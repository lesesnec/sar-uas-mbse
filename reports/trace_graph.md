# TERN requirement tree

```mermaid
flowchart LR
    STK_001["STK-001<br/>rapidSearch"]
    class STK_001 ok
    STK_002["STK-002<br/>safeOperations"]
    class STK_002 ok
    STK_003["STK-003<br/>predictableLinkLoss"]
    class STK_003 ok
    STK_004["STK-004<br/>navResilience"]
    class STK_004 ok
    STK_005["STK-005<br/>spanOfControl"]
    class STK_005 ok
    STK_006["STK-006<br/>rapidPlanning"]
    class STK_006 ok
    STK_007["STK-007<br/>situationalAwareness"]
    class STK_007 ok
    SYS_MP_001["SYS-MP-001<br/>searchCoverage"]
    class SYS_MP_001 ok
    SYS_MP_002["SYS-MP-002<br/>balancedPartition"]
    class SYS_MP_002 ok
    SYS_MP_003["SYS-MP-003<br/>noFlyZoneAvoidance"]
    class SYS_MP_003 ok
    SYS_MP_004["SYS-MP-004<br/>energyReserve"]
    class SYS_MP_004 ok
    SYS_MP_005["SYS-MP-005<br/>linkRangePlanning"]
    class SYS_MP_005 ok
    SYS_MP_006["SYS-MP-006<br/>planningTime"]
    class SYS_MP_006 ok
    SYS_MP_007["SYS-MP-007<br/>planExportFormat"]
    class SYS_MP_007 ok
    SYS_MP_008["SYS-MP-008<br/>windAwareEnergy"]
    class SYS_MP_008 ok
    SYS_MA_001["SYS-MA-001<br/>routeFollowing"]
    class SYS_MA_001 ok
    SYS_MA_002["SYS-MA-002<br/>lostLinkContingency"]
    class SYS_MA_002 ok
    SYS_MA_003["SYS-MA-003<br/>linkRecovery"]
    class SYS_MA_003 ok
    SYS_MA_004["SYS-MA-004<br/>navDegradedContingency"]
    class SYS_MA_004 ok
    SYS_MA_005["SYS-MA-005<br/>lowEnergyReturn"]
    class SYS_MA_005 ok
    SYS_MA_006["SYS-MA-006<br/>detectionConfirm"]
    class SYS_MA_006 ok
    SYS_MA_007["SYS-MA-007<br/>geofence"]
    class SYS_MA_007 ok
    SYS_MA_008["SYS-MA-008<br/>behaviorPriority"]
    class SYS_MA_008 ok
    SYS_MA_009["SYS-MA-009<br/>operatorOverride"]
    class SYS_MA_009 ok
    SYS_MA_010["SYS-MA-010<br/>plannedLinkLoss"]
    class SYS_MA_010 ok
    SYS_C2_001["SYS-C2-001<br/>stateReporting"]
    class SYS_C2_001 ok
    SYS_C2_002["SYS-C2-002<br/>linkLossDetection"]
    class SYS_C2_002 ok
    SYS_C2_003["SYS-C2-003<br/>commandAssurance"]
    class SYS_C2_003 ok
    SYS_C2_004["SYS-C2-004<br/>multiVehicleControl"]
    class SYS_C2_004 ok
    SYS_C2_005["SYS-C2-005<br/>operatorAlerting"]
    class SYS_C2_005 ok
    SYS_C2_006["SYS-C2-006<br/>messageIntegrity"]
    class SYS_C2_006 ok
    STK_001 --> SYS_MP_001
    STK_001 --> SYS_MP_002
    STK_005 --> SYS_MP_002
    STK_002 --> SYS_MP_003
    STK_002 --> SYS_MP_004
    STK_003 --> SYS_MP_005
    STK_006 --> SYS_MP_006
    STK_006 --> SYS_MP_007
    STK_002 --> SYS_MP_008
    STK_001 --> SYS_MA_001
    STK_003 --> SYS_MA_002
    STK_003 --> SYS_MA_003
    STK_007 --> SYS_MA_003
    STK_004 --> SYS_MA_004
    STK_002 --> SYS_MA_004
    STK_002 --> SYS_MA_005
    STK_001 --> SYS_MA_006
    STK_007 --> SYS_MA_006
    STK_002 --> SYS_MA_007
    STK_002 --> SYS_MA_008
    STK_003 --> SYS_MA_008
    STK_004 --> SYS_MA_008
    STK_005 --> SYS_MA_009
    STK_002 --> SYS_MA_009
    STK_001 --> SYS_MA_010
    STK_003 --> SYS_MA_010
    STK_007 --> SYS_C2_001
    STK_003 --> SYS_C2_002
    STK_007 --> SYS_C2_003
    STK_005 --> SYS_C2_003
    STK_005 --> SYS_C2_004
    STK_007 --> SYS_C2_005
    STK_003 --> SYS_C2_006
    classDef ok fill:#d4f7dc,stroke:#1a7f37
    classDef bad fill:#ffd7d5,stroke:#cf222e
    classDef part fill:#fff8c5,stroke:#9a6700
```
