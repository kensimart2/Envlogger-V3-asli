import asyncio, sys, os, json, re, pathlib
sys.path.insert(0, os.getcwd())
import bot
D = pathlib.Path("out/probes2")
async def main():
    res = []
    for p in sorted(D.glob("probe_*.lua")):
        code = p.read_text(encoding="utf-8", errors="replace")
        ok, content, log, strat = await bot.run_lua_dumper(code)
        lines = [l.strip() for l in content.strip().splitlines() if l.strip()]
        last = lines[-1][:140] if lines else ""
        err = ""
        if not ok:
            e = [l for l in log.splitlines() if "Runtime:" in l or "syntax error" in l or "attempt" in l]
            err = e[-1][:120] if e else "run gagal"
        rec = {"probe": p.stem, "ok": ok, "last": last, "err": err}
        res.append(rec)
        print(f'{p.stem:10} ok={ok} :: {last[:90] or err}')
    pathlib.Path("out/probes2_result.json").write_text(json.dumps(res, indent=1), encoding="utf-8")
    print("TOTAL", len(res), "ok", sum(1 for r in res if r["ok"]))
asyncio.run(main())
