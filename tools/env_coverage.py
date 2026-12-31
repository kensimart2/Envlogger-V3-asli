#!/usr/bin/env python3
"""
env_coverage.py
---------------
Harness pengukur cakupan environment `.l` (kenV3 | envlogger).

Mengukur, bukan menebak:
  * kelas    : Instance.new(cls) berhasil
  * properti : baca + tulis-balik nilai default
  * fungsi   : member ada sebagai function
  * event    : member ada dan :Connect() mengembalikan koneksi
  * enum     : setiap Enum.<Enum>.<Item> ada, .Value dan .Name konsisten
  * global   : daftar global/datatype penting dan smoke test-nya

Sumber kebenaran: roblox_api_registry.luau (hasil dump Roblox Client Tracker).
Uji dijalankan lewat jalur `.l` yang sesungguhnya (bot.run_lua_dumper),
bukan emulator terpisah, supaya angka yang dilaporkan mencerminkan
pengalaman pemakai perintah `.l`.

Pemakaian:
    .venv/bin/python tools/env_coverage.py            # semua kategori
    .venv/bin/python tools/env_coverage.py --only props
    .venv/bin/python tools/env_coverage.py --json out/coverage.json
"""

from __future__ import annotations

import argparse
import asyncio
import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

REGISTRY = ROOT / "roblox_api_registry.luau"
API_DUMP = ROOT / "deps" / "api" / "API-Dump.json"

# ---------------------------------------------------------------------------
# Parser registry (format hasil generate, stabil & sederhana)
# ---------------------------------------------------------------------------

_CLASS_SUPER_RE = re.compile(r'^\["([A-Za-z0-9_]+)"\]="([A-Za-z0-9_]+)",$')
_MEMBER_LINE_RE = re.compile(r'^\["([A-Za-z0-9_]+)"\]=\{(P|F|E|C)=\{(.*?)\},(P|F|E|C)=\{(.*?)\},(P|F|E|C)=\{(.*?)\},(P|F|E|C)=\{(.*?)\} \},$')
_TOKEN_RE = re.compile(r'\["([^"]+)"\]=true')


def _parse_lua_value(text: str, i: int):
    """Parser minimal untuk format registry (tabel/string/angka/boolean)."""
    n = len(text)
    while i < n and text[i] in " \t\r\n,":
        i += 1
    if i >= n:
        raise ValueError("eof")
    ch = text[i]
    if ch == "{":
        i += 1
        tbl = {}
        keyed = False
        arr = []
        while True:
            while i < n and text[i] in " \t\r\n,":
                i += 1
            if i >= n:
                raise ValueError("unterminated table")
            if text[i] == "}":
                i += 1
                break
            if text[i] == "[":
                j = i + 1
                while j < n and text[j] in " \t\r\n":
                    j += 1
                quote = text[j]
                val, j = _parse_lua_value(text, j)
                while j < n and text[j] in " \t\r\n":
                    j += 1
                if j < n and text[j] == "]":
                    j += 1
                while j < n and text[j] in " \t\r\n":
                    j += 1
                if j < n and text[j] == "=":
                    j += 1
                v, i = _parse_lua_value(text, j)
                tbl[val] = v
                keyed = True
            elif text[i].isalpha() or text[i] == "_":
                j = i
                while j < n and (text[j].isalnum() or text[j] == "_"):
                    j += 1
                ident = text[i:j]
                k = j
                while k < n and text[k] in " \t\r\n":
                    k += 1
                if k < n and text[k] == "=":
                    v, i = _parse_lua_value(text, k + 1)
                    tbl[ident] = v
                    keyed = True
                else:
                    arr.append(ident)
                    i = j
            else:
                v, i = _parse_lua_value(text, i)
                arr.append(v)
        if keyed:
            return tbl, i
        if arr:
            return arr, i
        return tbl, i
    if ch in "\"'":
        q = ch
        i += 1
        buf = []
        while i < n:
            c = text[i]
            if c == "\\" and i + 1 < n:
                nxt = text[i + 1]
                buf.append({"n": "\n", "t": "\t", "r": "\r"}.get(nxt, nxt))
                i += 2
                continue
            if c == q:
                i += 1
                break
            buf.append(c)
            i += 1
        return "".join(buf), i
    j = i
    while j < n and text[j] not in ",}\n":
        j += 1
    token = text[i:j].strip()
    i = j
    if token == "true":
        return True, i
    if token == "false":
        return False, i
    if token == "nil":
        return None, i
    try:
        return (int(token) if token.lstrip("-").isdigit() else float(token)), i
    except ValueError:
        return token, i


