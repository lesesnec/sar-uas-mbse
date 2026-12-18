"""Unit tests for the traceability checker: each check must catch the defect it targets."""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import gen_sysml  # noqa: E402
import trace  # noqa: E402
from reqlib import Requirement, model_satisfactions  # noqa: E402


def _stk(i="STK-001", title="need"):
    return Requirement(id=i, title=title, text="The operator needs a thing.", rationale="r")


def _sys(i="SYS-MP-001", title="req", parents=("STK-001",), text=None, alloc="MissionPlanning", evidence=("r::t",)):
    return Requirement(
        id=i, title=title, text=text or "The Mission Planning function shall do a thing.",
        rationale="r", parents=list(parents), allocated_to=alloc,
        verification={"method": "Test", "evidence": list(evidence)},
    )


def _msgs(res):
    return [(f.level, f.req, f.msg) for f in res.findings]


def test_baseline_is_clean():
    res = trace.run()
    assert res.errors == [], "\n".join(map(str, res.errors))


def test_generated_model_is_current():
    assert gen_sysml.main(["--check"]) == 0


def test_orphan_system_requirement():
    res = trace.TraceResult([_stk(), _sys(parents=())])
    trace.check_set(res)
    assert any("orphan" in m for _, _, m in _msgs(res))


def test_undecomposed_need():
    res = trace.TraceResult([_stk(), _stk("STK-002", "other"), _sys()])
    trace.check_set(res)
    assert ("ERROR", "STK-002", "stakeholder need is not decomposed into any system requirement") in _msgs(res)


def test_dangling_parent():
    res = trace.TraceResult([_stk(), _sys(parents=("STK-001", "STK-999"))])
    trace.check_set(res)
    assert any("STK-999 does not exist" in m for _, _, m in _msgs(res))


def test_wrong_allocation_prefix():
    res = trace.TraceResult([_stk(), _sys(alloc="MissionAutonomy")])
    trace.check_set(res)
    assert any("prefix implies MissionPlanning" in m for _, _, m in _msgs(res))


def test_missing_evidence():
    res = trace.TraceResult([_stk(), _sys(evidence=())])
    trace.check_set(res)
    assert any("no verification evidence" in m for _, _, m in _msgs(res))


def test_ambiguous_and_missing_shall():
    res = trace.TraceResult([_sys(text="The planner should be fast and user-friendly.")])
    trace.check_quality(res)
    msgs = [m for _, _, m in _msgs(res)]
    assert "system requirement has no 'shall'" in msgs
    assert "ambiguous term 'fast'" in msgs
    assert "ambiguous term 'user-friendly'" in msgs


def test_satisfy_outside_allocated_function():
    src = """
    requirement <'STK-001'> need { }
    requirement <'SYS-MP-001'> req { }
    satisfy req by aircraft.autonomy.executive;
    """
    res = trace.TraceResult([_stk(), _sys()])
    trace.check_model(res, src)
    assert any("outside allocated function MissionPlanning" in m for _, _, m in _msgs(res))


def test_satisfy_parser_ignores_comments():
    src = "/* satisfy a by gcs.c2; */ satisfy b by gcs.planning; // satisfy c by x;"
    assert model_satisfactions(src) == [("b", "gcs.planning")]


def test_verification_status(tmp_path):
    ev = {
        "repo": "r", "commit": "abc",
        "results": [{"nodeid": "t", "requirements": ["SYS-MP-001"], "outcome": "failed"}],
    }
    f = tmp_path / "ev.json"
    f.write_text(json.dumps(ev))
    res = trace.TraceResult([_stk(), _sys()])
    trace.check_set(res)
    trace.load_evidence(res, [f])
    trace.check_verification(res, True)
    assert res.status["SYS-MP-001"] == "FAILED"
    assert res.status["STK-001"] == "OPEN"


def test_evidence_must_be_tagged(tmp_path):
    ev = {"repo": "r", "results": [{"nodeid": "t", "requirements": ["SYS-MA-001"], "outcome": "passed"}]}
    f = tmp_path / "ev.json"
    f.write_text(json.dumps(ev))
    res = trace.TraceResult([_stk(), _sys()])
    trace.check_set(res)
    trace.load_evidence(res, [f])
    trace.check_verification(res, True)
    assert any("not tagged with SYS-MP-001" in m for _, _, m in _msgs(res))
