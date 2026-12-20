#!/usr/bin/env bash
# Memverifikasi peta port servis dan pola nama database
set -eu

DIR="$(cd "$(dirname "$0")" && pwd)"
CSV="$DIR/ports.csv"
TPL="$DIR/init/template.sql"
GAGAL=0

# Mencatat kegagalan asersi tanpa menghentikan pemeriksaan lain
gagal() {
  echo "GAGAL: $1" >&2
  GAGAL=1
}

# Berkas wajib harus ada sebelum asersi dijalankan
[ -f "$CSV" ] || { echo "GAGAL: ports.csv belum ada" >&2; exit 1; }
[ -f "$TPL" ] || { echo "GAGAL: template.sql belum ada" >&2; exit 1; }

# Ambil baris data tanpa header dan tanpa baris kosong
DATA=$(tail -n +2 "$CSV" | grep . || true)

# Jumlah servis harus sesuai daftar
JUMLAH=$(printf '%s\n' "$DATA" | grep -c . || true)
[ "$JUMLAH" -eq 20 ] || gagal "jumlah servis $JUMLAH, seharusnya 20"

# Port HTTP harus unik dan berada di rentang 8101 sampai 8120
HTTP=$(printf '%s\n' "$DATA" | awk -F, '{print $2}')
[ -z "$(printf '%s\n' "$HTTP" | sort | uniq -d)" ] || gagal "port HTTP ganda"
printf '%s\n' "$HTTP" | awk '$1 < 8101 || $1 > 8120 { bad = 1 } END { exit bad }' || gagal "port HTTP di luar 8101 sampai 8120"

# Port DB harus unik dan berada di rentang 3311 sampai 3330
DBP=$(printf '%s\n' "$DATA" | awk -F, '{print $3}')
[ -z "$(printf '%s\n' "$DBP" | sort | uniq -d)" ] || gagal "port DB ganda"
printf '%s\n' "$DBP" | awk '$1 < 3311 || $1 > 3330 { bad = 1 } END { exit bad }' || gagal "port DB di luar 3311 sampai 3330"

# Nama servis huruf kecil saja agar nama database dan user valid
printf '%s\n' "$DATA" | awk -F, '$1 !~ /^[a-z]+$/ { bad = 1 } END { exit bad }' || gagal "nama servis harus huruf kecil"

# Template harus memakai pola nama database dan user
grep -q '{{SERVICE}}_db' "$TPL" || gagal "template tidak memuat {{SERVICE}}_db"
grep -q '{{SERVICE}}_svc' "$TPL" || gagal "template tidak memuat {{SERVICE}}_svc"

if [ "$GAGAL" -eq 0 ]; then
  echo "LULUS: peta port dan template valid"
else
  exit 1
fi