def load_registry() -> dict:
    text = REGISTRY.read_text(encoding="utf-8")
    i = text.index("return")
    i = text.index("{", i)
    raw, _ = _parse_lua_value(text, i)
    members = raw.get("members", {}) or {}
    norm = {}
    for cls, m in members.items():
        norm[cls] = {k: sorted((m.get(k) or {}).keys()) for k in ("P", "F", "E", "C")}
    enums_raw = raw.get("enums", {}) or {}
    enums = {k: list((v.get("order") or [])) for k, v in enums_raw.items()}
    enum_values = {k: dict(v.get("values") or {}) for k, v in enums_raw.items()}
    return {
        "version": raw.get("version", ""),
        "classSuper": raw.get("classSuper", {}) or {},
        "classTags": raw.get("classTags", {}) or {},
        "members": norm,
        "propTypes": raw.get("propTypes", {}) or {},
        "funcReturns": raw.get("funcReturns", {}) or {},
        "enums": enums,
        "enumValues": enum_values,
    }


def load_class_tags() -> dict:
    """Tag kelas (Service / NotCreatable) dari API dump resmi."""
    import json
    if not API_DUMP.exists():
        return {}
    data = json.loads(API_DUMP.read_text(encoding="utf-8"))
    return {c.get("Name"): set(c.get("Tags") or []) for c in data.get("Classes", [])}


def is_creatable(name: str, tags: dict) -> bool:
    t = tags.get(name) or set()
    return "Service" not in t and "NotCreatable" not in t


# ---------------------------------------------------------------------------
# Pembangkit chunk uji Lua
# ---------------------------------------------------------------------------

LUA_PRELUDE = r'''
local _fails = {}
local _nils = {}
local _total = 0
local function T(label, fn)
  _total = _total + 1
  local ok = pcall(fn)
  if not ok then _fails[#_fails + 1] = label end
end
local function N(label, fn)
  local ok = pcall(fn)
  if ok then _nils[#_nils + 1] = label end
end
local function REPORT(tag)
  print("CV_" .. tag .. "_TOTAL", _total)
  print("CV_" .. tag .. "_FAIL", #_fails)
  print("CV_" .. tag .. "_LIST", table.concat(_fails, "|"))
  print("CV_" .. tag .. "_NIL", #_nils)
  print("CV_" .. tag .. "_NILLIST", table.concat(_nils, "|"))
end
'''


def lua_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def chunk_classes(classes: list[str], tag: str) -> str:
    body = [LUA_PRELUDE]
    body.append("local NAMES = {" + ",".join(lua_str(c) for c in classes) + "}")
    body.append(
        'for _, name in ipairs(NAMES) do T(name, function() local i = Instance.new(name) '
        'if typeof(i) ~= "Instance" then error("not instance") end end) end'
    )
    body.append(f'REPORT("{tag}")')
    body.append(f'print("CV_{tag}_DONE")')
    return "\n".join(body)


def chunk_props(members: dict, classes: list[str], tag: str) -> str:
    """Baca properti lalu tulis-balik nilai yang sama."""
    body = [LUA_PRELUDE]
    for cls in classes:
        props = members.get(cls, {}).get("P", [])
        if not props:
            continue
        plist = ",".join(lua_str(p) for p in props)
        body.append(f"do local okc, inst = pcall(Instance.new, {lua_str(cls)})")
        body.append("  if not okc or inst == nil then")
        body.append(f"    T({lua_str(cls)} .. ':create', function() error('create failed') end)")
        body.append("  else")
        body.append(f"  local P = {{{plist}}}")
        body.append("  for _, p in ipairs(P) do")
        body.append(f"    T({lua_str(cls)} .. \".\" .. p .. \":read\", function()")
        body.append("      local v = inst[p]")
        body.append("    end)")
        body.append(f"    N({lua_str(cls)} .. \".\" .. p .. \":nil\", function()")
        body.append("      local v = inst[p]")
        body.append("      if v ~= nil then error('has') end")
        body.append("    end)")
        body.append(f"    T({lua_str(cls)} .. \".\" .. p .. \":write\", function()")
        body.append("      local v = inst[p]")
        body.append("      inst[p] = v")
        body.append("    end)")
        body.append("  end")
        body.append("  end")
        body.append("end")
    body.append(f'REPORT("{tag}")')
    body.append(f'print("CV_{tag}_DONE")')
    return "\n".join(body)


