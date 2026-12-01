# SDN-NIDPS

An educational SDN intrusion detection and prevention project. It combines an OS-Ken OpenFlow 1.3 controller, Suricata EVE alerts, SQLite persistence, an incident API, and a Flask dashboard.

## Run the no-network demo

Python 3.10–3.12 is required by setup. The offline replay uses no Mininet, switch, or packet-capture privileges and never applies live blocking:

```bash
bash scripts/setup_environment.sh --demo
bash scripts/run_demo.sh --check
bash scripts/run_demo.sh
```

Open `http://127.0.0.1:5000`. The browser needs internet access for CDN-hosted styling and JavaScript. The replay uses `orchestrator/demo_scenarios.jsonl`; it includes reconnaissance, UDP, SSH, web, MQTT, and DNS alert records across multiple lab hosts. The topology and flows are simulated from those records, and incident actions are marked simulated. Press Ctrl-C to stop the dashboard. Use `--replay FILE` to load another Suricata EVE JSONL file.

## Run the live isolated lab

Live setup supports Fedora, Ubuntu and Debian and requires root, Open vSwitch, Mininet and Suricata. See [deployment details](docs/DEPLOYMENT.md) for Python selection and prerequisites. It creates a local Mininet topology; it does not monitor your host's physical network interface.

```bash
bash scripts/setup_environment.sh --live
sudo bash scripts/start_system.sh
```

The live launcher starts the OS-Ken controller, Suricata on the Mininet switch interface, the incident orchestrator, and the dashboard. It opens the Mininet CLI for local connectivity checks. The dashboard is at `http://127.0.0.1:5000`; Ctrl-C or Ctrl-D shuts down the stack. Logs and SQLite files are stored under `logs/`.

The `--live --check` option validates imports and required executables without creating a network. Verify packet capture, OpenFlow forwarding and mitigation with a live lab run.

## Configuration and tests

Project settings are in `config/controller_config.json`; `NIDPS_CONFIG` can point to an alternate JSON file. The control and dashboard APIs bind to loopback by default. Change network exposure only when you have configured appropriate access controls.

```bash
.venv/bin/python -m pip install -r requirements-dev.txt
.venv/bin/python -m pytest -q
.venv/bin/python -m src.demo --check
```

For service endpoints and architecture details, see [docs/API_DOCS.md](docs/API_DOCS.md) and [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). The optional attack simulator modules are intended for isolated labs only; the offline replay is the recommended demonstration path.
