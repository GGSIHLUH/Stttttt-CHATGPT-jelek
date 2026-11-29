--[[
    NoPoon | +1 Lompat untuk Mencapai Langit! (Reach The Sky)
    Author: GGSIHLUH
    Safe zone: Vector3.new(92.89, 3.00, 746.18)

    Menu: Steal Brainrot | Progression | Methods | Admin Abuse | DLL

    Brainrot / training / tombol rebirth dideteksi otomatis saat runtime.
    Kalau ada yang tidak terbaca, tekan "Debug Info" di menu Steal Brainrot
    (hasil ke console F9 + clipboard).
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")
repeat task.wait() until LP.Character

local CONFIG = {
    Name = "NoPoon",
    Author = "GGSIHLUH",
    Game = "+1 Lompat untuk Mencapai Langit!",
    Version = "v1.0",
    Icon = "rbxassetid://73146758999498",
    Background = "rbxassetid://132657873643515",
}

local SAFE = Vector3.new(92.89, 3.00, 746.18)
local TWEEN_SPEED = 300

local State = {
    All = false,
    Big = false,
    ByRarity = false,
    Admin = false,
    Busy = false,
    Method = "Fast Tween",
    AdminMethod = "FLUF",
    Rar = nil,
    ZoneOnly = true,
    TweenPath = "Below",
    Status = "Idle",
    Stolen = 0,
    Target = "-",
    Rebirth = false,
    Jump = false,
    Exercise = false,
    AntiAfk = true,
    InfJump = false,
    WalkOn = false,
    WalkSpeed = 32,
}

local function running()
    return State.All or State.Big or State.ByRarity or State.Admin
end

----------------------------------------------------------------
-- UTIL
----------------------------------------------------------------
local function guiParent()
    local ok, r = pcall(function() return gethui and gethui() end)
    if ok and r then return r end
    ok, r = pcall(function() return game:GetService("CoreGui") end)
    if ok and r then return r end
    return PlayerGui
end
local GuiRoot = guiParent()

local function mount(gui)
    if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
    local ok = pcall(function() gui.Parent = GuiRoot end)
    if not ok or not gui.Parent then gui.Parent = PlayerGui end
end

do
    local o = GuiRoot:FindFirstChild("NoPoonSky")
    if o then o:Destroy() end
    local o2 = PlayerGui:FindFirstChild("NoPoonSky")
    if o2 then o2:Destroy() end
end

local function new(class, props, kids)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    for _, c in ipairs(kids or {}) do c.Parent = o end
    if parent then o.Parent = parent end
    return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function stroke(c, t, tr)
    return new("UIStroke", { Color = c, Thickness = t or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function tween(o, t, props, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end
local function lower(s) return string.lower(tostring(s or "")) end
local function has(s, ...)
    s = lower(s)
    for _, w in ipairs({ ... }) do
        if s:find(w, 1, true) then return true end
    end
    return false
end

local function hrp()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function hum()
    local c = LP.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function alive()
    local h, r = hum(), hrp()
    return h and r and h.Health > 0
end

local Conns = {}

-- anti afk
table.insert(Conns, LP.Idled:Connect(function()
    if not State.AntiAfk then return end
    pcall(function()
        VirtualUser:Button2Down(Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
    end)
end))

----------------------------------------------------------------
-- DETEKSI BRAINROT
----------------------------------------------------------------
local Prompts, Bad = {}, {}
local function track(d)
    if d:IsA("ProximityPrompt") then Prompts[d] = true end
end
for _, d in ipairs(Workspace:GetDescendants()) do track(d) end
table.insert(Conns, Workspace.DescendantAdded:Connect(track))
table.insert(Conns, Workspace.DescendantRemoving:Connect(function(d)
    if Prompts[d] then Prompts[d] = nil end
end))

local function promptPart(p)
    local par = p.Parent
    if par and par:IsA("BasePart") then return par end
    if par and par:IsA("Attachment") and par.Parent and par.Parent:IsA("BasePart") then return par.Parent end
    local m = p:FindFirstAncestorOfClass("Model")
    if m then return m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true) end
    return nil
end

local function targetModel(p)
    return p:FindFirstAncestorOfClass("Model") or p.Parent
end

local function heldByPlayer(inst)
    local a = inst
    while a and a ~= Workspace do
        if Players:GetPlayerFromCharacter(a) then return true end
        a = a.Parent
    end
    return false
end

local function inBase(inst)
    local names = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        names[lower(pl.Name)] = true
        names[lower(pl.DisplayName)] = true
    end
    local a = inst
    while a and a ~= Workspace do
        local n = lower(a.Name)
        if names[n] then return true end
        if (n:find("base", 1, true) and not n:find("baseplate", 1, true)) or n:find("plot", 1, true) or n:find("tycoon", 1, true) then
            return true
        end
        if a:GetAttribute("Owner") ~= nil or a:GetAttribute("OwnerId") ~= nil or a:GetAttribute("OwnerName") ~= nil or a:GetAttribute("OwnerUserId") ~= nil then
            return true
        end
        a = a.Parent
    end
    return false
end

local BLOCK_ACT = { "hatch", "place", "open", "sell", "put", "taruh", "tetas", "jual", "upgrade", "rebirth", "buy", "beli", "talk", "shop", "exercise", "train" }

local function hasIncomeLabel(m)
    local n = 0
    for _, d in ipairs(m:GetDescendants()) do
        if d:IsA("TextLabel") and has(d.Text, "/s") then return true end
        n += 1
        if n > 60 then break end
    end
    return false
end

local function isBrainrotPrompt(p)
    if has(p.ActionText, table.unpack(BLOCK_ACT)) then return false end
    local m = targetModel(p)
    if not m then return false end
    if Players:GetPlayerFromCharacter(m) then return false end
    if has(p.ObjectText, "brainrot") or has(m.Name, "brainrot") then return true end
    if m.Parent and has(m.Parent.Name, "brainrot") then return true end
    if m:IsA("Model") and hasIncomeLabel(m) and has(p.ActionText, "steal", "take", "grab", "pick", "collect", "claim", "curi", "ambil") then
        return true
    end
    return false
end

local function isAdminTarget(p)
    local m = targetModel(p)
    if not m then return false end
    local hit = has(p.ObjectText, "admin")
    local a, depth = m, 0
    while a and a ~= Workspace and depth < 5 do
        if has(a.Name, "admin") or a:GetAttribute("Admin") ~= nil or a:GetAttribute("IsAdmin") ~= nil then hit = true end
        a = a.Parent
        depth += 1
    end
    if not hit then return false end
    if has(p.ActionText, table.unpack(BLOCK_ACT)) then return false end
    return isBrainrotPrompt(p) or has(p.ActionText, "steal", "take", "grab", "pick", "collect", "claim", "curi", "ambil")
end

local RAR = {
    { "brainrot god", "%f[%a]brainrot%s*god" },
    { "uncommon", "%f[%a]uncommon" },
    { "common", "%f[%a]common" },
    { "rare", "%f[%a]rare" },
    { "epic", "%f[%a]epic" },
    { "legendary", "%f[%a]legend" },
    { "mythic", "%f[%a]mythic" },
    { "secret", "%f[%a]secret" },
    { "celestial", "%f[%a]celestial" },
    { "divine", "%f[%a]divine" },
    { "infinite", "%f[%a]infinite" },
    { "og", "%f[%a]og%f[%A]" },
}
local function rarityIn(str)
    str = lower(str)
    for _, r in ipairs(RAR) do
        if str:find(r[2]) then return r[1] end
    end
    return nil
end

local function rarityOf(p)
    local m = targetModel(p)
    local cands = {}
    for _, inst in ipairs({ m, p.Parent }) do
        if inst then
            for _, a in ipairs({ "Rarity", "rarity", "Tier", "BrainrotRarity" }) do
                local v = inst:GetAttribute(a)
                if v ~= nil then cands[#cands + 1] = tostring(v) end
            end
            cands[#cands + 1] = inst.Name
        end
    end
    cands[#cands + 1] = p.ObjectText
    if m then
        local n = 0
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("TextLabel") then
                cands[#cands + 1] = d.Text
                n += 1
                if n > 14 then break end
            end
        end
        local a = m.Parent
        for _ = 1, 2 do
            if a and a ~= Workspace then
                cands[#cands + 1] = a.Name
                a = a.Parent
            end
        end
    end
    for _, s in ipairs(cands) do
        local r = rarityIn(s)
        if r then return r end
    end
    return "unknown"
end

-- income (untuk Big Income)
local MULT = { k = 1e3, m = 1e6, b = 1e9, t = 1e12, qa = 1e15, qi = 1e18, sx = 1e21, sp = 1e24, oc = 1e27, no = 1e30, dc = 1e33 }
local function parseAmount(s)
    s = lower(s):gsub(",", "")
    local num, suf = s:match("([%d%.]+)%s*([a-z]*)")
    num = tonumber(num)
    if not num then return nil end
    local mult = MULT[suf] or (#suf >= 2 and MULT[suf:sub(1, 2)]) or (#suf >= 1 and MULT[suf:sub(1, 1)]) or 1
    return num * mult
end

local function incomeOf(p)
    local m = targetModel(p)
    for _, inst in ipairs({ m, p.Parent }) do
        if inst then
            for _, a in ipairs({ "Income", "IncomePerSecond", "IncomePerSec", "Earnings", "Cash", "Value" }) do
                local v = inst:GetAttribute(a)
                if type(v) == "number" then return v end
            end
        end
    end
    local best = 0
    if m then
        local n = 0
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("TextLabel") and (has(d.Text, "/s") or has(d.Text, "$")) then
                local v = parseAmount(d.Text)
                if v and v > best then best = v end
                n += 1
                if n > 20 then break end
            end
        end
    end
    return best
end

local function listBrainrots(admin)
    local out, now = {}, os.clock()
    for p in pairs(Prompts) do
        if p.Parent and p.Enabled and not (Bad[p] and Bad[p] > now) then
            local ok
            if admin then
                ok = isAdminTarget(p)
            else
                ok = isBrainrotPrompt(p)
            end
            if ok then
                local part = promptPart(p)
                if part and not heldByPlayer(p) and (admin or not State.ZoneOnly or not inBase(p)) then
                    local r = rarityOf(p)
                    if admin or not State.ByRarity or State.Rar == nil or State.Rar[r] then
                        out[#out + 1] = { p = p, pos = part.Position, rarity = r }
                    end
                end
            end
        end
    end
    return out
end

-- lokasi latihan / exercise
local trainCache
local function findTraining()
    if trainCache and os.clock() - trainCache.t < 10 then return trainCache.v end
    local found
    for p in pairs(Prompts) do
        if p.Parent then
            local ctx = lower(p.ActionText .. " " .. p.ObjectText .. " " .. p.Parent.Name)
            if has(ctx, "exercise", "train", "workout", "gym", "lift", "latihan", "weight") and not has(ctx, "robux", "vip") then
                local part = promptPart(p)
                if part then
                    found = { pos = part.Position, prompt = p }
                    break
                end
            end
        end
    end
    trainCache = { t = os.clock(), v = found }
    return found
end

----------------------------------------------------------------
-- GERAK + AMBIL
----------------------------------------------------------------
local function setPos(pos)
    local root = hrp()
    if not root then return false end
    root.CFrame = CFrame.new(pos) * root.CFrame.Rotation
    root.AssemblyLinearVelocity = Vector3.zero
    return true
end

local function flyTo(pos)
    while running() do
        local dt = RunService.Heartbeat:Wait()
        local root = hrp()
        if not root or not alive() then return false end
        local diff = pos - root.Position
        local d = diff.Magnitude
        if d <= 3 then
            setPos(pos)
            return true
        end
        setPos(root.Position + diff.Unit * math.min(d, TWEEN_SPEED * dt))
    end
    return false
end

local function grab(prompt)
    pcall(function()
        prompt.HoldDuration = 0
        prompt.RequiresLineOfSight = false
        prompt.MaxActivationDistance = 1000
    end)
    for _ = 1, 4 do
        if fireproximityprompt then
            pcall(fireproximityprompt, prompt)
        else
            pcall(function()
                prompt:InputHoldBegin()
                task.wait(0.05)
                prompt:InputHoldEnd()
            end)
        end
        task.wait(0.1)
        if not prompt.Parent or not prompt.Enabled then return true end
    end
    return not prompt.Parent or not prompt.Enabled
end

local function flatDiff(from, to)
    return Vector3.new(to.X - from.X, 0, to.Z - from.Z)
end

-- Quick Step: naik 100, maju 300, lalu ulang (turun, maju 100, naik 100, maju 300) sampai safe zone
local function quickStepToSafe()
    local root = hrp()
    if not root then return false end
    local baseY = root.Position.Y

    local function vertical(y)
        local r = hrp()
        if not r then return false end
        setPos(Vector3.new(r.Position.X, y, r.Position.Z))
        RunService.Heartbeat:Wait()
        return true
    end
    local function forward(dist)
        local moved = 0
        while moved < dist and running() do
            local r = hrp()
            if not r or not alive() then return false end
            local d = flatDiff(r.Position, SAFE)
            local rem = d.Magnitude
            if rem <= 3 then return true end
            local step = math.min(100, dist - moved, rem)
            setPos(r.Position + d.Unit * step)
            moved += step
            RunService.Heartbeat:Wait()
        end
        return true
    end

    if not vertical(baseY + 100) then return false end
    if not forward(300) then return false end
    local guard = 0
    while running() and guard < 200 do
        guard += 1
        local r = hrp()
        if not r or not alive() then return false end
        if flatDiff(r.Position, SAFE).Magnitude <= 3 then break end
        if not vertical(baseY) then return false end
        if not forward(100) then return false end
        if not vertical(baseY + 100) then return false end
        if not forward(300) then return false end
    end
    setPos(SAFE)
    return true
end

-- FLUF: TP ke brainrot, ambil, ke latihan, lalu ke safe zone
local function fluf(e)
    if not setPos(e.pos + Vector3.new(0, 3, 0)) then return nil end
    task.wait(0.1)
    local ok = grab(e.p)
    task.wait(0.1)
    if not running() or not alive() then return nil end
    if not ok then Bad[e.p] = os.clock() + 8 end
    State.Status = "Ke latihan"
    local tr = findTraining()
    if tr then
        setPos(tr.pos + Vector3.new(0, 3, 0))
        task.wait(0.4)
        if tr.prompt and tr.prompt.Parent and fireproximityprompt then pcall(fireproximityprompt, tr.prompt) end
    end
    State.Status = "Ke safe zone"
    setPos(SAFE)
    task.wait(0.3)
    return ok
end

local function deliver(e, method)
    local root = hrp()
    if not root then return nil end
    local ok

    if method == "Bring Brainrot" then
        local part = promptPart(e.p)
        local m = targetModel(e.p)
        if part and m and m:IsA("Model") and not part.Anchored then
            pcall(function()
                m:PivotTo(CFrame.new(root.Position + root.CFrame.LookVector * 3))
            end)
            task.wait(0.1)
            ok = grab(e.p)
        end
        if not ok then
            -- fallback: TP biasa
            setPos(e.pos + Vector3.new(0, 3, 0))
            task.wait(0.12)
            ok = grab(e.p)
        end
        task.wait(0.1)
        if not running() or not alive() then return nil end
        if not ok then Bad[e.p] = os.clock() + 8 end
        State.Status = "Ke safe zone"
        setPos(SAFE)
        task.wait(0.3)
        return ok
    end

    if method == "TP" or method == "Klone" or method == "Teleport Quick Step" then
        setPos(e.pos + Vector3.new(0, 3, 0))
        task.wait(0.12)
        ok = grab(e.p)
        task.wait(0.12)
        if not running() or not alive() then return nil end
        if not ok then Bad[e.p] = os.clock() + 8 end
        State.Status = "Ke safe zone"
        if method == "Teleport Quick Step" then
            if not quickStepToSafe() then return nil end
        else
            setPos(SAFE)
        end
        task.wait(0.3)
        return ok
    end

    -- Fast Tween
    local below = (State.TweenPath == "Below")
    local cur = root.Position
    local alt1 = below and (math.min(cur.Y, e.pos.Y) - 60) or (math.max(cur.Y, e.pos.Y) + 60)
    if not flyTo(Vector3.new(cur.X, alt1, cur.Z)) then return nil end
    if not flyTo(Vector3.new(e.pos.X, alt1, e.pos.Z)) then return nil end
    if not flyTo(e.pos + Vector3.new(0, 3, 0)) then return nil end
    ok = grab(e.p)
    task.wait(0.1)
    if not running() or not alive() then return nil end
    if not ok then Bad[e.p] = os.clock() + 8 end
    State.Status = "Ke safe zone"
    local p2 = hrp().Position
    local alt2 = below and (math.min(p2.Y, SAFE.Y) - 60) or (math.max(p2.Y, SAFE.Y) + 60)
    if not flyTo(Vector3.new(p2.X, alt2, p2.Z)) then return nil end
    if not flyTo(Vector3.new(SAFE.X, alt2, SAFE.Z)) then return nil end
    if not flyTo(SAFE) then return nil end
    task.wait(0.3)
    return ok
end

----------------------------------------------------------------
-- KLONE (asli sibuk ambil brainrot, klone dikontrol analog)
----------------------------------------------------------------
local Clone, cloneConn, savedWalk
local cloneFacing = Vector3.new(0, 0, -1)

local function removeClone()
    if cloneConn then
        cloneConn:Disconnect()
        cloneConn = nil
    end
    local cpos
    if Clone then
        local cr = Clone:FindFirstChild("HumanoidRootPart")
        if cr then cpos = cr.Position end
        Clone:Destroy()
        Clone = nil
    end
    local h, cam = hum(), Workspace.CurrentCamera
    if h then
        if savedWalk then
            h.WalkSpeed = savedWalk
            savedWalk = nil
        end
        if cam and cam.CameraSubject ~= h then cam.CameraSubject = h end
    end
    if cpos and alive() and not running() then setPos(cpos + Vector3.new(0, 3, 0)) end
end

local function ensureClone()
    if Clone and Clone.Parent then return end
    local c, h, root = LP.Character, hum(), hrp()
    if not c or not h or not root then return end
    c.Archivable = true
    local ok, cl = pcall(function() return c:Clone() end)
    if not ok or not cl then return end
    for _, d in ipairs(cl:GetDescendants()) do
        if d:IsA("BaseScript") then
            d:Destroy()
        elseif d:IsA("BasePart") then
            d.CanCollide = false
            d.CanQuery = false
            d.CanTouch = false
        end
    end
    cl.Name = "NP_Clone"
    local ch = cl:FindFirstChildOfClass("Humanoid")
    local cr = cl:FindFirstChild("HumanoidRootPart")
    if not ch or not cr then
        cl:Destroy()
        return
    end
    ch.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    ch.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
    cr.Anchored = true
    cl.Parent = Workspace
    Clone = cl
    savedWalk = h.WalkSpeed
    local walk = math.max(savedWalk, 16)
    h.WalkSpeed = 0
    local cam = Workspace.CurrentCamera
    if cam then cam.CameraSubject = ch end

    cloneConn = RunService.Heartbeat:Connect(function(dt)
        local crr = Clone and Clone:FindFirstChild("HumanoidRootPart")
        local realHum = hum()
        if not crr or not realHum then return end
        local dir = realHum.MoveDirection
        local pos = crr.Position
        if dir.Magnitude > 0.05 then
            local flat = Vector3.new(dir.X, 0, dir.Z)
            if flat.Magnitude > 0 then
                cloneFacing = flat.Unit
                pos = pos + cloneFacing * walk * dt
            end
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { Clone, LP.Character }
        local res = Workspace:Raycast(pos + Vector3.new(0, 5, 0), Vector3.new(0, -80, 0), params)
        if res then
            pos = Vector3.new(pos.X, res.Position.Y + (ch.HipHeight + crr.Size.Y / 2), pos.Z)
        end
        crr.CFrame = CFrame.new(pos, pos + cloneFacing)
    end)
end

local function syncClone()
    if State.Method == "Klone" and running() then
        ensureClone()
    elseif Clone then
        removeClone()
    end
end

----------------------------------------------------------------
-- WORKER STEAL
----------------------------------------------------------------
local function stealCycle()
    if not alive() then
        State.Status = "Waiting respawn"
        task.wait(1)
        return
    end
    syncClone()

    if State.Admin then
        local al = listBrainrots(true)
        if #al > 0 then
            local root = hrp()
            table.sort(al, function(a, b)
                return (a.pos - root.Position).Magnitude < (b.pos - root.Position).Magnitude
            end)
            State.Target = "admin"
            State.Status = "Admin abuse"
            local ok = fluf(al[1])
            if ok then State.Stolen += 1 end
            return
        end
    end

    if not (State.All or State.Big or State.ByRarity) then
        State.Status = "Waiting admin brainrot"
        State.Target = "-"
        task.wait(0.3)
        return
    end

    local list = listBrainrots(false)
    if #list == 0 then
        State.Status = "No brainrot found"
        State.Target = "-"
        task.wait(1)
        return
    end
    local root = hrp()
    if State.Big then
        for _, e in ipairs(list) do e.income = incomeOf(e.p) end
        table.sort(list, function(a, b)
            if a.income ~= b.income then return a.income > b.income end
            return (a.pos - root.Position).Magnitude < (b.pos - root.Position).Magnitude
        end)
    else
        table.sort(list, function(a, b)
            return (a.pos - root.Position).Magnitude < (b.pos - root.Position).Magnitude
        end)
    end
    local e = list[1]
    State.Target = e.rarity
    State.Status = "Stealing brainrot"
    local ok = deliver(e, State.Method)
    if ok then State.Stolen += 1 end
end

local function startWorker()
    if State.Busy then return end
    task.spawn(function()
        State.Busy = true
        while running() do
            local ok, err = pcall(stealCycle)
            if not ok then
                warn("[NoPoon] " .. tostring(err))
                task.wait(0.5)
            end
            task.wait(0.05)
        end
        removeClone()
        State.Status = "Idle"
        State.Target = "-"
        State.Busy = false
    end)
end

-- noclip saat steal berjalan
table.insert(Conns, RunService.Stepped:Connect(function()
    if running() then
        local c = LP.Character
        if c then
            for _, p in ipairs(c:GetChildren()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end
end))

----------------------------------------------------------------
-- PROGRESSION (rebirth / exercise: tombol GUI, remote, prompt)
----------------------------------------------------------------
local KEY = {
    Rebirth = { "rebirth" },
    Exercise = { "exercise", "train", "workout", "lift", "latihan" },
}
local BAD_WORDS = { "robux", "r$", "gamepass", "game pass", "vip", "premium", "x2", "2x", "x3", "3x", "boost", "product" }

local function ctxOf(btn)
    local parts = { btn.Name }
    local function add(i)
        if i:IsA("TextLabel") or i:IsA("TextButton") or i:IsA("TextBox") then parts[#parts + 1] = i.Text end
        parts[#parts + 1] = i.Name
    end
    add(btn)
    for _, d in ipairs(btn:GetDescendants()) do add(d) end
    local par = btn.Parent
    for _ = 1, 2 do
        if not par or par == PlayerGui then break end
        parts[#parts + 1] = par.Name
        for _, c in ipairs(par:GetChildren()) do
            if c ~= btn then add(c) end
        end
        par = par.Parent
    end
    return lower(table.concat(parts, " "))
end

local function ownTextOf(btn)
    local parts = { btn.Name }
    if btn:IsA("TextButton") then parts[#parts + 1] = btn.Text end
    for _, d in ipairs(btn:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then parts[#parts + 1] = d.Text end
    end
    return lower(table.concat(parts, " "))
end

local function matchKind(kind, s)
    for _, k in ipairs(KEY[kind]) do
        if s:find(k, 1, true) then return true end
    end
    return false
end

local btnCache = {}
local function findButtons(kind)
    local c = btnCache[kind]
    if c and os.clock() - c.t < 8 then return c.list end
    local list = {}
    for _, d in ipairs(PlayerGui:GetDescendants()) do
        if d:IsA("TextButton") or d:IsA("ImageButton") then
            local ctx = ctxOf(d)
            local bad = false
            for _, w in ipairs(BAD_WORDS) do
                if ctx:find(w, 1, true) then bad = true break end
            end
            if not bad and matchKind(kind, ctx) then
                local own = ownTextOf(d)
                if matchKind(kind, own) or own:find("start", 1, true) or own:find("confirm", 1, true) then
                    list[#list + 1] = d
                end
            end
        end
    end
    btnCache[kind] = { t = os.clock(), list = list }
    return list
end

local function clickButton(b)
    pcall(function()
        if firesignal then
            pcall(firesignal, b.MouseButton1Click)
            pcall(firesignal, b.Activated)
            pcall(firesignal, b.MouseButton1Down)
            pcall(firesignal, b.MouseButton1Up)
        elseif getconnections then
            for _, sig in ipairs({ b.MouseButton1Click, b.Activated }) do
                for _, cn in ipairs(getconnections(sig)) do pcall(function() cn:Fire() end) end
            end
        end
    end)
end

local remCache = {}
local function findRemotes(kind)
    local c = remCache[kind]
    if c and os.clock() - c.t < 15 then return c.list end
    local list = {}
    for _, d in ipairs(RS:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            if matchKind(kind, lower(d.Name)) then list[#list + 1] = d end
        end
    end
    remCache[kind] = { t = os.clock(), list = list }
    return list
end

local function callRemote(r)
    task.spawn(function()
        pcall(function()
            if r:IsA("RemoteEvent") then r:FireServer() else r:InvokeServer() end
        end)
    end)
end

local function tryAction(kind)
    local n = 0
    for _, b in ipairs(findButtons(kind)) do
        if b.Parent then
            clickButton(b)
            n += 1
            if n >= 3 then break end
        end
    end
    for _, r in ipairs(findRemotes(kind)) do
        if r.Parent then callRemote(r) end
    end
    for p in pairs(Prompts) do
        if p.Parent then
            local ctx = lower(p.ActionText .. " " .. p.ObjectText .. " " .. p.Parent.Name)
            if matchKind(kind, ctx) and not has(ctx, "robux", "gamepass", "vip", "premium") then
                if fireproximityprompt then pcall(fireproximityprompt, p) end
            end
        end
    end
end

local Loops = {}
local function loopFlag(name, flag, delay, fn)
    if Loops[name] then return end
    Loops[name] = true
    task.spawn(function()
        while State[flag] do
            local ok, err = pcall(fn)
            if not ok then warn("[NoPoon] " .. tostring(err)) end
            task.wait(delay)
        end
        Loops[name] = false
    end)
end

local function setRebirth(v)
    State.Rebirth = v
    if v then loopFlag("Rebirth", "Rebirth", 2, function() tryAction("Rebirth") end) end
end

local function setExercise(v)
    State.Exercise = v
    if v then
        loopFlag("Exercise", "Exercise", 0.4, function()
            local t = findTraining()
            if t and not running() then
                local root = hrp()
                if root and (root.Position - t.pos).Magnitude > 12 then setPos(t.pos + Vector3.new(0, 3, 0)) end
            end
            tryAction("Exercise")
        end)
    end
end

local function setJump(v)
    State.Jump = v
    if v then
        loopFlag("Jump", "Jump", 0.25, function()
            local h = hum()
            if h and h.Health > 0 then
                h.Jump = true
                h:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end
end

-- DLL: walk speed + infinite jump
task.spawn(function()
    while task.wait(0.4) do
        if State.WalkOn and not Clone then
            local h = hum()
            if h and h.WalkSpeed ~= State.WalkSpeed then h.WalkSpeed = State.WalkSpeed end
        end
    end
end)
table.insert(Conns, UserInputService.JumpRequest:Connect(function()
    if State.InfJump then
        local h = hum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

----------------------------------------------------------------
-- DEBUG
----------------------------------------------------------------
local function debugDump()
    local lines = {}
    local function add(s) lines[#lines + 1] = s end
    local total = 0
    for _ in pairs(Prompts) do total += 1 end
    add("== NoPoon Debug (Reach The Sky) ==")
    add("Prompt total: " .. total)
    local raw, shown = 0, 0
    for p in pairs(Prompts) do
        if isBrainrotPrompt(p) then
            raw += 1
            if shown < 6 then
                shown += 1
                add(("  brainrot: %s | Action=%s Object=%s | rarity=%s | income=%s | inBase=%s | admin=%s"):format(
                    p:GetFullName(), p.ActionText, p.ObjectText, rarityOf(p), tostring(incomeOf(p)), tostring(inBase(p)), tostring(isAdminTarget(p))))
            end
        end
    end
    add("Brainrot prompt (sebelum filter): " .. raw .. " | eligible: " .. #listBrainrots(false) .. " | admin: " .. #listBrainrots(true))
    local tr = findTraining()
    add("Training: " .. (tr and (tr.prompt:GetFullName() .. " @ " .. tostring(tr.pos)) or "tidak ketemu"))
    for kind in pairs(KEY) do
        add(kind .. ": buttons=" .. #findButtons(kind) .. " remotes=" .. #findRemotes(kind))
        for i, b in ipairs(findButtons(kind)) do
            if i > 3 then break end
            add("   btn " .. b:GetFullName())
        end
        for i, r in ipairs(findRemotes(kind)) do
            if i > 3 then break end
            add("   remote " .. r:GetFullName())
        end
    end
    local text = table.concat(lines, "\n")
    print(text)
    if setclipboard then pcall(setclipboard, text) end
end

----------------------------------------------------------------
-- UI
----------------------------------------------------------------
local ACCENT = Color3.fromRGB(59, 130, 246)
local C = {
    Bg = Color3.fromRGB(12, 14, 20),
    Side = Color3.fromRGB(14, 16, 23),
    Card = Color3.fromRGB(20, 23, 32),
    Tile = Color3.fromRGB(27, 31, 42),
    Box = Color3.fromRGB(30, 34, 46),
    Stroke = Color3.fromRGB(42, 47, 60),
    Text = Color3.fromRGB(234, 237, 244),
    Sub = Color3.fromRGB(127, 134, 152),
    Off = Color3.fromRGB(58, 63, 78),
    Accent = ACCENT,
}

local Main = new("ScreenGui", {
    Name = "NoPoonSky", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
})
mount(Main)

local vp = Workspace.CurrentCamera.ViewportSize
local W = math.clamp(math.floor(vp.X * 0.74), 500, 780)
local H = math.clamp(math.floor(vp.Y * 0.82), 280, 390)
local SIDE_W = 124
local HEAD_H = 34
local FOOT_H = 20

local Win = new("Frame", {
    Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(W, H), BackgroundColor3 = C.Bg, BorderSizePixel = 0,
    ClipsDescendants = true, Visible = false, Parent = Main,
}, { corner(10), stroke(C.Stroke, 1) })
local WinScale = new("UIScale", { Scale = 0.9, Parent = Win })

-- Background image + overlay gelap
new("ImageLabel", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = CONFIG.Background, ScaleType = Enum.ScaleType.Crop,
    ImageTransparency = 0.45, ZIndex = 0, Parent = Win,
}, { corner(10) })
new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Bg, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 0, Parent = Win,
}, { corner(10) })

-- Header
local Header = new("Frame", { Size = UDim2.new(1, 0, 0, HEAD_H), BackgroundTransparency = 1, Parent = Win })
new("Frame", { Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.Stroke, BorderSizePixel = 0, Parent = Header })

local LogoOrb = new("Frame", {
    Position = UDim2.fromOffset(10, 6), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = C.Accent, BorderSizePixel = 0, Parent = Header,
}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }), stroke(Color3.fromRGB(140, 185, 255), 1.5, 0.2) })
new("ImageLabel", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = CONFIG.Icon, ScaleType = Enum.ScaleType.Crop, Parent = LogoOrb,
}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })

local TitleBox = new("Frame", {
    Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -80, 1, 0), BackgroundTransparency = 1, Parent = Header,
}, {
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 7),
        VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
    }),
})
new("TextLabel", {
    Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = string.upper(CONFIG.Name),
    Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = C.Text, LayoutOrder = 1, Parent = TitleBox,
})
new("TextLabel", {
    Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = "/  " .. CONFIG.Game,
    Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Sub, LayoutOrder = 2, Parent = TitleBox,
})
local function chip(text, order)
    local f = new("Frame", {
        Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.Box, BorderSizePixel = 0,
        LayoutOrder = order, Parent = TitleBox,
    }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }), stroke(C.Stroke, 1), new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }) })
    local l = new("TextLabel", {
        Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.GothamMedium, TextSize = 9, TextColor3 = C.Text, Parent = f,
    })
    return f, l
end
chip(CONFIG.Version, 3)
local stChip, stLbl = chip("Idle", 4)
local stDot = new("Frame", {
    Position = UDim2.new(0, -2, 0.5, -3), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = C.Sub, BorderSizePixel = 0, Parent = stChip,
}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
stLbl.Position = UDim2.fromOffset(9, 0)

local CloseBtn = new("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(20, 20),
    BackgroundColor3 = C.Box, BorderSizePixel = 0, Text = "×", Font = Enum.Font.GothamMedium, TextSize = 15,
    TextColor3 = C.Text, AutoButtonColor = false, Parent = Header,
}, { corner(5), stroke(C.Stroke, 1) })

do -- drag window via header
    local dragging, dragStart, startPos
    Header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = i.Position
            startPos = Win.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    table.insert(Conns, UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            Win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
end

-- Sidebar
local Side = new("Frame", {
    Position = UDim2.fromOffset(0, HEAD_H), Size = UDim2.new(0, SIDE_W, 1, -(HEAD_H + FOOT_H)),
    BackgroundColor3 = C.Side, BackgroundTransparency = 0.35, BorderSizePixel = 0, Parent = Win,
})
new("Frame", { Position = UDim2.new(1, -1, 0, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = C.Stroke, BorderSizePixel = 0, Parent = Side })

local SideSearchFrame = new("Frame", {
    Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 22), BackgroundColor3 = C.Box, BorderSizePixel = 0, Parent = Side,
}, { corner(7), stroke(C.Stroke, 1) })
new("Frame", { Position = UDim2.fromOffset(9, 6), Size = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, Parent = SideSearchFrame },
    { new("UICorner", { CornerRadius = UDim.new(1, 0) }), stroke(C.Sub, 1.2) })
new("Frame", { Position = UDim2.fromOffset(16, 15), Size = UDim2.fromOffset(4, 1.4), Rotation = 45, BackgroundColor3 = C.Sub, BorderSizePixel = 0, Parent = SideSearchFrame })
local SideSearch = new("TextBox", {
    Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -30, 1, 0), BackgroundTransparency = 1, Text = "",
    PlaceholderText = "Search", PlaceholderColor3 = C.Sub, TextColor3 = C.Text, Font = Enum.Font.Gotham, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = SideSearchFrame,
})

local NavList = new("Frame", {
    Position = UDim2.fromOffset(8, 38), Size = UDim2.new(1, -16, 1, -100), BackgroundTransparency = 1, Parent = Side,
}, { new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }) })

local Profile = new("Frame", {
    AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 34), BackgroundTransparency = 1, Parent = Side,
})
local Avatar = new("ImageLabel", {
    Position = UDim2.fromOffset(0, 3), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = C.Box, BorderSizePixel = 0, Image = "", Parent = Profile,
}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }), stroke(C.Stroke, 1) })
new("TextLabel", {
    Position = UDim2.fromOffset(34, 3), Size = UDim2.new(1, -34, 0, 14), BackgroundTransparency = 1, Text = LP.DisplayName,
    Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, Parent = Profile,
})
new("TextLabel", {
    Position = UDim2.fromOffset(34, 17), Size = UDim2.new(1, -34, 0, 12), BackgroundTransparency = 1, Text = "@" .. LP.Name,
    Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, Parent = Profile,
})
task.spawn(function()
    local ok, img = pcall(function()
        return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
    end)
    if ok and img then Avatar.Image = img end
end)

-- Footer
local Footer = new("Frame", {
    AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, FOOT_H), BackgroundTransparency = 1, Parent = Win,
})
new("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.Stroke, BorderSizePixel = 0, Parent = Footer })
new("TextLabel", {
    Position = UDim2.fromOffset(SIDE_W + 8, 0), Size = UDim2.new(0.5, 0, 1, 0), BackgroundTransparency = 1, Text = "by " .. CONFIG.Author,
    Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left, Parent = Footer,
})
new("TextLabel", {
    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), BackgroundTransparency = 1,
    Text = CONFIG.Name .. " Hub", Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Right, Parent = Footer,
})

-- Konten
local Content = new("Frame", {
    Position = UDim2.fromOffset(SIDE_W + 10, HEAD_H + 8), Size = UDim2.new(1, -(SIDE_W + 20), 1, -(HEAD_H + FOOT_H + 14)),
    BackgroundTransparency = 1, Parent = Win,
})
local PageTitle = new("TextLabel", {
    Size = UDim2.fromOffset(240, 22), BackgroundTransparency = 1, Text = "Steal Brainrot", Font = Enum.Font.GothamBold,
    TextSize = 17, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = Content,
})
local Pill = new("TextButton", {
    Position = UDim2.fromOffset(0, 27), Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X,
    BackgroundColor3 = C.Accent, BorderSizePixel = 0, Text = "Automation", Font = Enum.Font.GothamMedium, TextSize = 10,
    TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Parent = Content,
}, { new("UICorner", { CornerRadius = UDim.new(1, 0) }), new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }) })
local SectionLbl = new("TextLabel", {
    Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, -4, 0, 14), BackgroundTransparency = 1, Text = "AUTOMATION",
    Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left, Parent = Content,
})
new("TextLabel", {
    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 56), Size = UDim2.fromOffset(12, 14), BackgroundTransparency = 1,
    Text = "▾", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Sub, Parent = Content,
})
local PageHolder = new("Frame", {
    Position = UDim2.fromOffset(0, 76), Size = UDim2.new(1, 0, 1, -76), BackgroundTransparency = 1, ClipsDescendants = true, Parent = Content,
})