def chunk_members(members: dict, classes: list[str], tag: str, kinds=("F", "E")) -> str:
    body = [LUA_PRELUDE]
    for cls in classes:
        info = members.get(cls, {})
        funcs = info.get("F", [])
        events = info.get("E", [])
        if not funcs and not events:
            continue
        body.append(f"do local okc, inst = pcall(Instance.new, {lua_str(cls)})")
        body.append("  if not okc or inst == nil then")
        body.append(f"    T({lua_str(cls)} .. ':create', function() error('create failed') end)")
        body.append("  else")
        if funcs:
            body.append(f"  local F = {{{','.join(lua_str(f) for f in funcs)}}}")
            body.append("  for _, f in ipairs(F) do")
            body.append(f"    T({lua_str(cls)} .. \".\" .. f, function()")
            body.append("      local fn = inst[f]")
            body.append("      if type(fn) ~= 'function' then error('not function') end")
            body.append("    end)")
            body.append("  end")
        if events:
            body.append(f"  local E = {{{','.join(lua_str(e) for e in events)}}}")
            body.append("  for _, e in ipairs(E) do")
            body.append(f"    T({lua_str(cls)} .. \".\" .. e, function()")
            body.append("      local sig = inst[e]")
            body.append("      if sig == nil then error('nil') end")
            body.append("      local c = sig:Connect(function() end)")
            body.append("      if c == nil or c.Disconnect == nil then error('no connection') end")
            body.append("      pcall(function() c:Disconnect() end)")
            body.append("    end)")
            body.append("  end")
        body.append("  end")
        body.append("end")
    body.append(f'REPORT("{tag}")')
    body.append(f'print("CV_{tag}_DONE")')
    return "\n".join(body)


def chunk_enums(enums: dict, batch: int, tag: str, enum_values: dict | None = None) -> str:
    enum_values = enum_values or {}
    body = [LUA_PRELUDE]
    for name, items in enums.items():
        if not items:
            continue
        values = enum_values.get(name, {})
        body.append(
            f"do local E = Enum[{lua_str(name)}] "
            f"T({lua_str(name)}, function() if E == nil then error('nil enum') end end) "
            f"local ITEMS = {{{','.join(lua_str(i) for i in items)}}} "
            f"local VALS = {{{','.join(f'[{lua_str(i)}]={values.get(i, -1)}' for i in items)}}} "
            f"for idx, item in ipairs(ITEMS) do T({lua_str(name)} .. \".\" .. item, function() "
            f"local v = E[item] if v == nil then error('nil item') end "
            f"if v.Name ~= item then error('name mismatch') end "
            f"if type(v.Value) ~= 'number' then error('bad value') end "
            f"if v.Value ~= VALS[item] then error('value mismatch') end end) end end"
        )
    body.append(f'REPORT("{tag}")')
    body.append(f'print("CV_{tag}_DONE")')
    return "\n".join(body)


