#!/usr/bin/env bash
# Writes this server's hardware row to the share, then joins the rows of all
# machines into one CSV. Safe to run again: files are replaced, not appended.
# Usage (from the repository root): sudo bash scripts/bash/inventory-linux.sh
set -euo pipefail
export LC_ALL=C

SHARE=/srv/assets/shared
REPORT=data/inventory.csv

os=$(. /etc/os-release && echo "$PRETTY_NAME")
cpu=$(lscpu | sed -n 's/^Model name: *//p' | head -n 1)
threads=$(nproc)
ram=$(awk '/^MemTotal:/ {printf "%.0f", $2 / 1024 / 1024}' /proc/meminfo)
disk=$(lsblk -bdn -o TYPE,SIZE | awk '$1 == "disk" {sum += $2} END {printf "%.0f", sum / 1024 ^ 3}')
free=$(df -B1 --output=avail / | awk 'NR == 2 {printf "%.0f", $1 / 1024 ^ 3}')

{
  echo '"hostname","os","cpu","cpu_threads","ram_gb","disk_gb","disk_free_gb","collected_on"'
  echo "\"$(hostname)\",\"$os\",\"$cpu\",\"$threads\",\"$ram\",\"$disk\",\"$free\",\"$(date +%F)\""
} > "$SHARE/inventory-$(hostname).csv"

# One header, then the data row of every machine. tr removes the Windows CR.
{
  head -n 1 "$SHARE/inventory-$(hostname).csv"
  for file in "$SHARE"/inventory-*.csv; do
    tail -n +2 "$file"
  done
} | tr -d '\r' > "$REPORT"

echo "Machines in $REPORT: $(($(wc -l < "$REPORT") - 1))"
cat "$REPORT"
