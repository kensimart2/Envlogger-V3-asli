import asyncio, sys, os, re, pathlib
sys.path.insert(0, os.getcwd())
import bot
D = pathlib.Path("out/probes")

def instrument(code: str) -> str:
    lines = code.splitlines()
    out, n = [], 0
    for line in lines:
        s = line.strip()
        if s and not s.startswith(("print(", "local ok", "end)", "local ok,", "--", "```")):
            if s.startswith(("assert(", "local ", "if ", "for ", "while ", "part", "model", "ref", "clone", "root", "return", "m.")):
                n += 1
                out.append(f'    print("TR", {n})')
        out.append(line)
    return "\n".join(out)

async def main():
    for name in sys.argv[1:]:
        code = (D / f"probe_{name}.lua").read_text(encoding="utf-8", errors="replace")
        ok, content, log, strat = await bot.run_lua_dumper(instrument(code))
        trs = re.findall(r'print\("TR",\s*(\d+)\)', content)
        err = [l for l in log.splitlines() if "Runtime:" in l or "attempt" in l]
        print(f"probe_{name}: ok={ok} TR terakhir={trs[-1] if trs else None} total_TR={len(trs)}")
        if err: print("   ERR:", err[-1][:150])
asyncio.run(main())