local Pages, PageRows, NavBtns = {}, {}, {}
local CurrentPage

local function makePage(key)
    local sf = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.Stroke, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false, Parent = PageHolder,
    }, { new("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8) }) })
    local function col(xs, xo, ws, wo)
        return new("Frame", {
            Position = UDim2.new(xs, xo, 0, 0), Size = UDim2.new(ws, wo, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Parent = sf,
        }, { new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
    end
    Pages[key] = { frame = sf, L = col(0, 0, 0.5, -4), R = col(0.5, 4, 0.5, -4) }
    PageRows[key] = {}
end

local function openPopup(anchor, build, rows)
    local catcher = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 40, Parent = Win })
    local rel = anchor.AbsolutePosition - Win.AbsolutePosition
    local lh = rows * 26 + 8
    local y = rel.Y + anchor.AbsoluteSize.Y + 3
    if y + lh > H - 4 then y = math.max(4, rel.Y - lh - 3) end
    local list = new("ScrollingFrame", {
        Position = UDim2.fromOffset(rel.X, y), Size = UDim2.fromOffset(anchor.AbsoluteSize.X, math.min(lh, 170)),
        BackgroundColor3 = Color3.fromRGB(24, 27, 37), BorderSizePixel = 0, ScrollBarThickness = 2,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 41, Parent = Win,
    }, {
        corner(7), stroke(C.Stroke, 1),
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }),
    })
    local function close()
        catcher:Destroy()
        list:Destroy()
    end
    catcher.Activated:Connect(close)
    build(list, close)
end

local RAR_OPTIONS = { "All", "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Brainrot God", "Secret", "Celestial", "Divine", "Infinite", "OG" }

local function makeCard(page, colKey, title, glyph)
    local card = {}
    local frame = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Card, BackgroundTransparency = 0.2,
        BorderSizePixel = 0, Parent = Pages[page][colKey],
    }, {
        corner(8), stroke(C.Stroke, 1),
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingBottom = UDim.new(0, 6) }),
    })
    local head = new("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "", LayoutOrder = 1, Parent = frame })
    local ic = new("Frame", {
        Position = UDim2.fromOffset(10, 6), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = C.Accent, BackgroundTransparency = 0.8,
        BorderSizePixel = 0, Parent = head,
    }, { corner(4) })
    new("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = glyph or "•", Font = Enum.Font.GothamBold, TextSize = 10,
        TextColor3 = C.Accent, Parent = ic,
    })
    new("TextLabel", {
        Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -58, 1, 0), BackgroundTransparency = 1, Text = string.upper(title),
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, Parent = head,
    })
    local chev = new("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(12, 12),
        BackgroundTransparency = 1, Text = "▾", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Sub, Parent = head,
    })
    local body = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Parent = frame,
    }, {
        new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
    })
    local open = true
    head.Activated:Connect(function()
        open = not open
        body.Visible = open
        tween(chev, 0.2, { Rotation = open and 0 or -90 })
    end)

    local order = 0
    local function row(name, h)
        order += 1
        local r = new("Frame", { Size = UDim2.new(1, 0, 0, h or 30), BackgroundTransparency = 1, LayoutOrder = order, Parent = body })
        table.insert(PageRows[page], { r, name })
        return r
    end
    local function rowLabel(r, text, w)
        return new("TextLabel", {
            Size = UDim2.new(w or 0.5, 0, 1, 0), BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham,
            TextSize = 11, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd, Parent = r,
        })
    end
    local function dropBox(r, text)
        local box = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.5, 0, 0, 22),
            BackgroundColor3 = C.Box, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Parent = r,
        }, { corner(6), stroke(C.Stroke, 1) })
        local val = new("TextLabel", {
            Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -22, 1, 0), BackgroundTransparency = 1, Text = text,
            Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd, Parent = box,
        })
        new("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0), Size = UDim2.fromOffset(12, 12),
            BackgroundTransparency = 1, Text = "▾", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.Sub, Parent = box,
        })
        return box, val
    end

    function card:Toggle(name, default, cb)
        local state = default and true or false
        local r = row(name)
        rowLabel(r, name, 0.72)
        local sw = new("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(34, 18),
            BackgroundColor3 = state and C.Accent or C.Off, BorderSizePixel = 0, Parent = r,
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        local knob = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = state and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
            Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = sw,
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = r })
        hit.Activated:Connect(function()
            state = not state
            tween(sw, 0.2, { BackgroundColor3 = state and C.Accent or C.Off })
            tween(knob, 0.2, { Position = state and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
            if cb then task.spawn(cb, state) end
        end)
    end

    function card:Dropdown(name, options, default, cb)
        local current = default or options[1]
        local r = row(name)
        rowLabel(r, name, 0.42)
        local box, val = dropBox(r, current)
        box.Activated:Connect(function()
            openPopup(box, function(list, close)
                for k, opt in ipairs(options) do
                    local b = new("TextButton", {
                        Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = opt, Font = Enum.Font.Gotham, TextSize = 11,
                        TextColor3 = (opt == current) and C.Accent or C.Sub, AutoButtonColor = false, LayoutOrder = k, ZIndex = 42, Parent = list,
                    })
                    b.Activated:Connect(function()
                        current = opt
                        val.Text = opt
                        if cb then task.spawn(cb, opt) end
                        close()
                    end)
                end
            end, #options)
        end)
    end

    function card:Multi(name, options, cb)
        local selected = { All = true }
        local r = row(name)
        rowLabel(r, name, 0.42)
        local box, val = dropBox(r, "All")
        local function summary()
            if selected.All then return "All" end
            local t = {}
            for _, o in ipairs(options) do
                if selected[o] then t[#t + 1] = o end
            end
            return table.concat(t, ", ")
        end
        box.Activated:Connect(function()
            openPopup(box, function(list)
                local buttons = {}
                local function refresh()
                    for o, b in pairs(buttons) do
                        b.TextColor3 = selected[o] and C.Accent or C.Sub
                        b.Check.Visible = selected[o] == true
                    end
                    val.Text = summary()
                end
                for k, opt in ipairs(options) do
                    local b = new("TextButton", {
                        Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = "  " .. opt, Font = Enum.Font.Gotham, TextSize = 11,
                        TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, LayoutOrder = k, ZIndex = 42, Parent = list,
                    })
                    new("TextLabel", {
                        Name = "Check", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(12, 12),
                        BackgroundTransparency = 1, Text = "✓", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Accent, ZIndex = 43, Parent = b,
                    })
                    buttons[opt] = b
                    b.Activated:Connect(function()
                        if opt == "All" then
                            selected = { All = true }
                        else
                            selected.All = nil
                            selected[opt] = (not selected[opt]) or nil
                            local any = false
                            for _, o in ipairs(options) do
                                if selected[o] then any = true end
                            end
                            if not any then selected = { All = true } end
                        end
                        refresh()
                        if cb then task.spawn(cb, selected) end
                    end)
                end
                refresh()
            end, #options)
        end)
    end

    function card:Slider(name, min, max, default, suffix, cb)
        local value = default or min
        local r = row(name)
        rowLabel(r, name, 0.34)
        local vbox = new("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(52, 22),
            BackgroundColor3 = C.Box, BorderSizePixel = 0, Parent = r,
        }, { corner(6), stroke(C.Stroke, 1) })
        local vlbl = new("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = value .. (suffix or ""), Font = Enum.Font.GothamMedium,
            TextSize = 10, TextColor3 = C.Text, Parent = vbox,
        })
        local bar = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.36, 0, 0.5, 0), Size = UDim2.new(0.64, -62, 0, 4),
            BackgroundColor3 = C.Off, BorderSizePixel = 0, Parent = r,
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        local fill = new("Frame", {
            Size = UDim2.fromScale((value - min) / (max - min), 1), BackgroundColor3 = C.Accent, BorderSizePixel = 0, Parent = bar,
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(10, 10),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = fill,
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        local hit = new("TextButton", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.36, -4, 0.5, 0), Size = UDim2.new(0.64, -54, 1, 0),
            BackgroundTransparency = 1, Text = "", Parent = r,
        })
        local sliding = false
        local function update(x)
            local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
            value = math.floor(min + (max - min) * rel + 0.5)
            vlbl.Text = value .. (suffix or "")
            fill.Size = UDim2.fromScale((value - min) / (max - min), 1)
            if cb then task.spawn(cb, value) end
        end
        hit.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                sliding = true
                Pages[page].frame.ScrollingEnabled = false
                update(i.Position.X)
            end
        end)
        table.insert(Conns, UserInputService.InputChanged:Connect(function(i)
            if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                update(i.Position.X)
            end
        end))
        table.insert(Conns, UserInputService.InputEnded:Connect(function(i)
            if sliding and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                sliding = false
                Pages[page].frame.ScrollingEnabled = true
            end
        end))
    end

    function card:Button(name, cb)
        local r = row(name, 32)
        local b = new("TextButton", {
            Position = UDim2.fromOffset(0, 3), Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.Box, BorderSizePixel = 0,
            Text = name, Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.Text, AutoButtonColor = false, Parent = r,
        }, { corner(6), stroke(C.Stroke, 1) })
        b.Activated:Connect(function()
            b.BackgroundColor3 = C.Accent
            tween(b, 0.3, { BackgroundColor3 = C.Box })
            if cb then task.spawn(cb) end
        end)
    end

    function card:Tiles(defs)
        order += 1
        local grid = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order, Parent = body,
        }, {
            new("UIGridLayout", {
                CellSize = UDim2.new(0.5, -3, 0, 42), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder,
            }),
            new("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8) }),
        })
        local setters = {}
        for k, d in ipairs(defs) do
            local t = new("Frame", { BackgroundColor3 = C.Tile, BackgroundTransparency = 0.2, BorderSizePixel = 0, LayoutOrder = k, Parent = grid }, { corner(7), stroke(C.Stroke, 1, 0.3) })
            local tic = new("Frame", {
                Position = UDim2.fromOffset(7, 11), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = C.Accent, BackgroundTransparency = 0.8,
                BorderSizePixel = 0, Parent = t,
            }, { corner(5) })
            new("TextLabel", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = d.glyph, Font = Enum.Font.GothamBold, TextSize = 11,
                TextColor3 = C.Accent, Parent = tic,
            })
            new("TextLabel", {
                Position = UDim2.fromOffset(33, 4), Size = UDim2.new(1, -38, 0, 10), BackgroundTransparency = 1, Text = string.upper(d.label),
                Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left, Parent = t,
            })
            local v = new("TextLabel", {
                Position = UDim2.fromOffset(33, 14), Size = UDim2.new(1, -38, 0, 14), BackgroundTransparency = 1, Text = "-",
                Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, Parent = t,
            })
            local s = new("TextLabel", {
                Position = UDim2.fromOffset(33, 28), Size = UDim2.new(1, -38, 0, 10), BackgroundTransparency = 1, Text = d.sub or "",
                Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, Parent = t,
            })
            setters[d.label] = function(value, sub)
                v.Text = tostring(value)
                if sub then s.Text = sub end
            end
        end
        return setters
    end

    return card
