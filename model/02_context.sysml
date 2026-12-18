/*
 * Operational context (CONOPS section 3, OV-1 equivalent).
 * Who and what TERN interacts with during a search mission.
 */
package TERN_Context {
    private import TERN_Messages::*;
    private import TERN_LogicalArchitecture::*;

    part def RescueCoordinationCenter {
        doc /* Issues search tasking; receives detections for hand-off to surface assets. */
    }
    part def Operator {
        doc /* Single remote pilot supervising up to three aircraft (STK-005). */
    }
    part def SurfaceRescueAsset {
        doc /* Lifeboat or cutter that recovers the person in water. */
    }
    part def AirspaceAuthority {
        doc /* Publishes restricted areas that become no-fly zones. */
    }
    part def PersonInWater;
    part def GNSSConstellation;

    part def SearchMissionContext {
        part rcc : RescueCoordinationCenter;
        part operator : Operator;
        part surfaceAsset : SurfaceRescueAsset;
        part airspace : AirspaceAuthority;
        part target : PersonInWater;
        part gnss : GNSSConstellation;
        part tern : TERNSystem;

        message tasking of SearchTasking from rcc to tern.gcs;
        message handoff of DetectionReport from tern.gcs to rcc;
    }
}
