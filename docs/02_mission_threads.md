# Mission Threads

Mission threads are end-to-end walkthroughs of the CONOPS. Each step names the
function that does the work. That shows where every system requirement came from
and which parts of the architecture each thread exercises. The same threads are
modelled as SysML v2 use cases in [`model/40_mission_threads.sysml`](../model/40_mission_threads.sysml).
They are also run as simulation scenarios in the `uas-mission-autonomy` repo.

---

## MT-1 Nominal search (SearchForPersonInWater)

```mermaid
sequenceDiagram
    autonumber
    participant RCC
    participant OP as Operator
    participant MP as Mission Planning
    participant GC2 as Ground C2
    participant AC2 as Air C2
    participant MA as Mission Autonomy
    RCC->>GC2: SearchTasking (area, datum)
    GC2->>MP: tasking + available aircraft + NFZs
    MP->>MP: partition → tracks → deconflict → energy & link checks
    MP->>OP: 3 × MissionPlan (ICD-002) for review
    OP->>GC2: approve
    GC2->>AC2: MissionPlan (ICD-001 upload)
    AC2->>MA: plan accepted
    loop every 1 s
        AC2-->>GC2: Heartbeat + StateReport
    end
    MA->>MA: TRANSIT → SEARCH
    MA->>MA: detector confidence ≥ 0.8 → CONFIRM (orbit)
    MA->>AC2: DetectionReport
    AC2->>GC2: DetectionReport
    GC2->>OP: ALERT detection (≤ 2 s)
    GC2->>RCC: hand-off position
```

| Step | Function | Derived requirement(s) |
|---|---|---|
| Partition area across 1–3 aircraft | Mission Planning | SYS-MP-002 |
| Lay parallel search tracks | Mission Planning | SYS-MP-001 |
| Route around no-fly zones | Mission Planning | SYS-MP-003 |
| Predict energy, keep 20 % reserve | Mission Planning | SYS-MP-004 |
| Check radio range, place rally point | Mission Planning | SYS-MP-005 |
| Plan in ≤ 60 s | Mission Planning | SYS-MP-006 |
| Export ICD-002 plan | Mission Planning | SYS-MP-007 |
| Fly tracks within 50 m | Mission Autonomy | SYS-MA-001 |
| Orbit and report a detection | Mission Autonomy | SYS-MA-006 |
| 1 Hz state for up to 3 aircraft | C2 | SYS-C2-001, SYS-C2-004 |
| Alert operator ≤ 2 s | C2 | SYS-C2-005 |

## MT-2 Lost link (RecoverFromLostLink)

1. TERN-3 flies the far edge of its sub-area, ~58 km from the GCS. Heartbeats stop.
2. **Ground C2** declares the link lost 4 s after the last heartbeat (requirement ≤ 5 s) and alerts the operator (SYS-C2-002, SYS-C2-005).
3. **Air C2** also declares link loss after 4 s. Mission Autonomy keeps searching through short dropouts.
4. At 30 s without link, **Mission Autonomy** enters `LOST_LINK` and flies to the plan's rally point (SYS-MA-002). The planner put that point inside link range (SYS-MP-005).
5a. Link is regained on the way. The aircraft enters `HOLD` at the rally point and waits for the operator (SYS-MA-003). The operator sends `RESUME`.
5b. There is still no link 120 s after reaching the rally point. The aircraft returns to launch.
6. Throughout, the onboard geofence vets every contingency course (SYS-MA-007).

## MT-3 GNSS degradation (RecoverFromGNSSDegradation)

1. Jamming near a port grows the estimated horizontal position error past 50 m.
2. The **NavIntegrityMonitor** trips. Mission Autonomy suspends the search and turns for launch. It sends a `ModeChange` (reason `NAV_DEGRADED`) within 2 s (SYS-MA-004).
3. Ground C2 alerts the operator (SYS-C2-005).
4. Why not keep searching? Above 50 m error, the 200 m no-fly-zone buffer and the track spacing can no longer be trusted.

## MT-4 Low energy (ManageLowEnergy)

1. A stronger-than-forecast headwind makes the aircraft burn energy faster than planned.
2. The **EnergyMonitor** computes the energy needed to return to launch from the current position each tick. When the remaining energy drops to that value plus 10 %, it triggers `RTL` (SYS-MA-005).
3. This backs up the plan-time 20 % reserve (SYS-MP-004), which can't anticipate a wrong forecast.

## MT-5 Operator override

At any point the operator can send `ABORT`, `HOLD`, `RESUME` or `GOTO`.
Ground C2 retries an unacknowledged command 3 times at 1 s intervals and then
marks it failed (SYS-C2-003). On the aircraft, `ABORT` outranks every behaviour
except the geofence (SYS-MA-008, SYS-MA-009).
