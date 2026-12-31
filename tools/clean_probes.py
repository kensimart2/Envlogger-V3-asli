import re, pathlib, json
src = pathlib.Path('inbox/new_patch.lua').read_text(encoding='utf-8', errors='replace')
# buang pagar markdown, pertahankan isinya
text = re.sub(r'(?m)^\s*```[a-zA-Z]*\s*$', '', src)
# pisah pada '.l ' baik di awal baris maupun inline
parts = [p.strip() for p in re.split(r'\.l\s', text) if p.strip()]
out = pathlib.Path('out/probes2'); out.mkdir(parents=True, exist_ok=True)
meta = []
for i, c in enumerate(parts, 1):
    (out / f"probe_{i:02d}.lua").write_text(c + "\n", encoding='utf-8')
    meta.append({"i": i, "lines": c.count("\n") + 1, "first": c.splitlines()[0][:80]})
json.dump(meta, open(out / 'meta.json', 'w'), indent=1)
print("probes2:", len(parts))
for m in meta[:30]:
    print(f'{m["i"]:2} {m["lines"]:4}L  {m["first"]}')
