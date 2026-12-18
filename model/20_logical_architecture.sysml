/*
 * Logical architecture (docs/03_architecture.md).
 *
 * TERN is decomposed into three mission functions the system requirements are
 * allocated to:
 *   MissionPlanning   - ground, pre-flight and re-plan
 *   CommandAndControl - split into a ground half (GroundC2) and an air half (AirC2)
 *   MissionAutonomy   - onboard behavior arbitration and contingency management
 * plus the air-vehicle services autonomy depends on (navigation, payload,
 * flight control), which are bought-in and outside this design package.
 */
package TERN_LogicalArchitecture {
    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;
    private import TERN_Messages::*;

    /* ------------------------------------------------------------ ports */
    port def C2LinkPort {
        doc /* Ground side of the C2 radio link (ICD-001). Conjugate on the air side. */
        out item command : Command;
        out item plan : MissionPlan;
        out item heartbeatUp : Heartbeat;
        in item stateReport : StateReport;
        in item ack : CommandAck;
        in item modeChange : ModeChange;
        in item detection : DetectionReport;
        in item heartbeatDown : Heartbeat;
    }
    port def PlanPort {
        doc /* Mission Planning -> Ground C2 (ICD-002). */
        out item plan : MissionPlan;
    }
    port def TaskingPort {
        in item tasking : SearchTasking;
    }
    port def NavSolutionPort {
        out attribute estPositionError : LengthValue;
    }
    port def DetectionPort {
        out item detection : Detection;
    }
    port def GuidancePort {
        doc /* Autonomy -> flight control: commanded course, speed and altitude. */
        out attribute courseCmd : Real;
        out attribute speedCmd : SpeedValue;
        out attribute altitudeCmd : LengthValue;
    }

    /* ------------------------------------------------------------ interfaces */
    interface def C2Link {
        doc /* ICD-001. Line-of-sight UHF datalink, ~50 km range over water. */
        end ground : C2LinkPort;
        end air : ~C2LinkPort;
        attribute nominalRange : LengthValue = 50 [km];
        attribute heartbeatRate : Real = 1.0;
    }
    interface def PlanHandoff {
        doc /* ICD-002. In-process on the GCS; JSON MissionPlan document. */
        end producer : PlanPort;
        end consumer : ~PlanPort;
    }

    /* ------------------------------------------------------------ Mission Planning */
    part def MissionPlanning {
        doc /* Turns a SearchTasking into one MissionPlan per aircraft. */
        port tasking : TaskingPort;
        port planOut : PlanPort;
        part areaPartitioner : AreaPartitioner;
        part coveragePlanner : CoveragePlanner;
        part routeDeconflictor : RouteDeconflictor;
        part energyChecker : EnergyChecker;
        part linkRangeChecker : LinkRangeChecker;
        part planExporter : PlanExporter;
    }
    part def AreaPartitioner    { doc /* Equal-area split of the search area across aircraft. */ }
    part def CoveragePlanner    { doc /* Parallel-track (boustrophedon) sweep per sub-area. */ }
    part def RouteDeconflictor  { doc /* Shortest path around buffered no-fly zones. */ }
    part def EnergyChecker      { doc /* Predicts energy use; enforces 20% reserve. */ }
    part def LinkRangeChecker   { doc /* Flags out-of-range legs; places the lost-link rally point. */ }
    part def PlanExporter       { doc /* Serializes ICD-002 MissionPlan JSON. */ }

    /* ------------------------------------------------------------ Command and Control */
    abstract part def CommandAndControl {
        doc /* Logical C2 function; realized by a ground half and an air half. */
        attribute heartbeatTimeout : TimeValue = 4 [s]; // requirement: <= 5 s (SYS-C2-002)
    }
    part def GroundC2 :> CommandAndControl {
        port link : C2LinkPort;
        port planIn : ~PlanPort;
        part fleetManager : FleetManager;
        part linkMonitor : LinkMonitor;
        part commandManager : CommandManager;
        part alertManager : AlertManager;
    }
    part def AirC2 :> CommandAndControl {
        port link : ~C2LinkPort;
        part linkMonitor : LinkMonitor;
    }
    part def FleetManager   { doc /* Tracks state of up to 3 aircraft. */ }
    part def LinkMonitor    { doc /* Heartbeat timeout and sequence-number filtering. */ }
    part def CommandManager { doc /* Ack tracking; 3 retries at 1 s, then FAILED. */ }
    part def AlertManager   { doc /* Raises operator alerts for detections and contingencies. */ }

    /* ------------------------------------------------------------ Mission Autonomy */
    part def MissionAutonomy {
        doc /* Onboard supervised autonomy: behavior tree with fixed-priority arbitration. */
        port nav : ~NavSolutionPort;
        port detections : ~DetectionPort;
        port guidance : GuidancePort;
        part executive : BehaviorExecutive;
        part contingencyManager : ContingencyManager;
        part geofence : GeofenceMonitor;
        part energyMonitor : EnergyMonitor;
        part navMonitor : NavIntegrityMonitor;
        part detectionManager : DetectionManager;
        part waypointGuidance : WaypointGuidance;
    }
    part def BehaviorExecutive   { doc /* Ticks the behavior tree at 10 Hz; owns the current mode. */ }
    part def ContingencyManager  { doc /* Lost-link, low-energy and nav-degraded behaviors. */ }
    part def GeofenceMonitor     { doc /* Predictive no-fly-zone check on every commanded course. */ }
    part def EnergyMonitor       { doc /* Compares remaining energy to return-to-launch energy + 10%. */ }
    part def NavIntegrityMonitor { doc /* Watches estimated position error against the 50 m limit. */ }
    part def DetectionManager    { doc /* Confidence gating and orbit-on-detection. */ }
    part def WaypointGuidance    { doc /* Line-of-sight path following with cross-track correction. */ }

    /* ------------------------------------------------------------ bought-in services */
    part def NavigationSystem    { port solution : NavSolutionPort; }
    part def EOIRPayload         { port detections : DetectionPort; }
    part def FlightControlSystem { port guidanceIn : ~GuidancePort; }

    /* ------------------------------------------------------------ physical groupings */
    part def GroundControlStation {
        port tasking : ~TaskingPort;
        part planning : MissionPlanning;
        part c2 : GroundC2;
        interface planHandoff : PlanHandoff connect
            producer ::> planning.planOut to consumer ::> c2.planIn;
    }
    part def AirVehicle {
        attribute usableEnergy : EnergyValue;
        attribute cruiseSpeed : SpeedValue;
        part autonomy : MissionAutonomy;
        part c2 : AirC2;
        part nav : NavigationSystem;
        part payload : EOIRPayload;
        part flightControl : FlightControlSystem;
        connect nav.solution to autonomy.nav;
        connect payload.detections to autonomy.detections;
        connect autonomy.guidance to flightControl.guidanceIn;
    }

    part def TERNSystem {
        doc /* One coastal station: one GCS and up to three aircraft (STK-005). */
        part gcs : GroundControlStation;
        part aircraft : AirVehicle[1..3];
        interface c2Link : C2Link connect
            ground ::> gcs.c2.link to air ::> aircraft.c2.link;
    }

    /* Reference configuration used by the analyses and simulations. */
    part tern : TERNSystem {
        part redefines aircraft[3] {
            attribute redefines usableEnergy = 4000 [W*h];
            attribute redefines cruiseSpeed = 25 [m/s];
        }
    }
}
