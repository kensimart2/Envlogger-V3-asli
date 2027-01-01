# Cara Online-kan Bot Discord di Termux (Step by Step)

## Pahami dulu 3 file ini

| File | Isi | Siapa yang mengisi |
|---|---|---|
| `requirements.txt` | **Daftar library Python** (`discord.py`, `aiohttp`, `lupa`) — **BUKAN tempat token** | Sudah ada dari GitHub, jangan diedit |
| `token.txt` | **Tempat Anda menempelkan `DISCORD_TOKEN`** | **Anda**, diHP Termux saja (tidak naik ke GitHub) |
| `.env` | Konfigurasi bot yang dibaca program | Diisi otomatis dari `token.txt` oleh `termux.sh` |

> Token bot **jangan pernah** ditaruh di `requirements.txt` atau file yang di-commit ke GitHub. Kalau token masuk GitHub, siapa pun bisa mengambilnya dan menguasai bot Anda. Maka dari itu token hanya ada di `token.txt` + `.env` di HP, keduanya sudah masuk `.gitignore`.

Alur kerja setelah setup: **saya edit kode di GitHub → Anda jalankan 1 perintah `bash termux.sh restart` di Termux**. Anda tidak perlu mengedit file kode di HP.

---

## LANGKAH 1 — Install Termux (sekali)

1. Install **Termux dari F-Droid** (bukan Play Store, versi Play Store sudah tidak diperbarui).
2. Buka Termux, jalankan:
   ```bash
   termux-setup-storage
   pkg update && pkg upgrade -y
   pkg install -y python git curl unzip clang make nano
   ```
   Ketik `y` kalau ditanya, tunggu sampai selesai.

## LANGKAH 2 — Ambil kode dari GitHub (sekali)

```bash
git clone https://github.com/kensimart2/Envlogger-V3-asli.git
cd Envlogger-V3-asli
git checkout -b arena/4af9bd73-envlogger-v3-asli --track origin/arena/4af9bd73-envlogger-v3-asli
```

*(Kalau PR sudah di-merge ke `main`, langkah `git checkout` tidak perlu — langsung lanjut.)*

## LANGKAH 3 — Siapkan file & library (sekali)

```bash
bash termux.sh setup
```

Perintah ini otomatis:
- membuat `token.txt` (tempat token Anda) dan `.env`,
- memasang isi `requirements.txt` ke `deps/_pylib/` (tanpa menyentuh `deps/api/`),
- mengunduh binary Lune yang cocok dengan HP (atau memakai fallback Lua kalau tidak cocok),
- menyalakan bot di latar belakang.

Jangan panik kalau belum online — token belum diisi.

## LANGKAH 4 — Isi token Discord ANDA (sekali, atau kapan saja ganti token)

Buka file khusus token:

```bash
bash termux.sh token
```

Atau langsung:

```bash
nano token.txt
```

Isi baris ini dengan token bot dari **Discord Developer Portal → Bot → Reset Token → Copy**:

```
DISCORD_TOKEN="PASTE_TOKEN_DISINI"
```

Simpan: **Ctrl + O → Enter → Ctrl + X**.

Dapat token dari mana?
1. Buka https://discord.com/developers/applications
2. **New Application** → isi nama → **Create**
3. Menu **Bot** → **Add Bot** → **Reset Token** → **Copy**
4. (Opsional) Menu **OAuth2 → URL Generator**: centang `bot`, permission `Send Messages`, `Embed Links`, `Attach Files`, `Read Message History`, `Use External Emojis` → buka link yang muncul untuk mengundang bot ke server.

Lalu jalankan:

```bash
bash termux.sh restart
```

## LANGKAH 5 — Cek bot online

```bash
bash termux.sh status     # harus muncul RUNNING + OK
bash termux.sh logs       # lihat log kalau ada error
```

Kalau muncul `LoginFailure` / `token` salah → ulang LANGKAH 4, lalu `bash termux.sh restart`.
Panel web bot ada di `http://127.0.0.1:3000`.

---

## CARA HARIAN (setiap saya selesai edit di GitHub)

Cukup **satu perintah**:

```bash
cd Envlogger-V3-asli && bash termux.sh restart
```

Yang terjadi:
1. `git fetch` + `git reset --hard` → kode terbaru dari GitHub.
2. `token.txt`, `.env`, `deps/_pylib/`, `logs/`, dan binary Lune **tidak tertimpa**.
3. Isi `token.txt` disalin ke `.env` otomatis.
4. Supervisor lama dimatikan, bot dinyalakan ulang, `/health` dicek.

Perintah bantu lain:
```bash
bash termux.sh status    # cek hidup/mati
bash termux.sh logs      # 80 baris log terakhir
bash termux.sh stop      # matikan bot
bash termux.sh start     # nyalakan tanpa pull GitHub
bash termux.sh token     # buka editor untuk ganti token
```

## Supaya tetap online 24 jam

```bash
termux-wake-lock
```
- Matikan *Battery optimization* / *Doze* untuk Termux di pengaturan Android.
- Jangan tutup paksa Termux & jangan hapus data aplikasi.
- Kalau HP di-restart, jalankan lagi `cd Envlogger-V3-asli && bash termux.sh restart`.

## Masalah umum

| Gejala | Solusi |
|---|---|
| `Gagal fetch dari GitHub` | Cek internet, lalu `git remote -v`; pastikan remote `origin` benar |
| `LoginFailure` / bot tidak masuk | Token salah/cabut → `bash termux.sh token`, isi ulang, `bash termux.sh restart` |
| `mktemp: failed to create file via template '/tmp/...'` | Skrip sekarang otomatis memakai `$PREFIX/tmp` atau `.tools/tmp`; jalankan `bash termux.sh restart` (tidak perlu setup ulang) |
| Error install `lupa` / `clang` | `pkg install -y clang make python`, lalu `bash termux.sh restart` |
| Panel tidak bisa dibuka | Cek `bash termux.sh status`; port default `3000` |
| Mau paksa branch tertentu | `KENV1_BRANCH=main bash termux.sh restart` |

> **Catatan keamanan:** jangan pernah kirim, paste di chat, atau commit `token.txt` / `.env` ke GitHub. Port `3000` juga jangan diekspos ke internet publik.
