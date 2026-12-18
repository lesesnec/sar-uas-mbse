/*
 * GENERATED FILE - DO NOT EDIT.
 * Source: requirements/requirements.yaml (TERN-SRD rev C)
 * Regenerate with: python tools/gen_sysml.py
 */

package TERN_Verification {
    private import VerificationCases::*;
    private import TERN_Requirements::*;

    verification vc_searchCoverage_1 {
        doc /* Test: uas-mission-planner::tests/test_requirements.py::test_sys_mp_001_coverage */
        objective {
            verify searchCoverage;
        }
    }
    verification vc_balancedPartition_1 {
        doc /* Test: uas-mission-planner::tests/test_requirements.py::test_sys_mp_002_partition_balance */
        objective {
            verify balancedPartition;
        }
    }
    verification vc_noFlyZoneAvoidance_1 {
        doc /* Test: uas-mission-planner::tests/test_requirements.py::test_sys_mp_003_nfz_clearance */
        objective {
            verify noFlyZoneAvoidance;
        }
    }
    verification vc_energyReserve_1 {
        doc /* Test: uas-mission-planner::tests/test_requirements.py::test_sys_mp_004_energy_reserve */
        objective {
            verify energyReserve;
        }
    }
    verification vc_linkRangePlanning_1 {
        doc /* Test: uas-mission-planner::tests/test_requirements.py::test_sys_mp_005_link_range_and_rally */
        objective {
            verify linkRangePlanning;
        }
    }
    verification vc_planningTime_1 {
        doc /* Test: uas-mission-planner::tests/test_requirements.py::test_sys_mp_006_planning_time */
        objective {
            verify planningTime;
        }
    }
    verification vc_planExportFormat_1 {
        doc /* Test: uas-mission-planner::tests/test_requirements.py::test_sys_mp_007_icd002_schema */
        objective {
            verify planExportFormat;
        }
    }
    verification vc_planExportFormat_2 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_mp_007_plan_ingest */
        objective {
            verify planExportFormat;
        }
    }
    verification vc_windAwareEnergy_1 {
        doc /* Test: uas-mission-planner::tests/test_requirements.py::test_sys_mp_008_wind_energy */
        objective {
            verify windAwareEnergy;
        }
    }
    verification vc_windAwareEnergy_2 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_mp_008_energy_prediction_matches_sim */
        objective {
            verify windAwareEnergy;
        }
    }
    verification vc_routeFollowing_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_ma_001_cross_track */
        objective {
            verify routeFollowing;
        }
    }
    verification vc_lostLinkContingency_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_ma_002_lost_link_rally_then_rtl */
        objective {
            verify lostLinkContingency;
        }
    }
    verification vc_linkRecovery_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_ma_003_link_recovery_hold */
        objective {
            verify linkRecovery;
        }
    }
    verification vc_navDegradedContingency_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_ma_004_nav_degraded */
        objective {
            verify navDegradedContingency;
        }
    }
    verification vc_lowEnergyReturn_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_ma_005_low_energy_rtl */
        objective {
            verify lowEnergyReturn;
        }
    }
    verification vc_detectionConfirm_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_ma_006_detection_orbit_and_report */
        objective {
            verify detectionConfirm;
        }
    }
    verification vc_geofence_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_ma_007_geofence_all_modes */
        objective {
            verify geofence;
        }
    }
    verification vc_behaviorPriority_1 {
        doc /* Inspection: uas-mission-autonomy::tests/test_requirements.py::test_sys_ma_008_priority_order */
        objective {
            verify behaviorPriority;
        }
    }
    verification vc_operatorOverride_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_ma_009_operator_override */
        objective {
            verify operatorOverride;
        }
    }
    verification vc_plannedLinkLoss_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_ma_010_planned_link_loss */
        objective {
            verify plannedLinkLoss;
        }
    }
    verification vc_stateReporting_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_c2_001_state_rate */
        objective {
            verify stateReporting;
        }
    }
    verification vc_linkLossDetection_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_c2_002_link_loss_detection */
        objective {
            verify linkLossDetection;
        }
    }
    verification vc_commandAssurance_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_c2_003_command_retry */
        objective {
            verify commandAssurance;
        }
    }
    verification vc_multiVehicleControl_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_c2_004_three_aircraft */
        objective {
            verify multiVehicleControl;
        }
    }
    verification vc_operatorAlerting_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_c2_005_alerting */
        objective {
            verify operatorAlerting;
        }
    }
    verification vc_messageIntegrity_1 {
        doc /* Test: uas-mission-autonomy::tests/test_requirements.py::test_sys_c2_006_sequence_filtering */
        objective {
            verify messageIntegrity;
        }
    }
}