end

----------------------------------------------------------------
-- ISI HALAMAN
----------------------------------------------------------------
local pageOrder = { "steal", "progress", "methods", "admin", "dll" }
for _, k in ipairs(pageOrder) do makePage(k) end

local function toRarSet(sel)
    if sel.All then return nil end
    local set = {}
    for k in pairs(sel) do set[lower(k)] = true end
    return set
end

local StealTiles
do
    -- Steal Brainrot
    local a = makeCard("steal", "L", "Auto Steal", "S")
    StealTiles = a:Tiles({
        { label = "Stolen", glyph = "↓", sub = "this session" },
        { label = "Status", glyph = "◔", sub = "idle" },
        { label = "Speed", glyph = "»", sub = "walk speed" },
        { label = "Target", glyph = "◎", sub = "rarity" },
    })
    a:Toggle("Auto Steal Brainrot", false, function(v)
        State.All = v
        if v then startWorker() end
    end)
    a:Toggle("Auto Steal Big Income", false, function(v)
        State.Big = v
        if v then startWorker() end
    end)
    a:Toggle("Auto Steal By Rarity", false, function(v)
        State.ByRarity = v
        if v then startWorker() end
    end)

    local f = makeCard("steal", "R", "Filter", "F")
    f:Multi("Select Rarity", RAR_OPTIONS, function(sel) State.Rar = toRarSet(sel) end)
    f:Toggle("Zone Only (skip base)", true, function(v) State.ZoneOnly = v end)
    f:Button("Debug Info", debugDump)

    -- Progression
    local p = makeCard("progress", "L", "Progression", "P")
    p:Toggle("Auto Rebirth", false, setRebirth)
    p:Toggle("Auto Jump", false, setJump)
    p:Toggle("Auto Exercise", false, setExercise)

    -- Methods
    local m = makeCard("methods", "L", "Steal Method", "M")
    m:Dropdown("Methods Steal", { "Fast Tween", "TP", "Teleport Quick Step", "Klone", "Bring Brainrot" }, "Fast Tween", function(v) State.Method = v end)
    m:Dropdown("Tween Path", { "Below", "Above" }, "Below", function(v) State.TweenPath = v end)

    -- Admin abuse
    local ad = makeCard("admin", "L", "Admin Abuse", "A")
    ad:Toggle("Instant Steal Brainrot (Admin)", false, function(v)
        State.Admin = v
        if v then startWorker() end
    end)
    ad:Dropdown("Methods Admin Abuse", { "FLUF" }, "FLUF", function(v) State.AdminMethod = v end)

    -- DLL
    local d = makeCard("dll", "L", "Utility", "D")
    d:Toggle("Anti AFK", true, function(v) State.AntiAfk = v end)
    d:Toggle("Infinite Jump", false, function(v) State.InfJump = v end)
    d:Toggle("Custom Walk Speed", false, function(v) State.WalkOn = v end)
    d:Slider("Walk Speed", 16, 150, 32, "", function(v) State.WalkSpeed = v end)

    local s = makeCard("dll", "R", "Server", "R")
    s:Button("Rejoin Server", function()
        pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
    end)
