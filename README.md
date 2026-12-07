# Otomasi Deployment Aplikasi Web Multi-Tier (UK5 Sistem Operasi)

Repositori ini berisi kumpulan skrip Bash terstruktur untuk melakukan instalasi dan konfigurasi otomatis (*provisioning*) arsitektur aplikasi web *multi-tier* di server Linux. Seluruh skrip dirancang agar bersifat **idempoten**, artinya aman dijalankan berulang kali di server yang sama tanpa menimbulkan error konfigurasi ganda atau menimpa data yang sudah ada.

## Pembagian Tugas Kelompok

| No | Nama / NIM | Akun GitHub | Peran | File Tanggung Jawab |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Ahmad Dzaky Amanullah Amin / 21116152610004 | `@ahmaddzaky0411-max` | Integrator & Master Installer | `deploy.sh` |
| 2 | Christio Octarian Aditya / 21116152610024 | `@[username-anggota-2]` | Provisioning & Dependensi | `scripts/01_setup_users.sh`, `scripts/02_install_deps.sh`, `env.example` |
| 3 | Aqtabian Dhiyaul haq al alim / 21116152610018 | `@aqtabian2007-lab` | Systemd & Gateway Nginx | `systemd/webapp.service`, `configs/nginx.conf.template`, `scripts/04_deploy_services.sh` |
| 4 | Adhika Farindra Putra / 21116152610002 | `@dhkcmx-creator` | Keamanan, Dokumentasi & QA | `scripts/03_configure_sec.sh`, `tests/health_check.sh`, `README.md` |

## Arsitektur Sistem

Aplikasi dipisahkan ke dalam tiga lapisan (*tier*) agar beban kerja dan hak akses jaringan terisolasi dengan baik:

```mermaid
flowchart TD
    C[Client / Browser] -->|HTTP 80 / HTTPS 443| N[Tier 1: Nginx Reverse Proxy]
    N -->|Proxy Pass 127.0.0.1:8000| A[Tier 2: Backend Python - webapp.service]
    A -->|Loopback 127.0.0.1:3306| D[Tier 3: Database MariaDB]
```

1. **Tier 1 — Web Gateway (`Nginx`):** Bertindak sebagai satu-satunya pintu masuk dari jaringan luar pada port `80` (HTTP) dan `443` (HTTPS). Nginx meneruskan (*reverse proxy*) permintaan pengguna ke layanan backend lokal.
2. **Tier 2 — Application Backend (`systemd`):** Aplikasi web berjalan di latar belakang sebagai service `webapp.service` menggunakan akun sistem khusus tanpa hak akses `root`. Layanan ini hanya mendengarkan koneksi lokal pada `127.0.0.1:8000`.
3. **Tier 3 — Database (`MariaDB`):** Menyimpan data aplikasi dan diisolasi sepenuhnya pada antarmuka *loopback* (`127.0.0.1:3306`). Akses dari luar jaringan diblokir total oleh firewall.

## Struktur Folder

```text
uk5-sistem-operasi/
├── deploy.sh                     # Skrip utama untuk menjalankan seluruh tahapan instalasi secara berurutan
├── env.example                   # Contoh file konfigurasi environment (variabel koneksi database)
├── configs/
│   └── nginx.conf.template       # Template konfigurasi virtual host dan reverse proxy Nginx
├── systemd/
│   └── webapp.service            # Unit file systemd untuk manajemen proses aplikasi backend
├── scripts/
│   ├── 01_setup_users.sh         # Pembuatan user/group aplikasi dan pengaturan kepemilikan direktori
│   ├── 02_install_deps.sh        # Deteksi OS dan instalasi paket Nginx, Python, serta MariaDB
│   ├── 03_configure_sec.sh       # Pengaturan firewall (UFW/Firewalld) dan kebijakan SELinux
│   └── 04_deploy_services.sh     # Penyalinan konfigurasi, reload daemon systemd, dan restart Nginx
└── tests/
    └── health_check.sh           # Skrip pengujian otomatis untuk validasi service, port, dan beban HTTP
```

