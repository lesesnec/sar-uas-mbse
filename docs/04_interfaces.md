# Interface Control Documents

Two interfaces cross the boundaries between the three mission functions. Both are
typed in the model (`model/01_messages.sysml`, `model/20_logical_architecture.sysml`)
and both are implemented in the companion repositories.

| ICD | Between | Transport | Implemented in |
|---|---|---|---|
| ICD-001 | Ground C2 ↔ Air C2 | UHF datalink, ~50 km line of sight | `uas-mission-autonomy/autonomy/c2.py` |
| ICD-002 | Mission Planning → Ground C2 → Mission Autonomy | JSON document | `uas-mission-planner/planner/export.py` (producer), `uas-mission-autonomy/autonomy/plan.py` (consumer) |

---

## ICD-001 Command and Control link

### 1. Common header

Every message carries:

| Field | Type | Notes |
|---|---|---|
| `senderId` | string | `GCS-1`, `TERN-1` … `TERN-3` |
| `seq` | uint32 | Per-sender, strictly increasing. Receivers **discard** any message with `seq ≤ last seen` from that sender (SYS-C2-006). |
| `timestamp` | float, s | Sender clock, mission elapsed time |

### 2. Messages

| Message | Direction | Rate / trigger | Payload | Requirement |
|---|---|---|---|---|
| `Heartbeat` | both | 1 Hz | header only | SYS-C2-002 |
| `StateReport` | air → ground | 2 Hz (so ≥ 1 Hz survives ~10 % packet loss) | lat, lon, alt, mode, battery Wh, link quality, est. position error | SYS-C2-001 |
| `Command` | ground → air | on operator action | `commandId`, `kind` ∈ {ABORT, HOLD, RESUME, GOTO}, optional target | SYS-MA-009 |
| `CommandAck` | air → ground | on receipt of `Command` | `commandId`, `accepted` | SYS-C2-003 |
| `ModeChange` | air → ground | on every mode transition | from, to, reason | SYS-C2-005, SYS-MA-004 |
| `DetectionReport` | air → ground | on confirmed detection | lat, lon, confidence | SYS-MA-006 |
| `MissionPlan` | ground → air | on upload | ICD-002 document | SYS-MP-007 |

### 3. Link-state behaviour

| Event | Ground C2 | Air C2 / Mission Autonomy |
|---|---|---|
| No heartbeat for 4 s (requirement ≤ 5 s) | Declare `LINK_LOST` for that aircraft; alert operator | Declare link lost; start 30 s contingency timer |
| No heartbeat for 30 s | Show "aircraft in lost-link contingency" | Enter `LOST_LINK`, fly to rally point |
| Heartbeat resumes | Declare `LINK_OK`; alert operator | If in `LOST_LINK` → `HOLD` at the rally point |
| Command not acked in 1 s | Retry (max 3), then mark `FAILED` and alert | — |

## ICD-002 MissionPlan

Normative definition: [`interfaces/icd-002-mission-plan.schema.json`](../interfaces/icd-002-mission-plan.schema.json)
(JSON Schema 2020-12). Producers **must** validate against it before export, and
consumers **must** reject a plan that fails validation.

Some requirements are enforced by the schema itself, so a plan that breaks
them can't be passed across the interface at all:

| Schema rule | Requirement |
|---|---|
| `predicted.energyFraction ≤ 0.8` | SYS-MP-004 |
| `constraints.nfzBuffer_m ≥ 200` | SYS-MP-003 |
| `rallyPoint` required | SYS-MP-005 |
| `waypoints[].legType` ∈ {TRANSIT, SEARCH, RETURN} | SYS-MA-001 (autonomy uses SEARCH legs for coverage) |
| `plannedLinkLoss[].predictedDuration_s ≤ 600` | SYS-MP-005, SYS-MA-010 (v1.1) |
| `forecastWind` (east/north m/s) | SYS-MP-008 (v1.1) |

### Version history

| Version | Baseline | Change |
|---|---|---|
| 1.0 | rev B | Initial |
| 1.1 | rev C | Adds `plannedLinkLoss` (CP-001: out-of-range legs are declared, not just flagged) and `forecastWind` (CP-003). Both optional, so 1.0 consumers still validate. |

### Coordinate conventions

* WGS-84 latitude/longitude, decimal degrees; altitude in metres above mean sea level.
* Planning and simulation internally use a local East-North-Up frame centred on
  the launch point (equirectangular approximation, error < 0.1 % over 100 km).

### Example

```json
{
  "icd": "ICD-002", "version": "1.1",
  "header": {"senderId": "GCS-1", "seq": 1, "timestamp": 0.0},
  "planId": "scenario_a-TERN-1", "vehicleId": "TERN-1",
  "launch": {"lat": 50.3700, "lon": -4.1400, "alt_m": 0},
  "waypoints": [
    {"seq": 0, "lat": 50.37, "lon": -4.14, "alt_m": 120, "legType": "TRANSIT"},
    {"seq": 1, "lat": 50.21, "lon": -4.31, "alt_m": 120, "legType": "SEARCH"}
  ],
  "rallyPoint": {"lat": 50.30, "lon": -4.20, "alt_m": 150},
  "constraints": {"nfzBuffer_m": 200, "linkRange_m": 50000, "trackSpacing_m": 480, "energyReserveFraction": 0.2},
  "plannedLinkLoss": [{"fromSeq": 18, "toSeq": 23, "predictedDuration_s": 410}],
  "forecastWind": {"east_mps": 0, "north_mps": -8},
  "predicted": {"distance_m": 98000, "duration_s": 3920, "energy_Wh": 1210, "energyFraction": 0.67,
                "coverageFraction": 0.97, "outOfLinkLegs": []}
}
```