end

-- Navigasi
local pageMeta = {
    steal = { title = "Steal Brainrot", text = "Steal Brainrot", glyph = "S", pill = "Automation" },
    progress = { title = "Progression", text = "Progression", glyph = "P", pill = "Auto" },
    methods = { title = "Methods", text = "Methods", glyph = "M", pill = "Config" },
    admin = { title = "Admin Abuse", text = "Admin Abuse", glyph = "A", pill = "Event" },
    dll = { title = "DLL", text = "DLL", glyph = "D", pill = "Utility" },
}

local function showPage(key)
    CurrentPage = key
    for k, p in pairs(Pages) do p.frame.Visible = (k == key) end
    PageTitle.Text = pageMeta[key].title
    Pill.Text = pageMeta[key].pill
    SectionLbl.Text = string.upper(pageMeta[key].pill)
    for k, b in pairs(NavBtns) do
        local on = (k == key)
        tween(b, 0.15, { BackgroundTransparency = on and 0.7 or 1 })
        b.Label.TextColor3 = on and C.Text or C.Sub
    end
    SideSearch.Text = ""
    for _, e in ipairs(PageRows[key] or {}) do e[1].Visible = true end
end

for i, key in ipairs(pageOrder) do
    local meta = pageMeta[key]
    local b = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Accent, BackgroundTransparency = 1, BorderSizePixel = 0, Text = "",
        AutoButtonColor = false, LayoutOrder = i, Parent = NavList,
    }, { corner(7) })
    local gi = new("Frame", {
        Position = UDim2.fromOffset(7, 6), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = C.Accent, BackgroundTransparency = 0.8,
        BorderSizePixel = 0, Parent = b,
    }, { corner(4) })
    new("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = meta.glyph, Font = Enum.Font.GothamBold, TextSize = 10,
        TextColor3 = C.Accent, Parent = gi,
    })
    new("TextLabel", {
        Name = "Label", Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -34, 1, 0), BackgroundTransparency = 1, Text = meta.text,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = b,
    })
    NavBtns[key] = b
    b.Activated:Connect(function() showPage(key) end)
