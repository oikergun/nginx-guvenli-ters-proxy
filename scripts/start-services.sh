#!/bin/bash

set -e

cd "$(dirname "$0")/.."

mkdir -p logs pids

for port in 8081 8082; do
    if ss -H -ltn "sport = :$port" | grep -q .; then
        echo "[ERROR] Port $port is already in use."
        exit 1
    fi
done

nohup python3 -m http.server 8081 \
    --bind 127.0.0.1 \
    --directory servis1 \
    > logs/servis1.log 2>&1 &

echo $! > pids/servis1.pid

nohup python3 -m http.server 8082 \
    --bind 127.0.0.1 \
    --directory servis2 \
    > logs/servis2.log 2>&1 &

echo $! > pids/servis2.pid

sleep 1

curl -fsS http://127.0.0.1:8081/ > /dev/null
curl -fsS http://127.0.0.1:8082/ > /dev/null

echo "[OK] Service 1 running on port 8081"
echo "[OK] Service 2 running on port 8082"
