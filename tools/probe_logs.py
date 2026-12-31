import asyncio, sys, os, pathlib
sys.path.insert(0, os.getcwd())
import bot
D = pathlib.Path("out/probes")
async def main():
    for n in ["04","05","17","18","19","24"]:
        p = D / f"probe_{n}.lua"
        code = p.read_text(encoding="utf-8", errors="replace")
        ok, content, log, strat = await bot.run_lua_dumper(code)
        err = [l for l in log.splitlines() if ("attempt" in l or "error" in l.lower() or "Runtime:" in l)]
        print(f"--- probe_{n} lines={code.count(chr(10))+1} ok={ok}")
        print("   ERR:", (err[-1][:180] if err else log.strip().splitlines()[-1][:180] if log.strip() else "tanpa log"))
asyncio.run(main())
