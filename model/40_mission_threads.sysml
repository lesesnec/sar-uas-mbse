/*
 * Mission threads (docs/02_mission_threads.md) as SysML v2 use cases.
 * Each thread is an end-to-end slice through the CONOPS used to derive and
 * later demonstrate the system requirements.
 */
package TERN_MissionThreads {
    private import TERN_Context::*;
    private import TERN_LogicalArchitecture::*;

    use case def SearchForPersonInWater {
        doc /* MT-1: nominal. Tasking -> plan -> launch -> search -> detect -> confirm -> hand-off -> recover. */
        subject system : TERNSystem;
        actor coordinator : RescueCoordinationCenter;
        actor pilot : Operator;
        objective {
            doc /* Locate the person in water and pass an accurate position to a surface asset. */
        }
        include use case planSearch : PlanSearch;
        include use case superviseSearch : SuperviseSearch;
    }
    use case def PlanSearch {
        doc /* MT-1 steps 1-3: partition area, generate tracks, deconflict, check energy and link range. */
        subject system : TERNSystem;
        actor pilot : Operator;
    }
    use case def SuperviseSearch {
        doc /* MT-1 steps 4-9: one pilot monitoring up to three aircraft. */
        subject system : TERNSystem;
        actor pilot : Operator;
    }
    use case def RecoverFromLostLink {
        doc /* MT-2: aircraft leaves radio range mid-search; flies to rally point; re-acquires or returns. */
        subject system : TERNSystem;
        actor pilot : Operator;
    }
    use case def RecoverFromGNSSDegradation {
        doc /* MT-3: GNSS interference grows position error past 50 m; aircraft suspends search and returns. */
        subject system : TERNSystem;
        actor pilot : Operator;
        actor gnss : GNSSConstellation;
    }
    use case def ManageLowEnergy {
        doc /* MT-4: stronger-than-forecast headwind; in-flight energy monitor triggers return. */
        subject system : TERNSystem;
    }
}
