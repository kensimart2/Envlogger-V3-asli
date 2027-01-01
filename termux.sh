#!/usr/bin/env bash
# kenV3 | envlogger - kontrol bot di Termux
# GitHub = sumber kebenaran; .env (token) & dependensi lokal TIDAK pernah ditimpa.
#
#   bash termux.sh setup     # instalasi pertama kali
#   bash termux.sh restart   # ambil update GitHub + restart bot (perintah harian)
#   bash termux.sh status    # cek proses & health
#   bash termux.sh logs      # tampilkan log terakhir
#   bash termux.sh stop      # matikan bot
#   bash termux.sh token     # buka token.txt untuk isi/ganti DISCORD_TOKEN
#
# Token Discord diisi sendiri di file token.txt (hanya ada di HP, tidak ke GitHub).
# requirements.txt HANYA berisi nama library Python, BUKAN tempat token.

set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
DIR="$PWD"
PID_FILE="$DIR/bot.pid"
LOG_DIR="$DIR/logs"
LOG_FILE="$LOG_DIR/bot.log"
TOKEN_FILE="$DIR/token.txt"
LUNE_BIN="$DIR/.tools/lune-0.10.5/lune"
PYLIB="$DIR/deps/_pylib"
PORT="${PORT:-3000}"
ORIG_CMD="${1:-restart}"

say() { printf '[termux] %s\n' "$*"; }
die() { printf '[termux] ERROR: %s\n' "$*" >&2; exit 1; }

file_hash() {
  sha256sum "$1" 2>/dev/null | awk '{print $1}' || cksum "$1" | awk '{print $1}'
}

# Di Termux "/tmp" kadang tidak ada / rusak; pilih folder tmp yang benar-benar bisa ditulis.
pick_tmp_dir() {
  local d
  for d in "${TMPDIR:-}" "${PREFIX:-}/tmp" "$DIR/.tools/tmp" "/tmp"; do
    [ -n "$d" ] || continue
    if mkdir -p "$d" 2>/dev/null && [ -w "$d" ]; then
      printf '%s\n' "$d"
      return 0
    fi
  done
  die "Tidak ada direktori sementara yang bisa ditulis (TMPDIR, \$PREFIX/tmp, .tools/tmp)"
}

ensure_token_file() {
  if [ ! -f "$TOKEN_FILE" ]; then
    cat > "$TOKEN_FILE" <<'EOF'
# ============================================================
# TEMPAT ISI TOKEN BOT DISCORD (khusus HP kamu, JANGAN upload ke GitHub)
# ============================================================
# Cara: hapus tanda ... di baris bawah, tempel token kamu di antara tanda kutip,
# lalu simpan (Ctrl+O -> Enter -> Ctrl+X). Setelah itu jalankan:
#   bash termux.sh restart
#
DISCORD_TOKEN="..."
EOF
    chmod 600 "$TOKEN_FILE"
    say "File token.txt dibuat. Isi token kamu di file itu, lalu: bash termux.sh restart"
  fi
}

read_token_file() {
  python3 - "$TOKEN_FILE" <<'PY'
import sys
from pathlib import Path
p = Path(sys.argv[1])
try:
    lines = p.read_text(encoding="utf-8").splitlines()
except OSError:
    sys.exit(0)
for raw in lines:
    line = raw.strip()
    if not line or line.startswith("#") or "=" not in line:
        continue
    key, value = line.split("=", 1)
    if key.strip() != "DISCORD_TOKEN":
        continue
    value = value.strip().strip('"').strip("'").strip()
    if value and value != "...":
        print(value)
    break
PY
}

write_env_token() {
  python3 - "$1" <<'PY'
import sys
from pathlib import Path
p = Path(".env")
token = sys.argv[1].strip().replace("\\", "\\\\").replace('"', '\\"')
lines = [l for l in p.read_text(encoding="utf-8").splitlines()
         if not l.strip().startswith("DISCORD_TOKEN=")]
lines.append(f'DISCORD_TOKEN="{token}"')
p.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
  chmod 600 "$DIR/.env"
}

current_branch() {
  if [ -n "${KENV1_BRANCH:-}" ]; then echo "$KENV1_BRANCH"; return; fi
  git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null | sed 's|^origin/||' || true
}

ensure_env_file() {
  if [ ! -f "$DIR/.env" ]; then
    printf 'DISCORD_TOKEN=""\n' > "$DIR/.env"
    chmod 600 "$DIR/.env"
  fi
  chmod 600 "$DIR/.env" 2>/dev/null || true
  ensure_token_file
  local token
  token="$(read_token_file || true)"
  if [ -n "$token" ]; then
    write_env_token "$token"
    say "Token dari token.txt sudah diterapkan ke .env."
  fi
}