GLOBALS_SMOKE = r'''
T("Vector3.new", function() local v = Vector3.new(1,2,3) if v.X ~= 1 or v.Z ~= 3 then error("bad") end end)
T("Vector3.Magnitude", function() if math.abs(Vector3.new(3,4,0).Magnitude - 5) > 1e-6 then error("bad") end end)
T("Vector3.Unit", function() if math.abs(Vector3.new(3,0,0).Unit.X - 1) > 1e-6 then error("bad") end end)
T("Vector3.zero", function() if Vector3.zero.Magnitude ~= 0 then error("bad") end end)
T("Vector3.arith", function() local v = Vector3.new(1,1,1) + Vector3.new(2,2,2) if v.X ~= 3 then error("bad") end end)
T("Vector3.cross", function() local v = Vector3.new(1,0,0):Cross(Vector3.new(0,1,0)) if v.Z ~= 1 then error("bad") end end)
T("Vector3.lerp", function() local v = Vector3.new(0,0,0):Lerp(Vector3.new(2,2,2), 0.5) if v.X ~= 1 then error("bad") end end)
T("Vector3.Dot", function() if Vector3.new(1,0,0):Dot(Vector3.new(1,0,0)) ~= 1 then error("bad") end end)
T("Vector3.FuzzyEq", function() if not Vector3.new(1,1,1):FuzzyEq(Vector3.new(1,1,1)) then error("bad") end end)
T("Vector2.new", function() local v = Vector2.new(1,2) if v.Y ~= 2 then error("bad") end end)
T("CFrame.new", function() local c = CFrame.new(1,2,3) if c.Position.X ~= 1 then error("bad") end end)
T("CFrame.Angles", function() if CFrame.Angles(0,0,0) == nil then error("bad") end end)
T("CFrame.lookAt", function() if CFrame.lookAt(Vector3.zero, Vector3.new(0,0,1)) == nil then error("bad") end end)
T("CFrame.inverse", function() if CFrame.new(1,2,3):Inverse().Position.X ~= -1 then error("bad") end end)
T("CFrame.mul", function() local c = CFrame.new(1,0,0) * CFrame.new(0,1,0) if c.Position.Y ~= 1 then error("bad") end end)
T("Color3.new", function() if Color3.new(1,0,0).R ~= 1 then error("bad") end end)
T("Color3.fromRGB", function() if Color3.fromRGB(255,0,0).R ~= 1 then error("bad") end end)
T("Color3.fromHSV", function() if Color3.fromHSV(0,1,1) == nil then error("bad") end end)
T("Color3.ToHSV", function() local h = Color3.fromRGB(255,0,0):ToHSV() if h ~= 0 then error("bad") end end)
T("BrickColor.new", function() if BrickColor.new("Really red").Name ~= "Really red" then error("bad") end end)
T("UDim.new", function() local u = UDim.new(1,2) if u.Scale ~= 1 then error("bad") end end)
T("UDim2.new", function() if UDim2.new(0,1,0,2).X.Offset ~= 1 then error("bad") end end)
T("UDim2.fromScale", function() if UDim2.fromScale(0.5,0.5).X.Scale ~= 0.5 then error("bad") end end)
T("Rect.new", function() if Rect.new(0,0,10,10).Width ~= 10 then error("bad") end end)
T("Ray.new", function() if Ray.new(Vector3.zero, Vector3.new(0,1,0)).Direction.Y ~= 1 then error("bad") end end)
T("NumberRange.new", function() if NumberRange.new(1,2).Max ~= 2 then error("bad") end end)
T("NumberSequence.new", function() if #NumberSequence.new(1).Keypoints < 1 then error("bad") end end)
T("ColorSequence.new", function() if #ColorSequence.new(Color3.new(1,1,1)).Keypoints < 1 then error("bad") end end)
T("TweenInfo.new", function() if TweenInfo.new(1).Time ~= 1 then error("bad") end end)
T("PhysicalProperties.new", function() if PhysicalProperties.new(1,1,1).Density ~= 1 then error("bad") end end)
T("Axes.new", function() if Axes.new(Enum.Axis.X) == nil then error("bad") end end)
T("Faces.new", function() if Faces.new(Enum.NormalId.Top) == nil then error("bad") end end)
T("Random.new", function() if type(Random.new(1):NextNumber()) ~= "number" then error("bad") end end)
T("Random.NextInteger", function() if Random.new(1):NextInteger(1,1) ~= 1 then error("bad") end end)
T("DateTime.now", function() if DateTime.now().UnixTimestamp == nil then error("bad") end end)
T("OverlapParams.new", function() if OverlapParams.new() == nil then error("bad") end end)
T("RaycastParams.new", function() if RaycastParams.new() == nil then error("bad") end end)
T("typeof.instance", function() if typeof(Instance.new("Part")) ~= "Instance" then error("bad") end end)
T("typeof.enumitem", function() if typeof(Enum.Material.Plastic) ~= "EnumItem" then error("bad") end end)
T("typeof.vector3", function() if typeof(Vector3.new()) ~= "Vector3" then error("bad") end end)
T("typeof.cframe", function() if typeof(CFrame.new()) ~= "CFrame" then error("bad") end end)
T("task.wait", function() task.wait(0.01) end)
T("task.spawn", function() local ran = false task.spawn(function() ran = true end) if not ran then error("bad") end end)
T("game.GetService", function() if game:GetService("Players") == nil then error("bad") end end)
T("game.FindService", function() if game:FindService("Players") == nil then error("bad") end end)
T("game.PlaceId", function() if type(game.PlaceId) ~= "number" then error("bad") end end)
T("game.JobId", function() if type(game.JobId) ~= "string" then error("bad") end end)
T("workspace.GetChildren", function() if workspace:GetChildren() == nil then error("bad") end end)
T("Players.LocalPlayer", function() if game:GetService("Players").LocalPlayer == nil then error("bad") end end)
T("LocalPlayer.Character", function() if game:GetService("Players").LocalPlayer.Character == nil then error("bad") end end)
T("LocalPlayer.Humanoid", function()
  local lp = game:GetService("Players").LocalPlayer
  if lp.Character:FindFirstChildOfClass("Humanoid") == nil then error("bad") end
end)
T("Instance.Part", function() if Instance.new("Part").ClassName ~= "Part" then error("bad") end end)
T("Instance.Parent.set", function()
  local p = Instance.new("Part") p.Parent = workspace
  if p.Parent ~= workspace then error("bad") end p:Destroy()
end)
T("Instance.IsA", function() if not Instance.new("Part"):IsA("BasePart") then error("bad") end end)
T("Instance.FindFirstChild", function()
  local f = Instance.new("Folder") local c = Instance.new("Part") c.Name = "C" c.Parent = f
  if f:FindFirstChild("C") == nil then error("bad") end
end)
T("Instance.GetChildren", function()
  local f = Instance.new("Folder") local c = Instance.new("Part") c.Parent = f
  if #f:GetChildren() ~= 1 then error("bad") end
end)
T("Instance.Clone", function() if Instance.new("Part"):Clone() == nil then error("bad") end end)
T("Instance.Changed", function()
  local p = Instance.new("Part")
  if p.Changed:Connect(function() end) == nil then error("bad") end
end)
T("Enum.GetEnums", function() if #Enum:GetEnums() < 100 then error("bad") end end)
T("EnumItem.Value", function() if Enum.PartType.Ball.Value ~= 1 then error("bad") end end)
T("EnumItem.Name", function() if Enum.Material.Neon.Name ~= "Neon" then error("bad") end end)
T("debug.traceback", function() if type(debug.traceback()) ~= "string" then error("bad") end end)
T("debug.info", function() if type(debug.info(print, "s")) ~= "string" then error("bad") end end)
T("hookfunction", function()
  local target = function() return 1 end
  local f = hookfunction(target, function() return 2 end)
  if type(f) ~= "function" then error("bad") end
  pcall(restorefunction, target, f)
end)
'''

