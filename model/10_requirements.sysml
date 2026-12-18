/*
 * GENERATED FILE - DO NOT EDIT.
 * Source: requirements/requirements.yaml (TERN-SRD rev C)
 * Regenerate with: python tools/gen_sysml.py
 */

package TERN_Requirements {
    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;
    private import RequirementDerivation::*;
    private import TERN_LogicalArchitecture::*;

    /* ================= Stakeholder needs ================= */
    requirement <'STK-001'> rapidSearch {
        doc /* The rescue coordinator needs a reported distress area searched for persons in
            * the water before a crewed helicopter could arrive on scene. */
    }
    requirement <'STK-002'> safeOperations {
        doc /* The aviation authority needs the UAS to never enter restricted airspace and
            * to always retain enough energy to recover safely. */
    }
    requirement <'STK-003'> predictableLinkLoss {
        doc /* The operator needs every aircraft to behave predictably and safely when the
            * command-and-control link is lost. */
    }
    requirement <'STK-004'> navResilience {
        doc /* The operator needs aircraft to remain safe when satellite navigation is
            * degraded or jammed. */
    }
    requirement <'STK-005'> spanOfControl {
        doc /* The rescue service needs one operator to supervise up to three aircraft at
            * once. */
    }
    requirement <'STK-006'> rapidPlanning {
        doc /* The operator needs a flyable search plan within minutes of receiving a
            * distress report. */
    }
    requirement <'STK-007'> situationalAwareness {
        doc /* The rescue coordinator needs to see every aircraft's state and every
            * detection in near-real time. */
    }

    /* ================= System requirements ================= */

    /* ---- allocated to MissionPlanning ---- */
    requirement <'SYS-MP-001'> searchCoverage {
        doc /* The Mission Planning function shall generate search plans that cover at least
            * 95% of the searchable area (assigned area minus no-fly zones) at the
            * commanded track spacing. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionPlanning
        attribute coverageFraction : Real;
        require constraint { coverageFraction >= 0.95 }
    }
    requirement <'SYS-MP-002'> balancedPartition {
        doc /* The Mission Planning function shall partition a search area among 1 to 3
            * aircraft such that each aircraft's assigned area is within 15% of the mean
            * assigned area. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionPlanning
        attribute maxAreaDeviation : Real;
        require constraint { maxAreaDeviation <= 0.15 }
    }
    requirement <'SYS-MP-003'> noFlyZoneAvoidance {
        doc /* The Mission Planning function shall produce plans in which no route leg
            * intersects any no-fly zone expanded by a 200 m buffer. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionPlanning
        attribute minNfzClearance : LengthValue;
        require constraint { minNfzClearance >= 200 [m] }
    }
    requirement <'SYS-MP-004'> energyReserve {
        doc /* The Mission Planning function shall reject any plan whose predicted energy
            * use exceeds 80% of usable battery energy. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionPlanning
        attribute predictedEnergyFraction : Real;
        require constraint { predictedEnergyFraction <= 0.80 }
    }
    requirement <'SYS-MP-005'> linkRangePlanning {
        doc /* The Mission Planning function shall include a lost-link rally point inside
            * link range and outside all no-fly zones in every plan, and shall declare
            * every run of route legs beyond predicted C2 link range as a planned link-loss
            * window of no more than 600 s predicted duration. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionPlanning
        attribute maxPlannedSilence : TimeValue;
        require constraint { maxPlannedSilence <= 600 [s] }
    }
    requirement <'SYS-MP-006'> planningTime {
        doc /* The Mission Planning function shall generate a complete plan for 3 aircraft
            * over a 400 km^2 search area in no more than 60 seconds on a laptop-class
            * computer. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionPlanning
        attribute planningTime : TimeValue;
        require constraint { planningTime <= 60 [s] }
    }
    requirement <'SYS-MP-007'> planExportFormat {
        doc /* The Mission Planning function shall export plans in the MissionPlan message
            * format defined in ICD-002. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionPlanning
    }
    requirement <'SYS-MP-008'> windAwareEnergy {
        doc /* The Mission Planning function shall predict mission energy using the forecast
            * wind vector, with a prediction error of no more than 5% against closed-loop
            * simulation of the same plan and wind. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionPlanning
        attribute energyPredictionError : Real;
        require constraint { energyPredictionError <= 0.05 }
    }

    /* ---- allocated to MissionAutonomy ---- */
    requirement <'SYS-MA-001'> routeFollowing {
        doc /* The Mission Autonomy function shall fly uploaded mission plan waypoints in
            * sequence with a cross-track error of no more than 50 m in nominal conditions. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionAutonomy
        attribute crossTrackError : LengthValue;
        require constraint { crossTrackError <= 50 [m] }
    }
    requirement <'SYS-MA-002'> lostLinkContingency {
        doc /* When the C2 link has been lost for more than 30 s outside a planned link-loss
            * window, the Mission Autonomy function shall fly to the plan's lost-link rally
            * point; if the link is not regained within 120 s of reaching the rally point,
            * it shall return to launch. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionAutonomy
        attribute lostLinkDelay : TimeValue;
        require constraint { lostLinkDelay <= 30 [s] }
    }
    requirement <'SYS-MA-003'> linkRecovery {
        doc /* When the C2 link is regained during a lost-link contingency, the Mission
            * Autonomy function shall hold at the lost-link rally point and await an
            * operator command rather than resume the search autonomously. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionAutonomy
    }
    requirement <'SYS-MA-004'> navDegradedContingency {
        doc /* When estimated horizontal position error exceeds 50 m, the Mission Autonomy
            * function shall suspend the search, return toward launch, and notify the
            * operator within 2 s. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionAutonomy
        attribute notifyLatency : TimeValue;
        require constraint { notifyLatency <= 2 [s] }
    }
    requirement <'SYS-MA-005'> lowEnergyReturn {
        doc /* When remaining energy falls to the energy required to return to launch plus a
            * 10% margin plus 200 Wh, the Mission Autonomy function shall abort the mission
            * and return to launch. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionAutonomy
    }
    requirement <'SYS-MA-006'> detectionConfirm {
        doc /* When the onboard detector reports a person in water with confidence of at
            * least 0.8, the Mission Autonomy function shall orbit the detection and send a
            * DetectionReport to C2 within 2 s. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionAutonomy
        attribute reportLatency : TimeValue;
        require constraint { reportLatency <= 2 [s] }
    }
    requirement <'SYS-MA-007'> geofence {
        doc /* The Mission Autonomy function shall prevent the aircraft from entering any
            * no-fly zone in every mode, including contingency routing. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionAutonomy
    }
    requirement <'SYS-MA-008'> behaviorPriority {
        doc /* The Mission Autonomy function shall arbitrate behaviors in the fixed priority
            * order geofence, operator abort, low energy, navigation degraded, lost link,
            * operator hold, detection confirm, mission execution. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionAutonomy
    }
    requirement <'SYS-MA-009'> operatorOverride {
        doc /* The Mission Autonomy function shall accept ABORT, HOLD, RESUME and GOTO
            * commands in every mode, with ABORT taking precedence over every behavior
            * except the geofence. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionAutonomy
    }
    requirement <'SYS-MA-010'> plannedLinkLoss {
        doc /* During a planned link-loss window declared in the active mission plan, the
            * Mission Autonomy function shall continue the mission, and shall start the
            * SYS-MA-002 lost-link timer when the window ends or its declared duration is
            * exceeded, whichever is first. */
        subject fn; // allocated to TERN_LogicalArchitecture::MissionAutonomy
    }

    /* ---- allocated to CommandAndControl ---- */
    requirement <'SYS-C2-001'> stateReporting {
        doc /* The Command and Control function shall report each aircraft's position, mode,
            * battery state and link quality to the operator at no less than 1 Hz. */
        subject fn; // allocated to TERN_LogicalArchitecture::CommandAndControl
        attribute stateReportRate : Real;
        require constraint { stateReportRate >= 1.0 }
    }
    requirement <'SYS-C2-002'> linkLossDetection {
        doc /* The Command and Control function shall declare a lost link within 5 s of the
            * last received heartbeat, on both the ground and the air side. */
        subject fn; // allocated to TERN_LogicalArchitecture::CommandAndControl
        attribute detectionDelay : TimeValue;
        require constraint { detectionDelay <= 5 [s] }
    }
    requirement <'SYS-C2-003'> commandAssurance {
        doc /* The Command and Control function shall retry an unacknowledged operator
            * command up to 3 times at 1 s intervals and then report the command as failed. */
        subject fn; // allocated to TERN_LogicalArchitecture::CommandAndControl
    }
    requirement <'SYS-C2-004'> multiVehicleControl {
        doc /* The Command and Control function shall support simultaneous supervision of up
            * to 3 aircraft from one ground control station. */
        subject fn; // allocated to TERN_LogicalArchitecture::CommandAndControl
        attribute aircraftSupervised : Natural;
        require constraint { aircraftSupervised >= 3 }
    }
    requirement <'SYS-C2-005'> operatorAlerting {
        doc /* The Command and Control function shall alert the operator to every detection
            * report and every contingency mode change within 2 s of receipt. */
        subject fn; // allocated to TERN_LogicalArchitecture::CommandAndControl
        attribute alertLatency : TimeValue;
        require constraint { alertLatency <= 2 [s] }
    }
    requirement <'SYS-C2-006'> messageIntegrity {
        doc /* The Command and Control function shall discard duplicate and out-of-order
            * messages using per-sender sequence numbers. */
        subject fn; // allocated to TERN_LogicalArchitecture::CommandAndControl
    }

    /* ================= Derivation (trace up) ================= */
    #derivation connection { end #original ::> rapidSearch; end #derive ::> searchCoverage; }
    #derivation connection { end #original ::> rapidSearch; end #derive ::> balancedPartition; }
    #derivation connection { end #original ::> spanOfControl; end #derive ::> balancedPartition; }
    #derivation connection { end #original ::> safeOperations; end #derive ::> noFlyZoneAvoidance; }
    #derivation connection { end #original ::> safeOperations; end #derive ::> energyReserve; }
    #derivation connection { end #original ::> predictableLinkLoss; end #derive ::> linkRangePlanning; }
    #derivation connection { end #original ::> rapidPlanning; end #derive ::> planningTime; }
    #derivation connection { end #original ::> rapidPlanning; end #derive ::> planExportFormat; }
    #derivation connection { end #original ::> safeOperations; end #derive ::> windAwareEnergy; }
    #derivation connection { end #original ::> rapidSearch; end #derive ::> routeFollowing; }
    #derivation connection { end #original ::> predictableLinkLoss; end #derive ::> lostLinkContingency; }
    #derivation connection { end #original ::> predictableLinkLoss; end #derive ::> linkRecovery; }
    #derivation connection { end #original ::> situationalAwareness; end #derive ::> linkRecovery; }
    #derivation connection { end #original ::> navResilience; end #derive ::> navDegradedContingency; }
    #derivation connection { end #original ::> safeOperations; end #derive ::> navDegradedContingency; }
    #derivation connection { end #original ::> safeOperations; end #derive ::> lowEnergyReturn; }
    #derivation connection { end #original ::> rapidSearch; end #derive ::> detectionConfirm; }
    #derivation connection { end #original ::> situationalAwareness; end #derive ::> detectionConfirm; }
    #derivation connection { end #original ::> safeOperations; end #derive ::> geofence; }
    #derivation connection { end #original ::> safeOperations; end #derive ::> behaviorPriority; }
    #derivation connection { end #original ::> predictableLinkLoss; end #derive ::> behaviorPriority; }
    #derivation connection { end #original ::> navResilience; end #derive ::> behaviorPriority; }
    #derivation connection { end #original ::> spanOfControl; end #derive ::> operatorOverride; }
    #derivation connection { end #original ::> safeOperations; end #derive ::> operatorOverride; }
    #derivation connection { end #original ::> rapidSearch; end #derive ::> plannedLinkLoss; }
    #derivation connection { end #original ::> predictableLinkLoss; end #derive ::> plannedLinkLoss; }
    #derivation connection { end #original ::> situationalAwareness; end #derive ::> stateReporting; }
    #derivation connection { end #original ::> predictableLinkLoss; end #derive ::> linkLossDetection; }
    #derivation connection { end #original ::> situationalAwareness; end #derive ::> commandAssurance; }
    #derivation connection { end #original ::> spanOfControl; end #derive ::> commandAssurance; }
    #derivation connection { end #original ::> spanOfControl; end #derive ::> multiVehicleControl; }
    #derivation connection { end #original ::> situationalAwareness; end #derive ::> operatorAlerting; }
    #derivation connection { end #original ::> predictableLinkLoss; end #derive ::> messageIntegrity; }
}
