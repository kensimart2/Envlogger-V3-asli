.l local ok = pcall(function()
    local r = math.random(1, 1e9)
    local mt = setmetatable({}, {__index = function(_, k) return k * r end})
    assert(mt[7] == 7 * r and mt[-3] == -3 * r)
    local ok2, err = pcall(function() error("e" .. r) end)
    assert(not ok2 and string.find(err, tostring(r), 1, true) ~= nil)
    local co = coroutine.create(function(a) local b = coroutine.yield(a + r) return b * 2 end)
    local _, v1 = coroutine.resume(co, 10)
    assert(v1 == 10 + r)
    local _, v2 = coroutine.resume(co, 5)
    assert(v2 == 10 and coroutine.status(co) == "dead")
    assert(string.sub((string.gsub("abc" .. r, "(%a)(%a)", "%2%1")), 1, 3) == "bac")
    assert(table.isfrozen(table.freeze({1, 2, 3})))
    local w = newproxy(true)
    getmetatable(w).__tostring = function() return "n" .. r end
    assert(tostring(w) == "n" .. r)
    assert(debug.info(1, "l") > 0)
end)
print(ok and "pass" or "dtc").l local ok = pcall(function()
    local r = math.random(1, 1e6)
    local cf = CFrame.new(r, r * 2, r * 3)
    assert(cf.Position.X == r and cf.Position.Y == r * 2 and cf.Position.Z == r * 3)
    local v = Vector3.new(r, 0, 0)
    assert(v:Dot(Vector3.new(0, r, 0)) == 0)
    assert(v:Cross(Vector3.new(0, r, 0)) == Vector3.new(0, 0, r * r))
    local part = Instance.new("Part")
    part.Name = "DTC" .. r
    assert(typeof(part) == "Instance" and part.ClassName == "Part")
    assert(tostring(part) == "Part" and #tostring(part) == 4)
    part:Destroy()
    assert(part.Parent == nil and part.Name == "DTC" .. r)
end)
print(ok and "pass" or "dtc").l local ok = pcall(function()
    local brick = Instance.new("Part")
    brick.Name = "DTCBrick"
    brick.Anchored = true
    brick.Parent = workspace
    task.wait(0.1)
    assert(workspace:FindFirstChild("DTCBrick") == brick)
    brick:Destroy()
    assert(workspace:FindFirstChild("DTCBrick") == nil)
end)
print(ok and "pass" or "dtc").l local function check(name, fn)
    local ok, res = pcall(fn)
    print(name .. ":", (ok and res) and "pass" or "dtc")
end

check("cclosure", function()
    return debug.info(print, "s") == "[C]" and debug.info(task.wait, "s") == "[C]"
end)

check("instance", function()
    return type(game) == "userdata" and typeof(game) == "Instance"
end)

check("metatable", function()
    return getmetatable(game) == "The metatable is locked"
end)

check("wait", function()
    local t = os.clock()
    task.wait(0.3)
    return os.clock() - t >= 0.25
end)

check("error", function()
    local ok, err = pcall(function()
        game:GetService("NonExistentService123")
    end)
    return not ok and tostring(err):find("is not a valid Service name") ~= nil
end)
.l local ok = pcall(function()
    local r = math.random(1, 1e6) / 9
    local model = Instance.new("Model")
    model.Name = "DTC" .. r
    local root = Instance.new("Part")
    root.Name = "Root"
    root.Position = Vector3.new(r, r, r)
    root.Parent = model
    model.PrimaryPart = root
    assert(model.PrimaryPart == root and model:GetPivot().Position.X == r)
    model:PivotTo(CFrame.new(0, r, 0))
    assert(math.abs(root.Position.Y - r) < 1e-3)
    local pivot = model:GetPivot()
    assert(math.abs(pivot.Position.Y - r) < 1e-3)
    assert(root:IsDescendantOf(model) and #model:GetDescendants() == 1)
    assert(model:FindFirstChild("Root") == root)
    assert(root:IsA("BasePart") and root.ClassName == "Part")
    model:Destroy()
    assert(model.Parent == nil and root.Parent == nil)
end)
print(ok and "pass" or "dtc")
.l local ok = pcall(function()
    local r = math.random(1, 1e6) / 3
    local cf = CFrame.new(r, r, r) * CFrame.Angles(r, r, r)
    assert((cf:Inverse() * cf).Position.Magnitude < 1e-5)
    local v3 = Vector3.new(r, r * 2, r * 3)
    assert(math.abs(v3:Dot(v3) - v3.Magnitude * v3.Magnitude) < 1e-3)
    local c3 = Color3.fromHSV(r % 1, 1, 1)
    assert(math.abs(c3:ToHSV() - (r % 1)) < 1e-4)
    local ti = TweenInfo.new(r)
    assert(typeof(ti) == "TweenInfo" and ti.Time == r)
    assert(game:GetService("RunService"):IsClient())
end)
print(ok and "pass" or "dtc")

.l local ok = pcall(function()
    local r = math.random(1, 1e6) / 7
    local u2 = UDim2.fromScale(r, r * 2)
    assert(u2.X.Scale == r and u2.Y.Scale == r * 2)
    local ns = NumberSequence.new(NumberSequenceKeypoint.new(0, r))
    assert(typeof(ns) == "NumberSequence" and ns.Keypoints[1].Value == r)
    local ray = Ray.new(Vector3.new(r, 0, 0), Vector3.new(0, r, 0))
    assert(typeof(ray) == "Ray" and ray.Origin.X == r and ray.Direction.Y == r)
    local rect = Rect.new(r, r, r * 2, r * 2)
    assert(typeof(rect) == "Rect" and rect.Min.X == r and rect.Width == r)
    assert(typeof(Enum.Material.Plastic) == "EnumItem" and Enum.Material.Plastic.Value > 0)
end)
print(ok and "pass" or "dtc").l local ok = pcall(function()
    local r = math.random(1, 1e6) / 5
    local folder = Instance.new("Folder")
    folder.Name = "DTC" .. r
    local part = Instance.new("Part")
    part.Name = "Child"
    part.Size = Vector3.new(r, r, r)
    part.Parent = folder
    assert(folder:FindFirstChild("Child") == part and part.Parent == folder)
    assert(part:IsA("BasePart") and part:IsDescendantOf(folder))
    local n = 0
    for _, v in ipairs(folder:GetChildren()) do n += 1 end
    assert(n == 1 and #folder:GetChildren() == 1)
    folder:SetAttribute("Val", r)
    assert(folder:GetAttribute("Val") == r and folder:GetAttributes().Val == r)
    folder:AddTag("DTC")
    assert(folder:HasTag("DTC") and not folder:HasTag("Nope"))
    folder:Destroy()
    assert(not folder:IsDescendantOf(game) and part.Parent == nil)
end)
print(ok and "pass" or "dtc") .l local ok = pcall(function()
    local r = math.random(1, 1e6) / 9
    local model = Instance.new("Model")
    model.Name = "DTC" .. r
    local root = Instance.new("Part")
    root.Name = "Root"
    root.Position = Vector3.new(r, r, r)
    root.Parent = model
    model.PrimaryPart = root
    assert(model.PrimaryPart == root and model:GetPivot().Position.X == r)
    model:PivotTo(CFrame.new(0, r, 0))
    assert(math.abs(root.Position.Y - r) < 1e-3)
    local pivot = model:GetPivot()
    assert(math.abs(pivot.Position.Y - r) < 1e-3)
    assert(root:IsDescendantOf(model) and #model:GetDescendants() == 1)
    assert(model:FindFirstChild("Root") == root)
    assert(root:IsA("BasePart") and root.ClassName == "Part")
    model:Destroy()
    assert(model.Parent == nil and root.Parent == nil)
end)
print(ok and "pass" or "dtc")
.l ```lua
local a = true
local b = getgenv
local c = debug
local d = c and c.getinfo
local e = c and (c.getupvalue or c.getupvalues)
local f = getmetatable
local g = iscclosure

if not b or not d then
    a = false
else
    local h = b()
    if f(h) and (f(h).__index or f(h).__newindex or f(h).__metatable) then
        a = false
    end
    local k = d(b)
    if not k or k.what ~= "C" or k.source ~= "=[C]" then
        a = false
    end
    if g and not g(b) then
        a = false
    end
    if e then
        local l, m = pcall(e, b, 1)
        if l and m ~= nil then
            a = false
        end
    end
    local x = "_t"
    h[x] = 1
    if rawget(h, x) ~= 1 then
        a = false
    end
    h[x] = nil
end

print(a and "pass" or "fail")
```

.l local ok = pcall(function()
    local Workspace = game:GetService("Workspace")
    local Lighting = game:GetService("Lighting")
    local Players = game:GetService("Players")
    assert(Workspace.CurrentCamera ~= nil)
    assert(Workspace.CurrentCamera.CameraType ~= nil)
    assert(type(Workspace.Gravity) == "number" and Workspace.Gravity > 0)
    assert(Lighting:FindFirstChildOfClass("Sky") or true)
    assert(type(Lighting.ClockTime) == "number")
    assert(type(Lighting.Brightness) == "number")
    local lp = Players.LocalPlayer
    local pg = lp:FindFirstChild("PlayerGui")
    assert(pg and pg:IsA("PlayerGui"))
    assert(#pg:GetChildren() >= 1)
    local cam = Workspace.CurrentCamera
    assert(cam.CFrame.Position.Magnitude < math.huge)
    assert(type(cam.FieldOfView) == "number" and cam.FieldOfView > 0)
    assert(game:IsLoaded())
    assert(Workspace:FindFirstChildOfClass("Terrain") ~= nil)
end)
print(ok and "pass" or "dtc")

.l local part = Instance.new("Part")

local ok, result = pcall(function()
    part.Name = "ForestTest"

    assert(part.Name == "ForestTest")
    assert(part:IsA("BasePart"))
    assert(typeof(part.Position) == "Vector3")

    return true
end)

part:Destroy()

print(ok and "ud" or "dtc", not ok and tostring(result) or "")

.l local TextChatService = game:GetService("TextChatService")

local success = pcall(function()
    local channels = TextChatService:WaitForChild("TextChannels")
    local general = channels:WaitForChild("RBXGeneral")

    general:DisplaySystemMessage("1")
end)

if not success then
    kick()
end


local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local detections = {}

local function detect(reason)
    if detections[reason] then return end
    detections[reason] = true
    warn("[AntiTamper] DETECTED:", reason)
end

local function monitor(object, properties, prefix)
    for _, property in ipairs(properties) do
        local ok, original = pcall(function()
            return object[property]
        end)

        if ok then
            object:GetPropertyChangedSignal(property):Connect(function()
                local success, current = pcall(function()
                    return object[property]
                end)

                if success and current ~= original then
                    detect(prefix .. "." .. property)
                end
            end)
        end
    end
end

-- Lighting
monitor(Lighting, {
    "Brightness",
    "ClockTime",
    "Ambient",
    "OutdoorAmbient",
    "GlobalShadows",
    "FogEnd",
    "FogStart",
    "ExposureCompensation",
    "GeographicLatitude"
}, "Lighting")

-- Workspace
monitor(Workspace, {
    "Gravity",
    "FallenPartsDestroyHeight"
}, "Workspace")

-- Sound
monitor(SoundService, {
    "Volume",
    "RespectFilteringEnabled"
}, "SoundService")

-- Sky and lighting effects
local function monitorLightingChild(child)
    if child:IsA("Sky") then
        monitor(child, {
            "SkyboxBk",
            "SkyboxDn",
            "SkyboxFt",
            "SkyboxLf",
            "SkyboxRt",
            "SkyboxUp",
            "StarCount",
            "SunAngularSize",
            "MoonAngularSize"
        }, "Sky")
    elseif child:IsA("Atmosphere") then
        monitor(child, {
            "Density",
            "Offset",
            "Color",
            "Decay",
            "Glare",
            "Haze"
        }, "Atmosphere")
    elseif child:IsA("PostEffect") then
        monitor(child, {"Enabled"}, child.Name)
    end
end

for _, child in ipairs(Lighting:GetChildren()) do
    monitorLightingChild(child)
end

Lighting.ChildAdded:Connect(monitorLightingChild)

-- Camera
local function monitorCamera(camera)
    monitor(camera, {
        "FieldOfView",
        "CameraType",
        "CameraSubject"
    }, "Camera")
end

if Workspace.CurrentCamera then
    monitorCamera(Workspace.CurrentCamera)
end

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if Workspace.CurrentCamera then
        monitorCamera(Workspace.CurrentCamera)
    end
end)

-- GUI
local function monitorGui(gui)
    if gui:IsA("ScreenGui") then
        monitor(gui, {
            "Enabled",
            "DisplayOrder",
            "IgnoreGuiInset",
            "ResetOnSpawn"
        }, "PlayerGui." .. gui.Name)
    end
end

local function setupPlayer(player)
    local function setupCharacter(character)
        local humanoid = character:WaitForChild("Humanoid", 10)

        if humanoid then
            monitor(humanoid, {
                "WalkSpeed",
                "JumpPower",
                "HipHeight",
                "MaxHealth"
            }, "Humanoid." .. player.Name)
        end
    end

    player.CharacterAdded:Connect(setupCharacter)

    if player.Character then
        setupCharacter(player.Character)
    end

    local gui = player:WaitForChild("PlayerGui", 10)

    if gui then
        for _, child in ipairs(gui:GetChildren()) do
            monitorGui(child)
        end

        gui.ChildAdded:Connect(monitorGui)
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

Players.PlayerAdded:Connect(setupPlayer)

-- Environment integrity
local originals = {
    type = type,
    tostring = tostring,
    pcall = pcall,
    pairs = pairs,
    ipairs = ipairs
}

task.spawn(function()
    while task.wait(1) do
        for name, original in pairs(originals) do
            if _G[name] ~= original then
                detect("Environment." .. name)
            end
        end
    end
end)

print("[AntiTamper] Extended monitoring initialized")


local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local detections = {}

local function detect(reason)
    if detections[reason] then return end
    detections[reason] = true
    warn("[AntiTamper] DETECTED:", reason)
end

local function monitor(object, properties, prefix)
    for _, property in ipairs(properties) do
        local ok, original = pcall(function()
            return object[property]
        end)

        if ok then
            object:GetPropertyChangedSignal(property):Connect(function()
                local success, current = pcall(function()
                    return object[property]
                end)

                if success and current ~= original then
                    detect(prefix .. "." .. property)
                end
            end)
        end
    end
end

-- Lighting
monitor(Lighting, {
    "Brightness",
    "ClockTime",
    "Ambient",
    "OutdoorAmbient",
    "GlobalShadows",
    "FogEnd",
    "FogStart",
    "ExposureCompensation",
    "GeographicLatitude"
}, "Lighting")

-- Workspace
monitor(Workspace, {
    "Gravity",
    "FallenPartsDestroyHeight"
}, "Workspace")

-- Sound


-- Sky and lighting effects
local function monitorLightingChild(child)
    if child:IsA("Sky") then
        monitor(child, {
            "SkyboxBk",
            "SkyboxDn",
            "SkyboxFt",
            "SkyboxLf",
            "SkyboxRt",
            "SkyboxUp",
            "StarCount",
            "SunAngularSize",
            "MoonAngularSize"
        }, "Sky")
    elseif child:IsA("Atmosphere") then
        monitor(child, {
            "Density",
            "Offset",
            "Color",
            "Decay",
            "Glare",
            "Haze"
        }, "Atmosphere")
    elseif child:IsA("PostEffect") then
        monitor(child, {"Enabled"}, child.Name)
    end
end

for _, child in ipairs(Lighting:GetChildren()) do
    monitorLightingChild(child)
end

Lighting.ChildAdded:Connect(monitorLightingChild)

-- Camera
local function monitorCamera(camera)
    monitor(camera, {
        "FieldOfView",
        "CameraType",
        "CameraSubject"
    }, "Camera")
end

if Workspace.CurrentCamera then
    monitorCamera(Workspace.CurrentCamera)
end

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    if Workspace.CurrentCamera then
        monitorCamera(Workspace.CurrentCamera)
    end
end)

-- GUI
local function monitorGui(gui)
    if gui:IsA("ScreenGui") then
        monitor(gui, {
            "Enabled",
            "DisplayOrder",
            "IgnoreGuiInset",
            "ResetOnSpawn"
        }, "PlayerGui." .. gui.Name)
    end
end

local function setupPlayer(player)
    local function setupCharacter(character)
        local humanoid = character:WaitForChild("Humanoid", 10)

        if humanoid then
            monitor(humanoid, {
                "WalkSpeed",
                "JumpPower",
                "HipHeight",
                "MaxHealth"
            }, "Humanoid." .. player.Name)
        end
    end

    player.CharacterAdded:Connect(setupCharacter)

    if player.Character then
        setupCharacter(player.Character)
    end

    local gui = player:WaitForChild("PlayerGui", 10)

    if gui then
        for _, child in ipairs(gui:GetChildren()) do
            monitorGui(child)
        end

        gui.ChildAdded:Connect(monitorGui)
    end
end

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

Players.PlayerAdded:Connect(setupPlayer)

-- Environment integrity
local originals = {
    type = type,
    tostring = tostring,
    pcall = pcall,
    pairs = pairs,
    ipairs = ipairs
}

task.spawn(function()
    while task.wait(1) do
        for name, original in pairs(originals) do
            if _G[name] ~= original then
                detect("Environment." .. name)
            end
        end
    end
end)

print("[AntiTamper] Extended monitoring initialized")
.l local Players = game:GetService("Players")

local function fingerprint()
    local hash = 0

    for _, player in ipairs(Players:GetPlayers()) do
        for i = 1, #player.Name do
            hash = (hash + string.byte(player.Name, i) * 8) % 2147483647
        end
    end

    return hash
end

local original = fingerprint()

local function detect()
    return fingerprint() ~= original
end

Players.PlayerAdded:Connect(function()
    original = fingerprint()
end)

Players.PlayerRemoving:Connect(function()
    original = fingerprint()
end)

if detect() then
    warn("[AntiTamper] DETECTED")
end

print("[AntiTamper] Fingerprint:", original)

.l local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")

local function fingerprint()
    local data = {}

    -- Players
    for _, p in ipairs(Players:GetPlayers()) do
        data[#data + 1] = p.UserId
        data[#data + 1] = p.Name
        data[#data + 1] = p.DisplayName

        local char = p.Character
        data[#data + 1] = char and #char:GetChildren() or 0
    end

    -- Lighting / Sky
    data[#data + 1] = Lighting.ClockTime
    data[#data + 1] = Lighting.Brightness
    data[#data + 1] = tostring(Lighting.Ambient)

    local sky = Lighting:FindFirstChildOfClass("Sky")
    data[#data + 1] = sky and sky.SkyboxBk or "NoSky"

    -- Workspace
    data[#data + 1] = Workspace.Gravity
    data[#data + 1] = Workspace.FallenPartsDestroyHeight

    -- Camera
    local camera = Workspace.CurrentCamera
    if camera then
        data[#data + 1] = camera.FieldOfView
        data[#data + 1] = tostring(camera.CameraType)
    end

    -- GUI
    local player = Players.LocalPlayer
    if player then
        local gui = player:FindFirstChildOfClass("PlayerGui")

        if gui then
            for _, item in ipairs(gui:GetChildren()) do
                data[#data + 1] = item.Name
                data[#data + 1] = item.ClassName
                data[#data + 1] = tostring(item.Enabled)
            end
        end
    end



    return table.concat(data, "|")
end

local original = fingerprint()

local function detect()
    local current = fingerprint()

    if current ~= original then
        warn("[AntiTamper] WORLD STATE CHANGED")
        return true
    end

    return false
end

print("[AntiTamper] World fingerprint initialized")

return detect

.l local function unixtask()
    local t = task
    if type(t) ~= "table" or type(t.spawn) ~= "function" or type(t.wait) ~= "function" then
        return false
    end

do local c=os.clock()task.wait(.5)if os.clock()-c<.4 then while true do end end end

    local ran = false
    local co = t.spawn(function() ran = true end)
    if type(co) ~= "thread" or not ran then return false end
    local yielded = false
    t.spawn(function() t.wait(0); yielded = true end)
    t.wait(0)
    if not yielded then return false end

    local nested = false
    t.spawn(function()
        local co2 = coroutine.create(function() nested = true end)
        t.spawn(co2)
    end)
    t.wait(0)
    if not nested then return false end

    return true
end

if unixtask() then
    print("pass")
else
    print("dtc")
end

.l local Players = game:GetService("Players")

local function fingerprint()
    local hash = 0

    for _, player in ipairs(Players:GetPlayers()) do
        for i = 1, #player.Name do
            hash = (hash + string.byte(player.Name, i) * 8) % 2147483647
        end
    end

    return hash
end

local original = fingerprint()

local function detect()
    return fingerprint() ~= original
end

Players.PlayerAdded:Connect(function()
    original = fingerprint()
end)

Players.PlayerRemoving:Connect(function()
    original = fingerprint()
end)

if detect() then
    warn("[AntiTamper] DETECTED")
end

print("[AntiTamper] Fingerprint:", original)

.l local plr = game.Players.LocalPlayer
local plr_2 = game.Players:GetChildren()[1]

if plr ~= plr_2 then
    return print'dtc'
end

.l local plr = game.Players.LocalPlayer
local plr_2 = game.Players:GetChildren()[1]

local char = plr.Character
local char_2 = workspace:FindFirstChild(plr.Name)
local char_3 = workspace[plr.Name]

if char ~= char then return print'dtc: char ~= char' end
if char ~= char_2 then return print'dtc: char ~= char_2' end
if char ~= char_3 then return print'dtc: char ~= char_3' end

if char_2 ~= char then return print'dtc: char_2 ~= char' end
if char_2 ~= char_2 then return print'dtc: char_2 ~= char_2' end
if char_2 ~= char_3 then return print'dtc: char_2 ~= char_3' end

if char_3 ~= char then return print'dtc: char_3 ~= char' end
if char_3 ~= char_2 then return print'dtc: char_3 ~= char_2' end
if char_3 ~= char_3 then return print'dtc: char_3 ~= char_3' end

if char_4 ~= char then return print'dtc: char_4 ~= char' end
if char_4 ~= char_2 then return print'dtc: char_4 ~= char_2' end
if char_4 ~= char_3 then return print'dtc: char_4 ~= char_3' end
print'pass'

-- Smile Hub Obfuscator Anti Tamper

local rawGet = rawget
local setMetatable = setmetatable
local getMetatable = getmetatable
local rawEqual = rawequal
local pCall = pcall
local toString = tostring
local bitOperations = bit32
local stringLib = string
local mathLib = math
local tableLib = table
local typeOf = type
local setFEnv = setfenv
local getFEnv = getfenv
local loadString = loadstring
local ipairsFunc = ipairs
local selectFunc = select
local rawLen = rawlen
local typeOfInstance = typeof
local debugLib = debug
local dummyString = 'mmmmm'
local identityFunc = (function(value) return value + 0 end)(1)
local floorValueA = mathLib.floor(373.0)
local floorValueB = mathLib.floor(283.0)
local constantValue = 5639
local xorValue = bitOperations.bxor(57, 17)
local mmmString = 'mmm'
local floorValueC = mathLib.floor(879.0)
local xorData = {179, 177, 170, 181, 162, 183, 166, 172, 161, 165}
local decodedData = {}

for index = 1, #xorData do
    decodedData[index] = stringLib.char(bitOperations.bxor(xorData[index], 195))
end

local waterMark = tableLib.concat(decodedData)

local function getObfuscatedKeyA()
    local data = {43, 206, 106, 103, 231, 224, 160, 98, 52, 92, 216, 115, 196, 179, 253, 170, 29, 114, 165, 83, 131, 7, 122, 41, 127, 160, 46, 50, 83, 14, 62, 113, 151, 108, 149, 244, 201, 159, 144}
    local key = {220, 229, 160, 45, 109, 139, 137, 97}
    local state = {}
    for i = 0, 255 do
        state[i] = i
    end
    local j = 0
    for i = 0, 255 do
        j = (j + state[i] + key[(i % #key) + 1]) % 256
        state[i], state[j] = state[j], state[i]
    end
    local i = 0
    local k = 0
    local result = {}
    for index = 1, #data do
        i = (i + 1) % 256
        k = (k + state[i]) % 256
        state[i], state[k] = state[k], state[i]
        result[index] = bitOperations.bxor(data[index], state[(state[i] + state[k]) % 256])
    end
    return result
end

local function getObfuscatedKeyB()
    local data = {154, 38, 169, 206, 15, 143, 226, 175, 36, 63, 169, 104, 90, 100, 120, 171, 251, 56, 76, 60, 128, 19, 41, 27, 64, 72, 149, 109, 190, 58, 81, 86}
    local key = {163, 16, 190, 199, 228, 253, 73, 39}
    local state = {}
    for i = 0, 255 do
        state[i] = i
    end
    local j = 0
    for i = 0, 255 do
        j = (j + state[i] + key[(i % #key) + 1]) % 256
        state[i], state[j] = state[j], state[i]
    end
    local i = 0
    local k = 0
    local result = {}
    for index = 1, #data do
        i = (i + 1) % 256
        k = (k + state[i]) % 256
        state[i], state[k] = state[k], state[i]
        result[index] = bitOperations.bxor(data[index], state[(state[i] + state[k]) % 256])
    end
    return result
end

local checkIO = (rawGet(_G, 'io') == nil and mathLib.floor(210.0) or 0)
local checkDump = (rawGet(stringLib, 'dump') == nil and (function() return 39 end)() or 0)
local checkNewProxy = (typeOf(rawGet(_G, 'newproxy')) == 'function' and (bitOperations.bxor(177, 0xA5)) or 0)
local className = (function() local success, value = pCall(function() return typeOf(rawGet(game, 'ClassName')) end) return success and value or '' end)()
local stringCheck = (className == 'string' and (function() return 151 end)() or 0)
local instanceTableCheck = (typeOf(rawGet(_G, 'Instance')) == 'table' and mathLib.floor(183.0) or 0)
local timeNow = (function() local success, value = pCall(function() return os.time() end) return success and (value or 0) or 0 end)()
local timeCheck = (timeNow > 1700000000 and (function() return 23 end)() or 0)
local builtInsCheck = (rawGet(_G, '__builtins__') == nil and rawGet(_G, '__name__') == nil and (50 + 134) or 0)
local utf8Check = (typeOf(rawGet(_G, 'utf8')) == 'table' and (73 + 138) or 0)
local pCallCheck = (rawEqual(pCall, pcall) and (bitOperations.bxor(242, 0xA5)) or 0)
local toStringCheck = (rawEqual(toString, tostring) and (bitOperations.bxor(5, 0xA5)) or 0)
local ipairsCheck = (rawEqual(ipairsFunc, ipairs) and (bitOperations.bxor(35, 0xA5)) or 0)
local selectCheck = (rawEqual(selectFunc, select) and mathLib.floor(37.0) or 0)
local rawGetCheck = (rawEqual(rawGet, rawget) and (function() return 50 end)() or 0)
local setMetaCheck = (rawEqual(setMetatable, setmetatable) and (bitOperations.bxor(163, 0xA5)) or 0)
local gameCheck = (typeOf(game) == 'userdata' and (bitOperations.bxor(44, 0xA5)) or 0)
local workspaceCheck = (typeOf(workspace) == 'userdata' and mathLib.floor(98.0) or 0)
local instanceCheck = ((typeOfInstance and typeOfInstance(game) == 'Instance') and (bitOperations.bxor(235, 0xA5)) or 0)
local tickNow = (function() local success, value = pCall(tick) return success and (value or 0) or 0 end)()
local tickCheck = (tickNow > 1000000000 and mathLib.floor(121.0) or 0)
local clockNow = (function() local success, value = pCall(os.clock) return success and (value or -1) or -1 end)()
local clockCheck = (clockNow >= 0 and (2 + 91) or 0)
local floatHugeCheck = (mathLib.huge > mathLib.floor(mathLib.huge - 1) and (function() return 137 end)() or 0)
local xorIdentityCheck = (bitOperations.bxor(57005, 57005) == 0 and (function() return 134 end)() or 0)
local bitMaskCheck = (bitOperations.band(255, 15) == 15 and (function() return 197 end)() or 0)
local floorMathCheck = (mathLib.floor(1.9) == 1 and (37 + 7) or 0)
local stringByteCheck = (stringLib.byte('A') == 65 and (function() return 205 end)() or 0)
local coroutineCheck = (typeOf(coroutine.wrap) == 'function' and (98 + 45) or 0)
local formatCheck = (stringLib.format('%d', 1) == '1' and (99 + 136) or 0)
local typeOfCheck = (typeOf(typeOfInstance) == 'function' and mathLib.floor(16.0) or 0)
local enumCheck = (typeOf(rawGet(_G, 'Enum')) == 'userdata' and (98 + 59) or 0)
local getGEnvCheck = (typeOf(rawGet(_G, 'getgenv')) == 'function' and (bitOperations.bxor(213, 0xA5)) or 0)
local getFEnvCheck = (typeOf(rawGet(_G, 'getfenv')) == 'function' and (function() return 101 end)() or 0)
local setFEnvCheck = (typeOf(rawGet(_G, 'setfenv')) == 'function' and (102 + 21) or 0)
local traceBackCheck = (typeOf(debugLib and debugLib.traceback) == 'function' and (function() return 22 end)() or 0)

local function bxorAll(...)
    local args = {...}
    local result = 0
    for i = 1, #args do
        result = bitOperations.bxor(result, args[i])
    end
    return result
end

local totalVerificationSum = bxorAll(
    checkIO, checkDump, checkNewProxy, stringCheck, instanceTableCheck, timeCheck,
    builtInsCheck, utf8Check, pCallCheck, toStringCheck, ipairsCheck, selectCheck,
    rawGetCheck, setMetaCheck, gameCheck, workspaceCheck, instanceCheck, tickCheck,
    clockCheck, floatHugeCheck, xorIdentityCheck, bitMaskCheck, floorMathCheck,
    stringByteCheck, coroutineCheck, formatCheck, typeOfCheck, enumCheck,
    getGEnvCheck, getFEnvCheck, setFEnvCheck, traceBackCheck
)

local keySegmentA = {126, 75, 15, 46, 32, 86, 150, 30}
local keySegmentB = {219, 247, 252, 32, 229, 228, 164, 114}
local keySegmentC = {109, 23, 207, 251, 156, 78, 77, 250}
local keySegmentD = {93, 243, 173, 146, 58, 119, 204, 87}
local baseValueA = (39 + 113)
local baseValueB = (function() return 86 end)()
local baseValueC = (50 + 33)
local baseValueD = (function() return 99 end)()
local transformedKeyA = bitOperations.bxor(baseValueA, (totalVerificationSum == 230 and (function() return 37 end)() or 0))
local transformedKeyB = bitOperations.bxor(baseValueB, (totalVerificationSum == 230 and (bitOperations.bxor(232, 0xA5)) or 0))
local transformedKeyC = bitOperations.bxor(baseValueC, (totalVerificationSum == 230 and (18 + 82) or 0))
local transformedKeyD = bitOperations.bxor(baseValueD, (totalVerificationSum == 230 and (function() return 94 end)() or 0))
local finalKey = {}

for i = 1, 32 do
    local offset = (i - 1) % 4 + 1
    if offset == 1 then finalKey[i] = bitOperations.bxor(keySegmentA[((i - 1) // 4) + 1], transformedKeyA) end
    if offset == 2 then finalKey[i] = bitOperations.bxor(keySegmentB[((i - 1) // 4) + 1], transformedKeyB) end
    if offset == 3 then finalKey[i] = bitOperations.bxor(keySegmentC[((i - 1) // 4) + 1], transformedKeyC) end
    if offset == 4 then finalKey[i] = bitOperations.bxor(keySegmentD[((i - 1) // 4) + 1], transformedKeyD) end
end

local encryptedData = {241, 56, 14, 208, 220, 59, 227, 115, 188, 61, 136}
local dataIndexTable = {1}
local masterData = {encryptedData}
local processedData = {}
local counter = 0

for i = 1, 1 do
    local index = dataIndexTable[i]
    local target = masterData[index]
    local xorKey = ((index - 1) * 13 + 19) % 256
    for j = 1, #target do
        counter = counter + 1
        processedData[counter] = bitOperations.bxor(target[j], xorKey)
    end
end

local function decryptStream(data, key)
    local stream = {}
    for i = 0, 255 do
        stream[i] = i
    end
    local j = 0
    for i = 0, 255 do
        j = (j + stream[i] + key[(i % #key) + 1]) % 256
        stream[i], stream[j] = stream[j], stream[i]
    end
    local i = 0
    local k = 0
    local decrypted = {}
    for index = 1, #data do
        i = (i + 1) % 256
        k = (k + stream[i]) % 256
        stream[i], stream[k] = stream[k], stream[i]
        decrypted[index] = bitOperations.bxor(data[index], stream[(stream[i] + stream[k]) % 256])
    end
    return decrypted
end

if totalVerificationSum == 230 then
    local decryptedBytes = decryptStream(processedData, finalKey)
    for i = 1, #finalKey do
        finalKey[i] = 0
    end
    local partA = {}
    for i = 1, mathLib.min((210 + 174), #decryptedBytes) do
        partA[i] = stringLib.char(decryptedBytes[i])
    end
    local partB = {}
    for i = mathLib.min((335 + 49), #decryptedBytes) + 1, #decryptedBytes do
        partB[i - mathLib.min((bitOperations.bxor(293, 0xA5)), #decryptedBytes)] = stringLib.char(decryptedBytes[i])
    end
    local finalScript = tableLib.concat(partA) .. tableLib.concat(partB)
    local loadedFunc, errorMsg = loadString(finalScript)
    if loadedFunc then
        setFEnv(loadedFunc, getFEnv())
        pCall(loadedFunc)
    end
else
    local msg = 'evironment check failed'
    pCall(print, msg)
    pCall(warn, msg)
    pCall(print, stringLib.rep('-', 40))
end

print("pass")

.l if game.Players:GetChildren()[2] == nil then print'only 1 plr on the server aka the local player' end

--// GongService Test Suite
--// Output: PASS / FAIL only

local Tests = {}

local function test(name, callback)
    local ok, result = pcall(callback)
    print((ok and result ~= false and "PASS" or "FAIL") .. " | GongService | " .. name)
end

local function getService()
    return game:GetService("GongService")
end

--// 1. Service retrieval
test("GetService", function()
    return getService() ~= nil
end)

test("FindService", function()
    local service = game:FindService("GongService")
    return service ~= nil
end)

--// 2. Class identity
test("ClassName", function()
    return getService().ClassName == "GongService"
end)

test("IsA GongService", function()
    return getService():IsA("GongService")
end)

test("IsA Instance", function()
    return getService():IsA("Instance")
end)

test("Name", function()
    return getService().Name == "GongService"
end)

--// 3. Singleton behavior
test("Singleton identity", function()
    return game:GetService("GongService") == game:GetService("GongService")
end)

--// 4. Instance properties
test("Archivable", function()
    return type(getService().Archivable) == "boolean"
end)

test("Attributes", function()
    return type(getService():GetAttributes()) == "table"
end)

test("GetChildren", function()
    return type(getService():GetChildren()) == "table"
end)

test("GetDescendants", function()
    return type(getService():GetDescendants()) == "table"
end)

test("GetFullName", function()
    return type(getService():GetFullName()) == "string"
end)

--// 5. Instance methods
test("FindFirstChild", function()
    return getService():FindFirstChild("__GongService_Test_Missing") == nil
end)

test("FindFirstChildOfClass", function()
    return getService():FindFirstChildOfClass("Folder") == nil
        or typeof(getService():FindFirstChildOfClass("Folder")) == "Instance"
end)

test("FindFirstChildWhichIsA", function()
    return getService():FindFirstChildWhichIsA("Folder") == nil
        or typeof(getService():FindFirstChildWhichIsA("Folder")) == "Instance"
end)

test("GetAttribute", function()
    return getService():GetAttribute("__GongService_Test_Missing") == nil
end)

test("GetTags", function()
    return type(getService():GetTags()) == "table"
end)

test("HasTag", function()
    return type(getService():HasTag("__GongService_Test_Tag")) == "boolean"
end)

test("IsDescendantOf", function()
    return type(getService():IsDescendantOf(game)) == "boolean"
end)

test("IsAncestorOf", function()
    return type(getService():IsAncestorOf(game)) == "boolean"
end)

--// 6. Signals
test("AncestryChanged", function()
    return typeof(getService().AncestryChanged) == "RBXScriptSignal"
end)

test("AttributeChanged", function()
    return typeof(getService().AttributeChanged) == "RBXScriptSignal"
end)

test("ChildAdded", function()
    return typeof(getService().ChildAdded) == "RBXScriptSignal"
end)

test("ChildRemoved", function()
    return typeof(getService().ChildRemoved) == "RBXScriptSignal"
end)

test("DescendantAdded", function()
    return typeof(getService().DescendantAdded) == "RBXScriptSignal"
end)

test("DescendantRemoving", function()
    return typeof(getService().DescendantRemoving) == "RBXScriptSignal"
end)

test("Destroying", function()
    return typeof(getService().Destroying) == "RBXScriptSignal"
end)

test("Changed", function()
    return typeof(getService().Changed) == "RBXScriptSignal"
end)

--// 7. Property signals
test("GetPropertyChangedSignal", function()
    return typeof(getService():GetPropertyChangedSignal("Name")) == "RBXScriptSignal"
end)

test("GetAttributeChangedSignal", function()
    return typeof(getService():GetAttributeChangedSignal("__GongService_Test")) == "RBXScriptSignal"
end)

--// 8. Newer Instance APIs
test("QueryDescendants", function()
    return type(getService():QueryDescendants("*")) == "table"
end)

test("GetStyled", function()
    local result = getService():GetStyled("Name")
    return result == nil or type(result) == "string"
end)

test("GetStyledPropertyChangedSignal", function()
    return typeof(getService():GetStyledPropertyChangedSignal("Name")) == "RBXScriptSignal"
end)

test("IsPropertyModified", function()
    return type(getService():IsPropertyModified("Name")) == "boolean"
end)

--// 9. Lowercase aliases
test("className", function()
    return getService().className == "GongService"
end)

test("isA", function()
    return getService():isA("Instance")
end)

test("getChildren", function()
    return type(getService():getChildren()) == "table"
end)

test("findFirstChild", function()
    return getService():findFirstChild("__GongService_Test_Missing") == nil
end)

--// 10. Non-creatable validation
test("Instance.new rejected", function()
    local ok = pcall(function()
        Instance.new("GongService")
    end)

    return not ok
end)

print("GongService tests completed")

.l ```
if not pcall(function()
    Instance.new("CylindricalConstraint").Attachment0 = Instance.new("Attachment")
end) then
    while true do error()
    end
end
print('omg')
```

.l local model = Instance.new("Model")
local part = Instance.new("Part")
part.Name = "Target"
part.Parent = model
local ref = Instance.new("ObjectValue")
ref.Name = "Reference"
ref.Value = part
ref.Parent = model
local clone = model:Clone()
local clonedPart = clone:FindFirstChild("Target")
local clonedref = clone:FindFirstChild("Reference")
if clonedRef.Value == clonedPart and clonedRef.Value ~= part then
    print("pass")
else
    print("fail")
end
model:Destroy()
clone:Destroy()

.l
```lua
local HttpService = game:GetService("HttpService")

local GROUP_ID = 127081
local USER_ID = 1432423

local response = game:HttpGet(
    string.format("https://groups.roblox.com/v2/users/%d/groups/roles", USER_ID)
)

local data = HttpService:JSONDecode(response)

local inGroup = false
for _, entry in ipairs(data.data) do
    if entry.group.id == GROUP_ID then
        inGroup = true
        break
    end
end

if inGroup then
    print("boo")
else
    print("yay")
end
```.l local yo = "31313SONSONdideidiedieideideidiaefğoaefoaeı*fI9FI*9AWJFIAIJPFAEJFIJPAEFIJPAEIJPFAEIJPFIJPAESODI*QI*DQI*9WRI*9E1328U0FEWQIJOFFUO8FPOEWFIJPEWFIJPIJPFADFAFADJOFGIUADGFADFOOADFGVŞOADFSHQEŞQE80c#>#>#>#>k-rid#>#>#>???er-??????????>#ÆÆ\İ@€ÆÆ€İ]İÆÆ€Æ€|Æ|ß~ßVŞC¨@€\>#İ\$>#İ$>#}$>#İ}?!?!?!"
local son = false
local logservice = game:GetService("LogService")
local lmao = logservice.MessageOut:Connect(function(message)
    if string.find(message, yo, 1, true) then
        son = true
    end
end)
local bro = false
if typeof(printidentity) == "function" then
    bro = pcall(printidentity, yo)
end
task.wait(0.15)
lmao:Disconnect()
if bro and son then
    print'ud'
else
    print'dtc'
end

.l ```lua
local G={}
local t,pc,xp,gf,gm,di,tw,bx,pr,oc=type,pcall,xpcall,getfenv,getmetatable,debug.info,task.wait,bit32.bxor,print,os.clock
local LP=game:GetService("Players").LocalPlayer
local RE,RF=Instance.new("RemoteEvent"),Instance.new("RemoteFunction")
local FS,IS=RE.FireServer,RF.InvokeServer
RE:Destroy()RF:Destroy()
local function mm()local a,b xp(function()return(game::any):_X_()end,function()a=di(2,"f")end)xp(function()return(game::any)._X_ end,function()b=di(2,"f")end)return a,b end
local BNC,BIX=mm()
local tok,bad=0x4F2A,false
local function ai(x)local a,b,c=bx(x,0xA55A),0,1 while c>0 do if c==1 then b=bx(a,0x3C3C)c=b%2==0 and 2 or 3 elseif c==2 then a=bx(b,0x1234)c=4 elseif c==3 then a=bx(b,0x5678)c=4 else c=0 end end return a end
local function chk()
local t0,e0,e1=oc(),gf(0),gf(1)
if e0~=e1 or gm(e0)or gm(e1)or not pc(function()for k in e1 do if k=="_G"then error()end end end)then return false end
for _,f in{t,pc,xp,gf,gm,di,tw,bx,pr,oc,FS,IS,warn,error,loadstring,require,setfenv,setmetatable,rawget,rawset,rawequal,tostring,tonumber,select,unpack,string.dump,string.char,string.byte,table.insert,table.remove,hookfunction,hookmetamethod,newcclosure,replaceclosure,getgenv,getrenv,getsenv,getgc,getinstances,getnilinstances,getconnections,firesignal,fireclickdetector,firetouchinterest,checkcaller,islclosure,iscclosure,clonefunction,restorefunction}do
if f~=nil then local s,n,l=di(f,"snl")if t(f)~="function"or s~="[C]"or t(n)~="string"or l~=-1 or pc(di,f,1)then return false end end
end
local nc,ix=mm()
return di(ai,"s")~="[C]"and di(ai,"l")~=-1 and nc==BNC and ix==BIX and(ai(0x1337)==0x993B or ai(0x1337)==0xDD7F)and(oc()-t0)<=.25
end
function G.Audit()if not chk()then bad=true tok=bx(tok,0xFFFF)pr("dtc")else pr("passed")end return bad and 0 or tok end
function G.StartWatchdog(cb)task.spawn(function()while tw(2.5)do if G.Audit()==0 then if cb then cb()end if LP and LP.Character then LP.Character:BreakJoints()end break end end end)end
return G```

.l local function C(f) return type(f)=="function" and debug.info(f,"s")=="[C]" end

local ok = pcall(function()
    local gm=getmetatable(game)
    assert(gm.__metatable=="The metatable is locked" and C(gm.__index) and C(gm.__namecall))
    for _,f in ipairs({debug.info,getmetatable,setmetatable,rawget,rawset,type,typeof,pcall,xpcall,error,assert,Instance.new,string.gsub,os.clock,tick,coroutine.running,newproxy,select}) do assert(C(f)) end
    assert(type(game)=="userdata" and typeof(game)=="Instance")
    assert(game:IsA("DataModel") and not game:IsA("BasePart"))
    local p=Instance.new("Part")
    local pm=getmetatable(p)
    assert(C(pm.__index) and C(pm.__namecall) and typeof(p)=="Instance" and type(p)=="userdata")
    p:Destroy()
    assert(C(getmetatable(Enum.Material.Plastic).__index))
    local t=tick(); task.wait(); assert(tick()>t)
    assert(typeof(coroutine.running())=="thread")
    assert(not pcall(error,"x"))
    local m=setmetatable({},{__index=function() return 1 end})
    assert(rawget(m,"z")==nil and m.z==1)
    return true
end)

print(ok and "passed" or "DTC")

.l local exploitGlobals={"getgenv","getrenv","getgc","getreg","getrawmetatable","setrawmetatable","hookmetamethod","hookfunction","newcclosure","checkcaller","islclosure","iscclosure","identifyexecutor","getexecutorname","setclipboard","getconnections","queue_on_teleport","getscriptbytecode","decompile","syn","krnl","getthreadidentity","setthreadidentity","gethui","protectgui","firetouchinterest","fireclickdetector","firelclickdetector"}
local found=false
for _,name in ipairs(exploitGlobals) do
    if rawget(_G,name)~=nil or rawget(shared,name)~=nil then found=true break end
end
if not found then
    local ok,env=pcall(getfenv,0)
    if ok and type(env)=="table" then
        for _,name in ipairs(exploitGlobals) do
            if rawget(env,name)~=nil then found=true break end
        end
    end
end
print(found and "DTC" or "passed")

.l local d,p,e=debug.info,pcall,getfenv
local b=getgenv or e(0)~=e(1)or getmetatable(e(1))
for _,f in{d,p,e,print,xpcall,require}do b=b or d(f,"s")~="[C]"or p(d,f,1)end
print(b and"dtc"or"not dtc")

.l local Players = game and game:GetService("Players") or nil
local RunService = game and game:GetService("RunService") or nil
local sleep = (task and task.wait) or function(n)
    local t0 = os.clock()
    while os.clock() - t0 < n do end
end

local player = Players and Players.LocalPlayer or nil

local function runAction()
    print("cheeseburgers")
end

local function checkState()
    if script and script.GetAttribute then
        local ok, attr = pcall(function()
            return script:GetAttribute("IntegrityOK")
        end)
        if ok and attr == false then
            return false
        end
    end

    local character = player and player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.WalkSpeed > 24 then
        return false
    end

    return true
end

local function tick()
    if not checkState() then
        warn("cheeky boy")
        return
    end

    runAction()
end

tick()

local iterations = 0
while iterations < 1 do
    sleep(5)
    if RunService and RunService.IsStudio then
        RunService:IsStudio()
    end
    tick()
    iterations = iterations + 1
end

.l local function AntiEnv()
    local checks = {
        game = typeof(game) == "Instance",
        workspace = typeof(workspace) == "Instance",
        RunService = pcall(function()
            return game:GetService("RunService")
        end),
        TestService = pcall(function()
            return game:GetService("TestService")
        end),
        Instance = typeof(Instance) == "table",
        task = typeof(task) == "table",
        typeof = typeof == typeof,
    }

    local failed = {}

    for name, passed in pairs(checks) do
        if not passed then
            table.insert(failed, name)
        end
    end

    return #failed == 0, failed
end

local valid, failed = AntiEnv()

if not valid then
    warn("Environment check failed:", table.concat(failed, ", "))
    return
end

.v2 local success = pcall(function()
    return game:GetService("BackendReplicatedStorage")
end)

if success then
    print("pass")
else
    print("aye bra")
end

.l local success = pcall(function()
    return game:GetService("BackendReplicatedStorage")
end)

if success then
    print("pass")
else
    print("aye bra")
end

