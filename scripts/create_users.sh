#!/bin/bash
# Tao 10 tai khoan nguoi dung + 1 giang vien, han muc 5 GB.
# Chay tren vps-svc, trong thu muc ~/nextcloud. Mat khau sinh ngau nhien,
# ghi vao ~/secrets/tai-khoan.csv (KHONG dua len git, phat xong thi xoa).
set -euo pipefail
cd ~/nextcloud
mkdir -p ~/secrets && chmod 700 ~/secrets
OUT=~/secrets/tai-khoan.csv
echo "user,password" > "$OUT"; chmod 600 "$OUT"
OCC="docker compose exec -T -u www-data"
for u in user01 user02 user03 user04 user05 user06 user07 user08 user09 user10 giangvien; do
  pw="$(head -c 18 /dev/urandom | base64 | tr -d '/+=' | head -c 16)Aa1!"
  $OCC -e OC_PASS="$pw" app php occ user:add --password-from-env --group users "$u" >/dev/null
  $OCC app php occ user:setting "$u" files quota 5GB
  echo "$u,$pw" >> "$OUT"
done
echo "Xong. Mat khau o $OUT"
