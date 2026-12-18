"""Requirements traceability and verification-closure checker for TERN.

Checks, in order:
  1. Requirement set health   - unique/well-formed IDs, parents exist, every need
                                is decomposed, every system requirement is allocated
                                and has a verification method and evidence.
  2. Requirement quality      - "shall" statements, no ambiguous wording, no TBDs.
  3. Model consistency        - every requirement appears in the SysML v2 model with
                                the same name; every system requirement has a satisfy
                                relationship that lands inside its allocated function.
  4. Hazard mitigation      - every hazard in hazards.yaml is mitigated by existing
                                requirements; Catastrophic/Hazardous hazards need
                                mitigations in two or more functions (defense in depth).
  5. Verification closure     - (optional) reads verification result files exported by
                                the implementation repos and marks each requirement
                                VERIFIED / FAILED / NOT RUN, with measured values.

Writes reports/trace_matrix.md, reports/trace_matrix.csv and reports/trace_graph.md.
Exit status is non-zero if any ERROR is found (or, with --strict, if any system
requirement is not VERIFIED).

    python tools/trace.py --evidence verification/evidence/*.json
"""
from __future__ import annotations

import argparse
import csv
import json
import re
import sys
from collections import defaultdict
from dataclasses import dataclass, field
from pathlib import Path

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent))

from reqlib import (  # noqa: E402
    FUNCTION_PREFIX,
    ID_RE,
    ROOT,
    Requirement,
    load_hazards,
    load_requirements,
    model_requirements,
    model_satisfactions,
    read_model,
)

# Where each logical function lives in the reference configuration (model/20, model/50).
ALLOCATION_ROOTS = {
    "MissionPlanning": ("gcs.planning",),
    "MissionAutonomy": ("aircraft.autonomy",),
    "CommandAndControl": ("gcs.c2", "aircraft.c2"),
}
VERIFICATION_METHODS = {"Test", "Analysis", "Inspection", "Demonstration"}

# INCOSE Guide to Writing Requirements: vague terms and escape clauses.
AMBIGUOUS_TERMS = [
    "adequate", "appropriate", "as appropriate", "as possible", "as required",
    "easy", "efficient", "fast", "flexible", "if possible", "maximize", "minimize",
    "quickly", "robust", "sufficient", "user-friendly", "etc", "and/or", "tbd", "tbr",
    "several", "some", "various", "normally", "approximately",
]


@dataclass
class Finding:
    level: str  # ERROR | WARN
    req: str
    msg: str

    def __str__(self) -> str:
        return f"{self.level:5} {self.req:11} {self.msg}"


SEVERE = {"Catastrophic", "Hazardous"}


@dataclass
class TraceResult:
    reqs: list[Requirement]
    hazards: list[dict] = field(default_factory=list)
    findings: list[Finding] = field(default_factory=list)
    children: dict[str, list[str]] = field(default_factory=lambda: defaultdict(list))
    satisfied_by: dict[str, list[str]] = field(default_factory=lambda: defaultdict(list))
    evidence: dict[str, dict] = field(default_factory=dict)  # nodeid -> result record
    status: dict[str, str] = field(default_factory=dict)

    @property
    def errors(self) -> list[Finding]:
        return [f for f in self.findings if f.level == "ERROR"]

    def add(self, level: str, req: str, msg: str) -> None:
        self.findings.append(Finding(level, req, msg))


