(*
    Water Tank Control System for OpenPLC
    ------------------------------------------------------------
    Architecture:
      OpenPLC Runtime = PLC/controller
      Node-RED        = HMI/dashboard
      Modbus TCP      = communication link

    OpenPLC Modbus map used by this project:
      %QW0    Holding Register 0   Tank level, 0-100 percent
      %QW1    Holding Register 1   High setpoint, 0-100 percent
      %QW2    Holding Register 2   Low setpoint, 0-100 percent
      %QW3    Holding Register 3   Drain command from HMI, 0/1

      %QX0.0  Coil 0               Pump running status
      %QX0.1  Coil 1               Drain valve open status
      %QX0.2  Coil 2               Low-level active status
      %QX0.3  Coil 3               High-level active status
      %QX0.4  Coil 4               Low-low alarm
      %QX0.5  Coil 5               High-high alarm
      %QX0.6  Coil 6               Setpoint fault
      %QX0.7  Coil 7               Auto mode status
*)

PROGRAM main
VAR
    (* HMI-facing holding registers *)
    Tank_Level AT %QW0 : INT;
    High_SP AT %QW1 : INT;
    Low_SP AT %QW2 : INT;
    Drain_Command AT %QW3 : INT;

    (* HMI-facing coil/status outputs *)
    Pump_Status AT %QX0.0 : BOOL;
    Drain_Valve_Status AT %QX0.1 : BOOL;
    Low_Level_Active AT %QX0.2 : BOOL;
    High_Level_Active AT %QX0.3 : BOOL;
    LowLow_Alarm AT %QX0.4 : BOOL;
    HighHigh_Alarm AT %QX0.5 : BOOL;
    Setpoint_Fault AT %QX0.6 : BOOL;
    Auto_Mode AT %QX0.7 : BOOL;

    (* Internal PLC variables *)
    Pump_Latch : BOOL;
    Sim_Timer : TON;
    Init_Done : BOOL;
END_VAR

(* One-time startup defaults. The HMI can change High_SP, Low_SP, and Drain_Command later. *)
IF NOT Init_Done THEN
    Tank_Level := 50;
    High_SP := 80;
    Low_SP := 30;
    Drain_Command := 0;
    Pump_Latch := FALSE;
    Init_Done := TRUE;
END_IF;

(* Clamp operator setpoints to sane values. *)
IF High_SP > 100 THEN
    High_SP := 100;
END_IF;

IF High_SP < 5 THEN
    High_SP := 5;
END_IF;

IF Low_SP < 0 THEN
    Low_SP := 0;
END_IF;

IF Low_SP > 95 THEN
    Low_SP := 95;
END_IF;

Setpoint_Fault := Low_SP >= High_SP;

IF Low_SP >= High_SP THEN
    Low_SP := High_SP - 5;
END_IF;

IF Low_SP < 0 THEN
    Low_SP := 0;
END_IF;

(* Clamp tank level in case an external Modbus client writes a bad value. *)
IF Tank_Level > 100 THEN
    Tank_Level := 100;
END_IF;

IF Tank_Level < 0 THEN
    Tank_Level := 0;
END_IF;

(* Derived level switches and alarms. *)
Low_Level_Active := Tank_Level <= Low_SP;
High_Level_Active := Tank_Level >= High_SP;
LowLow_Alarm := Tank_Level <= 5;
HighHigh_Alarm := Tank_Level >= 95;
Auto_Mode := TRUE;

(* Interpret HMI drain command. Any non-zero value opens the drain. *)
Drain_Valve_Status := Drain_Command <> 0;

(* Hysteresis pump control.
   - Start pump when the level reaches/below the low setpoint.
   - Stop pump when the level reaches/above the high setpoint.
   - Drain command inhibits the pump.
*)
IF Low_Level_Active THEN
    Pump_Latch := TRUE;
END_IF;

IF High_Level_Active THEN
    Pump_Latch := FALSE;
END_IF;

IF Drain_Valve_Status THEN
    Pump_Latch := FALSE;
END_IF;

IF HighHigh_Alarm THEN
    Pump_Latch := FALSE;
END_IF;

Pump_Status := Pump_Latch AND NOT Drain_Valve_Status;

(* Simulated process dynamics. This replaces the real tank, level sensor, pump, and valve. *)
Sim_Timer(IN := NOT Sim_Timer.Q, PT := T#1s);

IF Sim_Timer.Q THEN
    IF Pump_Status THEN
        Tank_Level := Tank_Level + 2;
    END_IF;

    IF Drain_Valve_Status THEN
        Tank_Level := Tank_Level - 3;
    END_IF;

    IF Tank_Level > 100 THEN
        Tank_Level := 100;
    END_IF;

    IF Tank_Level < 0 THEN
        Tank_Level := 0;
    END_IF;
END_IF;

END_PROGRAM
