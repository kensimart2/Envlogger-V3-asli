#!/usr/bin/env python3
"""
build_registry.py
-----------------
Membangun ulang `roblox_api_registry.luau` dari sumber resmi:

  deps/api/API-Dump.json      -> MaximumADHD/Roblox-Client-Tracker (API resmi klien)
  deps/api/rbxdom_database.json -> rojo-rbx/rbx-dom (tipe properti per kelas)

Yang dihasilkan (v2):
  version       : versi klien Roblox
  classSuper    : peta kelas -> superclass (warisan)
  classTags     : Service / NotCreatable / Deprecated / NotScriptable / dll
  members       : member milik kelas itu sendiri {P,F,E,C} tanpa alias duplikat
  propTypes     : kelas -> {properti -> kode tipe}   (untuk nilai default bertipe)
  funcReturns   : kelas -> {fungsi -> kode tipe}     (untuk stub bertipe)
  enums         : nama -> {order, values}
  enumOrder     : daftar nama enum

Kode tipe (dipakai engine Lua untuk membuat default):
  b=boolean n=number s=string c=Content i=Instance t=table v=variant
  e:<Enum> e:<Enum> d:<DataType>   mis. d:Vector3, d:CFrame

Pemakaian:
    python3 tools/build_registry.py            # tulis roblox_api_registry.luau
    python3 tools/build_registry.py --check    # hanya laporkan statistik
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
API = ROOT / "deps" / "api" / "API-Dump.json"
RBXDOM = ROOT / "deps" / "api" / "rbxdom_database.json"
OUT = ROOT / "roblox_api_registry.luau"

NUMERIC = {"int", "int64", "float", "double", "int32", "uint", "uint64", "number"}
STRINGY = {"string", "ProtectedString", "BinaryString"}
CONTENT = {"Content", "ContentId"}

# DataType -> kode
DT_MAP = {
    "bool": "b",
    "string": "s",
    "int": "n", "int64": "n", "float": "n", "double": "n",
    "Vector2": "d:Vector2", "Vector3": "d:Vector3",
    "Vector2int16": "d:Vector2int16", "Vector3int16": "d:Vector3int16",
    "CFrame": "d:CFrame", "Color3": "d:Color3", "Color3uint8": "d:Color3",
    "BrickColor": "d:BrickColor", "UDim": "d:UDim", "UDim2": "d:UDim2",
    "Rect": "d:Rect", "Ray": "d:Ray", "Region3": "d:Region3",
    "Region3int16": "d:Region3int16", "NumberRange": "d:NumberRange",
    "NumberSequence": "d:NumberSequence", "ColorSequence": "d:ColorSequence",
    "NumberSequenceKeypoint": "d:NumberSequenceKeypoint",
    "ColorSequenceKeypoint": "d:ColorSequenceKeypoint",
    "TweenInfo": "d:TweenInfo", "PhysicalProperties": "d:PhysicalProperties",
    "Axes": "d:Axes", "Faces": "d:Faces", "Font": "d:Font",
    "Enum": "v", "Ref": "i", "Content": "c", "ContentId": "c",
    "SharedString": "s", "ProtectedString": "s", "BinaryString": "s",
    "Tags": "t", "SecurityCapabilities": "n",
}


def norm_dt(name: str) -> str:
    if not name:
        return "v"
    if name in DT_MAP:
        return DT_MAP[name]
    low = name.lower()
    for key, val in DT_MAP.items():
        if key.lower() == low:
            return val
    return "v"


def norm_valuetype(vt) -> str:
    """API-Dump ValueType {Category,Name} -> kode tipe properti."""
    if not isinstance(vt, dict):
        return "v"
    cat = vt.get("Category")
    name = vt.get("Name") or ""
    if cat == "Enum":
        return f"e:{name}"
    if cat == "Class" or cat == "Ref":
        return "i"
    if cat == "DataType":
        if name == "Content":
            return "c"
        return norm_dt(name)
    if cat == "Primitive":
        if name in NUMERIC:
            return "n"
        if name == "bool":
            return "b"
        if name in STRINGY:
            return "s"
        return "v"
    if cat == "Group":
        return "t"
    return "v"


def norm_return(rt) -> str:
    """API-Dump ReturnType -> kode tipe. Bisa dict (satu) atau list (banyak)."""
    if not rt:
        return "void"
    if isinstance(rt, list):
        if not rt:
            return "void"
        if len(rt) > 1:
            return "t"  # tuple
        rt = rt[0]
        if not isinstance(rt, dict):
            return "v"
    t = rt.get("Type") or rt.get("Category")
    n = rt.get("Name") or ""
    if t == "Primitive":
        if n in NUMERIC:
            return "n"
        if n == "bool":
            return "b"
        if n in STRINGY:
            return "s"
        if n == "void":
            return "void"
        return "v"
    if t == "Enum":
        return f"e:{n}"
    if t == "Class":
        return f"cls:{n}"
    if t == "Objects":
        return "i"
    if t in ("Array", "Dictionary", "Map"):
        return "t"
    if t == "Group":  # Tuple
        return "t"
    if t == "Variant":
        return "v"
    return "v"


def lua_quote(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def lua_set(items) -> str:
    return "{" + ",".join(f"[{lua_quote(i)}]=true" for i in sorted(items)) + "}"


def build() -> dict:
    api = json.loads(API.read_text(encoding="utf-8"))
    rbxd = json.loads(RBXDOM.read_text(encoding="utf-8"))
    rbxd_classes = rbxd.get("Classes", {})

    class_super: dict[str, str] = {}
    class_tags: dict[str, set[str]] = {}
    members: dict[str, dict[str, set[str]]] = {}
    prop_types: dict[str, dict[str, str]] = {}
    prop_defaults: dict[str, dict] = {}
    func_returns: dict[str, dict[str, str]] = {}

    for cls in api.get("Classes", []):
        name = cls.get("Name")
        if not name:
            continue
        sup = cls.get("Superclass")
        if sup:
            class_super[name] = sup
        tags = set(cls.get("Tags") or [])
        mem = {"P": set(), "F": set(), "E": set(), "C": set()}
        ptypes: dict[str, str] = {}
        fret: dict[str, str] = {}
        for m in cls.get("Members", []):
            mt = m.get("MemberType")
            mn = m.get("Name")
            if not mn:
                continue
            stags = set(m.get("Tags") or [])
            if mt == "Property":
                mem["P"].add(mn)
                vt = norm_valuetype(m.get("ValueType"))
                if vt != "v":
                    ptypes[mn] = vt
            elif mt == "Function":
                mem["F"].add(mn)
                fret[mn] = norm_return(m.get("ReturnType"))
            elif mt == "Event":
                mem["E"].add(mn)
            elif mt == "Callback":
                mem["C"].add(mn)
        members[name] = mem
        if fret:
            func_returns[name] = fret
        # tipe properti dari rbx-dom (milik kelas ini saja)
        rd = rbxd_classes.get(name) or {}
        for pname, pdef in (rd.get("Properties") or {}).items():
            kind = pdef.get("Kind") or {}
            if "Alias" in kind:
                continue  # alias (mis. "shap") tidak perlu
            if pname not in mem["P"]:
                continue
            dt = pdef.get("DataType")
            code = "v"
            if isinstance(dt, dict):
                if "Enum" in dt:
                    code = f"e:{dt['Enum']}"
                elif "Value" in dt:
                    code = norm_dt(dt["Value"])
                elif "Class" in dt:
                    code = "i"
            if code != "v" and pname not in ptypes:
                ptypes[pname] = code
        if ptypes:
            prop_types[name] = ptypes
        # default eksplisit dari rbx-dom (hanya skalar yang bisa dipetakan)
        dd: dict = {}
        for pname, pval in (rd.get("DefaultProperties") or {}).items():
            if not isinstance(pval, dict) or len(pval) != 1:
                continue
            kind, val = next(iter(pval.items()))
            if kind == "Bool":
                dd[pname] = ("b", bool(val))
            elif kind in ("Float32", "Float64", "Int32", "Int64", "Int16"):
                dd[pname] = ("n", val)
            elif kind == "String":
                dd[pname] = ("s", val)
        if dd:
            prop_defaults[name] = dd
        class_tags[name] = tags

    # enum
    enums: dict[str, dict] = {}
    for e in api.get("Enums", []):
        en = e.get("Name")
        if not en:
            continue
        items = sorted(
            ((i.get("Name"), int(i.get("Value", 0))) for i in e.get("Items", [])),
            key=lambda kv: kv[1],
        )
        enums[en] = {
            "order": [n for n, _ in items],
            "values": {n: v for n, v in items},
        }

    version = ".".join(str(x) for x in (rbxd.get("Version") or []))
    return {
        "version": version,
        "classSuper": class_super,
        "classTags": class_tags,
        "members": members,
        "propTypes": prop_types,
        "propDefaults": prop_defaults,
        "funcReturns": func_returns,
        "enums": enums,
    }


def emit(data: dict) -> str:
    out: list[str] = []
    a = out.append
    a("-- Generated by tools/build_registry.py from official Roblox API dumps.")
    a("-- Sources: MaximumADHD/Roblox-Client-Tracker (API-Dump.json),")
    a("--          rojo-rbx/rbx-dom (property DataTypes).")
    a("-- Data only: no fetched source is executed by the runner or user input.")
    a("return {")
    a(f'version={lua_quote(data["version"])},')

    a("classSuper={")
    for k in sorted(data["classSuper"]):
        a(f'["{k}"]="{data["classSuper"][k]}",')
    a("},")

    a("classTags={")
    for k in sorted(data["classTags"]):
        tags = data["classTags"][k]
        if not tags:
            continue
        a(f'["{k}"]={lua_set(tags)},')
    a("},")

    a("members={")
    for k in sorted(data["members"]):
        m = data["members"][k]
        a(
            f'["{k}"]={{P={lua_set(m["P"])},F={lua_set(m["F"])},'
            f'E={lua_set(m["E"])},C={lua_set(m["C"])}}},'
        )
    a("},")

    a("propTypes={")
    for k in sorted(data["propTypes"]):
        pairs = ",".join(f'[{lua_quote(p)}]={lua_quote(t)}'
                         for p, t in sorted(data["propTypes"][k].items())
                         if p and '"' not in p and "\n" not in p)
        a(f'["{k}"]={{{pairs}}},')
    a("},")

    a("propDefaults={")
    for k in sorted(data["propDefaults"]):
        parts = []
        for p, (kind, val) in sorted(data["propDefaults"][k].items()):
            if '"' in p:
                continue
            if kind == "b":
                lit = "true" if val else "false"
            elif kind == "n":
                lit = repr(float(val)) if isinstance(val, float) else str(val)
            else:
                lit = lua_quote(str(val))
            parts.append(f'[{lua_quote(p)}]={lit}')
        if parts:
            a(f'[{lua_quote(k)}]={{{",".join(parts)}}},')
    a("},")

    a("funcReturns={")
    for k in sorted(data["funcReturns"]):
        pairs = ",".join(f'[{lua_quote(f)}]={lua_quote(t)}'
                         for f, t in sorted(data["funcReturns"][k].items())
                         if f and '"' not in f and "\n" not in f)
        a(f'["{k}"]={{{pairs}}},')
    a("},")

    a("enumOrder={" + ",".join(lua_quote(e) for e in sorted(data["enums"])) + "},")
    a("enums={")
    for name in sorted(data["enums"]):
        e = data["enums"][name]
        order = ",".join(lua_quote(i) for i in e["order"])
        values = ",".join(f'[{lua_quote(i)}]={v}' for i, v in e["values"].items()
                          if i and '"' not in i)
        a(f'[{lua_quote(name)}]={{order={{{order}}},values={{{values}}}}},')
    a("},")
    a("}")
    return "\n".join(out) + "\n"


def merge_preferred_enums(data: dict, path: str) -> int:
    """Pakai data enum dari registry lama untuk nama yang sudah terverifikasi
    (mis. sudah lulus uji eunc), sambil tetap menambah enum baru dari dump."""
    import sys as _sys
    _sys.path.insert(0, str(ROOT / "tools"))
    import env_coverage as _ec
    from pathlib import Path as _P

    original = _ec.REGISTRY
    try:
        _ec.REGISTRY = _P(path)
        old = _ec.load_registry()
    finally:
        _ec.REGISTRY = original
    used = 0
    for name, items in (old.get("enums") or {}).items():
        if not items:
            continue
        values = (old.get("enumValues") or {}).get(name) or {}
        data["enums"][name] = {
            "order": list(items),
            "values": {i: int(values.get(i, n)) for n, i in enumerate(items)},
        }
        used += 1
    return used


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--out", default=str(OUT))
    ap.add_argument("--prefer-enums", default=None,
                    help="registry lama sebagai acuan data enum terverifikasi")
    args = ap.parse_args()

    data = build()
    if args.prefer_enums:
        n = merge_preferred_enums(data, args.prefer_enums)
        print(f"enum acuan lama dipakai: {n}")
    print(f"version {data['version']}")
    print(f"classes  : {len(data['classSuper'])}")
    print(f"services : {sum(1 for t in data['classTags'].values() if 'Service' in t)}")
    print(f"notcreate: {sum(1 for t in data['classTags'].values() if 'NotCreatable' in t)}")
    print(f"props    : {sum(len(m['P']) for m in data['members'].values())} "
          f"(typed {sum(len(v) for v in data['propTypes'].values())})")
    print(f"funcs    : {sum(len(m['F']) for m in data['members'].values())} "
          f"(typed {sum(len(v) for v in data['funcReturns'].values())})")
    print(f"events   : {sum(len(m['E']) for m in data['members'].values())}")
    print(f"enums    : {len(data['enums'])} "
          f"({sum(len(e['order']) for e in data['enums'].values())} item)")
    if args.check:
        return 0
    text = emit(data)
    Path(args.out).write_text(text, encoding="utf-8")
    print(f"written  : {args.out} ({len(text) / 1024:.0f} KB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
