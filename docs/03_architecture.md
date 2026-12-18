# Logical Architecture and Design Decisions

Model: [`model/20_logical_architecture.sysml`](../model/20_logical_architecture.sysml),
[`model/30_behavior.sysml`](../model/30_behavior.sysml),
[`model/50_allocation.sysml`](../model/50_allocation.sysml)

## 1. Decomposition

The system requirements are allocated to three logical functions. Each function
is broken down into components that each satisfy specific requirements.

```mermaid
flowchart TB
    subgraph GCS[Ground Control Station]
        subgraph MP[Mission Planning]
            AP[AreaPartitioner<br/>SYS-MP-002]
            CP[CoveragePlanner<br/>SYS-MP-001]
            RD[RouteDeconflictor<br/>SYS-MP-003]
            EC[EnergyChecker<br/>SYS-MP-004]
            LR[LinkRangeChecker<br/>SYS-MP-005]
            PE[PlanExporter<br/>SYS-MP-007]
        end
        subgraph GC2[Ground C2]
            FM[FleetManager<br/>SYS-C2-001, -004]
            LMg[LinkMonitor<br/>SYS-C2-002, -006]
            CM[CommandManager<br/>SYS-C2-003]
            AM[AlertManager<br/>SYS-C2-005]
        end
        MP -- "ICD-002 MissionPlan" --> GC2
    end
    subgraph AV["Air Vehicle (×3)"]
        subgraph AC2[Air C2]
            LMa[LinkMonitor<br/>SYS-C2-002, -006]
        end
        subgraph MA[Mission Autonomy]
            EX[BehaviorExecutive<br/>SYS-MA-008, -009]
            CMg[ContingencyManager<br/>SYS-MA-002, -003]
            GF[GeofenceMonitor<br/>SYS-MA-007]
            EM[EnergyMonitor<br/>SYS-MA-005]
            NM[NavIntegrityMonitor<br/>SYS-MA-004]
            DM[DetectionManager<br/>SYS-MA-006]
            WG[WaypointGuidance<br/>SYS-MA-001]
        end
        NAV[(Navigation)] --> NM
        EOIR[(EO/IR payload)] --> DM
        WG --> FCS[(Flight control)]
    end
    GC2 <-- "ICD-001 C2 link" --> AC2
    AC2 --- MA
```

Components in `( )` are bought-in services outside this design package. Their
interfaces to autonomy (`NavSolutionPort`, `DetectionPort`, `GuidancePort`) are
still modelled, because Mission Autonomy's requirements depend on them.

## 2. Key design decisions (trade studies)

### TS-1 Behavior arbitration: behavior tree vs. finite state machine

| Criterion (weight) | Flat FSM | Hierarchical FSM | **Behavior tree with fixed-priority fallback** |
|---|---|---|---|
| Inspectability of priority order (0.30) | 2: priority is implicit in dozens of transitions | 3 | **5: priority is the left-to-right order of one node** |
| Ease of adding a contingency (0.25) | 1: new transitions from every state (see `30_behavior.sysml`: 5 per contingency) | 3 | **5: insert one subtree** |
| Reactivity (re-evaluate every tick) (0.20) | 3 | 3 | **5** |
| Testability per behavior (0.15) | 3 | 4 | **4** |
| Team familiarity / tooling (0.10) | **5** | 4 | 3 |
| **Weighted score** | 2.40 | 3.25 | **4.65** |

**Decision:** implement Mission Autonomy as a behavior tree whose root is a
fixed-priority *Fallback* node, ordered as in SYS-MA-008. The SysML state machine
in `30_behavior.sysml` is kept as the **specification** of observable modes. The
autonomy repo's tests check that the behavior tree produces exactly those modes.

### TS-2 Where lost-link logic lives: ground vs. air

The aircraft must act when the link is down, so the decision has to be made
**on the aircraft**. The ground side only has to *agree* that the link is lost so
it can tell the operator. Both sides use the same 4 s heartbeat timeout (requirement: ≤ 5 s)
(SYS-C2-002). The longer 30 s autonomy threshold (SYS-MA-002) lets short dropouts
pass without triggering a contingency.

### TS-3 Lost-link destination: rally point vs. immediate return-to-launch

Going straight home throws away the rest of the search whenever the aircraft
flies briefly out of range. A **planned rally point inside link range** gives
the link a chance to come back before the aircraft commits to returning. The
planner places the point and checks it (outside no-fly zones, inside range).
The aircraft only has to fly to it, so the onboard logic stays simple.

### TS-4 Area partitioning: equal-area strips vs. Voronoi vs. auction

Equal-area strips along the area's long axis were chosen. They are
deterministic, run in milliseconds, and give each aircraft one convex-ish region,
which keeps track turns to a minimum. An auction-based allocator would cope better
with aircraft that differ from each other, but all TERN aircraft are identical,
so it is not needed for now.

## 3. Requirement allocation summary

| Function | Requirements | Count |
|---|---|---|
| Mission Planning | SYS-MP-001 … 007 | 7 |
| Mission Autonomy | SYS-MA-001 … 009 | 9 |
| Command and Control | SYS-C2-001 … 006 | 6 |

The live, generated version with satisfy relationships and verification status
is in [`reports/trace_matrix.md`](../reports/trace_matrix.md).

## 4. Mode specification

```mermaid
stateDiagram-v2
    [*] --> PREFLIGHT
    PREFLIGHT --> TRANSIT: PlanAccepted
    TRANSIT --> SEARCH: on station
    SEARCH --> CONFIRM: DetectionConfirmed (≥0.8)
    CONFIRM --> SEARCH: OperatorResume
    SEARCH --> RTL: SearchComplete
    TRANSIT --> LOST_LINK: LinkLost (30 s)
    SEARCH --> LOST_LINK: LinkLost
    CONFIRM --> LOST_LINK: LinkLost
    HOLD --> LOST_LINK: LinkLost
    LOST_LINK --> HOLD: LinkRegained
    LOST_LINK --> RTL: RallyTimeout (120 s)
    TRANSIT --> HOLD: OperatorHold
    SEARCH --> HOLD: OperatorHold
    CONFIRM --> HOLD: OperatorHold
    HOLD --> SEARCH: OperatorResume
    note right of RTL
      Entered from any airborne mode on
      OperatorAbort, LowEnergy or NavDegraded
    end note
    RTL --> LANDED: Landed
    LANDED --> [*]
```
