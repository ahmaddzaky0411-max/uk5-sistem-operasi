#!/usr/bin/env bash
set -Eeuo pipefail

declare -F log_info >/dev/null || log_info() { echo "[INFO] $*"; }
declare -F log_ok >/dev/null   || log_ok()   { echo "[SUCCESS] $*"; }
declare -F log_err >/dev/null  || log_err()  { echo "[ERROR] $*" >&2; }

run_root() {
    if [[ $EUID -eq 0 ]]; then
        "$@"
    else
        sudo "$@"
    fi
}

configure_security() {
    local os_id
    if [[ -f /etc/os-release ]]; then
        # shellcheck source=/etc/os-release
        os_id="$(. /etc/os-release && echo "${ID}")"
    else
        log_err "File /etc/os-release tidak ditemukan."
        exit 1
    fi

    log_info "Mengonfigurasi keamanan jaringan untuk OS: ${os_id}..."

    case "${os_id}" in
        ubuntu|debian)
            run_root env DEBIAN_FRONTEND=noninteractive apt-get install -y ufw
            run_root ufw allow 22/tcp
            run_root ufw allow 80/tcp
            run_root ufw allow 443/tcp
            run_root ufw --force enable
            log_ok "UFW aktif (port 22, 80, 443 dibuka; port 3306 tetap tertutup)."
            ;;
        rhel|rocky|almalinux|fedora)
            run_root dnf install -y firewalld
            run_root systemctl enable --now firewalld
            run_root firewall-cmd --permanent --add-service=ssh
            run_root firewall-cmd --permanent --add-service=http
            run_root firewall-cmd --permanent --add-service=https
            run_root firewall-cmd --reload
            log_ok "Firewalld aktif (ssh, http, https dibuka; port 3306 tetap tertutup)."

            if command -v getenforce >/dev/null 2>&1 && [[ "$(getenforce)" != "Disabled" ]]; then
                run_root setsebool -P httpd_can_network_connect 1
                log_ok "SELinux boolean httpd_can_network_connect diaktifkan."
            fi
            ;;
        *)
            log_err "Distro ${os_id} tidak didukung!"
            exit 1
            ;;
    esac
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    configure_security
fi
