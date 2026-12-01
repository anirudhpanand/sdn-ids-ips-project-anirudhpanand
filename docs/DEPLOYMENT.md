# Deployment

Use Python 3.10–3.12 and run commands from the repository root. Dependencies belong in `.venv`; do not install into the system Python.

## Replay demo

```bash
bash scripts/setup_environment.sh --demo
bash scripts/run_demo.sh --check
bash scripts/run_demo.sh
```

Open http://127.0.0.1:5000. This mode needs no root privileges, switches, or packet capture. The browser needs internet access for CDN-hosted Bootstrap, Font Awesome, Chart.js and Socket.IO assets.

Setup selects a compatible existing `.venv` or Python 3.12/3.11/3.10 on PATH. If none is installed, install one first. On Fedora:

```bash
sudo dnf install python3.12
NIDPS_BOOTSTRAP_PYTHON=/usr/bin/python3.12 bash scripts/setup_environment.sh --demo
```

`NIDPS_BOOTSTRAP_PYTHON` selects the setup interpreter; `NIDPS_PYTHON` overrides the launcher interpreter. Use the project's `.venv` for normal operation.

## Live isolated lab

Automatic OS package installation supports Fedora, Ubuntu and Debian. Python 3.10–3.12 is still required; newer distribution interpreters do not establish controller compatibility. Ubuntu 22.04/24.04 provide supported Python versions by default. Root is required to create network namespaces and virtual switches.

```bash
bash scripts/setup_environment.sh --live
bash scripts/run_demo.sh --live --check
sudo bash scripts/start_system.sh
```

Setup installs Mininet (including `mnexec`), Open vSwitch, Suricata, nmap, `tc`, `ip`, `ifconfig`, ping and process utilities. Fedora's service is `openvswitch`; Ubuntu/Debian use `openvswitch-switch`. Setup starts that service and validates the repository Suricata rules and configuration.

Mininet is installed by the OS package manager. On hosts such as Fedora 44, the distro Python is newer than the project's Python. `scripts/link_mininet.py` exposes only the distro's pure-Python `mininet` package in `.venv`. It does not add another interpreter's entire site-packages directory. Rerun the helper after a distro upgrade if its symlink becomes stale. Mininet's native helper and OVS remain OS dependencies; installing a Python package alone is insufficient. See the [upstream installation guide](https://mininet.org/download/).

The live launcher starts the controller, Suricata, incident service and dashboard and opens the Mininet CLI. Try `pingall`; use `exit` or Ctrl-D to shut down the stack. It observes the selected switch port, not every link or the host's physical network interface. Example targets for optional SSH/HTTP attack exercises need corresponding services running inside the lab; the topology does not automatically provision vulnerable servers.

Dashboard: http://127.0.0.1:5000. Controller API: http://127.0.0.1:8080. Incident API: http://127.0.0.1:5001. Settings are in `config/controller_config.json`; `NIDPS_CONFIG` selects an alternate JSON file. Logs and SQLite files are in `logs/`. Repository-relative Suricata paths assume the project root as working directory, as the scripts enforce.

## Verification and troubleshooting

```bash
.venv/bin/python -m pip install -r requirements-dev.txt
.venv/bin/python -m pip check
.venv/bin/python -m pytest -q
.venv/bin/python verify_structure.py
bash scripts/run_demo.sh --check
bash scripts/run_demo.sh --live --check
```

The final command checks imports and executables without creating a network. It does not test root privileges, OVS service health, packet capture or forwarding. Inspect `logs/controller.log`, `logs/suricata.log`, `logs/orchestrator.log` and `logs/dashboard.log` on a startup failure. Ports 6653, 8080, 5000 and 5001 must be available for the default configuration.

`requirements.txt` installs the application and replay dependencies. `requirements-controller.txt` adds OS-Ken and Eventlet; `requirements-dev.txt` adds pytest. `orchestrator/requirements.txt` is for the standalone incident service only. Use module entry points (`python -m ...`) so package-relative imports resolve.

Setup generates a synthetic demonstration model. ML detection is disabled by default. After changing scikit-learn versions, regenerate the model using `.venv/bin/python -m models.train_models --synthetic` before enabling ML. Synthetic training accuracy is not measured intrusion detection effectiveness.

This repository supplies a local educational lab. It does not supply working Docker/Kubernetes deployments, production authentication/TLS, PostgreSQL provisioning, or Prometheus export. The configuration flags alone do not implement these features.
