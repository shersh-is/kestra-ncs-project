#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname -- "$SCRIPT_DIR")"
BASELINE_DIR="$PROJECT_DIR/baseline"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_DIR="${1:-$SCRIPT_DIR/baseline-$STAMP}"
KESTRA_URL="${2:-http://127.0.0.1:8080/}"

mkdir -p "$OUT_DIR"
OUT_DIR="$(cd -- "$OUT_DIR" && pwd)"
cd "$BASELINE_DIR"

{
  printf 'Captured UTC: %s\n' "$STAMP"
  printf 'Configuration: baseline\n'
  printf 'Kestra URL: %s\n' "$KESTRA_URL"
} > "$OUT_DIR/capture-meta.txt"

cat /etc/os-release > "$OUT_DIR/os-release.txt"
uname -a > "$OUT_DIR/kernel.txt"
docker version > "$OUT_DIR/runtime-versions.txt"
docker compose version >> "$OUT_DIR/runtime-versions.txt"
ip -brief -4 addr > "$OUT_DIR/network.txt"
ip route >> "$OUT_DIR/network.txt"
docker compose config --quiet
docker compose ps > "$OUT_DIR/service-status.txt"
docker compose exec -T postgres sh -lc \
  'pg_isready -d "$POSTGRES_DB" -U "$POSTGRES_USER"' \
  > "$OUT_DIR/postgres-readiness.txt"

docker compose images --quiet | sort -u | while IFS= read -r image_id; do
  [ -n "$image_id" ] || continue
  docker image inspect "$image_id" \
    --format '{{.RepoTags}} | {{.Id}} | {{json .RepoDigests}}'
done > "$OUT_DIR/image-identities.txt"

http_code="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 10 "$KESTRA_URL" || true)"
printf 'URL: %s\nHTTP status: %s\n' "$KESTRA_URL" "$http_code" \
  > "$OUT_DIR/http-status.txt"

docker compose logs --no-color --tail=100 > "$OUT_DIR/startup.log"
sha256sum "$BASELINE_DIR/docker-compose.yml" > "$OUT_DIR/compose-sha256.txt"

printf 'Baseline evidence written to: %s\n' "$OUT_DIR"
printf 'Review startup.log and redact sensitive data before sharing.\n'