GLOBALS_PRELUDE = r'''
local _fails = {}
local _total = 0
local function T(label, fn)
  _total = _total + 1
  local ok = pcall(fn)
  if not ok then _fails[#_fails + 1] = label end
end
'''


def _split_smoke(max_per_chunk: int = 6) -> list[str]:
    """Pecah GLOBALS_SMOKE menjadi beberapa chunk agar tiap run ringkas."""
    lines = GLOBALS_SMOKE.splitlines()
    head, blocks, cur = [], [], []
    for line in lines:
        if line.startswith(("T(", "--")) and cur:
            blocks.append("\n".join(cur))
            cur = []
        if line.startswith("T("):
            cur.append(line)
        elif cur:
            cur.append(line)
        else:
            head.append(line)
    if cur:
        blocks.append("\n".join(cur))
    chunks, group = [], []
    for b in blocks:
        group.append(b)
        if len(group) >= max_per_chunk:
            chunks.append("\n".join(group))
            group = []
    if group:
        chunks.append("\n".join(group))
    header = "\n".join(head)
    return [header + "\n" + c for c in chunks]


GLOBAL_NAMES = """game workspace script shared plugin print warn error assert pcall xpcall select
type typeof tostring tonumber ipairs pairs next unpack rawget rawset rawequal rawlen setmetatable
getmetatable require loadstring load newproxy gcinfo collectgarbage getfenv setfenv tick time
elapsedTime wait spawn delay settings UserSettings version Instance Enum Vector3 Vector2
Vector3int16 Vector2int16 CFrame Color3 Color3uint8 BrickColor UDim UDim2 Rect Ray Region3
Region3int16 NumberRange NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint
TweenInfo PhysicalProperties Axes Faces Random DateTime Font CatalogSearchParams OverlapParams
RaycastParams PathWaypoint FloatCurveKey RotationCurveKey task debug utf8 bit32 buffer string table
math coroutine os io vector getgenv getrenv getsenv getgc getreg hookfunction restorefunction
newcclosure iscclosure islclosure checkcaller identifyexecutor getconnections firesignal
setclipboard request""".split()


