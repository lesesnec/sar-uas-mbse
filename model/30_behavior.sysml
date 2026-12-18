/*
 * Mission Autonomy mode logic (docs/03_architecture.md section 4).
 *
 * The implementation is a behavior tree (uas-mission-autonomy repo); this state
 * machine is the *specification* of the externally visible modes it must exhibit
 * and the events that move between them. Priorities follow SYS-MA-008.
 */
package TERN_Behavior {
    private import ScalarValues::*;
    private import TERN_LogicalArchitecture::*;

    /* Events raised by the monitors in MissionAutonomy and by GroundC2. */
    attribute def PlanAccepted;
    attribute def TakeoffComplete;
    attribute def SearchComplete;
    attribute def LinkLost      { doc /* no heartbeat for 30 s outside a planned link-loss window (SYS-MA-002, SYS-MA-010) */ }
    attribute def LinkRegained;
    attribute def RallyTimeout  { doc /* 120 s at rally point without link */ }
    attribute def NavDegraded   { doc /* estimated position error > 50 m (SYS-MA-004) */ }
    attribute def LowEnergy     { doc /* energy <= RTL energy + 10% (SYS-MA-005) */ }
    attribute def DetectionConfirmed { doc /* confidence >= 0.8 (SYS-MA-006) */ }
    attribute def OperatorAbort;
    attribute def OperatorHold;
    attribute def OperatorResume;
    attribute def Landed;

    state def MissionModes {
        entry; then PREFLIGHT;

        state PREFLIGHT;
        state TRANSIT;
        state SEARCH;
        state CONFIRM    { doc /* orbit detection at 150 m radius, report to C2 */ }
        state HOLD       { doc /* loiter, await operator; on link recovery, loiter at the rally point (finding F-1) */ }
        state LOST_LINK  { doc /* fly to rally point, wait up to 120 s */ }
        state RTL        { doc /* return to launch; terminal except for landing */ }
        state LANDED;

        transition PREFLIGHT_to_TRANSIT first PREFLIGHT accept PlanAccepted then TRANSIT;
        transition TRANSIT_to_SEARCH    first TRANSIT accept TakeoffComplete then SEARCH;
        transition SEARCH_to_CONFIRM    first SEARCH accept DetectionConfirmed then CONFIRM;
        transition SEARCH_to_RTL_done   first SEARCH accept SearchComplete then RTL;
        transition CONFIRM_to_SEARCH    first CONFIRM accept OperatorResume then SEARCH;
        transition HOLD_to_SEARCH       first HOLD accept OperatorResume then SEARCH;

        /* Lost link: only from mission modes; safety modes already outrank it. */
        transition TRANSIT_lost first TRANSIT accept LinkLost then LOST_LINK;
        transition SEARCH_lost  first SEARCH  accept LinkLost then LOST_LINK;
        transition CONFIRM_lost first CONFIRM accept LinkLost then LOST_LINK;
        transition HOLD_lost    first HOLD    accept LinkLost then LOST_LINK;
        transition LOST_LINK_regained first LOST_LINK accept LinkRegained then HOLD;
        transition LOST_LINK_timeout  first LOST_LINK accept RallyTimeout then RTL;

        /* Operator hold from any mission mode. */
        transition TRANSIT_hold first TRANSIT accept OperatorHold then HOLD;
        transition SEARCH_hold  first SEARCH  accept OperatorHold then HOLD;
        transition CONFIRM_hold first CONFIRM accept OperatorHold then HOLD;

        /* Safety-of-flight exits: any airborne mode -> RTL. */
        transition TRANSIT_abort   first TRANSIT   accept OperatorAbort then RTL;
        transition SEARCH_abort    first SEARCH    accept OperatorAbort then RTL;
        transition CONFIRM_abort   first CONFIRM   accept OperatorAbort then RTL;
        transition HOLD_abort      first HOLD      accept OperatorAbort then RTL;
        transition LOST_LINK_abort first LOST_LINK accept OperatorAbort then RTL;
        transition SEARCH_energy    first SEARCH    accept LowEnergy then RTL;
        transition CONFIRM_energy   first CONFIRM   accept LowEnergy then RTL;
        transition HOLD_energy      first HOLD      accept LowEnergy then RTL;
        transition LOST_LINK_energy first LOST_LINK accept LowEnergy then RTL;
        transition TRANSIT_energy   first TRANSIT   accept LowEnergy then RTL;
        transition SEARCH_nav    first SEARCH    accept NavDegraded then RTL;
        transition CONFIRM_nav   first CONFIRM   accept NavDegraded then RTL;
        transition HOLD_nav      first HOLD      accept NavDegraded then RTL;
        transition LOST_LINK_nav first LOST_LINK accept NavDegraded then RTL;
        transition TRANSIT_nav   first TRANSIT   accept NavDegraded then RTL;

        transition RTL_to_LANDED first RTL accept Landed then LANDED;
    }

    /* Bind the mode logic to the executive that owns it. */
    part def ModedExecutive :> BehaviorExecutive {
        exhibit state modes : MissionModes;
    }
}
