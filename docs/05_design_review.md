# Design Review Package — TERN SAR UAS

This page shows how the artifacts in this repository would be presented at
a system design review. It lists the entry criteria, what each one is checked
against, and the open items.

## Entry criteria

| # | Criterion | Evidence | Status |
|---|---|---|---|
| 1 | CONOPS baselined, stakeholder needs agreed | [01_CONOPS.md](01_CONOPS.md), STK-001…007 | ✅ |
| 2 | Every need decomposed into ≥ 1 system requirement | `tools/trace.py` check | ✅ automated |
| 3 | Every system requirement allocated to one function and satisfied in the model | `tools/trace.py` check against `model/50_allocation.sysml` | ✅ automated |
| 4 | Requirements pass quality checks (shall, no vague terms, no TBD) | `tools/trace.py` check | ✅ automated |
| 5 | Interfaces defined for every boundary that crosses functions | [04_interfaces.md](04_interfaces.md), ICD-002 JSON Schema | ✅ |
| 6 | SysML v2 model parses and validates with the OMG pilot implementation | CI job `sysml-validate` | ✅ automated |
| 7 | Every system requirement has a verification method and named evidence | `tools/trace.py` check | ✅ automated |
| 8 | Verification evidence collected | [`reports/trace_matrix.md`](../reports/trace_matrix.md): **22/22 system requirements VERIFIED**, with measured values | ✅ automated |

## Risks and open items

| ID | Risk / issue | L | I | Mitigation | Owner |
|---|---|---|---|---|---|
| R-1 | Real C2 range over water varies with sea state and antenna height; 50 km may be optimistic. | 3 | 4 | Rally point placed at 80 % of rated range; flight-test range characterisation before fielding. | C2 |
| R-2 | Detector false-alarm rate unknown; frequent CONFIRM orbits would erode coverage. | 3 | 3 | 0.8 confidence gate; operator RESUME from CONFIRM; track false-alarm rate in sim. | Autonomy |
| R-3 | Energy model ignores wind; plan-time reserve could be consumed. | 4 | 4 | In-flight EnergyMonitor (SYS-MA-005) is the backstop. Next step: add forecast wind to EnergyChecker. | Planning |
| R-4 | Position error estimate itself may be wrong under spoofing (not jamming). | 2 | 5 | Out of scope for this study; candidate requirement for INS/visual-nav cross-check. | Autonomy |
| R-5 | Single operator for 3 aircraft during simultaneous contingencies. | 2 | 4 | Alert prioritisation in AlertManager; human-in-the-loop study recommended. | C2 |

## Integration findings (from `uas-mission-autonomy` closed-loop simulation)

Full write-up: [uas-mission-autonomy/docs/FINDINGS.md](https://github.com/lesesnec/uas-mission-autonomy/blob/main/docs/FINDINGS.md)

| ID | Finding | Disposition | Requirements affected |
|---|---|---|---|
| F-1 | Holding where the link came back put the aircraft on the edge of radio range: 274 alerts per mission | Fixed: hold at the rally point (7 alerts). Mode spec and ICD-001 updated. | SYS-MA-003 (clarify location) |
| F-2 | Planned out-of-range legs (SYS-MP-005) contradict the lost-link rule (SYS-MA-002); TERN-3 can never finish its search | **CP-001**: add `plannedLinkLossWindows` to ICD-002 | SYS-MP-005, SYS-MA-002, ICD-002 |
| F-3 | 15 m/s crosswind gave 105 m cross-track error (limit 50 m) | Fixed: wind-triangle feed-forward (24 m) | SYS-MA-001 |
| F-4 | 10 % low-energy margin left 31 Wh at landing under 1.5× power draw | **CP-002**: add a 200 Wh floor | SYS-MA-005 |

Every requirement passed on its own tests, but F-1 and F-2 only showed up
when the functions ran together. This is the reason the verification plan
includes end-to-end mission-thread scenarios as well as tests for each
requirement.

## Next steps

1. Disposition CP-001 and CP-002; update requirements.yaml and re-baseline (rev C).
2. Add wind to the planner's energy model (closes R-3).
3. Add a GNSS-spoofing requirement and an integrity cross-check (R-4).
4. Hardware-in-the-loop test of ICD-001 over a real radio link.
