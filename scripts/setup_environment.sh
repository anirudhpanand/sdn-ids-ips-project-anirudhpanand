#!/usr/bin/env bash
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"
MODE="${1:---demo}"
if [[ "$MODE" != "--demo" && "$MODE" != "--live" ]]; then
    echo "Usage: $0 [--demo|--live]" >&2
    exit 2
fi
OVS_SERVICE=openvswitch-switch
if [[ "$MODE" == "--live" ]]; then
    . /etc/os-release
    case "$ID" in
        fedora)
            sudo dnf install -y python3.12 python3.12-devel gcc openvswitch mininet suricata curl iproute iproute-tc iputils procps-ng net-tools nmap
            OVS_SERVICE=openvswitch
            ;;
        ubuntu|debian)
            sudo apt-get update
            sudo apt-get install -y python3-venv python3-dev build-essential openvswitch-switch mininet suricata curl iproute2 iputils-ping procps net-tools nmap
            ;;
        *) echo "Automatic live setup supports Fedora, Ubuntu and Debian." >&2; exit 1 ;;
    esac
fi
PYTHON="${NIDPS_BOOTSTRAP_PYTHON:-}"
if [[ -z "$PYTHON" ]]; then
    for candidate in .venv/bin/python python3.12 python3.11 python3.10 python3; do
        if command -v "$candidate" >/dev/null && "$candidate" -c 'import sys; sys.exit(not (3,10) <= sys.version_info[:2] <= (3,12))'; then
            PYTHON="$candidate"
            break
        fi
    done
fi
if [[ -z "$PYTHON" ]]; then
    echo "Install Python 3.10–3.12 and set NIDPS_BOOTSTRAP_PYTHON to its path. On Fedora: sudo dnf install python3.12" >&2
    exit 1
fi
"$PYTHON" -c 'import sys; sys.exit(0 if (3,10) <= sys.version_info[:2] <= (3,12) else "Use Python 3.10–3.12 (set NIDPS_BOOTSTRAP_PYTHON)")'
# Resolve an existing venv interpreter before refreshing that same environment.
PYTHON="$("$PYTHON" -c 'import sys; print(sys._base_executable)')"
"$PYTHON" -m venv .venv
.venv/bin/python -m pip install --upgrade pip
REQUIREMENTS=requirements.txt
if [[ "$MODE" == "--live" ]]; then REQUIREMENTS=requirements-controller.txt; fi
.venv/bin/python -m pip install -r "$REQUIREMENTS"
.venv/bin/python -m pip check
mkdir -p logs .run logs/suricata
.venv/bin/python -m models.setup_model
if [[ "$MODE" == "--live" ]]; then
    .venv/bin/python scripts/link_mininet.py
    .venv/bin/python -m src.network.demo --check
    sudo systemctl start "$OVS_SERVICE"
    suricata -T -c "$PROJECT_ROOT/config/suricata.yaml" \
        -S "$PROJECT_ROOT/src/detection/rules/custom.rules" -l "$PROJECT_ROOT/logs/suricata"
fi
.venv/bin/python -m src.demo --check
if [[ "$MODE" == "--live" ]]; then
    echo "Setup complete. Start the isolated live lab with: sudo bash scripts/start_system.sh"
else
    echo "Setup complete. Start the offline demo with: bash scripts/run_demo.sh"
fi
