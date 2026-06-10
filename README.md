# Simulated Industrial Water Tank Control System

```text
Simulated sensors/actuators -> OpenPLC Runtime -> Node-RED HMI Dashboard
```

The tank, pump, valve, and level sensor are simulated in the PLC program. The HMI communicates with the PLC over Modbus TCP.

## What is included

```text
water_tank_ics/
├── README.md
├── docker-compose.node-red.yml
├── openplc/
│   ├── water_tank_control.st
│   └── ladder_logic_rungs.md
├── node-red/
│   ├── flows_dashboard1_classic.json
│   └── package.json
├── docs/
│   ├── architecture.svg
│   ├── modbus_map.csv
│   ├── modbus_map.md
│   └── references.md
└── scripts/
    ├── run_node_red.sh
    └── run_node_red_windows.bat
```

## System behavior

The PLC keeps the tank level between a low and high setpoint:

- Pump starts when `Tank_Level <= Low_SP`.
- Pump stops when `Tank_Level >= High_SP`.
- Manual drain command from the HMI opens the drain valve.
- Pump is inhibited while the drain valve is open.
- Tank level increases by 2% per second when the pump is running.
- Tank level decreases by 3% per second when the drain valve is open.
- Tank level is clamped between 0% and 100%.
- Low-low and high-high alarm bits are exposed to the HMI.

Default startup values:

```text
Tank level:     50%
High setpoint:  80%
Low setpoint:   30%
Drain command:  0 / closed
```

## Modbus map

### Holding registers

| Register | OpenPLC Address | Name | Direction |
|---:|---|---|---|
| 0 | `%QW0` | `Tank_Level` | PLC -> HMI |
| 1 | `%QW1` | `High_SP` | HMI -> PLC |
| 2 | `%QW2` | `Low_SP` | HMI -> PLC |
| 3 | `%QW3` | `Drain_Command` | HMI -> PLC |

### Coils

| Coil | OpenPLC Address | Name | Direction |
|---:|---|---|---|
| 0 | `%QX0.0` | `Pump_Status` | PLC -> HMI |
| 1 | `%QX0.1` | `Drain_Valve_Status` | PLC -> HMI |
| 2 | `%QX0.2` | `Low_Level_Active` | PLC -> HMI |
| 3 | `%QX0.3` | `High_Level_Active` | PLC -> HMI |
| 4 | `%QX0.4` | `LowLow_Alarm` | PLC -> HMI |
| 5 | `%QX0.5` | `HighHigh_Alarm` | PLC -> HMI |
| 6 | `%QX0.6` | `Setpoint_Fault` | PLC -> HMI |
| 7 | `%QX0.7` | `Auto_Mode` | PLC -> HMI |

Full details are in [`docs/modbus_map.md`](docs/modbus_map.md).

## Step 1: Run OpenPLC Runtime

Install and start OpenPLC Runtime. The common local setup is:

```text
Runtime web UI:     http://localhost:8080
Modbus TCP server:  localhost:502
```

On Windows, run OpenPLC Runtime as Administrator since port 502 is a privileged port.

## Step 2: Load the PLC program

Open the file:

```text
openplc/water_tank_control.st
```

1. Open OpenPLC Editor.
2. Create a new project using Structured Text.
3. Paste the contents of `water_tank_control.st` into the main program.
4. Build/compile it.
5. Upload it to OpenPLC Runtime.
6. Start the PLC program from the runtime web interface.

## Step 3: Run Node-RED HMI

### Windows

```bat
scripts\run_node_red_windows.bat
```

### macOS/Linux

```sh
./scripts/run_node_red.sh
```

Then open:

```text
http://localhost:1880/ui
```

## Manual Node-RED import option

If you already have Node-RED running:

1. Install these palettes:
   - `node-red-contrib-modbus`
   - `node-red-dashboard`
2. Open the Node-RED editor at `http://localhost:1880`.
3. Menu -> Import -> select `node-red/flows_dashboard1_classic.json`.
4. Deploy.
5. Open `http://localhost:1880/ui`.

## Docker option for Node-RED only

```sh
docker compose -f docker-compose.node-red.yml up
```

Note: if Node-RED runs in Docker while OpenPLC runs on the host, replace `127.0.0.1` in the Modbus client node with `host.docker.internal` (Docker Desktop) or your host IP (Linux).

## Expected demo

1. Tank starts around 50%.
2. Open the drain or lower the low setpoint to drop the tank level.
3. When tank level reaches the low setpoint, pump status changes to `RUNNING`.
4. Tank level rises on the gauge and trend chart.
5. When tank level reaches the high setpoint, pump status changes to `STOPPED`.
6. Toggle the manual drain switch — drain valve opens and pump is inhibited.
7. Watch alarms activate near 5% (low-low) and 95% (high-high).

## Troubleshooting

### Node-RED says Modbus connection failed

Confirm OpenPLC Runtime is running and its Modbus server is on port 502. The flow expects:

```text
Host:    127.0.0.1
Port:    502
Unit ID: 1
```

### Dashboard shows blank values

Make sure the flow is deployed and the OpenPLC program is running. Modbus read nodes poll once per second.

### Setpoints do not change in OpenPLC

The flow writes holding registers 1, 2, and 3 with FC6. Confirm the PLC program uses `%QW1`, `%QW2`, and `%QW3` exactly as provided.

### Dashboard nodes are missing after install

Run inside the `node-red` folder:

```sh
npm install
```

Then restart Node-RED.