# --------------------------------------------------------------------------- checks
def check_set(res: TraceResult) -> None:
    ids = [r.id for r in res.reqs]
    by_id = {r.id: r for r in res.reqs}
    for rid in {i for i in ids if ids.count(i) > 1}:
        res.add("ERROR", rid, "duplicate requirement ID")
    titles = [r.title for r in res.reqs]
    for t in {t for t in titles if titles.count(t) > 1}:
        res.add("ERROR", "-", f"duplicate requirement title '{t}'")

    for r in res.reqs:
        if not ID_RE.match(r.id):
            res.add("ERROR", r.id, "ID does not match STK-nnn or SYS-(MP|MA|C2)-nnn")
            continue
        for p in r.parents:
            if p not in by_id:
                res.add("ERROR", r.id, f"parent {p} does not exist")
            else:
                res.children[p].append(r.id)
        if r.is_stakeholder:
            continue
        if not r.parents:
            res.add("ERROR", r.id, "system requirement has no parent need (orphan)")
        prefix = r.id.split("-")[1]
        if r.allocated_to != FUNCTION_PREFIX[prefix]:
            res.add("ERROR", r.id, f"allocated_to={r.allocated_to} but ID prefix implies {FUNCTION_PREFIX[prefix]}")
        v = r.verification or {}
        if v.get("method") not in VERIFICATION_METHODS:
            res.add("ERROR", r.id, f"verification method must be one of {sorted(VERIFICATION_METHODS)}")
        if not r.evidence:
            res.add("ERROR", r.id, "no verification evidence identified")

    for r in res.reqs:
        if r.is_stakeholder and r.id not in res.children:
            res.add("ERROR", r.id, "stakeholder need is not decomposed into any system requirement")


def check_quality(res: TraceResult) -> None:
    for r in res.reqs:
        text = " ".join(r.text.lower().split())
        if not r.is_stakeholder:
            n = len(re.findall(r"\bshall\b", text))
            if n == 0:
                res.add("ERROR", r.id, "system requirement has no 'shall'")
            elif n > 2:
                res.add("WARN", r.id, f"{n} 'shall' clauses - consider splitting")
        for term in AMBIGUOUS_TERMS:
            if re.search(r"(?<![\w-])" + re.escape(term) + r"(?![\w-])", text):
                res.add("WARN" if r.is_stakeholder else "ERROR", r.id, f"ambiguous term '{term}'")
        if not r.rationale:
            res.add("WARN", r.id, "no rationale recorded")


def check_model(res: TraceResult, model_src: str) -> None:
    declared = model_requirements(model_src)
    for r in res.reqs:
        if r.id not in declared:
            res.add("ERROR", r.id, "not declared in SysML model (run tools/gen_sysml.py)")
        elif declared[r.id] != r.title:
            res.add("ERROR", r.id, f"model name '{declared[r.id]}' != '{r.title}'")
    for rid in set(declared) - {r.id for r in res.reqs}:
        res.add("ERROR", rid, "declared in model but not in requirements.yaml")

    title_to_id = {r.title: r.id for r in res.reqs}
    for title, path in model_satisfactions(model_src):
        rid = title_to_id.get(title)
        if rid is None:
            res.add("ERROR", "-", f"satisfy references unknown requirement '{title}'")
            continue
        res.satisfied_by[rid].append(path)

    for r in res.reqs:
        if r.is_stakeholder:
            continue
        paths = res.satisfied_by.get(r.id, [])
        if not paths:
            res.add("ERROR", r.id, "no satisfy relationship in model (unallocated)")
            continue
        roots = ALLOCATION_ROOTS.get(r.allocated_to or "", ())
        for p in paths:
            if not any(p == root or p.startswith(root + ".") for root in roots):
                res.add("ERROR", r.id, f"satisfied by '{p}', outside allocated function {r.allocated_to}")


def check_hazards(res: TraceResult) -> None:
    by_id = {r.id: r for r in res.reqs}
    for h in res.hazards:
        mit = h.get("mitigations", [])
        if not mit:
            res.add("ERROR", h["id"], "hazard has no mitigating requirement")
            continue
        missing = [m for m in mit if m not in by_id]
        for m in missing:
            res.add("ERROR", h["id"], f"mitigation {m} does not exist")
        functions = {by_id[m].allocated_to for m in mit if m in by_id}
        if h.get("severity") in SEVERE and len(functions) < 2:
            res.add("ERROR", h["id"], f"{h['severity']} hazard mitigated in only one function "
                    f"({', '.join(sorted(functions))}); defense in depth needs two")


def hazard_status(res: TraceResult, h: dict) -> str:
    sts = [res.status.get(m) for m in h.get("mitigations", [])]
    if not (sts and all(s == "VERIFIED" for s in sts)):
        return "OPEN"
    return "RESIDUAL" if h.get("residual") else "MITIGATED"