# Nama yang memang diblokir host/engine (sandbox policy), bukan celah env.
BLOCKED_BY_ENGINE = {
    "require", "loadstring", "collectgarbage", "dofile",
    "loadfile", "package", "io",
}


def _global_checks() -> str:
    out = []
    for n in GLOBAL_NAMES:
        if n in BLOCKED_BY_ENGINE:
            continue
        out.append(
            f"do local ok, v = pcall(function() return {n} end) "
            f'T("global.{n}", function() if not ok or v == nil then error("missing") end end) end'
        )
    return "\n".join(out)


def chunk_globals(tag: str, part: str | None = None) -> str:
    body = part if part is not None else GLOBALS_SMOKE
    body = _global_checks() + "\n" + body
    return GLOBALS_PRELUDE + body + f'\nREPORT("{tag}")\nprint("CV_{tag}_DONE")\n'


# ---------------------------------------------------------------------------
# Eksekusi lewat jalur `.l`
# ---------------------------------------------------------------------------

async def run_chunk(code: str) -> tuple[bool, str, str]:
    import bot  # import di sini supaya CLI arg terbaca lebih dulu

    ok, content, log, _strategy = await bot.run_lua_dumper(code)
    return ok, content, log


def parse_report(content: str, tag: str) -> dict:
    out = {"total": None, "fail": None, "failed": []}
    m = re.search(rf'print\("CV_{tag}_TOTAL",\s*(-?\d+)\)', content)
    if m:
        out["total"] = int(m.group(1))
    m = re.search(rf'print\("CV_{tag}_FAIL",\s*(-?\d+)\)', content)
    if m:
        out["fail"] = int(m.group(1))
    m = re.search(rf'print\("CV_{tag}_LIST",\s*"((?:[^"\\]|\\.)*)"\)', content)
    if m and m.group(1):
        out["failed"] = [x for x in m.group(1).replace('\\"', '"').split("|") if x]
    m = re.search(rf'print\("CV_{tag}_NIL",\s*(-?\d+)\)', content)
    if m:
        out["nil"] = int(m.group(1))
    m = re.search(rf'print\("CV_{tag}_NILLIST",\s*"((?:[^"\\]|\\.)*)"\)', content)
    if m and m.group(1):
        out["nil_list"] = [x for x in m.group(1).replace('\\"', '"').split("|") if x]
    out["done"] = f"CV_{tag}_DONE" in content
    return out


async def measure(chunk: str, tag: str, label: str, results: dict) -> dict:
    ok, content, log = await run_chunk(chunk)
    rep = parse_report(content, tag)
    rep["run_ok"] = ok
    if not ok or not rep["done"]:
        rep["log_tail"] = log[-400:]
    results[label] = rep
    tot = rep["total"] if rep["total"] is not None else 0
    fail = rep["fail"] if rep["fail"] is not None else 0
    status = "OK" if rep["done"] and ok else "RUN-FAIL"
    pct = (100.0 * (tot - fail) / tot) if tot else 0.0
    print(f"  [{label}] {status} total={tot} fail={fail} pass={pct:.1f}%")
    if rep["failed"]:
        preview = ", ".join(rep["failed"][:8])
        print(f"      gagal: {preview}{' ...' if len(rep['failed']) > 8 else ''}")
    return rep


