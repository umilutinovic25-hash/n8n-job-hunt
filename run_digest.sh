#!/bin/bash
# Dnevni job digest — pokreće n8n workflow jednokratno (launchd ga zove u 9h).
# n8n 2.x odbija da pokrene Execute Command node bez NODES_EXCLUDE="[]".
set -uo pipefail

export PATH="/Users/urosmilutinovic/.nvm/versions/node/v22.23.1/bin:/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin"
export NODES_EXCLUDE="[]"
export N8N_RUNNERS_ENABLED=true

cd /Users/urosmilutinovic/n8n-job-hunt || exit 1
mkdir -p logs digests

echo "=== $(date '+%Y-%m-%d %H:%M:%S') pokretanje ==="
n8n execute --id JobHuntPipeline0
status=$?
echo "=== izlazni kod: $status ==="

if [ -f .env ]; then
  set -a
  source .env
  set +a
fi
if [ -n "${SUPABASE_URL:-}" ] && [ -n "${SUPABASE_SERVICE_ROLE_KEY:-}" ]; then
  report_status=$([ "$status" -eq 0 ] && echo "ok" || echo "error")
  now_iso=$(date -u '+%Y-%m-%dT%H:%M:%SZ')
  curl -sS -m 10 -X POST "$SUPABASE_URL/rest/v1/agent_status" \
    -H "apikey: $SUPABASE_SERVICE_ROLE_KEY" \
    -H "Authorization: Bearer $SUPABASE_SERVICE_ROLE_KEY" \
    -H "Content-Type: application/json" \
    -H "Prefer: resolution=merge-duplicates" \
    -d "[{\"agent_name\":\"n8n-job-hunt\",\"last_run_at\":\"$now_iso\",\"status\":\"$report_status\",\"message\":\"izlazni kod $status\"}]" \
    >/dev/null 2>&1 || true
fi

exit $status
