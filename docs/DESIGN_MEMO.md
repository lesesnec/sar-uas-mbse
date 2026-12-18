# Design Memo: Maritime SAR UAS System Design

Author: Christiane Lesesne · December 2026

## 1. Problem

A vessel is missing at sea. The goal is a team of three autonomous drones (TERN) that can search a 400 km² ocean area and find survivors. The drones have to stay safe and in contact with operators even when GPS, the radio link or the weather works against them. This repo defines what that system must do, and then it proves that the design actually does it. It goes from a Concept of Operations (CONOPS) to 7 stakeholder needs, 24 system requirements, a SysML v2 architecture, two interface control documents and a traceability matrix.

## 2. Key decisions

- **I modeled the system instead of only documenting it.** The architecture is written in SysML v2, a text-based modeling language. It is split into Mission Planning, Mission Autonomy and Command & Control (C2), and every requirement is allocated to one of them with a `satisfy` relationship. CI checks the model with the OMG reference implementation, so it can't quietly drift away from the requirements.
- **Requirements have one source of truth.** All requirements live in a single YAML file. A script generates the SysML requirement and verification packages from it, and CI fails if the model is out of date.
- **Every requirement must be testable and traced.** Each of the 24 requirements traces up to a stakeholder need and down to an automated test in the planner or autonomy repo. The test results are fed back in, and the traceability matrix shows 24/24 VERIFIED. A lint rejects untestable wording (INCOSE rules).
- **Two safeguards for every serious hazard.** The hazard analysis (HAZ-01 to HAZ-07) requires every hazard rated Hazardous or worse to be mitigated by requirements in at least two different subsystems. The checker enforces this.
- **Changes go through change control.** Rev B is frozen as a baseline. Every change since then is tied to a change proposal (CP-001 to CP-005), and `impact.py` reports what each change touches.

## 3. Alternatives rejected

- **Word or Excel requirements.** They are easier to start with, but nothing can check them automatically, so gaps and stale models go unnoticed until a review.
- **A graphical-only modeling tool.** Cameo-style diagrams are the industry norm, but they can't be diffed, reviewed in a pull request or validated in CI. A text-based model fits a version-controlled workflow.
- **Single-layer safety.** It is simpler, but one software bug could cause a hazard. Simulation showed this: a strong-wind geofence bug got past every scripted test (finding F-5), and a second safeguard in the planner closed the gap.

## 4. What I tested and found

- **Requirement quality check.** I added the word "quickly" to SYS-MA-002, the lost-link rule. The trace checker failed with `ERROR SYS-MA-002 ambiguous term 'quickly'`, because "quickly" can't be verified. The model check also reported `Generated model is out of date: 10_requirements.sysml`. Either error would block a merge in CI.
- **Change impact.** `python3 tools/impact.py SYS-MA-002` showed what that one requirement touches. It traces to need STK-003, is satisfied by `aircraft.autonomy.contingencyManager` and mitigates HAZ-03 (unpredictable behavior after link loss, rated Hazardous). It also names the exact autonomy test that would have to be re-run.
- **Integration found real conflicts.** Two requirements that were each correct contradicted each other: the planner was allowed to plan legs out of radio range, and autonomy aborted after 30 s without a link. Together, one aircraft could never finish its search. That finding, plus three others from simulation, drove a formal revision from rev B to rev C (CP-001 to CP-004). That is the same change-control process real programs use.
- **An open trade.** The planner's trade study showed that "≥ 95 % coverage" doesn't measure what matters. The baseline finds only 56 % of survivors within 2 hours. CP-005 proposes a time-to-detect requirement and is open pending a stakeholder decision.

## 5. What I'd do next

- Close CP-005 by adding a time-to-detect requirement, after agreeing on a target with the (notional) customer.
- Import the SysML v2 model into a commercial tool such as Cameo for a formal design review, and add requirements for night-time search with thermal cameras.
