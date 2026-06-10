# Modbus Map

This project uses OpenPLC output words `%QW` for the HMI-facing holding registers because they map cleanly to low-numbered Modbus holding registers in the default OpenPLC Linux/Windows runtime mapping.

## Holding Registers, Function Code 3/6

| Register | OpenPLC Address | Name | Type | Direction | Description |
|---:|---|---|---|---|---|
| 0 | `%QW0` | `Tank_Level` | INT | PLC -> HMI | Simulated tank level, 0-100% |
| 1 | `%QW1` | `High_SP` | INT | HMI -> PLC | Pump stop setpoint, default 80% |
| 2 | `%QW2` | `Low_SP` | INT | HMI -> PLC | Pump start setpoint, default 30% |
| 3 | `%QW3` | `Drain_Command` | INT | HMI -> PLC | 0 = drain closed, nonzero = drain open |

## Coils, Function Code 1

| Coil | OpenPLC Address | Name | Direction | Description |
|---:|---|---|---|---|
| 0 | `%QX0.0` | `Pump_Status` | PLC -> HMI | TRUE when pump is running |
| 1 | `%QX0.1` | `Drain_Valve_Status` | PLC -> HMI | TRUE when drain valve is open |
| 2 | `%QX0.2` | `Low_Level_Active` | PLC -> HMI | TRUE when tank level <= low setpoint |
| 3 | `%QX0.3` | `High_Level_Active` | PLC -> HMI | TRUE when tank level >= high setpoint |
| 4 | `%QX0.4` | `LowLow_Alarm` | PLC -> HMI | TRUE when tank level <= 5% |
| 5 | `%QX0.5` | `HighHigh_Alarm` | PLC -> HMI | TRUE when tank level >= 95% |
| 6 | `%QX0.6` | `Setpoint_Fault` | PLC -> HMI | TRUE when HMI setpoints were invalid |
| 7 | `%QX0.7` | `Auto_Mode` | PLC -> HMI | TRUE when PLC is in automatic control mode |

## Node-RED Addressing

Use zero-based addresses in the Node-RED Modbus nodes:

```text
Read Holding Registers: address 0, quantity 4
Read Coils:             address 0, quantity 8
Write High_SP:          holding register address 1
Write Low_SP:           holding register address 2
Write Drain_Command:    holding register address 3
```
