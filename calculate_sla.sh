#!/bin/bash

LOG_FILE="/root/websites_logs.log"
OUTPUT="/root/sla_by_target_and_region.txt"

if [[ ! -f "$LOG_FILE" ]]; then
  echo "Log file not found: $LOG_FILE"
  exit 1
fi

> "$OUTPUT"

echo "SLA Report by Target and Region" >> "$OUTPUT"
echo "Generated at (UTC): $(date -u)" >> "$OUTPUT"
echo "---------------------------------------------" >> "$OUTPUT"

targets=$(grep '__raw_url__=' "$LOG_FILE" \
  | sed -n 's/.*__raw_url__=\([^ ]*\).*/\1/p' \
  | sort -u)

for target in $targets; do
  echo "" >> "$OUTPUT"
  echo "Target: $target" >> "$OUTPUT"

  regions=$(grep "__raw_url__=$target" "$LOG_FILE" \
    | sed -n 's/.*region=\([^ ]*\).*/\1/p' \
    | sort -u)

  for region in $regions; do
    total=$(grep "__raw_url__=$target" "$LOG_FILE" | grep "region=$region" | wc -l)
    failed=$(grep "__raw_url__=$target" "$LOG_FILE" | grep "region=$region" \
      | grep -Ei 'timeout|error|status=4|status=5|connection refused' | wc -l)

    success=$((total - failed))

    if [[ "$total" -gt 0 ]]; then
      sla=$(echo "scale=2; ($success/$total)*100" | bc)
    else
      sla="N/A"
    fi

    echo "  Region: $region" >> "$OUTPUT"
    echo "    Total checks : $total" >> "$OUTPUT"
    echo "    Successful   : $success" >> "$OUTPUT"
    echo "    SLA (%)      : $sla" >> "$OUTPUT"
  done
done

echo "" >> "$OUTPUT"
echo "SLA report generated: $OUTPUT"

