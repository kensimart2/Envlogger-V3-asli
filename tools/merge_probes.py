import re, pathlib, json

D = pathlib.Path("out/probes2")
files = sorted(D.glob("probe_*.lua"))
parts = []
for p in files:
    idx = int(p.stem.split("_")[1])
    code = p.read_text(encoding="utf-8", errors="replace").strip()
    parts.append((idx, code))

head = [
    "-- Semua probe digabung menjadi satu berkas .l",
    "-- Tiap probe dibungkus pcall agar satu kegagalan tidak menghentikan sisanya.",
    "local ALL = {}",
    "local function run(tag, fn)",
    '    print("=== " .. tag .. " ===")',
    "    local ok, err = pcall(fn)",
    '    print("[" .. tag .. "] " .. (ok and "selesai" or ("GAGAL: " .. tostring(err))))',
    "end",
]
body = []
meta = []
for idx, code in parts:
    tag = f"probe_{idx:02d}"
    body.append(f'ALL[#{meta}] = function()\n{code}\nend')
    # metadata sederhana
    meta.append({"n": idx, "lines": code.count("\n") + 1,
                 "first": code.splitlines()[0][:70] if code.strip() else ""})

out = []
out += head
for i, (idx, code) in enumerate(parts):
    out.append(f"run(\"probe_{idx:02d}\", function()")
    out += ["    " + l if l.strip() else l for l in code.splitlines()]
    out.append("end)")
out.append('print("ALL DONE")')
text = "\n".join(out)
pathlib.Path("out/merged_all.lua").write_text(text, encoding="utf-8")
json.dump(meta, open("out/merged_meta.json", "w"), indent=1)
print(f"probe digabung: {len(parts)}")
print(f"baris total : {text.count(chr(10))+1}")
print(f"ukuran      : {len(text)/1024:.1f} KB")
