# Test Plan

Use this checklist after loading the OpenPLC program and deploying the Node-RED flow.


## 0. Modbus connectivity test
- [ ] OpenPLC Runtime is running at `localhost:8080`.
- [ ] Node-RED Modbus client shows connected (no error on the read nodes).
- [ ] Dashboard at `localhost:1880/ui` loads without blank widgets.

Pass criteria:
- All Modbus read nodes report connected status.
- Dashboard displays numeric values, not dashes or nulls.


## 1. Startup test

Expected results:

- `Tank_Level` starts at about 50%.
- `High_SP` starts at 80%.
- `Low_SP` starts at 30%.
- `Drain_Command` starts at 0 / closed.
- Pump is stopped.
- Drain valve is closed.
- Auto mode is active.

## 2. Pump start/stop hysteresis test

1. Open the Node-RED dashboard.
2. Set low setpoint to a value above the current level, or open the drain until the level falls below the low setpoint.
3. Confirm pump status changes to `RUNNING`.
4. Confirm tank level increases about 2% per second.
5. Confirm pump stops when tank level reaches high setpoint.

Pass criteria:

- Pump starts only at/below the low setpoint.
- Pump stops at/above the high setpoint.
- Pump does not chatter between the setpoints.

## 3. Manual drain interlock test

1. Toggle manual drain valve ON from the dashboard.
2. Confirm drain valve status changes to `OPEN`.
3. Confirm pump status changes to `STOPPED` even if the tank is low.
4. Confirm tank level decreases about 3% per second.
5. Toggle manual drain valve OFF.
6. If tank level is below low setpoint, confirm pump restarts.

Pass criteria:

- Drain valve command overrides pump operation.
- Pump cannot run while drain valve is open.

## 4. Setpoint validation test

1. Try setting low setpoint close to or above high setpoint.
2. Confirm the PLC clamps/adjusts the low setpoint.
3. Confirm `Setpoint_Fault` briefly indicates the invalid condition.

Pass criteria:

- PLC prevents invalid low/high setpoint ordering.
- HMI values reflect corrected PLC setpoints after the next polling cycle.

## 5. Alarm test

1. Open the drain until tank level reaches 5% or below.
2. Confirm low-low alarm becomes active.
3. Let the pump fill the tank close to 95%.
4. Confirm high-high alarm becomes active.

Pass criteria:

- Low-low alarm activates at or below 5%.
- High-high alarm activates at or above 95%.
