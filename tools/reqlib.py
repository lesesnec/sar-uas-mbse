"""Shared loading and parsing helpers for the TERN requirements toolchain."""
from __future__ import annotations

import re
from dataclasses import dataclass, field
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
REQ_FILE = ROOT / "requirements" / "requirements.yaml"
HAZARD_FILE = ROOT / "requirements" / "hazards.yaml"
MODEL_DIR = ROOT / "model"

ID_RE = re.compile(r"^(STK-\d{3}|SYS-(MP|MA|C2)-\d{3})$")
FUNCTION_PREFIX = {"MP": "MissionPlanning", "MA": "MissionAutonomy", "C2": "CommandAndControl"}


@dataclass
class Requirement:
    id: str
    title: str
    text: str
    rationale: str = ""
    parents: list[str] = field(default_factory=list)
    allocated_to: str | None = None
    verification: dict | None = None
    measure: dict | None = None
    change: str | None = None

    @property
    def is_stakeholder(self) -> bool:
        return self.id.startswith("STK-")

    @property
    def evidence(self) -> list[str]:
        return list((self.verification or {}).get("evidence", []))


def load_requirements(path: Path = REQ_FILE) -> tuple[str, list[Requirement]]:
    data = yaml.safe_load(path.read_text())
    reqs = [Requirement(**r) for r in data.get("stakeholder_needs", [])]
    reqs += [Requirement(**r) for r in data.get("system_requirements", [])]
    return data.get("baseline", "unbaselined"), reqs


# --------------------------------------------------------------------------- model parsing
# A deliberately small parser: it only needs to find requirement declarations and
# satisfy relationships, not understand the full SysML v2 grammar. Full syntax and
# semantic validation is done by the OMG pilot implementation in CI.

_COMMENT_RE = re.compile(r"/\*.*?\*/|//[^\n]*", re.S)
_REQ_DECL_RE = re.compile(r"requirement\s+<'([^']+)'>\s+(\w+)")
_SATISFY_RE = re.compile(r"satisfy\s+(?:requirement\s+)?([\w:]+)\s+by\s+([\w.:]+)\s*;")


def read_model(model_dir: Path = MODEL_DIR) -> str:
    return "\n".join(p.read_text() for p in sorted(model_dir.glob("*.sysml")))


def strip_comments(src: str) -> str:
    return _COMMENT_RE.sub("", src)


def model_requirements(src: str) -> dict[str, str]:
    """Return {requirement id: element name} declared in the model."""
    return {m.group(1): m.group(2) for m in _REQ_DECL_RE.finditer(strip_comments(src))}


def model_satisfactions(src: str) -> list[tuple[str, str]]:
    """Return [(requirement element name, satisfying feature path)]."""
    out = []
    for m in _SATISFY_RE.finditer(strip_comments(src)):
        out.append((m.group(1).split("::")[-1], m.group(2)))
    return out


def load_hazards(path: Path = HAZARD_FILE) -> list[dict]:
    if not path.exists():
        return []
    return yaml.safe_load(path.read_text()).get("hazards", [])
