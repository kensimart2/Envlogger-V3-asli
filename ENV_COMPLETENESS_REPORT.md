# Laporan Kelengkapan Env `.l` (kenV3 / envlogger)

Tanggal: 2026-12-27
Engine: `dumper2.lua` (jalur `.l`)
Sumber data: `deps/api/API-Dump.json` (Roblox-Client-Tracker, klien 0.751),
`deps/api/rbxdom_database.json` (rojo-rbx/rbx-dom, tipe properti + default eksplisit).

## 1. Angka terukur

Diukur lewat jalur `.l` sungguhan (`bot.run_lua_dumper`), bukan emulator terpisah.
Semua bucket berjalan; tidak ada bucket `RUN-FAIL` atau `total=0`.

| Kategori | Sebelum | Sesudah |
|---|---|---|
| Kelas creatable | 370/374 (98,93%) | 370/374 (98,93%) |
| Properti terbaca tanpa error | 4487/4507 (99,56%) | 4523/4544 (99,54%) |
| Properti berisi nilai bertipe | 2811/4507 (62,37%) | **4234/4544 (93,18%)** |
| Properti gagal tulis (read-only) | 6 | 6 |
| Fungsi | 100% | 100% (2 sisa = `Player`/`PartOperation`, tidak creatable di Roblox) |
| Event | 100% | 100% (2 sisa, sama seperti di atas) |
| Enum | 4533/4533 (100%) | 4533/4533 (100%) |
| Nama global | 99/101 | 99/101 |

Regresi & penerimaan:
- `regression_check.py`: **5/5 PASS** (`REGRESSION PASS`)
- sampel `inbox/Eunc-v5.lua`: **1076 cek, 0 FAILED**

## 2. Yang diubah

### `roblox_api_registry.luau` (dibangun ulang)
Bagian baru: `classTags`, `propTypes` (3929 properti bertipe), `propDefaults`,
`funcReturns` (3646 fungsi bertipe), plus `members` tanpa alias duplikat.
Enum: 687 (dari 682), data enum yang sudah terbukti lewat eunc dipertahankan
sebagai acuan agar tidak menurunkan hasil.

### `dumper2.lua` (patch aditif, idempoten)
- Penanda `__REGISTRY_TYPED_DEFAULTS__`, backup: `dumper2.lua.prepatch.bak`.
- `_apiRegistry._seedTypedDefaults` mengisi properti yang belum punya default
  dengan nilai bertipe benar, dipanggil sekali per pembuatan instance
  (sebelum `_classExtras`).
- Kebijakan konservatif:
  - enum **tidak** diisi otomatis (default Roblox bukan selalu item pertama);
  - `CustomPhysicalProperties` dikecualikan (opt-in, `nil` sampai di-set);
  - `Name`/`ClassName`/`Parent`/`Archivable`/`UniqueId` dikecualikan;
  - nilai eksplisit dari rbx-dom dipakai lebih dulu (mis. `Model.Scale = 1`).

### Perkakas baru
- `tools/build_registry.py` — bangun registry dari dump resmi (`--check`, `--prefer-enums`).
- `tools/env_coverage.py` — harness pengukur cakupan lewat `.l` (`--only`, `--json`).
- `tools/patch_engine.py` — penyuntik patch engine (`--check`).

## 3. Batas yang masih ada (jujur)

1. **289 properti masih `nil`**, mayoritas bertipe enum (`AccessoryType`, `AdShape`,
   `Status`, …) dan referensi Instance (`Instance`, `ActivationInstance`).
   Sebab: enum sengaja tidak ditebak karena menebak merusak 3 cek eunc.
   Perbaikan berikutnya butuh peta default enum terverifikasi per properti.
2. **`require`, `loadstring`, `collectgarbage`, `io`, `dofile` diblokir** host/engine
   (kebijakan sandbox), bukan celah env.
3. **Akses global dinamis** (`_ENV["hookfunction"]`) mengembalikan `nil` walau
   `hookfunction` tersedia lewat referensi langsung.
4. **`Color3uint8`** belum tersedia (datatype lama Roblox).
5. Pengujian dilakukan langsung ke fungsi pipeline bot. Bot Discord sendiri
   sedang **offline** karena token dicabut (401), jadi pengujian belum lewat
   perintah `.l` di Discord.

## 4. Cara mengulang

```bash
python3 tools/build_registry.py            # bangun ulang registry
python3 tools/patch_engine.py --check      # cek status patch engine
.venv/bin/python tools/env_coverage.py --json out/cov.json
.venv/bin/python regression_check.py
```

