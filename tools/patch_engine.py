#!/usr/bin/env python3
"""
patch_engine.py
---------------
Menyuntik lapisan kelengkapan environment berbasis registry ke `dumper2.lua`
(engine yang dipakai perintah `.l`).

Yang disuntikkan:
  1. `_apiRegistry._seedTypedDefaults` — mengisi properti yang belum punya nilai
     default memakai tipe dari registry (bool/number/string/Content/Enum/
     Vector3/CFrame/... sesuai API dump resmi).
  2. Satu pemanggilan di dalam `_createInstance` tepat sebelum `_classExtras`,
     sehingga default bertipe diterapkan untuk SETIAP kelas yang dibuat,
     termasuk kelas yang belum punya cabang hand-written.

Sifat patch:
  * idempoten (penanda `__REGISTRY_TYPED_DEFAULTS__`)
  * aditif: hanya mengisi properti yang belum diisi kode hand-written
  * tidak menyentuh `Name`/`ClassName`/`Parent`/`Archivable`

Pemakaian:
    python3 tools/patch_engine.py --check
    python3 tools/patch_engine.py
"""

from __future__ import annotations

import argparse
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ENGINE = ROOT / "dumper2.lua"
MARKER = "__REGISTRY_TYPED_DEFAULTS__"

BLOCK = r'''
-- ==== __REGISTRY_TYPED_DEFAULTS__ ====
-- Lapisan kelengkapan berbasis registry (dibuat oleh tools/patch_engine.py).
-- Mengisi properti yang belum punya default memakai tipe resmi dari API dump,
-- supaya kelas tanpa cabang hand-written tetap punya nilai bertipe benar.
_apiRegistry._seedTypedDefaults = (function()
    local propTypes = _apiRegistry.propTypes
    local classSuper = _apiRegistry.classSuper
    local enumDefs = _apiRegistry.enums
    if hostType(propTypes) ~= "table" or hostType(classSuper) ~= "table" then
        return nil
    end
    local DENY = {
        Name = true, ClassName = true, Parent = true, Archivable = true,
        UniqueId = true, HistoryId = true, SourceAssetId = true,
        RobloxLocked = true, InternalObject = true,
    }
    local planCache = {}
    local enumFirst = {}
    local function firstEnumItem(enumName)
        local cached = enumFirst[enumName]
        if cached ~= nil then
            if cached == false then return nil end
            return cached
        end
        enumFirst[enumName] = false
        local def = enumDefs and enumDefs[enumName]
        local order = def and def.order
        local enumObj = _Enum and _Enum[enumName]
        if hostType(order) == "table" and enumObj ~= nil then
            for _, itemName in hostIpairs(order) do
                local ok, item = hostPcall(function() return enumObj[itemName] end)
                if ok and item ~= nil then
                    enumFirst[enumName] = item
                    return item
                end
            end
        end
        return nil
    end
    local function makeDefault(code)
        if hostType(code) ~= "string" or #code == 0 then return nil end
        local kind = code:sub(1, 1)
        if kind == "b" then return false end
        if kind == "n" then return 0 end
        if kind == "s" then return "" end
        if kind == "c" then return "" end
        if kind == "t" then return {} end
        if code:sub(1, 2) == "e:" then return firstEnumItem(code:sub(3)) end
        if code:sub(1, 2) == "d:" then
            local dt = code:sub(3)
            if dt == "Vector3" and _Vector3 then return _Vector3.new() end
            if dt == "Vector2" and _Vector2 then return _Vector2.new() end
            if dt == "Vector3int16" and _Vector3int16 then return _Vector3int16.new() end
            if dt == "Vector2int16" and _Vector2int16 then return _Vector2int16.new() end
            if dt == "CFrame" and _CFrame then return _CFrame.new() end
            if dt == "Color3" and _Color3 then return _Color3.new() end
            if dt == "BrickColor" and _BrickColor then return _BrickColor.new("Medium stone grey") end
            if dt == "UDim" and _UDim then return _UDim.new() end
            if dt == "UDim2" and _UDim2 then return _UDim2.new() end
            if dt == "Rect" and _Rect then return _Rect.new() end
            if dt == "Ray" and _Ray then return _Ray.new(_Vector3.new(), _Vector3.new()) end
            if dt == "Region3" and _Region3 then return _Region3.new(_Vector3.new(), _Vector3.new()) end
            if dt == "NumberRange" and _NumberRange then return _NumberRange.new(0) end
            if dt == "NumberSequence" and _NumberSequence then return _NumberSequence.new(0) end
            if dt == "ColorSequence" and _ColorSequence then return _ColorSequence.new(_Color3.new()) end
            if dt == "NumberSequenceKeypoint" and _NumberSequenceKeypoint then return _NumberSequenceKeypoint.new(0, 0) end
            if dt == "ColorSequenceKeypoint" and _ColorSequenceKeypoint then return _ColorSequenceKeypoint.new(0, _Color3.new()) end
            if dt == "TweenInfo" and _TweenInfo then return _TweenInfo.new() end
            if dt == "PhysicalProperties" and _PhysicalProperties then return _PhysicalProperties.new(0.7, 0.3, 0.5) end
            if dt == "Axes" and _Axes then return _Axes.new() end
            if dt == "Faces" and _Faces then return _Faces.new() end
            if dt == "Font" and _Font then return _Font.new("SourceSans") end
            return nil
        end
        return nil
    end
    local function planFor(className)
        local cached = planCache[className]
        if cached ~= nil then return cached end
        local plan = {}
        local cur, guard = className, 0
        while cur ~= nil and guard < 64 do
            local types = propTypes[cur]
            if hostType(types) == "table" then
                for prop, code in hostPairs(types) do
                    if plan[prop] == nil and not DENY[prop] then
                        plan[prop] = code
                    end
                end
            end
            cur = classSuper[cur]
            guard = guard + 1
        end
        planCache[className] = plan
        return plan
    end
    return function(className, extras)
        if hostType(extras) ~= "table" or hostType(className) ~= "string" then return end
        local plan = planFor(className)
        for prop, code in hostPairs(plan) do
            if extras[prop] == nil then
                local ok, value = hostPcall(makeDefault, code)
                if ok and value ~= nil then
                    extras[prop] = value
                end
            end
        end
    end
end)()
-- ==== /__REGISTRY_TYPED_DEFAULTS__ ====
'''

