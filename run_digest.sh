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
exit $status
