/*
 * TERN Maritime SAR UAS
 * Message (item) definitions shared by the ICDs.
 * Field-level detail lives in docs/04_interfaces.md; this package fixes
 * the names and key attributes so interfaces can be typed in the model.
 */
package TERN_Messages {
    private import ScalarValues::*;
    private import ISQ::*;
    private import SI::*;

    abstract item def Message {
        doc /* Common header carried by every C2 message (ICD-001 section 2). */
        attribute senderId : String;
        attribute seq : Natural;
        attribute timestamp : Real;
    }

    /* ---- ICD-001: GCS <-> Air Vehicle ---- */
    item def Heartbeat :> Message;
    item def StateReport :> Message {
        attribute latitude : Real;
        attribute longitude : Real;
        attribute altitude : LengthValue;
        attribute mode : String;
        attribute batteryEnergy : EnergyValue;
        attribute linkQuality : Real;
        attribute estPositionError : LengthValue;
    }
    item def Command :> Message {
        attribute commandId : Natural;
        attribute kind : CommandKind;
    }
    enum def CommandKind {
        enum ABORT;
        enum HOLD;
        enum RESUME;
        enum GOTO;
    }
    item def CommandAck :> Message {
        attribute commandId : Natural;
        attribute accepted : Boolean;
    }
    item def ModeChange :> Message {
        attribute fromMode : String;
        attribute toMode : String;
        attribute reason : String;
    }
    item def DetectionReport :> Message {
        attribute latitude : Real;
        attribute longitude : Real;
        attribute confidence : Real;
    }

    /* ---- ICD-002: Mission Planning -> C2 -> Air Vehicle ---- */
    item def MissionPlan :> Message {
        attribute planId : String;
        attribute vehicleId : String;
        attribute predictedEnergyFraction : Real;
        item waypoints : Waypoint[1..*] ordered;
        item rallyPoint : Waypoint;
    }
    item def Waypoint {
        attribute latitude : Real;
        attribute longitude : Real;
        attribute altitude : LengthValue;
        attribute legType : String;
    }

    /* ---- Planning inputs ---- */
    item def SearchTasking {
        doc /* Distress datum, search area polygon, no-fly zones and available aircraft. */
        attribute areaKm2 : Real;
        attribute trackSpacing : LengthValue;
    }

    /* ---- Sensor ---- */
    item def EOIRFrame;
    item def Detection {
        attribute confidence : Real;
    }
}