async def main_async(args) -> int:
    reg = load_registry()
    classes = sorted(reg["members"].keys())
    print(f"Registry: {len(classes)} kelas, "
          f"{sum(len(v['P']) for v in reg['members'].values())} properti, "
          f"{sum(len(v['F']) for v in reg['members'].values())} fungsi, "
          f"{sum(len(v['E']) for v in reg['members'].values())} event, "
          f"{len(reg['enums'])} enum "
          f"({sum(len(v) for v in reg['enums'].values())} item)")

    results: dict = {"registry": {"classes": len(classes)}}
    batch = args.batch

    want = set(args.only) if args.only else {"classes", "props", "members", "events", "enums", "globals"}

    tagmap = load_class_tags()
    creatable = [c for c in classes if is_creatable(c, tagmap)]
    skipped = len(classes) - len(creatable)
    print(f"Kelas creatable: {len(creatable)} (dilewati {skipped} service/abstract/notcreatable)")
    classes = creatable

    if "classes" in want:
        print("== kelas ==")
        for i in range(0, len(classes), batch):
            part = classes[i:i + batch]
            tag = f"CLS{i // batch}"
            await measure(chunk_classes(part, tag), tag, tag, results)

    if "props" in want:
        print("== properti ==")
        for i in range(0, len(classes), batch):
            part = classes[i:i + batch]
            tag = f"PRP{i // batch}"
            await measure(chunk_props(reg["members"], part, tag), tag, tag, results)

    if "members" in want:
        print("== fungsi ==")
        for i in range(0, len(classes), batch):
            part = classes[i:i + batch]
            tag = f"FNC{i // batch}"
            await measure(chunk_members(reg["members"], part, tag, kinds=("F",)), tag, tag, results)

    if "events" in want:
        print("== event ==")
        for i in range(0, len(classes), batch):
            part = classes[i:i + batch]
            tag = f"EVT{i // batch}"
            await measure(chunk_members(reg["members"], part, tag, kinds=("E",)), tag, tag, results)

    if "enums" in want:
        print("== enum ==")
        tag = "ENM"
        await measure(chunk_enums(reg["enums"], batch, tag, reg.get("enumValues")), tag, tag, results)

    if "globals" in want:
        print("== global & datatype ==")
        for gi, part in enumerate(_split_smoke()):
            tag = f"GLB{gi}"
            await measure(chunk_globals(tag, part), tag, tag, results)

    # --- agregasi ---
    def agg_nil(prefix: str) -> int:
        tot = 0
        for k, v in results.items():
            if k.startswith(prefix) and isinstance(v, dict):
                tot += v.get("nil") or 0
        return tot

    def agg(prefix: str) -> tuple[int, int]:
        tot = fail = 0
        for k, v in results.items():
            if k.startswith(prefix) and isinstance(v, dict) and v.get("total") is not None:
                tot += v["total"]
                fail += v["fail"] or 0
        return tot, fail

    summary = {}
    print("\n=== RINGKASAN ===")
    for label, prefix in (
        ("kelas", "CLS"), ("properti", "PRP"), ("fungsi", "FNC"),
        ("event", "EVT"), ("enum", "ENM"), ("global", "GLB"),
    ):
        tot, fail = agg(prefix)
        if tot:
            pct = 100.0 * (tot - fail) / tot
            nils = agg_nil(prefix) if label == "properti" else 0
            summary[label] = {"total": tot, "fail": fail, "pass_pct": round(pct, 2),
                              "nil": nils,
                              "seeded_pct": round(100.0 * (tot - fail - nils) / tot, 2)}
            extra = f"  default-nil={nils} ({100.0 * (tot - fail - nils) / tot:.2f}% berisi)" if nils else ""
            print(f"{label:10} {tot - fail:6}/{tot:<6} {pct:6.2f}%{extra}")
    results["summary"] = summary

    if args.json:
        Path(args.json).parent.mkdir(parents=True, exist_ok=True)
        Path(args.json).write_text(json.dumps(results, indent=2, ensure_ascii=False), encoding="utf-8")
        print(f"\nJSON: {args.json}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", nargs="*", default=None,
                    help="classes props members events enums globals")
    ap.add_argument("--batch", type=int, default=40)
    ap.add_argument("--json", default=None)
    args = ap.parse_args()
    return asyncio.run(main_async(args))


if __name__ == "__main__":
    raise SystemExit(main())