def load_evidence(res: TraceResult, files: list[Path]) -> None:
    for f in files:
        data = json.loads(Path(f).read_text())
        repo = data["repo"]
        for rec in data["results"]:
            rec = dict(rec, repo=repo, commit=data.get("commit", "?"))
            res.evidence[f"{repo}::{rec['nodeid']}"] = rec


def check_verification(res: TraceResult, have_evidence: bool) -> None:
    for r in res.reqs:
        if r.is_stakeholder:
            continue
        outcomes = []
        for ev in r.evidence:
            rec = res.evidence.get(ev)
            if rec is None:
                outcomes.append("missing")
                if have_evidence:
                    res.add("WARN", r.id, f"no result for {ev}")
                continue
            if r.id not in rec.get("requirements", []):
                res.add("ERROR", r.id, f"{ev} ran but is not tagged with {r.id}")
            outcomes.append(rec["outcome"])
        if outcomes and all(o == "passed" for o in outcomes):
            res.status[r.id] = "VERIFIED"
        elif any(o == "failed" for o in outcomes):
            res.status[r.id] = "FAILED"
            res.add("ERROR", r.id, "verification evidence FAILED")
        elif any(o == "passed" for o in outcomes):
            res.status[r.id] = "PARTIAL"
        else:
            res.status[r.id] = "NOT RUN"

    for r in res.reqs:
        if r.is_stakeholder:
            kids = res.children.get(r.id, [])
            sts = [res.status.get(k) for k in kids]
            res.status[r.id] = "VERIFIED" if kids and all(s == "VERIFIED" for s in sts) else "OPEN"


def run(evidence_files: list[Path] | None = None) -> TraceResult:
    _, reqs = load_requirements()
    res = TraceResult(reqs, hazards=load_hazards())
    check_set(res)
    check_quality(res)
    check_model(res, read_model())
    check_hazards(res)
    load_evidence(res, evidence_files or [])
    check_verification(res, bool(evidence_files))
    return res


# --------------------------------------------------------------------------- reports
def _measured(res: TraceResult, r: Requirement) -> str:
    vals = []
    for ev in r.evidence:
        rec = res.evidence.get(ev)
        if rec:
            for k, v in (rec.get("measured") or {}).items():
                vals.append(f"{k}={v}")
    return "; ".join(vals)