sync_github() {
  command -v git >/dev/null || die "git belum terpasang: pkg install -y git"
  local branch
  branch="$(current_branch)"
  [ -n "$branch" ] || branch="main"
  say "Mengambil update dari GitHub (origin/$branch)..."
  local before_hash after_hash
  before_hash="$(file_hash "$0")"
  git fetch origin "$branch" || die "Gagal fetch dari GitHub (cek koneksi/remote)."
  git reset --hard "origin/$branch" >/dev/null
  after_hash="$(file_hash "$0")"
  if [ "$before_hash" != "$after_hash" ]; then
    say "termux.sh diperbarui dari GitHub — memuat ulang skrip baru..."
    exec bash "$0" "$ORIG_CMD"
  fi
  ensure_env_file
  say "Sinkron selesai (token.txt, .env, deps/_pylib, log, dan Lune lokal tetap aman)."
}

setup_python_deps() {
  command -v python3 >/dev/null || die "python3 belum terpasang: pkg install -y python"
  if [ ! -f "$PYLIB/discord/__init__.py" ] || [ ! -f "$PYLIB/lupa/__init__.py" ] || [ "${1:-}" = "--force" ]; then
    say "Memasang dependensi Python ke deps/_pylib (deps/api tidak disentuh)..."
    python3 -m pip install --no-cache-dir --upgrade --target "$PYLIB" -r "$DIR/requirements.txt" \
      || die "Gagal pasang requirements.txt (coba: pkg install -y clang make python)"
  fi
}

lune_arch_matches() {
  [ -f "$LUNE_BIN" ] && [ -x "$LUNE_BIN" ] || return 1
  python3 - "$LUNE_BIN" <<'PY'
import platform, sys
with open(sys.argv[1], "rb") as f:
    h = f.read(20)
if h.startswith(b"#!"):
    sys.exit(0)
want = {"x86_64": 62, "amd64": 62, "aarch64": 183, "arm64": 183}.get(platform.machine().lower())
sys.exit(0 if len(h) >= 20 and h[:4] == b"\x7fELF" and h[4] == 2
         and want is not None and int.from_bytes(h[18:20], "little") == want else 1)
PY
}

setup_lune() {
  local arch lune_arch url tmp
  if lune_arch_matches && "$LUNE_BIN" --version >/dev/null 2>&1; then
    say "Lune sudah sesuai perangkat."
    return 0
  fi

  case "$(uname -m)" in
    aarch64|arm64) lune_arch="aarch64" ;;
    x86_64|amd64)  lune_arch="x86_64" ;;
    *) die "Arsitektur $(uname -m) tidak didukung" ;;
  esac
  arch="$lune_arch"
  url="https://github.com/lune-org/lune/releases/download/v0.10.5/lune-0.10.5-linux-$arch.zip"
  tmp_dir="$(pick_tmp_dir)"
  mkdir -p "$tmp_dir"
  tmp="$tmp_dir/kenv1-lune-$$.zip"
  say "Mengunduh Lune 0.10.5 ($arch)..."
  curl -fLsS -o "$tmp" "$url" || { rm -f "$tmp"; die "Gagal unduh Lune"; }
  mkdir -p "$DIR/.tools/lune-0.10.5"
  unzip -oq "$tmp" -d "$DIR/.tools/lune-0.10.5" || { rm -f "$tmp"; die "Gagal ekstrak Lune"; }
  rm -f "$tmp"
  chmod +x "$LUNE_BIN"

  if "$LUNE_BIN" --version >/dev/null 2>&1; then
    say "Lune siap."
    return 0
  fi

  # Termux memakai bionic; binary Linux membutuhkan glibc-termux.
  local loader="${PREFIX:-}/glibc/lib/ld-linux-aarch64.so.1"
  if [ "$arch" = "aarch64" ] && [ -f "$loader" ]; then
    say "Membuat wrapper glibc-termux untuk Lune..."
    mv -f "$LUNE_BIN" "$DIR/.tools/lune-0.10.5/lune.bin"
    cat > "$LUNE_BIN" <<EOF
#!${PREFIX:-/data/data/com.termux/files/usr}/bin/sh
exec "$loader" --library-path "${PREFIX:-}/glibc/lib" "$DIR/.tools/lune-0.10.5/lune.bin" "\$@"
EOF
    chmod +x "$LUNE_BIN"
    if "$LUNE_BIN" --version >/dev/null 2>&1; then
      say "Lune siap via glibc-termux."
      return 0
    fi
  fi

  say "WARNING: Lune tidak bisa dijalankan di perangkat ini; memakai fallback Lua (Lupa)."
  if ! grep -q '^FORCE_LUPA=' "$DIR/.env"; then
    printf 'FORCE_LUPA="1"\n' >> "$DIR/.env"
  fi
}

