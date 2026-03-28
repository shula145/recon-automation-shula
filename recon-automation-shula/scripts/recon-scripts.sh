#!/bin/bash

# — Folder & File Setup —
INPUT_FILE="/home/kali/recon-automation-shula/input/domains.txt"
ALL_SUBS="/home/kali/recon-automation-shula/output/all-subdomains.txt"
OUTPUT_LIVE="output/live.txt"
LOG_PROGRESS="logs/progress.log"
LOG_ERROR="logs/errors.log"

log_info() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] INFO: $1" | tee -a "$LOG_PROGRESS"; }
log_err() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: $1" | tee -a "$LOG_ERROR"; }

mkdir -p output logs
log_info "Memulai Recon Automation..."

# 1. Subdomain Enumeration
while read -r domain || [ -n "$domain" ]; do
    [[ -z "$domain" ]] && continue
    log_info "Scanning: $domain"
    log_info "Menggunakan subfinder & anew sesuai requirement"
   subfinder -d "$domain" -silent 2>>"$LOG_ERROR" | anew "$ALL_SUBS" >> /dev/null 2>>"$LOG_ERROR"
done < "$INPUT_FILE"

# 2. Filter Live Hosts (Pake httpx biar gak bentrok di Kali)
log_info "Memfilter live hosts..."
if [[ -s "$ALL_SUBS" ]]; then
    log_info "Format output wajib ada status code & title"
  cat "$ALL_SUBS" | httpx -silent -status-code -title -no-color -timeout 10 -retries 2 -o "$OUTPUT_LIVE" 2>>"$LOG_ERROR"
fi

# 3. Ringkasan Akhir
UNIQUE_COUNT=$(cat "$ALL_SUBS" 2>/dev/null | wc -l)
LIVE_COUNT=$(cat "$OUTPUT_LIVE" 2>/dev/null | wc -l)

log_info "Recon Selesai!"
echo "----------------------------------------"
echo "Total Subdomain Unik : $UNIQUE_COUNT"
echo "Total Live Hosts     : $LIVE_COUNT"
echo "----------------------------------------"
