#!/bin/bash

cd "$(dirname "$0")/.."

for service in servis1 servis2; do

    pidfile="pids/$service.pid"

    if [ -f "$pidfile" ]; then

        pid=$(cat "$pidfile")

        if [[ "$pid" =~ ^[0-9]+$ ]] &&
           kill -0 "$pid" 2>/dev/null &&
           ps -p "$pid" -o args= | grep -Fq "python3 -m http.server" &&
           ps -p "$pid" -o args= | grep -Fq -- "--directory $service"; then

            kill "$pid"
            echo "[OK] $service stopped."

        else
            echo "[INFO] $service process not found."
        fi

        rm -f "$pidfile"

    else
        echo "[INFO] $service is not running via script."
    fi

done
