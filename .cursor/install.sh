#!/usr/bin/env bash
# Idempotent bootstrap for the RachelSDK PlatformIO (ESP32-S3) environment.
# Safe to re-run: every step checks for existing state before doing work.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENV="$HOME/.platformio-venv"

# PlatformIO Core is installed inside a dedicated venv because Ubuntu 24.04 marks
# the system Python as externally managed (PEP 668), which blocks global pip installs.
if [ ! -x "$VENV/bin/pio" ]; then
    if ! python3 -m venv --help >/dev/null 2>&1 || ! dpkg -s python3-venv >/dev/null 2>&1; then
        sudo apt-get update -qq
        sudo apt-get install -y -qq python3-venv
    fi
    python3 -m venv "$VENV"
    "$VENV/bin/pip" install --upgrade pip
    "$VENV/bin/pip" install platformio
fi

# Expose the `pio` CLI to interactive shells.
PATH_LINE='export PATH="$HOME/.platformio-venv/bin:$PATH"'
grep -qxF "$PATH_LINE" "$HOME/.bashrc" 2>/dev/null || echo "$PATH_LINE" >>"$HOME/.bashrc"
export PATH="$VENV/bin:$PATH"

# Fetch the ESP32 platform, cross toolchains and pinned libraries, then compile
# once so the toolchain cache and build artifacts are ready for the agent.
cd "$REPO_ROOT"
pio run
