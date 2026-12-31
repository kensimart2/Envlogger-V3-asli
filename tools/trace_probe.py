import asyncio, sys, os, re, pathlib
sys.path.insert(0, os.getcwd())
import bot
D = pathlib.Path("out/probes")

def instrument(code):
    out, n = [], 0
    for line in code.splitlines():
        s = line.strip()
        if s.startswith("assert(") or s.startswith("if ") and "then return print" in s:
            n += 1
            out.append(f'print("CHK", {n}, "{s[:40].replace(chr(34),"")}")')
            out.append(line)
        else:
            out.append(line)
    return "\n".join(out), n

async def main():
    for name in sys.argv[1:]:
        code = (D / f"probe_{name}.lua").read_text(encoding="utf-8", errors="replace")
        code2, n = instrument(code)
        ok, content, log, strat = await bot.run_lua_dumper(code2)
        chks = re.findall(r'print\("CHK",\s*(\d+),\s*"([^"]*)"', content)
        print(f"=== probe_{name} ok={ok} checks={n}")
        print("   urutan CHK:", [c[0] for c in chks][-4:], "| terakhir:", chks[-1] if chks else None)
        if not ok:
            err=[l for l in log.splitlines() if "Runtime:" in l or "attempt" in l]
            print("   ERR:", err[-1][:160] if err else "?")
asyncio.run(main())
