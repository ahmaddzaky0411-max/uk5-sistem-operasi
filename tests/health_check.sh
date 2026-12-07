#!/usr/bin/env bash
set -uo pipefail

PASS=0
FAIL=0

check() {
    local name="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        echo "[PASS] ${name}"
        PASS=$((PASS + 1))
    else
        echo "[FAIL] ${name}"
        FAIL=$((FAIL + 1))
    fi
}

db_not_public() {
    ! ss -tln | grep -Eq '(0\.0\.0\.0|\*|\[::\]):3306'
}

runs_as_webapp() {
    local pid
    pid="$(systemctl show -p MainPID --value webapp.service)"
    [[ -n "${pid}" && "${pid}" != "0" ]] && [[ "$(ps -o user= -p "${pid}" | tr -d ' ')" == "webapp" ]]
}

has_nologin_shell() {
    getent passwd webapp | grep -q 'nologin'
}

load_test() {
    local i
    for i in $(seq 1 30); do
        curl -fsS --max-time 5 http://127.0.0.1/ >/dev/null || return 1
    done
}

echo "=== Memulai Health Check ==="
check "Service nginx aktif" systemctl is-active --quiet nginx
check "Service mariadb aktif" systemctl is-active --quiet mariadb
check "Service webapp aktif" systemctl is-active --quiet webapp
check "Endpoint HTTP / merespons via Nginx" curl -fsS --max-time 5 http://127.0.0.1/
check "Endpoint /health merespons via Nginx" curl -fsS --max-time 5 http://127.0.0.1/health
check "Database port 3306 tidak terekspos ke publik" db_not_public
check "Aplikasi berjalan sebagai user webapp (non-root)" runs_as_webapp
check "User webapp tidak memiliki shell interaktif" has_nologin_shell
check "Load test ringan (30 request sukses)" load_test

echo "Hasil Akhir: ${PASS} passed, ${FAIL} failed"
[[ ${FAIL} -eq 0 ]]