## Alur Kerja & Kebijakan Keamanan

Saat `./deploy.sh` dijalankan, sistem akan mengeksekusi tahapan berikut secara otomatis:

- **Deteksi Distribusi Linux:** Skrip membaca `/etc/os-release` untuk menyesuaikan perintah instalasi paket dan firewall (mendukung keluarga Debian/Ubuntu maupun RHEL/AlmaLinux/Rocky).
- **Manajemen Rahasia (`.env`):** Kredensial database seperti `DB_PASS` tidak ditulis langsung (*hardcoded*) di dalam kode sumber. Pengguna wajib menyalin `env.example` menjadi `.env`, dan file `.env` sudah didaftarkan ke `.gitignore` agar tidak ikut terunggah ke GitHub.
- **Hardening Firewall & SELinux:**
  - Pada Ubuntu/Debian, `UFW` diaktifkan dengan aturan hanya membuka port `22` (SSH), `80` (HTTP), dan `443` (HTTPS).
  - Pada RHEL/AlmaLinux/Rocky, `firewalld` dikonfigurasi untuk layanan `ssh`, `http`, dan `https`, sekaligus mengaktifkan boolean SELinux `httpd_can_network_connect` agar Nginx diizinkan meneruskan koneksi ke port backend `8000`.
  - Port database `3306` tidak dibuka di firewall sehingga tidak bisa diakses langsung dari luar VM.

## Prasyarat Sistem

- Mesin virtual (VM) atau server Linux: **Ubuntu 22.04 / 24.04 LTS**, **Debian 12**, atau **AlmaLinux / Rocky Linux 9**.
- Spesifikasi minimal: 1 vCPU, 1 GB RAM, dan 10 GB penyimpanan kosong.
- Akun pengguna dengan hak akses `sudo` serta koneksi internet untuk mengunduh paket sistem.

## Cara Menjalankan

1. **Clone repositori ini ke dalam VM Linux:**
   ```bash
   git clone [https://github.com/ahmaddzaky0411-max/uk5-sistem-operasi.git](https://github.com/ahmaddzaky0411-max/uk5-sistem-operasi.git)
   cd uk5-sistem-operasi
   ```

2. **Siapkan file konfigurasi `.env`:**
   Salin file contoh lalu sesuaikan isi password database sesuai kebutuhan:
   ```bash
   cp env.example .env
   nano .env
   ```

3. **Beri izin eksekusi dan jalankan Master Installer:**
   ```bash
   chmod +x deploy.sh
   ./deploy.sh
   ```

4. **Jalankan pengujian otomatis (Health Check):**
   Skrip ini akan memeriksa status aktif service (`nginx`, `webapp`, `mariadb`), memastikan port `80` terbuka, port `3306` tertutup dari luar, dan melakukan uji beban ringan ke endpoint web:
   ```bash
   bash tests/health_check.sh
   ```

## Troubleshooting Singkat

- **Permission denied saat menjalankan skrip:** Pastikan seluruh skrip memiliki izin eksekusi dengan menjalankan `chmod +x deploy.sh scripts/*.sh tests/*.sh`.
- **Halaman web tidak bisa diakses dari browser host:** Periksa pengaturan jaringan VM (gunakan mode *Bridged Adapter* atau *Port Forwarding* port `80` jika memakai NAT di VirtualBox) dan pastikan status UFW/Firewalld sudah mengizinkan HTTP.
- **Error `502 Bad Gateway` pada Nginx:** Periksa apakah service backend berjalan normal menggunakan perintah `sudo systemctl status webapp.service` atau lihat log kesalahannya lewat `sudo journalctl -u webapp.service -n 30`.

## Hasil Pengujian

- **Cek Linting (`shellcheck -x deploy.sh scripts/*.sh tests/*.sh`):** *(tempel output di sini setelah pengujian di VM)*
- **Tes Idempotensi (2x eksekusi `./deploy.sh`):** *(tempel output di sini setelah pengujian di VM)*
- **Tes Health Check (`bash tests/health_check.sh`):** *(tempel output di sini setelah pengujian di VM)*