CALL_OLD = "    if _apiRegistry._classExtras then _apiRegistry._classExtras(className, extras) end\n"
CALL_NEW = (
    "    if _apiRegistry._seedTypedDefaults then\n"
    "        hostPcall(_apiRegistry._seedTypedDefaults, className, extras)\n"
    "    end\n"
    + CALL_OLD
)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--engine", default=str(ENGINE))
    args = ap.parse_args()

    path = Path(args.engine)
    text = path.read_text(encoding="utf-8")

    if MARKER in text:
        print("sudah dipatch (penanda ditemukan)")
        return 0

    anchor = "_createInstance = function(className, name, parent, extraProps)\n"
    idx = text.find(anchor)
    if idx < 0:
        print("GAGAL: anchor _createInstance tidak ditemukan")
        return 1

    call_idx = text.find(CALL_OLD, idx)
    if call_idx < 0:
        print("GAGAL: anchor pemanggilan _classExtras tidak ditemukan")
        return 1

    print(f"anchor _createInstance  : offset {idx}")
    print(f"anchor _classExtras call: offset {call_idx}")

    if args.check:
        return 0

    backup = path.with_suffix(path.suffix + ".prepatch.bak")
    if not backup.exists():
        shutil.copy2(path, backup)
        print(f"backup: {backup.name}")

    # sisipkan definisi sebelum fungsi, lalu panggilan di dalam fungsi
    text = text[:idx] + BLOCK + "\n" + text[idx:]
    text = text.replace(CALL_OLD, CALL_NEW, 1)
    path.write_text(text, encoding="utf-8")
    print(f"dipatch: {path.name} (+{len(text)} byte)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
