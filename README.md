# sar-uas-mbse

**A model-based systems engineering (MBSE) design package for TERN, a notional
fleet of maritime search-and-rescue drones. It goes from a Concept of Operations
to stakeholder needs, system requirements, a SysML v2 architecture,
interface control documents and a traceability matrix. Test results from the
implementation repos are fed back in automatically to close verification.**

[![design-checks](https://github.com/lesesnec/sar-uas-mbse/actions/workflows/ci.yml/badge.svg)](https://github.com/lesesnec/sar-uas-mbse/actions/workflows/ci.yml)

**Status (baseline rev C): 24 / 24 system requirements VERIFIED · 7 / 7 hazards with verified mitigations (1 residual risk open) · 5 change proposals processed** ([traceability matrix](reports/trace_matrix.md) · [change log](docs/06_change_log.md))

**[Design memo](docs/DESIGN_MEMO.md)**: a one-page summary of the problem, key decisions, alternatives I rejected, what I tested, and what I would do next.

This is the first of three linked repositories:

| Repo | Role |
|---|---|
| **`sar-uas-mbse`** (this repo) | Systems engineering: CONOPS → requirements → architecture → interfaces → traceability |
| [`uas-mission-planner`](https://github.com/lesesnec/uas-mission-planner) | Mission Planning function: verifies SYS-MP-001…007 |
| [`uas-mission-autonomy`](https://github.com/lesesnec/uas-mission-autonomy) | Mission Autonomy + Command & Control: verifies SYS-MA-001…009, SYS-C2-001…006 |

```mermaid
flowchart LR
    CONOPS[CONOPS<br/>docs/01] --> MT[Mission threads<br/>docs/02]
    MT --> STK[7 stakeholder needs]
    STK --> SYS[24 system requirements<br/>requirements.yaml rev C]
    SYS -- gen_sysml.py --> MODEL[SysML v2 model<br/>model/*.sysml]
    MODEL --> ARCH[Logical architecture<br/>+ allocation]
    MODEL --> ICD[ICD-001 / ICD-002<br/>+ JSON Schema]
    ICD --> PLN[uas-mission-planner]
    ICD --> AUT[uas-mission-autonomy]
    PLN -- "verification/results.json" --> TRACE
    AUT -- "verification/results.json" --> TRACE
    HAZ[7 hazards<br/>hazards.yaml] --> TRACE
    SYS --> TRACE[trace.py<br/>traceability + closure]
    SYS -- "vs. frozen rev B" --> IMP[impact.py<br/>change record]
    MODEL --> TRACE
    TRACE --> RTM[reports/trace_matrix.md]
```

## What's in here

| Artifact | File |
|---|---|
| Concept of Operations: problem, operational concept, actors, phases, contingencies, measures of effectiveness | [docs/01_CONOPS.md](docs/01_CONOPS.md) |
| Mission threads: sequence diagrams and how each step derives a requirement | [docs/02_mission_threads.md](docs/02_mission_threads.md) |
| Logical architecture, 4 trade studies, mode specification | [docs/03_architecture.md](docs/03_architecture.md) |
| Interface control documents (C2 link, mission plan) | [docs/04_interfaces.md](docs/04_interfaces.md), [interfaces/](interfaces/) |
| Design review package: entry criteria, risks, integration findings | [docs/05_design_review.md](docs/05_design_review.md) |
| Configuration control: baselines, change proposals and dispositions | [docs/06_change_log.md](docs/06_change_log.md) |
| Requirements baseline rev C (single source of truth) + frozen rev B | [requirements/](requirements/) |
| Functional hazard assessment (7 hazards, severity, mitigations) | [requirements/hazards.yaml](requirements/hazards.yaml) |
| Change-impact report rev B → rev C (generated) | [reports/change_impact_rev-B_to_rev-C.md](reports/change_impact_rev-B_to_rev-C.md) |
| SysML v2 textual model | [model/](model/) |
| Traceability matrix and requirement tree (generated) | [reports/](reports/) |

### SysML v2 model

| File | Contents |
|---|---|
| `01_messages.sysml` | Item definitions for every ICD message |
| `02_context.sysml` | Operational context: RCC, operator, surface asset, airspace, GNSS |
| `10_requirements.sysml` | *Generated.* Requirement usages with measurable `require constraint`s and `#derivation` links |
| `20_logical_architecture.sysml` | Part, port and interface definitions for Mission Planning, C2 (ground/air) and Mission Autonomy; reference configuration |
| `30_behavior.sysml` | `MissionModes` state machine (the specification the behavior tree must exhibit) |
| `40_mission_threads.sysml` | Use cases for each mission thread |
| `50_allocation.sysml` | `satisfy` relationships from each requirement to the component that implements it |
| `60_verification.sysml` | *Generated.* Verification cases linking requirements to test evidence |

The model is validated in CI with the **OMG SysML v2 Pilot Implementation**
(`tools/sysml_validate/validate.sh`), the reference parser and validator for
the SysML v2 standard.

## The tools

### `trace.py`: traceability and verification closure

It runs the checks a design review would otherwise do by hand:

1. **Requirement set health.** IDs are unique and well formed, every parent
   exists, and there are no orphan requirements. Every stakeholder need is
   decomposed, and every system requirement is allocated and has a verification
   method and named evidence.
2. **Requirement quality.** Every system requirement is a "shall" statement and
   uses none of the vague words flagged by the INCOSE requirements-writing
   guide (*adequate, fast, user-friendly, TBD, and/or…*).
3. **Model consistency.** Every requirement appears in the SysML model under
   the same name, and every `satisfy` relationship lands *inside* the function
   the requirement is allocated to.
4. **Hazard mitigation.** Every hazard is mitigated by requirements that
   exist and are VERIFIED. Catastrophic and Hazardous hazards must be mitigated
   in **at least two different functions** (defense in depth), so a single
   software fault can't remove every protection. A hazard whose mitigations
   pass but aren't yet sufficient is marked RESIDUAL, not closed.
5. **Verification closure.** The tool reads the test results each
   implementation repo exports and marks each requirement VERIFIED, FAILED or
   NOT RUN, with the measured value next to the threshold.

### `impact.py`: change-impact analysis

```bash
python tools/impact.py SYS-MA-002            # what does changing this touch?
python tools/impact.py --baseline requirements/baselines/rev-B.yaml   # full change record
```

For any requirement it lists the needs it traces to, the model components that
satisfy it, the interface definitions that mention it, the tests to re-run,
the hazards it mitigates and the repositories affected. Compared against a
frozen baseline, it produces a change record with a word-level text diff of
every modified requirement. That record is what a change board reviews.

```bash
pip install -r requirements.txt
python tools/gen_sysml.py                      # regenerate model from requirements.yaml
python tools/trace.py --strict --evidence verification/evidence/*.json
python tools/impact.py --baseline requirements/baselines/rev-B.yaml
pytest                                         # 18 tests: each check catches the defect it targets
tools/sysml_validate/validate.sh               # needs Java 21; downloads the pilot implementation once
```

CI pulls the latest `verification/results.json` from both implementation repos
on every push. If either repo's tests start failing, this repo's build fails too.

## How the design evolved: rev B → rev C

Every requirement passed its own tests at rev B. Running whole missions, and
then hundreds of randomized fault missions, still turned up five design
problems. Two of them came from requirements that were each correct but
contradicted each other. They led to four approved change proposals and one
open one:

* **CP-001** changed three requirements, one interface and both implementation
  repos, so an aircraft can search beyond radio range in planned, bounded
  windows (TERN-3 went from *never finishing* to completing its search).
* **CP-005 (open)**: the planner's Monte Carlo trade study showed the coverage
  requirement is met (99.9 %) while only 56 % of survivors are found within
  2 hours. The requirement set measured the wrong thing for STK-001. That
  question goes back to the stakeholders.

Details: [change log](docs/06_change_log.md) · [design review](docs/05_design_review.md) ·
[autonomy findings](https://github.com/lesesnec/uas-mission-autonomy/blob/main/docs/FINDINGS.md) ·
[trade study](https://github.com/lesesnec/uas-mission-planner/blob/main/docs/trade_study.md)

## Scope

This is a student design study. TERN, the organizations and all numbers are
notional, chosen to be realistic for a Group 2 VTOL UAS. No proprietary or
controlled information was used.
