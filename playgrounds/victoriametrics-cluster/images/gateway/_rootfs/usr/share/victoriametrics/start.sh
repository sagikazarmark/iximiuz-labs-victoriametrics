#!/usr/bin/env bash
set -euo pipefail

services=(vminsert vmselect vmagent)

if [[ $(ps -p 1 -o comm=) == "systemd" ]]; then
    sudo systemctl enable --now "${services[@]}"
else
    sudo systemctl enable "${services[@]}"
fi