end

SideSearch:GetPropertyChangedSignal("Text"):Connect(function()
    local q = lower(SideSearch.Text)
    for _, e in ipairs(PageRows[CurrentPage] or {}) do
        e[1].Visible = (q == "" or string.find(lower(e[2]), q, 1, true) ~= nil)
    end
end)

----------------------------------------------------------------
-- FLOATING ICON (buka/tutup)
----------------------------------------------------------------
local shown = true
local function SetShown(v)
    shown = v
    if v then
        Win.Visible = true
        tween(WinScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
    else
        local tw = tween(WinScale, 0.2, { Scale = 0.9 })
        tw.Completed:Connect(function()
            if not shown then Win.Visible = false end
        end)
    end
end
CloseBtn.Activated:Connect(function() SetShown(false) end)

local Glow = new("Frame", {
    Position = UDim2.new(0, 9, 0.4, -6), Size = UDim2.fromOffset(64, 64), BackgroundColor3 = C.Accent, BackgroundTransparency = 0.75,
    BorderSizePixel = 0, Parent = Main,
}, { corner(18) })
local Float = new("ImageButton", {
    Position = UDim2.new(0, 15, 0.4, 0), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = Color3.fromRGB(8, 12, 22),
    BackgroundTransparency = 0.2, Image = CONFIG.Icon, ScaleType = Enum.ScaleType.Fit, AutoButtonColor = false, ZIndex = 2, Parent = Main,
}, { corner(12), stroke(C.Accent, 2.5) })

local function followGlow()
    Glow.Position = UDim2.new(Float.Position.X.Scale, Float.Position.X.Offset - 6, Float.Position.Y.Scale, Float.Position.Y.Offset - 6)
end
task.spawn(function()
    while Main.Parent do
        tween(Glow, 1.1, { BackgroundTransparency = 0.9 }, Enum.EasingStyle.Sine)
        task.wait(1.1)
        tween(Glow, 1.1, { BackgroundTransparency = 0.7 }, Enum.EasingStyle.Sine)
        task.wait(1.1)
    end
end)

do
    local fdrag, fstart, fpos, moved
    Float.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            fdrag, moved = true, false
            fstart, fpos = i.Position, Float.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    fdrag = false
                    if not moved then SetShown(not shown) end
                end
            end)
        end
    end)
    table.insert(Conns, UserInputService.InputChanged:Connect(function(i)
        if fdrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - fstart
            if d.Magnitude > 6 then moved = true end
            if moved then
                Float.Position = UDim2.new(fpos.X.Scale, fpos.X.Offset + d.X, fpos.Y.Scale, fpos.Y.Offset + d.Y)
                followGlow()
            end
        end
    end))
end

----------------------------------------------------------------
-- UPDATE STATUS
----------------------------------------------------------------
task.spawn(function()
    while Main.Parent do
        local h = hum()
        local speed = h and math.floor(h.WalkSpeed + 0.5) or 0
        stLbl.Text = State.Status
        stDot.BackgroundColor3 = running() and Color3.fromRGB(80, 220, 120) or C.Sub
        StealTiles["Stolen"](State.Stolen)
        StealTiles["Status"](State.Status, running() and "auto steal on" or "auto steal off")
        StealTiles["Speed"](Clone and "clone" or speed, Clone and "analog = clone" or "walk speed")
        StealTiles["Target"](State.Target, "rarity")
        task.wait(0.25)
    end
end)

Main.Destroying:Connect(function()
    State.All, State.Big, State.ByRarity, State.Admin = false, false, false, false
    State.Rebirth, State.Jump, State.Exercise = false, false, false
    removeClone()
    for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
end)

showPage("steal")
Win.Visible = true
tween(WinScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