is_running() {
  [ -f "$PID_FILE" ] || return 1
  local pid
  pid="$(cat "$PID_FILE" 2>/dev/null || true)"
  [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null
}

stop_bot() {
  if is_running; then
    local pid
    pid="$(cat "$PID_FILE")"
    say "Menghentikan supervisor (PID $pid)..."
    kill -TERM "$pid" 2>/dev/null || true
    for _ in $(seq 1 20); do
      kill -0 "$pid" 2>/dev/null || break
      sleep 0.5
    done
    kill -KILL "$pid" 2>/dev/null || true
  fi
  # Pastikan tidak ada supervisor lama yang menyisakan port 3000 / mutex 48290
  for pid in $(pgrep -f "^[^ ]*python3? .*${DIR}/main.py" 2>/dev/null || true); do
    [ "$pid" = "$$" ] && continue
    kill -TERM "$pid" 2>/dev/null || true
  done
  rm -f "$PID_FILE"
}

start_bot() {
  mkdir -p "$LOG_DIR"
  ensure_env_file
  export TMPDIR="$(pick_tmp_dir)"
  say "Menjalankan main.py di latar belakang (TMPDIR=$TMPDIR, panel http://127.0.0.1:$PORT)..."
  nohup python3 -u "$DIR/main.py" >> "$LOG_FILE" 2>&1 &
  echo "$!" > "$PID_FILE"
  local i ok=0
  for i in $(seq 1 30); do
    if ! kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
      say "Proses berhenti. Cek: bash termux.sh logs"
      return 1
    fi
    if python3 - "$PORT" <<'PY' 2>/dev/null
import sys, urllib.request
body = urllib.request.urlopen("http://127.0.0.1:" + sys.argv[1] + "/health", timeout=1).read().strip()
sys.exit(0 if body == b"OK" else 1)
PY
    then ok=1; break; fi
    sleep 1
  done
  if [ "$ok" = "1" ]; then
    say "BOT ONLINE (PID $(cat "$PID_FILE"), Discord terhubung). Log: logs/bot.log"
  else
    say "WARNING: Discord belum ONLINE setelah 30s. Detail: bash termux.sh status / bash termux.sh logs"
  fi
}

cmd_setup() {
  if [ -n "${PREFIX:-}" ]; then
    say "Memasang paket Termux..."
    pkg install -y python git curl unzip clang make >/dev/null
    termux-setup-storage 2>/dev/null || true
  fi
  ensure_env_file
  sync_github
  setup_python_deps --force
  setup_lune
  start_bot
}

cmd_restart() {
  sync_github
  setup_python_deps
  setup_lune
  stop_bot
  start_bot
}

cmd_token() {
  ensure_env_file
  local editor="${EDITOR:-nano}"
  command -v "$editor" >/dev/null || editor="vi"
  say "Membuka token.txt — tempel token di dalam tanda kutip, simpan (Ctrl+O, Enter, Ctrl+X)"
  "$editor" "$TOKEN_FILE" || true
  local token
  token="$(read_token_file || true)"
  if [ -z "$token" ]; then
    say "Token belum diisi (masih '...' atau kosong)."
    return 0
  fi
  write_env_token "$token"
  say "DISCORD_TOKEN tersimpan. Jalankan: bash termux.sh restart"
}

case "${1:-restart}" in
  setup)   cmd_setup ;;
  restart) cmd_restart ;;
  start)   is_running && say "Sudah jalan (PID $(cat "$PID_FILE"))" || start_bot ;;
  stop)    stop_bot; say "Bot dimatikan." ;;
  status)  if is_running; then
             say "SUPERVISOR RUNNING (PID $(cat "$PID_FILE"))"
             local health
             health="$(curl -fsS "http://127.0.0.1:$PORT/health" 2>/dev/null || true)"
             if [ "$health" = "OK" ]; then
               say "DISCORD: ONLINE (health OK)"
             else
               say "DISCORD: ${health:-tidak respon} (belum terhubung)"
               curl -fsS "http://127.0.0.1:$PORT/api/status" 2>/dev/null | python3 -c '
import json,sys
try:
    d=json.load(sys.stdin)
    for k in ("bot_state","bot_user","token_configured","lune_ready","last_error"):
        if d.get(k): print(f"  {k}: {d[k]}")
except Exception: pass' || true
             fi
           else say "STOPPED"; fi ;;
  logs)    tail -n 80 "$LOG_FILE" 2>/dev/null || say "Belum ada log. Jalankan: bash termux.sh restart" ;;
  token)   cmd_token ;;
  *)       die "Perintah tidak dikenal: $1 (setup|restart|start|stop|status|logs|token)" ;;
esac
