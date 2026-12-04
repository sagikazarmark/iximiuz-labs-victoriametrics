#!/usr/bin/env bash
set -euo pipefail

if [[ $(ps -p 1 -o comm=) == "systemd" ]]; then
    sudo systemctl enable --now vmstorage
else
    sudo systemctl enable vmstorage
fi
