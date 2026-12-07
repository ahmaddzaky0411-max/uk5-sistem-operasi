# uk5-sistem-operasi

\# Multi-Tier Web Application \& Automated Bash Deployment



Otomasi penyediaan arsitektur web multi-tier (Nginx Reverse Proxy -> Python Backend Systemd Service -> MariaDB Loopback) secara idempoten.



\## Pembagian Tugas Tim

| No | Nama / NIM | Peran | File Tanggung Jawab |

| :--- | :--- | :--- | :--- |

| 1 | \[Ahmad Dzaky Amanullah Amin/21116152610004] | Integrator \& Master Installer | `deploy.sh` |

| 2 | \[Christio Octarian Aditya/21116152610024 ] | Provisioning \& Dependensi | `scripts/01\_setup\_users.sh`, `scripts/02\_install\_deps.sh`, `env.example` |

| 3 | \[Aqtabian Dhiyaul haq al alim/21116152610018] | Systemd \& Gateway Nginx | `systemd/webapp.service`, `configs/nginx.conf.template`, `scripts/04\_deploy\_services.sh` |

| 4 | \[Adhika Farindra Putra/21116152610002] | Keamanan, Dokumentasi \& QA Git | `scripts/03\_configure\_sec.sh`, `tests/health\_check.sh`, `README.md` |



\## Arsitektur Multi-Tier

```mermaid

flowchart TD

&#x20;   C\[Internet / Client] -->|HTTP 80 / HTTPS 443| N\[Tier 1: Nginx Reverse Proxy]

&#x20;   N -->|Localhost 127.0.0.1:8000| A\[Tier 2: Backend App - webapp.service]

&#x20;   A -->|Loopback 127.0.0.1:3306| D\[Tier 3: MariaDB Isolated]

```



\## Quick Start

1\. Clone repositori ini:

&#x20;  ```bash

&#x20;  git clone \[TEMPEL\_LINK\_REPO\_GITHUB]

&#x20;  cd uk5-sistem-operasi

&#x20;  ```

2\. Salin template environment dan isi kredensial database:

&#x20;  ```bash

&#x20;  cp env.example .env

&#x20;  nano .env

&#x20;  ```

3\. Jalankan installer utama:

&#x20;  ```bash

&#x20;  chmod +x deploy.sh

&#x20;  ./deploy.sh

&#x20;  ```

4\. Jalankan pengujian otomatis:

&#x20;  ```bash

&#x20;  bash tests/health\_check.sh

&#x20;  ```



\## Bukti Pengujian (Test Evidence)

\- \*\*Idempotensi (2x Run `./deploy.sh`):\*\* \*(Akan diisi setelah pengujian di VM)\*

\- \*\*Health Check (`tests/health\_check.sh`):\*\* \*(Akan diisi setelah pengujian di VM)\*

\- \*\*Linting (`shellcheck`):\*\* \*(Akan diisi setelah pengujian di VM)\*

