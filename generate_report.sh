#!/usr/bin/env bash
set -euo pipefail
LOG="${HOME}/huntops/security/auth.log"
FAILED_SUM="${HOME}/lab01/failed_summary.txt"
OUT="${HOME}/lab01/report_analysis.txt"
SUSP="${HOME}/lab01/suspicious.txt"

# fallback: اگر failed_summary نیست، تولیدش کن
if [[ ! -f "$FAILED_SUM" ]]; then
  grep -i "Failed password" "$LOG" | sed -E 's/.* from ([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+).*/\1/' | sort | uniq -c | sort -rn > "$FAILED_SUM"
fi

awk '$1>=2{print $2}' "$FAILED_SUM" > "$SUSP" || true

{
  echo "Security Analysis Report - $(date)"
  echo "---------------------------------"
  echo
  echo "Top failed login counts:"
  awk '{printf("%3s attempts - %s\n",$1,$2)}' "$FAILED_SUM"
  echo
  echo "Suspicious IPs (>=2):"
  if [[ -s "$SUSP" ]]; then nl -ba "$SUSP"; else echo "(none)"; fi
  echo
  echo "Samples per IP (up to 10 lines):"
  while read -r line; do
    cnt=$(echo "$line" | awk '{print $1}')
    ip=$(echo "$line" | awk '{print $2}')
    echo "---- $ip (count: $cnt) ----"
    grep -n -- "$ip" "$LOG" | sed -n '1,10p' || echo "(no matches)"
    if grep -i "Accepted password" "$LOG" | grep -q -- "$ip"; then echo "NOTE: Has Accepted entries"; fi
    echo
  done < "$FAILED_SUM"
  echo "Recommendations:"
  echo "- Investigate suspicious IPs; consider temporary block in lab: sudo ufw deny from <IP>"
  echo "- In production: enable fail2ban, disable password auth, use SSH keys."
} > "$OUT"
