# TERN Concept of Operations (CONOPS)

**Document:** TERN-CONOPS rev B  
**System:** TERN, a maritime search-and-rescue (SAR) unmanned aircraft system  
**Status:** Student design study. The scenario, organizations and numbers are notional. They are chosen to be realistic for a Group 2 VTOL UAS, not taken from any fielded program.

---

## 1. Purpose

This CONOPS describes how a coastal rescue service would use a small fleet of
vertical-takeoff unmanned aircraft to search for people in the water. It is the
starting point for the stakeholder needs (STK-xxx) and system requirements
(SYS-xxx) in [`requirements/requirements.yaml`](../requirements/requirements.yaml).

## 2. Problem

When a vessel sinks or a person goes overboard, survival depends on how long they
spend in the water. In 10–15 °C water, an adult without a survival suit may become
incapacitated within 1–2 hours. Today a regional rescue coordination centre (RCC)
tasks a crewed helicopter or a lifeboat. Both are scarce, can be 45–90 minutes away,
and spend most of that time getting to the search area.

**Capability gap:** no asset can begin a structured search of the distress area
within the first 30 minutes.

## 3. Operational concept

Each coastal station keeps **three TERN aircraft and one ground control station
(GCS)** ready to launch. One remote pilot supervises all three aircraft.

```mermaid
flowchart LR
    RCC[Rescue Coordination Centre] -- "search tasking<br/>(datum, area, drift)" --> GCS
    subgraph Station[Coastal station]
        GCS[Ground Control Station<br/>Mission Planning + C2]
        OP((Operator))
        OP --- GCS
    end
    GCS <-- "C2 link (UHF, ~50 km LOS)" --> A1[TERN-1]
    GCS <-- "C2 link" --> A2[TERN-2]
    GCS <-- "C2 link" --> A3[TERN-3]
    A1 & A2 & A3 -. "EO/IR search" .-> PIW((Person in water))
    GCS -- "detection hand-off" --> RCC
    RCC -- "vector" --> SRU[Surface rescue unit]
    SRU -.-> PIW
    AUTH[Airspace authority] -- "restricted areas → no-fly zones" --> GCS
    GNSS[(GNSS)] -.-> A1 & A2 & A3
```

### 3.1 Actors

| Actor | Role |
|---|---|
| Rescue Coordination Centre (RCC) | Issues search tasking (datum, search area, drift estimate); receives detections; directs surface assets. |
| Operator (remote pilot) | Approves plans, launches aircraft, supervises the search, handles contingencies. One per station. |
| TERN aircraft (×3) | VTOL fixed-wing hybrid, ~25 m/s cruise, ~4 kWh usable energy (≈ 8 h endurance), EO/IR payload (600 m effective sweep width), onboard detector. |
| Ground control station | Runs Mission Planning and the ground half of C2. |
| Airspace authority | Publishes restricted areas (military ranges, airport approaches, wind farms). |
| Surface rescue unit | Lifeboat or cutter that recovers the survivor. |

### 3.2 Mission phases

| # | Phase | Description | Key functions |
|---|---|---|---|
| 1 | Tasking | RCC sends the datum and search area. | C2 |
| 2 | Planning | GCS partitions the area across available aircraft, lays parallel search tracks, routes around no-fly zones, checks energy and radio range. Operator reviews and approves. | Mission Planning |
| 3 | Launch & transit | Aircraft take off vertically, transition to wing-borne flight, fly to their sub-areas. | Mission Autonomy |
| 4 | Search | Each aircraft flies its parallel-track pattern. Onboard detector screens EO/IR frames. | Mission Autonomy |
| 5 | Detect & confirm | On a confident detection the aircraft orbits the contact and reports it. Operator confirms on video. | Mission Autonomy, C2 |
| 6 | Hand-off | GCS passes the confirmed position to the RCC, which vectors a surface unit. Aircraft keeps orbiting until relieved. | C2 |
| 7 | Recovery | Aircraft return to launch and land vertically. | Mission Autonomy |

## 4. Operating environment

* **Over water, beyond visual line of sight.** Search areas are 50–400 km², with
  their far edges up to 60 km offshore. That can exceed the ~50 km line-of-sight
  radio range, so **loss of the C2 link is expected, not exceptional.**
* **Restricted airspace** near the coast: firing ranges, approach corridors, offshore
  wind farms. Some cut through the search area itself.
* **GNSS interference** near ports and shipping lanes can grow the position
  error from about 5 m to hundreds of metres.
* **Weather:** winds up to 15 m/s, sea state up to 5. The forecast wind may be wrong.

## 5. Contingencies the design must handle

| Contingency | Expected behaviour | Requirement |
|---|---|---|
| C2 link lost > 30 s | Fly to the pre-planned rally point inside radio range; if still no link after 120 s, return to launch. | SYS-MA-002, SYS-MP-005 |
| Link regained during contingency | Hold and wait for the operator. Do **not** resume the search on its own. | SYS-MA-003 |
| GNSS degraded (error > 50 m) | Suspend the search, return toward launch, alert the operator. | SYS-MA-004 |
| Energy at return-to-launch threshold | Abort and return to launch. | SYS-MA-005 |
| Route would cross a no-fly zone | Never. Planner routes around it with a 200 m buffer, and onboard geofence enforces it in every mode. | SYS-MP-003, SYS-MA-007 |
| Operator command | ABORT, HOLD, RESUME, GOTO are always available. ABORT outranks everything but the geofence. | SYS-MA-009 |

## 6. Measures of effectiveness

| MOE | Target | Traces to |
|---|---|---|
| Time from tasking to search start | ≤ 30 min (station 20 km from datum) | STK-001, STK-006 |
| Search area coverage | ≥ 95 % of searchable area | SYS-MP-001 |
| Probability of detection (cumulative) | ≈ 0.9 at 95 % coverage | SYS-MP-001 rationale |
| Restricted-airspace incursions | 0 | STK-002 |
| Aircraft per operator | 3 | STK-005 |

## 7. Out of scope

Airframe and propulsion design, the detector's neural network, radio hardware,
airworthiness certification, and maritime drift modelling. Drift is supplied by the
RCC as part of the search area.
