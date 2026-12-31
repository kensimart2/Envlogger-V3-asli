import asyncio, sys, os, re, pathlib
sys.path.insert(0, os.getcwd())
import bot
D = pathlib.Path("out/probes")

def split_asserts(code):
    lines = code.splitlines()
    idx = [i for i,l in enumerate(lines) if l.strip().startswith("assert(")]
    return lines, idx

async def main():
    name = sys.argv[1]
    code = (D / f"probe_{name}.lua").read_text(encoding="utf-8", errors="replace")
    lines, idx = split_asserts(code)
    print(f"probe_{name}: {len(idx)} assert")
    for k in range(1, len(idx)+1):
        keep = set(idx[:k])
        mod = []
        for i,l in enumerate(lines):
            if i in idx and i not in keep:
                continue
            mod.append(l)
        ok, content, log, strat = await bot.run_lua_dumper("\n".join(mod))
        verdict = "pass" if re.search(r'print\("pass"\)', content) else ("dtc" if 'print("dtc")' in content else "?")
        print(f"  assert 1..{k}: {verdict}")
        if verdict == "dtc":
            print(f"    -> gagal di assert #{k}: {lines[idx[k-1]].strip()[:120]}")
            break
asyncio.run(main())
