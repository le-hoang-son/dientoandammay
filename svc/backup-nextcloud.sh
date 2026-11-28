#!/bin/bash
set -euo pipefail
cd /home/son/nextcloud
set -a; . ./.env; set +a
REPO="sftp:rbackup@10.10.20.20:/srv/backups/rbackup/repo"
SFTP="ssh -i /root/.ssh/restic_ed25519 rbackup@10.10.20.20 -s sftp"
export RESTIC_PASSWORD_FILE=/root/.restic/pass
DUMP_DIR=/var/backups/nextcloud-dump
mkdir -p "$DUMP_DIR"; chmod 700 "$DUMP_DIR"
log(){ echo "$(date -u +%FT%TZ) $*"; }
cleanup(){ docker compose exec -T -u www-data app php occ maintenance:mode --off >/dev/null 2>&1 || true; }
trap cleanup EXIT
log "bat che do bao tri"
docker compose exec -T -u www-data app php occ maintenance:mode --on >/dev/null
log "dump MariaDB"
docker run --rm -e MYSQL_PWD="$DB_PASSWORD" mariadb:11 mariadb-dump --skip-ssl -h "$DB_HOST" -u "$DB_USER" --single-transaction --no-tablespaces "$DB_NAME" | gzip > "$DUMP_DIR/nextcloud-db.sql.gz"
log "restic backup"
restic -r "$REPO" -o sftp.command="$SFTP" backup /home/son/nextcloud/data/nextcloud "$DUMP_DIR" /home/son/nextcloud/docker-compose.yml --tag nextcloud --host vps-svc-2324802010338
cleanup
trap - EXIT
log "forget 7 ngay + 4 tuan"
restic -r "$REPO" -o sftp.command="$SFTP" forget --keep-daily 7 --keep-weekly 4 --prune --tag nextcloud
log "xong"
