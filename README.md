# recon-automation-shulapenjelasan baris per baris dari script  recon-automation-shula  yang terlihat di gambar, beserta fungsi masing-masing bagiannya:
 
 
 
PENJELASAN SCRIPT RECON AUTOMATION
 
Script ini adalah program berbasis bash untuk melakukan recon otomatis terhadap domain yang diberikan — mulai dari menemukan subdomain hingga memfilter host yang aktif. Berikut penjelasan setiap bagiannya:
 
BARIS 1-2: PENGATURAN AWAL SCRIPT
 
bash
  
#!/bin/bash
 
 
- Fungsi: Menandakan bahwa file ini adalah script bash yang akan dijalankan oleh program  /bin/bash . Tanpa baris ini, sistem tidak akan tahu cara menjalankan script.
 
BARIS 3-9: PENDEFINISIAN PATH FILE
 
bash
  
# Folder & File Setup
INPUT_FILE="input/domains.txt"
ALL_SUBS="output/all-subdomains.txt"
OUTPUT_LIVE="output/live.txt"
LOG_PROGRESS="logs/progress.log"
LOG_ERROR="logs/errors.log"
 
 
- Fungsi: Mendefinisikan lokasi file input, output, dan log agar mudah diubah nantinya tanpa harus mengedit seluruh script.
-  INPUT_FILE : File yang berisi daftar domain yang akan discan (misal  example.com ,  github.com ).
-  ALL_SUBS : File output untuk menyimpan semua subdomain yang ditemukan.
-  OUTPUT_LIVE : File output untuk menyimpan host yang aktif (live).
-  LOG_PROGRESS  &  LOG_ERROR : File untuk mencatat perkembangan scan dan kesalahan yang terjadi.
 
BARIS 10-14: FUNGSI UNTUK LOG
 
bash
  
log_info() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] INFO: $1" | tee -a "$LOG_PROGRESS"
}
log_err() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: $1" | tee -a "$LOG_ERROR"
}
 
 
- Fungsi: Membuat pesan log dengan format standar (tanggal + waktu + jenis pesan).
-  log_info : Untuk pesan informasi perkembangan scan (misal "Memulai scan...").
-  log_err : Untuk pesan kesalahan yang terjadi selama scan.
-  tee -a : Menyimpan pesan ke file log sekaligus menampilkannya di terminal.
 
BARIS 15-17: MEMULAI RECON
 
bash
  
log_info "Memulai Recon Automation..."
mkdir -p output logs  # Membuat folder output dan logs jika belum ada
 
 
-  log_info : Memberitahu bahwa recon mulai berjalan.
-  mkdir -p : Membuat folder  output  dan  logs  secara aman — jika folder sudah ada, tidak akan muncul error.
 
BARIS 18-22: LOOP UNTUK SCAN SETIAP DOMAIN
 
bash
  
while read -r domain; do
  [ -z "$domain" ] && continue  # Lewati baris kosong di INPUT_FILE
  log_info "Scanning: $domain"
  log_info "Menggunakan subfinder & anew sesuai requirement"
 
 
-  while read -r domain : Membaca setiap baris di  INPUT_FILE  sebagai domain yang akan discan.
-  [ -z "$domain" ] && continue : Lewati baris yang kosong agar tidak terjadi kesalahan.
-  log_info : Memberitahu domain yang sedang discan dan alat yang digunakan.
 
BARIS 23-24: MENEMUKAN SUBDOMAIN DENGAN SUBFINDER
 
bash
  
subfinder -d "$domain" -silent 2>>"$LOG_ERROR" | anew "$ALL_SUBS" >> /dev/null
 
 
-  subfinder -d "$domain" -silent : Alat untuk menemukan subdomain dari domain target, mode  silent  agar output tidak berantakan.
-  anew "$ALL_SUBS" : Menambahkan subdomain baru ke file  ALL_SUBS  tanpa menimpa yang sudah ada.
-  >> /dev/null : Menyembunyikan output yang tidak perlu agar terminal tetap bersih.
 
BARIS 25-29: MEMFILTER HOST AKTIF DENGAN HTTPS
 
bash
  
log_info "Memfilter live hosts..."
log_info "Format output wajib ada status code & title"
if [ -f "$ALL_SUBS" ]; then
  cat "$ALL_SUBS" | httpx -silent -status-code -title -no-color -o "$OUTPUT_LIVE" 2>>"$LOG_ERROR"
fi
 
 
-  log_info : Memberitahu tahap filtering host aktif.
-  if [ -f "$ALL_SUBS" ] : Memastikan file  ALL_SUBS  ada sebelum menjalankan  httpx .
-  httpx -silent -status-code -title : Mengecek subdomain apakah aktif, lalu menyimpan status code (misal  200 OK ) dan judul halaman web ke file  OUTPUT_LIVE .
 
BARIS 30-33: PENGHITUNGAN HASIL
 
bash
  
UNIQUE_COUNT=$(wc -l < "$ALL_SUBS")
LIVE_COUNT=$(wc -l < "$OUTPUT_LIVE")
log_info "Recon Selesai!"
echo "Total Subdomain Unik: $UNIQUE_COUNT"
echo "Total Live Hosts: $LIVE_COUNT"
 
 
-  wc -l < "$FILE" : Menghitung jumlah baris di file (jumlah subdomain/host aktif).
- Menampilkan total hasil scan di terminal.
 
 
 
KESIMPULAN
 
Script ini bekerja dengan alur:
 
1. Membaca daftar domain dari file input.
2. Menemukan subdomain dengan  subfinder .
3. Menyimpan subdomain baru dengan  anew .
4. Memfilter host aktif dengan  httpx  dan menyimpan hasilnya.
5. Menampilkan total subdomain dan host aktif yang ditemukan.
 
Jika ada bagian tertentu yang masih kurang jelas, bisa bilang aja ya! 😊 Mau saya jelaskan bagian tertentu secara lebih rinci?
