# Dich vu luu tru Nextcloud (SaaS) tren Hyper-V - MSSV 2324802010338

Nextcloud cho 10 nguoi dung (5 GB/nguoi) + 1 giang vien, cong bo qua Cloudflare Tunnel
(drive.sonhoang.id.vn), trang trang thai status.sonhoang.id.vn (Uptime Kuma), quan tri qua Tailscale.

## Kien truc
- Host Hyper-V: switch sw-service (10.10.10.0/24, NAT), sw-data (10.10.20.0/24, Private).
- vps-svc: nginx, Nextcloud (docker: app, cron, redis), cloudflared, Uptime Kuma, Tailscale.
- vps-data: MariaDB, kho sao luu restic.

## Cau truc repo
- svc/ docker-compose Nextcloud, Kuma, script sao luu
- nginx/ cau hinh reverse proxy
- fail2ban/ filter, jail, action chan IP qua nginx
- systemd/ timer sao luu 02:00 hang dem
- ufw/ luat tuong lua vps-svc; vps-data/ cau hinh MariaDB va ufw
- scripts/ create_users.sh; hyperv/ tuong lua lop 1 (neu co)

## Dung lai tu dau (tom tat)
1. Tao 2 switch va 2 VM Ubuntu 24.04, dat IP tinh theo so do tren.
2. Cai docker, nginx, fail2ban, restic, Tailscale, cloudflared tren vps-svc; MariaDB tren vps-data.
3. Tao ~/nextcloud/.env tu mau .env.example (DB_*, REDIS_PASSWORD, NC_ADMIN_*), chay `docker compose up -d`.
4. Chep nginx/*.conf vao /etc/nginx, fail2ban/* vao /etc/fail2ban, systemd/* vao /etc/systemd/system.
5. Tao tunnel Cloudflare, route drive. -> localhost:8080, status. -> localhost:8082.
6. Chay scripts/create_users.sh de tao tai khoan.
7. Bat timer: `systemctl enable --now backup-nextcloud.timer`.

## Bi mat
.env, mat khau, khoa, token KHONG nam trong repo (xem .gitignore).
