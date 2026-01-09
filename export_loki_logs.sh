#!/bin/bash

LOG_DIR="/root"
JSON_FILE="$LOG_DIR/websites_logs.json"
LOG_FILE="$LOG_DIR/websites_logs.log"

mkdir -p "$LOG_DIR"
touch "$JSON_FILE" "$LOG_FILE"

# UTC timestamps (last 24 hours)
END=$(date -u +%s)
START=$(date -u -d "24 hours ago" +%s)

QUERY='{job="public-websites"}'

# ⚠️ BASIC AUTH — THIS IS THE KEY FIX
curl -s -G \
  -u "1447569:$GRAFANA_TOKEN" \
  --data-urlencode "query=$QUERY" \
  --data-urlencode "start=${START}000000000" \
  --data-urlencode "end=${END}000000000" \
  "https://logs-prod-021.grafana.net/loki/api/v1/query_range" \
  -o "$JSON_FILE"

# Always recreate log file
> "$LOG_FILE"

RESULT_COUNT=$(jq '.data.result | length' "$JSON_FILE" 2>/dev/null || echo 0)

if [ "$RESULT_COUNT" -gt 0 ]; then
  jq -r '.data.result[].values[][1]' "$JSON_FILE" \
    | sort | uniq >> "$LOG_FILE"
else
  echo "No logs found in the last 24 hours (UTC)" >> "$LOG_FILE"
fi

echo "Log export completed:"
echo " - JSON: $JSON_FILE"
echo " - LOG : $LOG_FILE"