def write_reports(res: TraceResult, outdir: Path) -> None:
    outdir.mkdir(parents=True, exist_ok=True)
    sysreqs = [r for r in res.reqs if not r.is_stakeholder]
    stk = [r for r in res.reqs if r.is_stakeholder]
    icon = {"VERIFIED": "✅", "FAILED": "❌", "PARTIAL": "🟡", "NOT RUN": "⚪", "OPEN": "⚪"}

    n_ver = sum(res.status.get(r.id) == "VERIFIED" for r in sysreqs)
    lines = [
        "# TERN Requirements Traceability Matrix",
        "",
        "_Generated by `tools/trace.py`. Do not edit by hand._",
        "",
        f"**System requirements verified: {n_ver}/{len(sysreqs)}** · "
        f"errors: {len(res.errors)} · warnings: {len(res.findings) - len(res.errors)}",
        "",
        "## Stakeholder needs → system requirements",
        "",
        "| Need | Title | Derived system requirements | Status |",
        "|---|---|---|---|",
    ]
    for r in stk:
        kids = ", ".join(res.children.get(r.id, [])) or "—"
        st = res.status.get(r.id, "OPEN")
        lines.append(f"| {r.id} | {r.title} | {kids} | {icon[st]} {st} |")
    lines += [
        "",
        "## System requirements → design → verification",
        "",
        "| Req | Title | Parents | Allocated to | Satisfied by (model) | Method | Evidence | Measured | Status |",
        "|---|---|---|---|---|---|---|---|---|",
    ]
    for r in sysreqs:
        st = res.status.get(r.id, "NOT RUN")
        ev = "<br>".join(f"`{e}`" for e in r.evidence)
        sat = "<br>".join(f"`{p}`" for p in res.satisfied_by.get(r.id, [])) or "—"
        lines.append(
            f"| {r.id} | {r.title} | {', '.join(r.parents)} | {r.allocated_to} | {sat} | "
            f"{(r.verification or {}).get('method', '—')} | {ev} | {_measured(res, r) or '—'} | {icon[st]} {st} |"
        )
    if res.hazards:
        lines += [
            "",
            "## Hazards → mitigating requirements",
            "",
            "| Hazard | Title | Severity | Mitigations | Functions | Status |",
            "|---|---|---|---|---|---|",
        ]
        by_id = {r.id: r for r in res.reqs}
        for h in res.hazards:
            fns = sorted({by_id[m].allocated_to for m in h["mitigations"] if m in by_id})
            st = hazard_status(res, h)
            lines.append(f"| {h['id']} | {h['title']} | {h['severity']} | {', '.join(h['mitigations'])} | "
                         f"{', '.join(fns)} | {'✅' if st == 'MITIGATED' else '🟡' if st == 'RESIDUAL' else '⚪'} {st} |")
            if h.get("residual"):
                lines.append(f"|  | ↳ residual risk: {' '.join(h['residual'].split())} | | | | |")
    if res.findings:
        lines += ["", "## Findings", "", "```"] + [str(f) for f in res.findings] + ["```"]
    (outdir / "trace_matrix.md").write_text("\n".join(lines) + "\n")

    with open(outdir / "trace_matrix.csv", "w", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["id", "title", "parents", "allocated_to", "satisfied_by", "method", "evidence", "measured", "status"])
        for r in sysreqs:
            w.writerow([
                r.id, r.title, ";".join(r.parents), r.allocated_to,
                ";".join(res.satisfied_by.get(r.id, [])),
                (r.verification or {}).get("method", ""), ";".join(r.evidence),
                _measured(res, r), res.status.get(r.id, "NOT RUN"),
            ])

    g = ["# TERN requirement tree", "", "```mermaid", "flowchart LR"]
    cls = {"VERIFIED": "ok", "FAILED": "bad", "PARTIAL": "part"}
    for r in res.reqs:
        node = r.id.replace("-", "_")
        g.append(f'    {node}["{r.id}<br/>{r.title}"]')
        if res.status.get(r.id) in cls:
            g.append(f"    class {node} {cls[res.status[r.id]]}")
    for r in sysreqs:
        for p in r.parents:
            g.append(f"    {p.replace('-', '_')} --> {r.id.replace('-', '_')}")
    g += [
        "    classDef ok fill:#d4f7dc,stroke:#1a7f37",
        "    classDef bad fill:#ffd7d5,stroke:#cf222e",
        "    classDef part fill:#fff8c5,stroke:#9a6700",
        "```",
    ]
    (outdir / "trace_graph.md").write_text("\n".join(g) + "\n")


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="TERN traceability checker")
    ap.add_argument("--evidence", nargs="*", type=Path, default=[], help="verification result JSON files")
    ap.add_argument("--out", type=Path, default=ROOT / "reports")
    ap.add_argument("--strict", action="store_true", help="fail unless every system requirement is VERIFIED")
    args = ap.parse_args(argv)

    res = run(args.evidence)
    write_reports(res, args.out)

    for f in res.findings:
        print(f)
    sysreqs = [r for r in res.reqs if not r.is_stakeholder]
    counts = defaultdict(int)
    for r in sysreqs:
        counts[res.status.get(r.id, "NOT RUN")] += 1
    print(
        f"\n{len(res.reqs) - len(sysreqs)} needs, {len(sysreqs)} system requirements | "
        + ", ".join(f"{k}: {v}" for k, v in sorted(counts.items()))
        + f" | {len(res.errors)} errors"
    )
    if res.errors:
        return 1
    open_haz = [h["id"] for h in res.hazards if hazard_status(res, h) == "OPEN"]
    if res.hazards:
        resid = [h["id"] for h in res.hazards if hazard_status(res, h) == "RESIDUAL"]
        print(f"{len(res.hazards)} hazards | {len(res.hazards) - len(open_haz)} with all mitigations verified"
              + (f" | residual risk open: {', '.join(resid)}" if resid else ""))
    if args.strict and counts.get("VERIFIED", 0) != len(sysreqs):
        print("--strict: not every system requirement is VERIFIED")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
