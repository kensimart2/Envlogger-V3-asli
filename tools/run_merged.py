import asyncio, sys, os, pathlib, re
sys.path.insert(0, os.getcwd())
import bot

D = pathlib.Path("out/probes2")

def clean(code: str) -> str:
    out = []
    for l in code.splitlines():
        s = l.strip()
        if s.startswith("```"):
            continue
        out.append(l)
    txt = "\n".join(out).strip()
    # buang kutip/karakter nyasar di akhir
    txt = re.sub(r'["`]+\s*$', '', txt).strip()
    return txt

items = []
for p in sorted(D.glob("probe_*.lua")):
    i = int(p.stem.split("_")[1])
    items.append((i, clean(p.read_text(encoding="utf-8", errors="replace"))))

def build(sub):
    out = ["-- gabungan semua probe .l (dibungkus pcall per probe)", ""]
    for i, c in sub:
        out.append(f'do local ok, err = pcall(function()')
        out += ["    " + l if l.strip() else l for l in c.splitlines()]
        out.append(f'end) print("=== probe_{i:02d} === " .. (ok and "selesai" or ("GAGAL: " .. tostring(err)))) end')
    out.append('print("ALL DONE")')
    return "\n".join(out)

async def try_compile(sub):
    ok, content, log, strat = await bot.run_lua_dumper(build(sub))
    return ok, content, log, strat

async def main():
    kept = list(items)
    dropped = []
    for _ in range(8):
        ok, content, log, strat = await try_compile(kept)
        if ok:
            break
        # bisect untuk menemukan pelanggar
        good, left, right = 0, 1, len(kept)
        while left <= right:
            mid = (left + right) // 2
            okm, _, _, _ = await try_compile(kept[:mid])
            if okm:
                good = mid; left = mid + 1
            else:
                right = mid - 1
        if good >= len(kept):
            print("gagal bisect"); break
        dropped.append(kept[good][0])
        print(f"probe {kept[good][0]} tidak bisa digabung (sintaks), dikeluarkan")
        kept = kept[:good] + kept[good + 1:]

    code = build(kept)
    pathlib.Path("out/merged_all.lua").write_text(code, encoding="utf-8")
    ok, content, log, strat = await try_compile(kept)
    pathlib.Path("output.txt").write_text(content, encoding="utf-8")

    print(f"probe digabung : {len(kept)} ({', '.join(f'{i:02d}' for i, _ in kept)})")
    print(f"dikeluarkan    : {dropped if dropped else 'tidak ada'}")
    print(f"baris / ukuran : {code.count(chr(10))+1} baris / {len(code)/1024:.1f} KB")
    print(f"run_ok         : {ok} (strategy {strat})")
    print(f"output chars   : {len(content)}")
    done = re.findall(r'print\("=== probe_(\d+) === ",\s*"([^"]{0,60})', content)
    print("probe tercatat :", len(done))
    print("ALL DONE       :", "ALL DONE" in content)
    for tag, st in done:
        if not st.startswith("selesai"):
            print("   ", tag, st[:70])

asyncio.run(main())