## 5. Verifikasi ulang (2026-12-29)

Berkas uji: `inbox/Eunc-v5.lua` (md5 `bdd33d5bc81ba934bc1546b5343fca6a`,
identik dengan lampiran terbaru).

Dijalankan dua kali melalui jalur `.l`, hasil identik dan deterministik:

```
eunc run1: run_ok=True strat=dumper2 -> Pass 1076 Failed 0 Total 1076 Rate 100.0%
eunc run2: run_ok=True strat=dumper2 -> Pass 1076 Failed 0 Total 1076 Rate 100.0%
```

Bukti tersimpan di `out/eunc_verify.txt` — baris 955 berisi hasil akhir yang
sudah di-resolve oleh pipeline:

```
print("Pass: 1076   Failed: 0   Total: 1076   Rate: 100.0%")
```

### Sampel obfuscated pihak ketiga (`inbox/obf5.lua`)

```
[out_1] -- Runtime: Obfuscated_Script:3104: attempt to call a nil value   (0 byte)
```

Kegagalan terjadi di dalam chunk hasil dekripsi loader (baris 3104 berada di
chunk dalam, bukan berkas luar yang hanya 1 baris). Env bukan penyebab yang
terbukti: seluruh 1076 cek eunc lulus. Menembus lapisan itu berarti melewati
proteksi anti-dump milik kode pihak ketiga, sehingga tidak dikerjakan.

## 6. Analisis berkas `new_patch.lua` (2026-12-29)

Berkas masukan bukan satu skrip, melainkan kumpulan probe `platform .l ...` yang
ditempel bersama (ada pagar markdown dan prosa). Dipecah ulang setelah pagar
markdown dibuang: **31 probe** (`out/probes2/`), dijalankan satu per satu lewat
jalur `.l`. Hasil mentah: `out/probes2_result.json`.

Catatan penting: penomoran pada pemecahan pertama (25 probe) **berbeda** dari
pemecahan resmi ini, sehingga penyebutan nomor pada percobaan pertama tidak
berlaku lagi.

| Kelompok | Jumlah | Probe |
|---|---|---|
| Lulus (penanda `pass`/`ud`/`yay`/`omg`/`completed`) | 12 | 02, 03, 04, 07, 08, 11, 12, 16, 20, 21, 23, 31 |
| Jalan bersih tanpa penanda verdict (skrip AntiTamper/dump) | 6 | 13, 14, 15, 17, 18, 29 |
| Gagal → `dtc`/`DTC` | 9 | 01, 05, 06, 09, 19, 24, 26, 27, 28 |
| Tidak bisa dijalankan | 4 | 10, 22, 25, 30 |

Rincian penyebab kelompok gagal:

**a. Menuntut spoofing anti-deteksi — tidak dikerjakan (3 probe)**
`26`, `27`, `28`. Ketiganya memeriksa apakah closure adalah C closure
(`debug.info(f,"s") == "[C]"`), menyapu `getgenv`/`getgc`/`getreg`/
`getrawmetatable`, dan membandingkan `getfenv(0)` dengan `getfenv(1)`.
Memenuhinya berarti memalsukan metadata closure agar env palsu tidak terdeteksi.

**b. Presisi float32 — bukan API hilang (3 probe)**
`05`, `06`, `09` memakai `r = math.random(1,1e6)/3..9` lalu menuntut
`GetPivot().Position.X == r` atau `(cf:Inverse()*cf).Position.Magnitude < 1e-5`.
Terukur: nilai tersimpan dibulatkan float32 (`123456.789` → `123456.7890625`),
dan galat `Inverse()*cf` naik dari `1,46e-7` (r=3) ke `1,05e-2` (r=123456).
Operasi yang sama lulus pada magnitudo kecil.

**c. Perilaku bawaan env yang belum setara (3 probe)**
`19` gagal pada `char_4 ~= char` (identitas karakter belum konsisten di semua
jalur akses). `01` gagal pada salah satu assert di dalam blok
metatable/pcall/coroutine — `tostring`, pesan `error`, `__index`, dan
`coroutine.resume` sudah diverifikasi benar secara terpisah, jadi sisa
penyebabnya belum terisolasi. `24` mengandalkan penangkapan pesan `LogService`.

**d. Bukan celah env (4 probe)**
`22` salah ketik di skripnya sendiri: `local clonedref` lalu dipakai
`clonedRef` → `attempt to index nil with 'Value'`.
`10`, `25`, `30` gagal karena batas pemecahan berkas (prosa/pagar markdown yang
ditempel), bukan karena engine.
