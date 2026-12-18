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
| 7a | Every hazard mitigated by verified requirements; Catastrophic/Hazardous hazards mitigated in ≥ 2 functions | [requirements/hazards.yaml](../requirements/hazards.yaml), `tools/trace.py` check | ✅ automated, 1 residual risk open (HAZ-07) |
| 7b | Requirement changes since last baseline analysed for impact | [change log](06_change_log.md), `tools/impact.py` | ✅ |
| 8 | Verification evidence collected | [`reports/trace_matrix.md`](../reports/trace_matrix.md): **24/24 system requirements VERIFIED** (rev C), with measured values | ✅ automated |

## Risks and open items

| ID | Risk / issue | L | I | Mitigation | Owner |
|---|---|---|---|---|---|
| R-1 | Real C2 range over water varies with sea state and antenna height; 50 km may be optimistic. | 3 | 4 | Rally point placed at 80 % of rated range; flight-test range characterisation before fielding. | C2 |
| R-2 | Detector false-alarm rate unknown; frequent CONFIRM orbits would erode coverage. | 3 | 3 | 0.8 confidence gate; operator RESUME from CONFIRM; track false-alarm rate in sim. | Autonomy |
| R-3 | ~~Energy model ignores wind~~ **Closed (rev C)**: SYS-MP-008 wind-aware prediction, 1.3 % error vs. simulation. | 1 | 4 | — | Planning |
| R-4 | Position error estimate itself may be wrong under spoofing (not jamming). | 2 | 5 | Out of scope for this study; candidate requirement for INS/visual-nav cross-check. | Autonomy |
| R-5 | Single operator for 3 aircraft during simultaneous contingencies. | 2 | 4 | Alert prioritisation in AlertManager; human-in-the-loop study recommended. | C2 |

## Integration findings (from `uas-mission-autonomy` closed-loop simulation)

Full write-up: [uas-mission-autonomy/docs/FINDINGS.md](https://github.com/lesesnec/uas-mission-autonomy/blob/main/docs/FINDINGS.md)

| ID | Finding | Disposition | Requirements affected |
|---|---|---|---|
| F-1 | Holding where the link came back put the aircraft on the edge of radio range: 274 alerts per mission | Fixed: hold at the rally point (7 alerts). Mode spec and ICD-001 updated. | SYS-MA-003 (clarify location) |
| F-2 | Planned out-of-range legs (SYS-MP-005) contradict the lost-link rule (SYS-MA-002); TERN-3 can never finish its search | **Closed in rev C** (CP-001): planned link-loss windows; TERN-3 now completes its search | SYS-MP-005, SYS-MA-002, SYS-MA-010, ICD-002 v1.1 |
| F-3 | 15 m/s crosswind gave 105 m cross-track error (limit 50 m) | Fixed: wind-triangle feed-forward (24 m) | SYS-MA-001 |
| F-4 | 10 % low-energy margin left 31 Wh at landing under 1.5× power draw | **Closed in rev C** (CP-002): 200 Wh floor | SYS-MA-005 |
| F-5 | Monte Carlo campaign: 2/300 random missions entered a no-fly zone while loitering in strong wind | Fixed in both functions: wind-aware geofence + loiter-safe rally points; 0/300 after fix | SYS-MA-007, SYS-MP-005 |

Every requirement passed on its own tests, but F-1 and F-2 only showed up
when the functions ran together. This is the reason the verification plan
includes end-to-end mission-thread scenarios as well as tests for each
requirement.

## Next steps

1. Decide CP-005: time-to-detect requirement and fleet sizing (closes residual risk on HAZ-07).
2. Replace the uniform-survivor assumption with a drift-based probability map in the trade study.
3. Add a GNSS-spoofing requirement and an integrity cross-check (R-4).
4. Hardware-in-the-loop test of ICD-001 over a real radio link.
