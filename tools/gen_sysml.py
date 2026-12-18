"""Generate SysML v2 requirement and verification packages from requirements.yaml.

The YAML file is the single source of truth for requirement text. Generating the
model keeps the two from drifting apart, and CI fails if the committed model is
out of date (``python tools/gen_sysml.py --check``).

Outputs
    model/10_requirements.sysml   requirement usages, derivation links, constraints
    model/60_verification.sysml   one verification case per evidence item
"""
from __future__ import annotations

import argparse
import sys
import textwrap
from pathlib import Path

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent))

from reqlib import ROOT, Requirement, load_requirements  # noqa: E402

FUNCTION_TYPES = {
    "MissionPlanning": "TERN_LogicalArchitecture::MissionPlanning",
    "MissionAutonomy": "TERN_LogicalArchitecture::MissionAutonomy",
    "CommandAndControl": "TERN_LogicalArchitecture::CommandAndControl",
}

HEADER = """\
/*
 * GENERATED FILE - DO NOT EDIT.
 * Source: requirements/requirements.yaml ({baseline})
 * Regenerate with: python tools/gen_sysml.py
 */
"""


def _doc(text: str, indent: str) -> str:
    body = textwrap.fill(" ".join(text.split()), width=88 - len(indent) - 3)
    lines = body.splitlines()
    out = [f"{indent}doc /* {lines[0]}"]
    out += [f"{indent}    * {ln}" for ln in lines[1:]]
    out[-1] += " */"
    return "\n".join(out)


def _req_block(r: Requirement) -> str:
    ind = "        "
    lines = [f"    requirement <'{r.id}'> {r.title} {{", _doc(r.text, ind)]
    if r.allocated_to:
        # Subject left untyped: requirements are satisfied by components *inside*
        # the allocated function, which do not specialize the function type.
        lines.append(f"{ind}subject fn; // allocated to {FUNCTION_TYPES[r.allocated_to]}")
    if r.measure:
        m = r.measure
        lines.append(f"{ind}attribute {m['name']} : {m['type']};")
        lines.append(f"{ind}require constraint {{ {m['name']} {m['op']} {m['value']} }}")
    lines.append("    }")
    return "\n".join(lines)


def render_requirements(baseline: str, reqs: list[Requirement]) -> str:
    stk = [r for r in reqs if r.is_stakeholder]
    sysr = [r for r in reqs if not r.is_stakeholder]
    by_id = {r.id: r for r in reqs}
    out = [HEADER.format(baseline=baseline)]
    out.append("package TERN_Requirements {")
    out.append("    private import ScalarValues::*;")
    out.append("    private import ISQ::*;")
    out.append("    private import SI::*;")
    out.append("    private import RequirementDerivation::*;")
    out.append("    private import TERN_LogicalArchitecture::*;\n")
    out.append("    /* ================= Stakeholder needs ================= */")
    for r in stk:
        out.append(_req_block(r))
    out.append("\n    /* ================= System requirements ================= */")
    current = None
    for r in sysr:
        if r.allocated_to != current:
            current = r.allocated_to
            out.append(f"\n    /* ---- allocated to {current} ---- */")
        out.append(_req_block(r))
    out.append("\n    /* ================= Derivation (trace up) ================= */")
    for r in sysr:
        for p in r.parents:
            out.append(
                f"    #derivation connection {{ end #original ::> {by_id[p].title}; "
                f"end #derive ::> {r.title}; }}"
            )
    out.append("}")
    return "\n".join(out) + "\n"


def render_verification(baseline: str, reqs: list[Requirement]) -> str:
    out = [HEADER.format(baseline=baseline)]
    out.append("package TERN_Verification {")
    out.append("    private import VerificationCases::*;")
    out.append("    private import TERN_Requirements::*;\n")
    for r in reqs:
        if r.is_stakeholder or not r.verification:
            continue
        for i, ev in enumerate(r.verification.get("evidence", []), start=1):
            name = f"vc_{r.title}_{i}"
            out.append(f"    verification {name} {{")
            out.append(f"        doc /* {r.verification['method']}: {ev} */")
            out.append("        objective {")
            out.append(f"            verify {r.title};")
            out.append("        }")
            out.append("    }")
    out.append("}")
    return "\n".join(out) + "\n"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--check", action="store_true", help="fail if generated files are stale")
    args = ap.parse_args(argv)

    baseline, reqs = load_requirements()
    targets = {
        ROOT / "model" / "10_requirements.sysml": render_requirements(baseline, reqs),
        ROOT / "model" / "60_verification.sysml": render_verification(baseline, reqs),
    }
    stale = []
    for path, text in targets.items():
        if args.check:
            if not path.exists() or path.read_text() != text:
                stale.append(path.name)
        else:
            path.write_text(text)
            print(f"wrote {path.relative_to(ROOT)}")
    if stale:
        print("Generated model is out of date: " + ", ".join(stale))
        print("Run: python tools/gen_sysml.py")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
