# Ladder Logic Rung Plan

## Variables

| Variable | Type | Address | Purpose |
|---|---|---:|---|
| `Tank_Level` | INT | `%QW0` | Simulated tank level, 0-100% |
| `High_SP` | INT | `%QW1` | Operator high setpoint |
| `Low_SP` | INT | `%QW2` | Operator low setpoint |
| `Drain_Command` | INT | `%QW3` | HMI drain request, 0/1 |
| `Pump_Status` | BOOL | `%QX0.0` | Pump output/status coil |
| `Drain_Valve_Status` | BOOL | `%QX0.1` | Drain valve output/status coil |
| `Low_Level_Active` | BOOL | `%QX0.2` | Tank level <= low setpoint |
| `High_Level_Active` | BOOL | `%QX0.3` | Tank level >= high setpoint |
| `LowLow_Alarm` | BOOL | `%QX0.4` | Tank level <= 5% |
| `HighHigh_Alarm` | BOOL | `%QX0.5` | Tank level >= 95% |
| `Setpoint_Fault` | BOOL | `%QX0.6` | Invalid setpoint entry |
| `Auto_Mode` | BOOL | `%QX0.7` | Auto mode indication |
| `Pump_Latch` | BOOL | internal | Latched pump demand |

## Rungs

```text
Rung 1: Low-level detection
[Tank_Level <= Low_SP] ---------------------------- (Low_Level_Active)

Rung 2: High-level detection
[Tank_Level >= High_SP] --------------------------- (High_Level_Active)

Rung 3: Start pump latch
[Low_Level_Active] -------------------------------- (SET Pump_Latch)

Rung 4: Stop pump latch at high level
[High_Level_Active] ------------------------------- (RESET Pump_Latch)

Rung 5: Drain interlock resets pump latch
[Drain_Command <> 0] ------------------------------ (RESET Pump_Latch)

Rung 6: Pump output/status
[Pump_Latch] ---- [/Drain_Valve_Status] ----------- (Pump_Status)

Rung 7: Drain valve output/status
[Drain_Command <> 0] ------------------------------ (Drain_Valve_Status)

Rung 8: Alarms
[Tank_Level <= 5] --------------------------------- (LowLow_Alarm)
[Tank_Level >= 95] -------------------------------- (HighHigh_Alarm)

Rung 9: Simulated process, usually easier in ST
Every 1 second:
  If Pump_Status = TRUE, Tank_Level = Tank_Level + 2
  If Drain_Valve_Status = TRUE, Tank_Level = Tank_Level - 3
  Clamp Tank_Level between 0 and 100
```

For the comparison rungs, use OpenPLC comparison blocks such as `LE`, `GE`, and `NE`. For the simulation rung, Structured Text is much easier than pure contacts/coils.
