#!/usr/bin/env bash
# simple log analyzer - saves a short report
LOG="$1"
OUT="${2:-$HOME/lab01/report.txt}"

if [ -z "$LOG" ] || [ ! -f "$LOG" ]; then
  echo "Usage: $0 <path_to_auth.log> [output_report]"
  exit 1
fi

# counts
TOTAL_FAILED=$(grep -i "Failed password" "$LOG" | wc -l)
TOTAL_ACCEPTED=$(grep -i "Accepted password" "$LOG" | wc -l)

# unique failed IPs and top offenders (count + ip)
TOP_FAILED=$(grep -i "Failed password" "$LOG" | sed -E 's/.* from ([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+).*/\1/' | sort | uniq -c | sort -rn | head -n 20)

# users with failures
USER_FAILS=$(grep -i "Failed password" "$LOG" | awk '{for(i=1;i<=NF;i++) if($i=="for"){ if($(i+1)=="invalid") print $(i+3); else print $(i+1) }}' | sort | uniq -c | sort -rn)

# accepted logins list
ACCEPTED_LIST=$(grep -i "Accepted password" "$LOG" | sed -E 's/.* from ([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+).*/\1/' | sort | uniq -c)

# write report
{
  echo "=== Log analysis for: $LOG ==="
  echo "Date: $(date -Iseconds)"
  echo
  echo "Total failed attempts: $TOTAL_FAILED"
  echo "Total accepted logins: $TOTAL_ACCEPTED"
  echo
  echo "--- Top failed IPs (count ip) ---"
  echo "$TOP_FAILED"
  echo
  echo "--- Users with failed attempts (count user) ---"
  echo "$USER_FAILS"
  echo
  echo "--- Accepted logins (count ip) ---"
  echo "$ACCEPTED_LIST"
  echo
  echo "Report saved to: $OUT"
} > "$OUT"

echo "[✓] Analysis complete. Report: $OUT"
