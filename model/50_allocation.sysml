/*
 * Requirement satisfaction / allocation to logical components.
 *
 * Hand-maintained. tools/trace.py checks every system requirement has at least
 * one satisfy relationship and that it lands inside the function the requirement
 * is allocated to in requirements.yaml.
 */
package TERN_Allocation {
    private import TERN_LogicalArchitecture::*;
    private import TERN_Requirements::*;

    part ternAllocated :> tern {
        /* ---- Mission Planning ---- */
        satisfy searchCoverage        by gcs.planning.coveragePlanner;
        satisfy balancedPartition     by gcs.planning.areaPartitioner;
        satisfy noFlyZoneAvoidance    by gcs.planning.routeDeconflictor;
        satisfy energyReserve         by gcs.planning.energyChecker;
        satisfy linkRangePlanning     by gcs.planning.linkRangeChecker;
        satisfy planningTime          by gcs.planning;
        satisfy planExportFormat      by gcs.planning.planExporter;
        satisfy windAwareEnergy       by gcs.planning.energyChecker;

        /* ---- Mission Autonomy ---- */
        satisfy routeFollowing        by aircraft.autonomy.waypointGuidance;
        satisfy lostLinkContingency   by aircraft.autonomy.contingencyManager;
        satisfy linkRecovery          by aircraft.autonomy.contingencyManager;
        satisfy plannedLinkLoss       by aircraft.autonomy.contingencyManager;
        satisfy navDegradedContingency by aircraft.autonomy.navMonitor;
        satisfy lowEnergyReturn       by aircraft.autonomy.energyMonitor;
        satisfy detectionConfirm      by aircraft.autonomy.detectionManager;
        satisfy geofence              by aircraft.autonomy.geofence;
        satisfy behaviorPriority      by aircraft.autonomy.executive;
        satisfy operatorOverride      by aircraft.autonomy.executive;

        /* ---- Command and Control ---- */
        satisfy stateReporting        by gcs.c2.fleetManager;
        satisfy linkLossDetection     by gcs.c2.linkMonitor;
        satisfy linkLossDetection     by aircraft.c2.linkMonitor;
        satisfy commandAssurance      by gcs.c2.commandManager;
        satisfy multiVehicleControl   by gcs.c2.fleetManager;
        satisfy operatorAlerting      by gcs.c2.alertManager;
        satisfy messageIntegrity      by gcs.c2.linkMonitor;
        satisfy messageIntegrity      by aircraft.c2.linkMonitor;
    }
}
