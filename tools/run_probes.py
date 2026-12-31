import asyncio, sys, os, json, re, pathlib
sys.path.insert(0, os.getcwd())
import bot
D = pathlib.Path("out/probes")
async def main():
    res=[]
    for p in sorted(D.glob("probe_*.lua")):
        code = p.read_text(encoding="utf-8", errors="replace")
        try:
            ok, content, log, strat = await bot.run_lua_dumper(code)
        except Exception as exc:
            res.append({"probe":p.stem,"run_ok":False,"last":"EXC "+str(exc)[:120],"pass":False})
            print(f"{p.stem:10} EXC {str(exc)[:100]}"); continue
        lines=[l.strip() for l in content.strip().splitlines() if l.strip()]
        last = lines[-1][:160] if lines else ""
        has_pass = bool(re.search(r'\bpass\b', content, re.I))
        res.append({"probe":p.stem,"run_ok":ok,"last":last,"pass":has_pass,"strategy":strat})
        print(f"{p.stem:10} run_ok={ok} pass_token={has_pass} :: {last[:110]}")
    pathlib.Path("out/probes_result.json").write_text(json.dumps(res, indent=1), encoding="utf-8")
    print("TOTAL", len(res), "run_ok", sum(1 for r in res if r["run_ok"]), "pass_token", sum(1 for r in res if r["pass"]))
asyncio.run(main())
