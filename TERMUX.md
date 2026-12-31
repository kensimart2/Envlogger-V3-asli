# Menjalankan bot di Termux + alur edit dari GitHub

Pola kerjanya:

```
Arena / GitHub  ──(edit & commit / merge PR)──▶  GitHub repo
                                                     │
Termux (HP)     ◀──(bash termux.sh restart)──────────┘
  ├── .env              → token Discord, TIDAK pernah dikirim ke GitHub
  ├── deps/_pylib/      → paket Python, di-install lokal
  ├── .tools/lune-.../lune → binary Lune sesuai arsitektur HP
  └── logs/bot.log      → log bot
```

File yang saya ubah di GitHub akan Anda dapatkan dengan **satu perintah**:
`bash termux.sh restart`. Perintah itu menarik kode terbaru, menyelaraskan
dependensi/Lune, mematikan supervisor lama, lalu menyalakan ulang bot. `.env`
(berisi `DISCORD_TOKEN`) dan file lokal lainnya **tidak akan tertimpa**.

## 1. Setup pertama kali (sekali saja)

Install Termux dari **F-Droid** (bukan Play Store), lalu di Termux:

```bash
termux-setup-storage
pkg update && pkg upgrade -y
pkg install -y git curl unzip python clang make

git clone https://github.com/kensimart2/Envlogger-V3-asli.git
cd Envlogger-V3-asli

# Kalau ingin memakai branch ini sebelum PR #1 di-merge ke main:
git checkout -b arena/4af9bd73-envlogger-v3-asli --track origin/arena/4af9bd73-envlogger-v3-asli

bash termux.sh setup
bash termux.sh token      # tempel DISCORD_TOKEN, tidak tampil di layar
bash termux.sh restart
```

Perintah `setup` membuat `.env` (chmod 600), memasang `requirements.txt` ke
`deps/_pylib/`, mengunduh binary Lune yang cocok untuk HP, lalu menjalankan
`main.py` di latar belakang.

Cek hidup bot:

```bash
bash termux.sh status
bash termux.sh logs
```

Panel web tersedia di `http://127.0.0.1:3000` (atau `PORT` dari `.env`).
Token juga bisa diisi lewat panel tersebut.

## 2. Cara harian setelah saya edit file di GitHub

Cukup satu baris di Termux:

```bash
cd Envlogger-V3-asli && bash termux.sh restart
```

Yang terjadi:
1. `git fetch` + `git reset --hard origin/<branch>` → semua file kode mengikuti GitHub.
   (Itu sebabnya **jangan mengedit file kode langsung di Termux**; edit lewat saya/GitHub.)
2. Dependensi Python dicek; kalau belum ada baru di-install (folder `deps/api/` aman).
3. Binary Lune dicek kesesuaian arsitektur; kalau HP tidak bisa menjalankan Lune,
   skrip otomatis memakai fallback `FORCE_LUPA=1` di `.env`.
4. Supervisor lama dimatikan, `main.py` dinyalakan lagi, health `/health` dicek.

Perintah lain: `bash termux.sh status | logs | stop | start | token`.

## 3. Supaya bot tetap online

- Jangan tutup sesi Termux secara paksa; aktifkan wake lock:
  ```bash
  termux-wake-lock
  ```
- Matikan *Battery optimization* untuk Termux di pengaturan Android, dan
  jangan hapus data Termux.
- Setelah HP restart, jalankan lagi:
  ```bash
  cd Envlogger-V3-asli && bash termux.sh restart
  ```
- Untuk pemakaian 24/7 yang stabil, VPS tetap lebih disarankan; Termux bergantung
  pada HP menyala & koneksi internet.

## 4. Keamanan & troubleshooting

- **Jangan pernah commit `.env`** — isinya `DISCORD_TOKEN`. `.gitignore` sudah
  melindunginya; kalau token pernah terbocor, reset token di Discord Developer Portal.
- Port `3000` terbuka di `0.0.0.0`; jangan diekspos ke internet/public tunnel
  tanpa mengamankan panel terlebih dahulu.
- `LoginFailure` / bot tidak masuk → cek token: `bash termux.sh token`, lalu restart.
- Error `lupa` saat install → `pkg install -y clang make python`, lalu
  `bash termux.sh restart`.
- Ingin memaksa branch tertentu:
  `KENV1_BRANCH=main bash termux.sh restart`.
