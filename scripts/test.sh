#!/bin/bash

BASE="https://127.0.0.1"
CERT="/etc/nginx/ssl/reverse-proxy.crt"

PASS=0
FAIL=0

check() {
    name="$1"
    expected="$2"
    actual="$3"

    if [ "$expected" = "$actual" ]; then
        echo "[PASS] $name ($actual)"
        PASS=$((PASS + 1))
    else
        echo "[FAIL] $name"
        echo "Expected: $expected - Received: $actual"
        FAIL=$((FAIL + 1))
    fi
}

status() {
    curl --cacert "$CERT" \
        -sS -o /dev/null \
        -w "%{http_code}" "$@"
}

echo "=== NGINX Reverse Proxy Security Tests ==="

check "HTTP to HTTPS redirect" 301 \
    "$(status http://127.0.0.1/servis1/)"

check "Unauthorized Service 1" 401 \
    "$(status "$BASE/servis1/")"

check "Unauthorized Service 2" 401 \
    "$(status "$BASE/servis2/")"

check "Wrong password" 401 \
    "$(status -u proxyadmin:invalid-test-password "$BASE/servis1/")"

check "Custom 404 page" 404 \
    "$(status "$BASE/nonexistent/")"

echo "Enter your proxyadmin password for Service 1:"

check "Authenticated Service 1" 200 \
    "$(status -u proxyadmin "$BASE/servis1/")"

echo "Enter your proxyadmin password for Service 2:"

check "Authenticated Service 2" 200 \
    "$(status -u proxyadmin "$BASE/servis2/")"

echo "=== Test Results ==="
echo "Passed: $PASS"
echo "Failed: $FAIL"

[ "$FAIL" -eq 0 ]
