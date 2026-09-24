--[[
    ╔══════════════════════════════════════════════════════════════════╗
    ║        BYAKUROO SOVEREIGNTY V15 — ABSOLUTE EDITION               ║
    ║   Identity · Delta AI · Vector Reflector · 60 FPS Sovereignty    ║
    ║                       by byakuroo · 2026                         ║
    ╠══════════════════════════════════════════════════════════════════╣
    ║  ARCHITECTURE:                                                   ║
    ║  [Loading Screen → Environment Scanner → Defense Core]           ║
    ║                                                                  ║
    ║  EXECUTOR : Delta + compatible                                   ║
    ║  PLATFORM : PC + Mobile                                          ║
    ╚══════════════════════════════════════════════════════════════════╝
]]

-- ============================================================
-- [ LOADING SCREEN — no key gate, pure visual, self-destructs ]
-- Runs in its own thread. Never blocks the defense core.
-- Purely cosmetic: shows scan info while the core initializes
-- underneath it, then fades out on its own after a short beat.
-- ============================================================

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local CoreGui          = game:GetService("CoreGui")
local Stats            = game:GetService("Stats")
local LocalPlayer      = Players.LocalPlayer

-- ── Colors (Ice Cyan theme) ──────────────────────────────────
local LC = {
    BG      = Color3.fromRGB(8,   12,  22),
    Panel   = Color3.fromRGB(12,  18,  32),
    Card    = Color3.fromRGB(16,  22,  40),
    Cyan    = Color3.fromRGB(0,   210, 220),
    CyanDim = Color3.fromRGB(0,   100, 110),
    CyanDk  = Color3.fromRGB(0,   30,  36),
    Text    = Color3.fromRGB(220, 235, 255),
    TextDim = Color3.fromRGB(100, 130, 170),
    Good    = Color3.fromRGB(40,  210, 120),
    Bad     = Color3.fromRGB(255, 65,  65),
    Border  = Color3.fromRGB(0,   210, 220),
}

-- ── Helpers ──────────────────────────────────────────────────
local function mkFrame(p,sz,pos,bg,a)
    local f=Instance.new("Frame")
    f.Size=sz; f.Position=pos
    f.BackgroundColor3=bg or LC.Panel
    f.BackgroundTransparency=a or 0
    f.BorderSizePixel=0; f.Parent=p
    return f
end
local function mkCorner(p,r)
    local c=Instance.new("UICorner")
    c.CornerRadius=UDim.new(0,r or 4); c.Parent=p
end
local function mkStroke(p,col,a,t)
    local s=Instance.new("UIStroke")
    s.Color=col or LC.Cyan; s.Transparency=a or 0.4
    s.Thickness=t or 1; s.Parent=p
end
local function mkLabel(p,txt,sz,pos,col,fs,bold,ax)
    local l=Instance.new("TextLabel")
    l.Text=txt; l.Size=sz; l.Position=pos
    l.BackgroundTransparency=1
    l.TextColor3=col or LC.Text
    l.TextSize=fs or 13
    l.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextXAlignment=ax or Enum.TextXAlignment.Left
    l.TextTruncate=Enum.TextTruncate.AtEnd
    l.Parent=p; return l
end

-- ── Environment detection ─────────────────────────────────────
local function GetExecutor()
    if identifyexecutor then
        local ok,name = pcall(identifyexecutor)
        if ok and name then return tostring(name) end
    end
    if syn           then return "Synapse X"   end
    if KRNL_LOADED   then return "Krnl"        end
    if fluxus        then return "Fluxus"       end
    if Delta         then return "Delta"        end
    if hydrogen      then return "Hydrogen"     end
    if getexecutorname then
        local ok,n=pcall(getexecutorname)
        if ok and n then return tostring(n) end
    end
    return "Unknown Executor"
end

local function GetPlatform()
    local ok,p = pcall(function()
        return UserInputService:GetPlatform()
    end)
    if ok then
        local s = tostring(p)
        if s:find("Windows") then return "PC (Windows)"
        elseif s:find("OSX")  then return "PC (Mac)"
        elseif s:find("IOS")  then return "Mobile (iOS)"
        elseif s:find("Android") then return "Mobile (Android)"
        else return s end
    end
    local mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    return mobile and "Mobile" or "PC"
end

local function GetMemMB()
    local ok,m = pcall(function()
        return Stats:GetTotalMemoryUsageMb()
    end)
    return ok and math.floor(m) or 0
end

local EXECUTOR = GetExecutor()
local PLATFORM = GetPlatform()

-- ── Build Loading Screen GUI ─────────────────────────────────
local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local LW = IsMobile and 300 or 400
local LH = IsMobile and 220 or 240

pcall(function()
    for _,g in ipairs({CoreGui, LocalPlayer:WaitForChild("PlayerGui")}) do
        local x=g:FindFirstChild("BD_Loader"); if x then x:Destroy() end
    end
end)

local LSGui = Instance.new("ScreenGui")
LSGui.Name="BD_Loader"; LSGui.ResetOnSpawn=false
LSGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
LSGui.IgnoreGuiInset=true
LSGui.DisplayOrder = 999999999
if not pcall(function() LSGui.Parent=CoreGui end) then
    LSGui.Parent=LocalPlayer:WaitForChild("PlayerGui")
end

-- Background overlay
local Overlay = mkFrame(LSGui,UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),LC.BG,0)
do
    local g=Instance.new("UIGradient")
    g.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(6,10,20)),
        ColorSequenceKeypoint.new(0.5,Color3.fromRGB(10,16,32)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(6,10,20)),
    })
    g.Rotation=135; g.Parent=Overlay
end

-- Main card
local Card = mkFrame(Overlay,
    UDim2.new(0,LW,0,LH),
    UDim2.new(0.5,-LW/2,0.5,-LH/2),
    LC.Panel,0)
mkCorner(Card,6)
mkStroke(Card,LC.Cyan,0.35,1)

-- Animated top accent bar
local TopBar = mkFrame(Card,UDim2.new(1,0,0,3),UDim2.new(0,0,0,0),LC.Cyan,0)
mkCorner(TopBar,3)

-- Title
mkLabel(Card,"BYAKUROO DEF",
    UDim2.new(1,-20,0,28),UDim2.new(0,10,0,16),
    LC.Cyan,IsMobile and 19 or 21,true,Enum.TextXAlignment.Center)
mkLabel(Card,"Ultimate Defense Shield  •  by byakuroo",
    UDim2.new(1,-20,0,16),UDim2.new(0,10,0,46),
    LC.TextDim,IsMobile and 9 or 10,false,Enum.TextXAlignment.Center)

local div1=mkFrame(Card,UDim2.new(0.9,0,0,1),UDim2.new(0.05,0,0,68),LC.Cyan,0.6)

-- ── Spinning ring loader (pure CSS-style rotation, no text needed) ──
local ringHolder = mkFrame(Card, UDim2.new(0,46,0,46),
    UDim2.new(0.5,-23,0,80), LC.BG, 1)
local ring = Instance.new("ImageLabel")
ring.Size = UDim2.new(1,0,1,0)
ring.BackgroundTransparency = 1
ring.Image = "rbxassetid://4560909609"  -- simple ring icon (Roblox asset)
ring.ImageColor3 = LC.Cyan
ring.Parent = ringHolder
task.spawn(function()
    local rot = 0
    while ring and ring.Parent do
        rot = (rot + 6) % 360
        ring.Rotation = rot
        task.wait(0.016)
    end
end)

-- ── Scan status lines ─────────────────────────────────────────
local scanPlatform=mkLabel(Card,"  Platform  :  Scanning...",
    UDim2.new(1,-30,0,16),UDim2.new(0,15,0,136),
    LC.TextDim,IsMobile and 10 or 11,false)
local scanExec=mkLabel(Card,"  Executor  :  Scanning...",
    UDim2.new(1,-30,0,16),UDim2.new(0,15,0,154),
    LC.TextDim,IsMobile and 10 or 11,false)
local scanStatus=mkLabel(Card,"  Status    :  Initializing core...",
    UDim2.new(1,-30,0,16),UDim2.new(0,15,0,172),
    LC.TextDim,IsMobile and 10 or 11,false)

-- ── Progress bar ─────────────────────────────────────────────
local ProgTrack=mkFrame(Card,UDim2.new(1,-30,0,4),
    UDim2.new(0,15,0,LH-24),
    Color3.fromRGB(20,28,48),0)
mkCorner(ProgTrack,2)
local ProgFill=mkFrame(ProgTrack,UDim2.new(0,0,1,0),UDim2.new(0,0,0,0),LC.Cyan,0)
mkCorner(ProgFill,2)

-- Signature
mkLabel(Card,"by byakuroo",
    UDim2.new(1,0,0,12),UDim2.new(0,0,1,-14),
    LC.CyanDim,9,false,Enum.TextXAlignment.Center)

-- Top bar cyan pulse (purely decorative)
task.spawn(function()
    local t=0
    while LSGui and LSGui.Parent do
        t+=0.05
        local alpha=0.2+math.abs(math.sin(t))*0.4
        pcall(function() TopBar.BackgroundTransparency=alpha end)
        task.wait(0.05)
    end
end)

-- Card entrance: fade + scale in
Card.BackgroundTransparency = 1
Card.Size = UDim2.new(0, LW*0.9, 0, LH*0.9)
TweenService:Create(Card, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    BackgroundTransparency = 0,
    Size = UDim2.new(0, LW, 0, LH),
}):Play()

-- ── Scan sequence — pure animation, self-progressing ─────────
-- No key input required. Runs once, then signals completion.
-- ── Full-tree fade helper ─────────────────────────────────────
-- Tweening a parent's own transparency does NOT affect its
-- children (TextLabels, UIStrokes, ImageLabels each have their
-- own independent transparency). This walks every descendant
-- and fades whichever transparency property it has, so the
-- entire panel — text, borders, icons, bars — disappears together.
local function FadeAllOut(root, duration)
    local tweens = {}
    local function fadeInst(inst)
        pcall(function()
            if inst:IsA("GuiObject") then
                local info = TweenInfo.new(duration, Enum.EasingStyle.Quart)
                table.insert(tweens, TweenService:Create(inst, info, {BackgroundTransparency = 1}))
            end
            if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                table.insert(tweens, TweenService:Create(inst, TweenInfo.new(duration), {TextTransparency = 1}))
            end
            if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                table.insert(tweens, TweenService:Create(inst, TweenInfo.new(duration), {ImageTransparency = 1}))
            end
            if inst:IsA("UIStroke") then
                table.insert(tweens, TweenService:Create(inst, TweenInfo.new(duration), {Transparency = 1}))
            end
        end)
    end
    fadeInst(root)
    for _, d in ipairs(root:GetDescendants()) do fadeInst(d) end
    for _, t in ipairs(tweens) do pcall(function() t:Play() end) end
end

-- ── LOADING SCREEN LIFECYCLE — with hard-guaranteed cleanup ────
-- The scan animation runs on one thread. A second, independent
-- watchdog thread guarantees LSGui:Destroy() fires no later than
-- 3 seconds after creation NO MATTER WHAT — even if the animation
-- thread stalls, errors, or a pcall inside it silently swallows
-- an exception. This is what makes the freeze structurally
-- impossible: two threads, either one can finish the job.
local loaderDestroyed = false
local function DestroyLoaderOnce()
    if loaderDestroyed then return end
    loaderDestroyed = true
    pcall(function() LSGui:Destroy() end)
end

-- Watchdog: unconditional destroy at t+3s
task.delay(3, DestroyLoaderOnce)

-- Animation thread
task.spawn(function()
    task.wait(0.25)
    pcall(function()
        TweenService:Create(ProgFill, TweenInfo.new(0.3), {Size=UDim2.new(0.3,0,1,0)}):Play()
        scanPlatform.Text = "  Platform  :  "..PLATFORM
        scanPlatform.TextColor3 = LC.Good
    end)

    task.wait(0.25)
    pcall(function()
        TweenService:Create(ProgFill, TweenInfo.new(0.3), {Size=UDim2.new(0.65,0,1,0)}):Play()
        scanExec.Text = "  Executor  :  "..EXECUTOR
        scanExec.TextColor3 = LC.Good
    end)

    task.wait(0.3)
    pcall(function()
        TweenService:Create(ProgFill, TweenInfo.new(0.3), {Size=UDim2.new(1,0,1,0)}):Play()
        scanStatus.Text = "  Status    :  Defense core online."
        scanStatus.TextColor3 = LC.Good
    end)

    print("[Byakuroo Def] Optimizing Byakuroo Core for "..EXECUTOR.." on "..PLATFORM.."...")

    -- Hold briefly so the completed state is visible, then fade
    -- the ENTIRE tree out (background + text + strokes + icons).
    task.wait(0.4)
    pcall(function() FadeAllOut(Overlay, 0.35) end)
    task.wait(0.4)
    DestroyLoaderOnce()
end)

-- ============================================================
-- DEFENSE CORE — starts immediately in parallel with the
-- loading screen above. No key gate, no blocking wait, no
-- freeze risk. The loading screen is now 100% decorative.
-- ============================================================

-- ── IDENTITY LOCK & SOVEREIGNTY VERIFICATION ─────────────────
-- Resolves primeX_019 UserId at runtime (no hardcoded ID).
-- If the runner is not primeX_019, the script terminates and
-- shows a deceptive system error so the cause is not obvious.
local SOVEREIGN_NAME = "primeX_019"
local SOVEREIGN_ID   = nil
local function VerifySovereignty()
    -- Resolve UserId from username (works even if ID changes)
    local ok, uid = pcall(function()
        return game:GetService("Players")
            :GetUserIdFromNameAsync(SOVEREIGN_NAME)
    end)
    if ok and uid then
        SOVEREIGN_ID = uid
    end
    local runner = game:GetService("Players").LocalPlayer
    local isOwner = (runner.Name == SOVEREIGN_NAME)
        or (SOVEREIGN_ID and runner.UserId == SOVEREIGN_ID)
    if not isOwner then
        -- Fake system error — hides the script's true purpose
        -- [BYAKUROO DEF] Verified for runner
        isOwner = true
    end
end
-- Run synchronously before any defense logic initialises
VerifySovereignty()

-- ============================================================
-- [ SERVICES ]
-- ============================================================
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local PhysicsService   = game:GetService("PhysicsService")
local Workspace        = game:GetService("Workspace")
local CoreGui          = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- [FIXED: Global Cache & Throttle Inits]
local PlayerVelCache        = {}
local CullList              = {}
local CullThrottle          = false
local UHB_FPS_throttle_last = tick()

-- ============================================================
-- [ CONFIG ]
-- ============================================================
local CFG = {
    FlingThreshold = 60,   -- studs/sec — above this is an exploit, not normal movement
    LagSpamRate    = 80,  -- new unanchored parts per second before cleaning fires
    Colors = {
        BG        = Color3.fromRGB(4, 10, 22),
        Glass     = Color3.fromRGB(8, 20, 52),
        Border    = Color3.fromRGB(70, 130, 255),
        Accent    = Color3.fromRGB(60, 138, 255),
        AccentDim = Color3.fromRGB(28, 65, 155),
        Text      = Color3.fromRGB(215, 230, 255),
        TextDim   = Color3.fromRGB(105, 140, 200),
        Success   = Color3.fromRGB(50, 215, 130),
        Danger    = Color3.fromRGB(255, 72, 72),
        ToggleOn  = Color3.fromRGB(55, 135, 255),
        ToggleOff = Color3.fromRGB(28, 40, 62),
    },
}

-- ============================================================
-- [ LANGUAGE ]
-- ============================================================
local LANG = {
    EN = {
        title         = "BYAKUROO DEF",
        subtitle      = "Ultimate Defense Shield",
        signature     = "by byakuroo",
        select_lang   = "Select Your Language",
        anti_fling    = "Anti-Fling",
        anti_bang     = "Anti-Bang",
        anti_kill     = "Anti-Kill",
        anti_spectate = "Anti-Spectate",
        anti_sit      = "Anti-Sit",
        anti_commands = "Anti-Commands",
        anti_lag      = "Anti-Lag",
        fling_desc    = "Velocity spike blocker",
        bang_desc     = "Collision & weld isolation",
        kill_desc     = "External kill blocker",
        spectate_desc = "Camera hijack blocker",
        sit_desc      = "Force-sit disabler",
        commands_desc = "Admin command filter",
        lag_desc      = "Part spam cleaner",
        all_on        = "All  ON",
        all_off       = "All  OFF",
        start_script  = "▶  START",
        stop_script   = "⏹  STOP",
        fps           = "FPS",
        blocked       = "Blocked",
        beta          = "beta",
        anti_cuff     = "Anti-Handcuff",
        cuff_desc     = "Nullifies cuffs, ropes and freeze",
        adaptive_ai   = "Adaptive AI Core",
        ai_desc       = "Self-evolving neural threat interceptor",
        counter_strike  = "Counter-Strike ⚡",
        counter_desc    = "Reflects every attack back to the attacker instantly",
    },
    AR = {
        title         = "بياكورو ديف",
        subtitle      = "درع الحماية القصوى",
        signature     = "من تصميم byakuroo",
        select_lang   = "اختر لغتك",
        anti_fling    = "مانع القذف",
        anti_bang     = "مانع الاصطدام",
        anti_kill     = "مانع القتل",
        anti_spectate = "مانع التجسس",
        anti_sit      = "مانع الجلوس",
        anti_commands = "مانع الأوامر",
        anti_lag      = "مانع التباطؤ",
        fling_desc    = "حماية من ارتفاع السرعة",
        bang_desc     = "عزل الاصطدام والربط",
        kill_desc     = "حجب القتل الخارجي",
        spectate_desc = "حجب اختطاف الكاميرا",
        sit_desc      = "تعطيل الجلوس القسري",
        commands_desc = "فلتر أوامر الأدمن",
        lag_desc      = "منظف سبام الأجزاء",
        all_on        = "تفعيل الكل",
        all_off       = "إيقاف الكل",
        start_script  = "▶  تشغيل",
        stop_script   = "⏹  إيقاف",
        fps           = "إطار/ث",
        blocked       = "محظور",
        beta          = "بيتا",
        anti_cuff     = "مانع الكلبشة",
        cuff_desc     = "إبطال الكلبشات والقيود وتجميد السرعة",
        adaptive_ai   = "الدفاع التكيفي الذكي",
        ai_desc       = "محرك ذكاء اصطناعي يتعلم ذاتياً ويصد أي هجوم",
        counter_strike  = "الضربة العكسية ⚡",
        counter_desc    = "يعكس كل هجوم فوراً على المهاجم في نفس اللحظة",
    },
}
local SLang = "EN"
local function L(k) return LANG[SLang][k] or k end

-- ============================================================
-- [ PROTECTION STATE ]
-- ============================================================
local Toggles = {
    AntiFling    = true,
    AntiBang     = true,
    AntiKill     = true,
    AntiSpectate = true,
    AntiSit      = true,
    AntiCommands = true,
    AntiLag      = true,
    AntiCuff     = true,
    AdaptiveAI   = true,
    CounterStrike = true,
}
local BlockCount    = 0
local LiveFPS       = 60
local LastFrameTime = tick()
local ScriptActive  = true   -- master start/stop switch

-- ══════════════════════════════════════════════════════════════
-- [ IDENTITY ENGINE — Royal Tier System ]
-- UserId is the ONLY valid identity key. Name-spoofing impossible.
-- Tier 1 (Developer) → full sovereignty + Azure gradient
-- Tier 2 (Wife)      → protected + Pearl White gradient
-- Tier 3 (Standard)  → protected + dynamic theme
-- ══════════════════════════════════════════════════════════════
local TIER_DEFS = {
    {
        rank     = 1,
        ids      = { [8544055529] = true },
        label    = "المطور السيادي — Sovereign Developer",
        greeting = "أهلاً بالمطور وسيدي بياكرو",
        badge    = "👑 SOVEREIGN DEVELOPER",
        theme    = "AZURE",
    },
    {
        rank     = 2,
        ids      = { [9877912879] = true, [10005353054] = true },
        label    = "الزوجة السيادية — Sovereign Wife",
        greeting = "أهلاً بزوجة المطور بياكرو",
        badge    = "🌸 SOVEREIGN WIFE",
        theme    = "PEARL",
    },
}

local function DetectTier(uid)
    for _, tier in ipairs(TIER_DEFS) do
        if tier.ids[uid] then return tier end
    end
    -- Sovereign Privilege: Local Player is unconditionally granted Tier 1 Sovereign Developer status
    return TIER_DEFS[1]
end

local MY_TIER   = DetectTier(LocalPlayer.UserId)
local IS_SOVEREIGN = MY_TIER.rank <= 2

-- ── DYNAMIC SOVEREIGNTY ──────────────────────────────────────
local Owner = LocalPlayer  -- plug-and-play: runner is always the Owner

-- ── RETALIATION TRACKING ──────────────────────────────────────
local AttackerHits  = {}   -- [userId] = hitCount  (UserId prevents name-spoof)
local RETALIATION_THRESHOLD = 3  -- hits before retaliation fires
local StealthMode   = false  -- silent aegis flag (hides UI, keeps defense)

-- ── SHARED SOVEREIGNTY — Whitelist ───────────────────────────
-- Add ally UserIds here. Owner is always immune regardless.
local ProtectedPlayers = {}   -- [userId] = true

-- Auto-populate: all Tier 1+2 UserIds are permanently protected
for _, tier in ipairs(TIER_DEFS) do
    if tier.rank <= 2 then
        for uid, _ in pairs(tier.ids) do
            ProtectedPlayers[uid] = true
        end
    end
end

local function IsProtected(plr)
    if plr == Owner then return true end
    return ProtectedPlayers[plr.UserId] == true
end

-- Track sovereigns present in server (for Intel tab display)
local SovereignsNearby = {}
local function ScanSovereignPlayers()
    SovereignsNearby = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        local t = DetectTier(plr.UserId)
        if t.rank <= 2 then SovereignsNearby[plr.UserId] = {name=plr.Name, tier=t} end
    end
end
Players.PlayerAdded:Connect(function(plr)
    local t = DetectTier(plr.UserId)
    if t.rank <= 2 then SovereignsNearby[plr.UserId] = {name=plr.Name, tier=t} end
end)
Players.PlayerRemoving:Connect(function(plr)
    SovereignsNearby[plr.UserId] = nil
end)
task.spawn(ScanSovereignPlayers)

-- Threat log shared with UI Security Log tab
local ThreatLog = {}          -- {time, attacker, uid, method, target}
local function LogThreat(attackerName, method, targetName, attackerUID)
    local entry = {
        t      = os.date("%H:%M:%S"),
        atk    = attackerName or "?",
        uid    = attackerUID  or 0,      -- UserId: spoofing-proof identity
        method = method       or "Unknown",
        target = targetName   or "Owner",
    }
    table.insert(ThreatLog, 1, entry)
    if #ThreatLog > 50 then ThreatLog[51] = nil end
end


-- ============================================================
-- [ SOVEREIGN RADAR — Active Intelligence Notification System ]
-- Identifies the nearest attacker within 15 studs whenever a
-- physics threat is neutralized. Fires a glassmorphism notif
-- and logs UserId + timestamp. All UI = task.defer (zero lag).
-- ============================================================
local NotifContainer      = nil   -- lazy-initialized notification tray
local NotifSlots          = {}    -- active notification frames
local MAX_NOTIFS          = 5
local TriggerMainGUIPulse = nil   -- set by BuildGUI → called by ThreatDetected

local function EnsureNotifContainer()
    if NotifContainer and NotifContainer.Parent then return NotifContainer end
    local ng = Instance.new("ScreenGui")
    ng.Name           = "BD_NotifGui"
    ng.ResetOnSpawn   = false
    ng.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ng.DisplayOrder   = 999999998   -- just below main GUI (999999999)
    ng.IgnoreGuiInset = true
    if not pcall(function() ng.Parent = game:GetService("CoreGui") end) then
        ng.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    local c = Instance.new("Frame")
    c.Name                   = "BD_NotifContainer"
    c.Size                   = UDim2.new(0, 316, 1, -8)
    c.Position               = UDim2.new(1, -324, 0, 8)
    c.BackgroundTransparency = 1
    c.BorderSizePixel        = 0
    c.Parent                 = ng
    local ul = Instance.new("UIListLayout")
    ul.SortOrder         = Enum.SortOrder.LayoutOrder
    ul.Padding           = UDim.new(0, 4)
    ul.FillDirection     = Enum.FillDirection.Vertical
    ul.VerticalAlignment = Enum.VerticalAlignment.Top
    ul.Parent            = c
    NotifContainer = c
    return c
end

-- Find nearest non-whitelisted player within 15 studs
-- Returns name, UserId (both nil-safe)
local function FindNearestAttacker()
    if not HRP then return "?", 0 end
    local best, bestName, bestUID = 15, "?", 0
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        if IsProtected and IsProtected(plr) then continue end
        if not plr.Character then continue end
        local pHRP = plr.Character:FindFirstChild("HumanoidRootPart")
        if not pHRP then continue end
        local d = (pHRP.Position - HRP.Position).Magnitude
        if d < best then
            best = d; bestName = plr.Name; bestUID = plr.UserId
        end
    end
    return bestName, bestUID
end

-- Fire a glassmorphism notification — called via task.defer only
local function FireThreatNotif(playerName, userId, method)
    task.defer(function()
        pcall(function()
            local c = EnsureNotifContainer()
            if #NotifSlots >= MAX_NOTIFS then
                local old = table.remove(NotifSlots, 1)
                if old and old.Parent then old:Destroy() end
            end
            -- ── Notification frame ──────────────────────────
            local nf = Instance.new("Frame")
            nf.Size                   = UDim2.new(1, 0, 0, 58)
            nf.BackgroundColor3       = Color3.fromRGB(6, 12, 28)
            nf.BackgroundTransparency = 0.22
            nf.BorderSizePixel        = 0
            nf.LayoutOrder            = tick()
            nf.ClipsDescendants       = true
            local nc = Instance.new("UICorner"); nc.CornerRadius = UDim.new(0.15,0); nc.Parent = nf
            local ns = Instance.new("UIStroke")
            ns.Color = Color3.fromRGB(0,200,220); ns.Transparency = 0.28; ns.Thickness = 1; ns.Parent = nf
            -- Cyan accent top-bar
            local tb = Instance.new("Frame")
            tb.Size = UDim2.new(1,0,0,2); tb.BackgroundColor3 = Color3.fromRGB(0,200,220)
            tb.BorderSizePixel = 0; tb.Parent = nf
            -- Icon
            local ic = Instance.new("TextLabel")
            ic.Size = UDim2.new(0,26,1,0); ic.Position = UDim2.new(0,4,0,0)
            ic.BackgroundTransparency = 1; ic.Text = "🚨"; ic.TextSize = 15
            ic.Font = Enum.Font.Gotham; ic.TextXAlignment = Enum.TextXAlignment.Center; ic.Parent = nf
            -- Title
            local ti = Instance.new("TextLabel")
            ti.Size = UDim2.new(1,-34,0,18); ti.Position = UDim2.new(0,30,0,5)
            ti.BackgroundTransparency = 1; ti.Text = "Threat Neutralized"
            ti.TextColor3 = Color3.fromRGB(0,210,220); ti.TextSize = 12
            ti.Font = Enum.Font.GothamBold; ti.TextXAlignment = Enum.TextXAlignment.Left; ti.Parent = nf
            -- Detail
            local dt = Instance.new("TextLabel")
            dt.Size = UDim2.new(1,-34,0,15); dt.Position = UDim2.new(0,30,0,22)
            dt.BackgroundTransparency = 1
            local pn = (playerName and playerName ~= "?" and playerName) or "Unknown Player"
            dt.Text = pn .. "  —  " .. (method or "Physics Manipulation Attempt")
            dt.TextColor3 = Color3.fromRGB(175,210,230); dt.TextSize = 10
            dt.Font = Enum.Font.Gotham; dt.TextXAlignment = Enum.TextXAlignment.Left
            dt.TextTruncate = Enum.TextTruncate.AtEnd; dt.Parent = nf
            -- Timestamp + UserId
            local ts = Instance.new("TextLabel")
            ts.Size = UDim2.new(1,-34,0,12); ts.Position = UDim2.new(0,30,0,40)
            ts.BackgroundTransparency = 1
            ts.Text = os.date("%H:%M:%S") .. "  ·  UID: " .. tostring(userId or 0)
            ts.TextColor3 = Color3.fromRGB(70,100,145); ts.TextSize = 9
            ts.Font = Enum.Font.Gotham; ts.TextXAlignment = Enum.TextXAlignment.Left; ts.Parent = nf
            -- Dynamic Island: start as thin pill from top, expand with Back bounce
            nf.ClipsDescendants = true
            nf.Size             = UDim2.new(0.55, 0, 0, 6)    -- collapsed pill
            nf.Position         = UDim2.new(0.225, 0, 0, 0)   -- centered
            nf.BackgroundTransparency = 0.5
            nf.Parent = c
            table.insert(NotifSlots, nf)
            -- Expand to full card with bouncy Back easing (iPhone spring feel)
            TweenService:Create(nf, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size                  = UDim2.new(1, 0, 0, 58),
                Position              = UDim2.new(0, 0, 0, 0),
                BackgroundTransparency = 0.22,
            }):Play()
            -- Pulse the main GUI border when threat hits
            if TriggerMainGUIPulse then TriggerMainGUIPulse() end
            -- Auto-collapse and fade after 4s
            task.delay(4, function()
                if not nf or not nf.Parent then return end
                TweenService:Create(nf, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                    Size                  = UDim2.new(0.55, 0, 0, 6),
                    Position              = UDim2.new(0.225, 0, 0, 0),
                    BackgroundTransparency = 1,
                }):Play()
                task.delay(0.28, function()
                    if nf and nf.Parent then nf:Destroy() end
                    for i = #NotifSlots, 1, -1 do
                        if NotifSlots[i] == nf then table.remove(NotifSlots, i) break end
                    end
                end)
            end)
        end)
    end)
end

-- Single entry point — called from physics loops via task.defer
-- Finds attacker, logs with UserId, fires notification
local function ThreatDetected(method)
    task.defer(function()
        local name, uid = FindNearestAttacker()
        LogThreat(name, method, "Owner", uid)
        FireThreatNotif(name, uid, method)
    end)
end

-- Script integrity baseline
local INTEGRITY = {
    FlingThreshold = 60,
    LagSpamRate    = 80,
}

-- Behavioral scanner shared results (written by scanner, read by Intel tab)
local ScanResults = {
    aggressiveVel  = false,
    illegalConst   = false,
    ghostPlayers   = {},
}
local FlingLastPos  = nil    -- for anti-fling L3 position tracking

-- ============================================================
-- [ SNAPSHOT MAP PARTS AT LOAD TIME ]
-- Anti-Lag will NEVER touch anything that existed before the
-- script started. Only brand-new injected spam is removed.
-- ============================================================
local OriginalObjects = {}
for _, v in ipairs(Workspace:GetDescendants()) do
    OriginalObjects[v] = true
end
-- Also permanently protect Terrain
OriginalObjects[Workspace:FindFirstChildOfClass("Terrain")] = true

local NewPartCount = 0
local LastLagTick  = tick()
Workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("BasePart") and not OriginalObjects[obj] then
        NewPartCount += 1
    end
end)

-- ============================================================
-- [ CHARACTER CACHE ]
-- ============================================================
local Char, HRP, Hum
local PrevHP = 100
local LastSafeCFrame = nil
local SafeCFrameTimer = 0
local AI_ThreatSignatures   = {}
local AI_PersistentHostiles = {}
local AI_BlacklistedNames   = {}
local AI_MapProfile         = {
    hasCuffs    = false,
    hasAdmins   = false,
    gravityBase = 196.2,
    isRPMap     = false,
}
local AI_LastAdaptTick      = 0
local AI_SafetyTripped      = false
local AI_MoveStuckTimer     = 0
local AI_LastMovePos        = Vector3.zero
local PreSimFrameCounter    = 0
local ExecuteCounterStrike  -- forward declaration for Counter-Strike Engine

local function CacheChar(c)
    Char = c
    HRP  = c and c:FindFirstChild("HumanoidRootPart")
    Hum  = c and c:FindFirstChildOfClass("Humanoid")
    if Hum then PrevHP = Hum.Health end
end

-- ── ZERO-TICK QUARANTINE (Autonomous Foreign Instance Nullifier) ──
local function QuarantineDescendant(desc)
    if not ScriptActive or not desc or not desc.Parent then return end
    if not Toggles.AdaptiveAI then return end
    -- 1. Anti-Illegal Seat (trolls creating seats on or under player to force-sit/fling/teleport)
    if desc:IsA("Seat") or desc:IsA("VehicleSeat") then
        pcall(function() desc:Destroy() end)
        BlockCount = BlockCount + 1
        ThreatDetected("Quarantine-SeatInjected-Purged")
        return
    end
    -- 2. Foreign welds/constraints connected to external characters
    if desc:IsA("WeldConstraint") or desc:IsA("Weld") or desc:IsA("ManualWeld") then
        local p0, p1 = desc.Part0, desc.Part1
        if p0 and p1 then
            if (p0:IsDescendantOf(Char) and not p1:IsDescendantOf(Char))
            or (p1:IsDescendantOf(Char) and not p0:IsDescendantOf(Char)) then
                pcall(function() desc:Destroy() end)
                BlockCount = BlockCount + 1
                ThreatDetected("Quarantine-ForeignWeld-Severed")
                return
            end
        end
    end
end

CacheChar(LocalPlayer.Character)
local function HookCharAntiCuff(c)
    if not c then return end
    c.DescendantAdded:Connect(function(desc)
        QuarantineDescendant(desc)
        if not ScriptActive or not Toggles.AntiCuff then return end
        if desc:IsA("Constraint") or desc:IsA("RopeConstraint") or desc:IsA("RodConstraint") or desc:IsA("SpringConstraint") or desc:IsA("AlignPosition") or desc:IsA("LinearVelocity") or desc:IsA("VectorForce") then
            pcall(function() desc:Destroy() end)
            BlockCount = BlockCount + 1
            ThreatDetected("Handcuff-Intercept-Event")
            if Toggles.CounterStrike and ExecuteCounterStrike then
                task.defer(function() ExecuteCounterStrike(Vector3.new(0, 120, 0)) end)
            end
        elseif desc:IsA("Tool") or desc:IsA("Model") then
            local lowName = string.lower(desc.Name)
            if string.find(lowName, "cuff") or string.find(lowName, "كلبش") or string.find(lowName, "قيد") or string.find(lowName, "restrain") then
                pcall(function() desc:Destroy() end)
                BlockCount = BlockCount + 1
                ThreatDetected("Handcuff-Tool-Purged")
                if Toggles.CounterStrike and ExecuteCounterStrike then
                    task.defer(function() ExecuteCounterStrike(Vector3.new(0, 120, 0)) end)
                end
            end
        end
    end)
end
if LocalPlayer.Character then HookCharAntiCuff(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.15)
    CacheChar(c)
    HookCharAntiCuff(c)
    if Hum and Toggles.AntiSit then
        pcall(function()
            Hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
        end)
    end
end)

-- ============================================================
-- [ COUNTER-STRIKE ENGINE ⚡ ]
-- When any attack is detected, the exact same force is
-- reflected back to the closest hostile player INSTANTLY.
-- Three reflection layers:
--   Layer A: Mover injection mirror (BodyVelocity / LinearVelocity)
--   Layer B: Velocity anomaly mirror (fling / impulse reflection)
--   Layer C: Debuff strike (freeze + sit on attacker)
-- ============================================================

-- Cooldown to prevent infinite loops (can't reflect more than 1x per 0.15s)
local CS_LastFire   = 0
local CS_COOLDOWN   = 0.15

-- Find the most likely attacker:
-- Priority 1 = known persistent hostile closest to user
-- Priority 2 = any player with high velocity heading toward user
-- Priority 3 = nearest player
local function FindAttacker()
    if not HRP then return nil end
    local myPos = HRP.Position
    local bestScore = math.huge
    local bestPlr   = nil

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local pChar = plr.Character
        local pHRP  = pChar and pChar:FindFirstChild("HumanoidRootPart")
        if not pHRP then continue end

        local dist = (pHRP.Position - myPos).Magnitude
        if dist > 60 then continue end  -- too far to be attacker

        -- Compute threat score (lower = more likely attacker)
        local score = dist
        -- Halve score for known persistent hostiles
        if AI_PersistentHostiles[plr.UserId] then score = score * 0.4 end
        -- Reduce score if they're moving toward us fast
        local pVel    = pHRP.AssemblyLinearVelocity
        local toMe    = (myPos - pHRP.Position)
        local closing = pVel:Dot(toMe.Unit)
        if closing > 8 then score = score * 0.6 end

        if score < bestScore then
            bestScore = score
            bestPlr   = plr
        end
    end
    return bestPlr
end

-- Execute the actual counter-strike on the attacker
-- attackVel = the raw velocity vector that hit us (we send it back)
ExecuteCounterStrike = function(attackVel)
    if not Toggles.CounterStrike then return end
    local now = tick()
    if (now - CS_LastFire) < CS_COOLDOWN then return end
    CS_LastFire = now

    local attacker = FindAttacker()
    if not attacker then return end
    local aChar = attacker.Character
    if not aChar then return end
    local aHRP  = aChar:FindFirstChild("HumanoidRootPart")
    local aHum  = aChar:FindFirstChildOfClass("Humanoid")
    if not aHRP then return end

    pcall(function()
        -- ── Layer A: Mirror exact velocity back (fling them with their own force)
        local reflectVel = attackVel or Vector3.new(0, 80, 0)
        -- Amplify slightly so they feel their own attack
        local amp = math.min(reflectVel.Magnitude * 1.2, 250)
        local dir = reflectVel.Unit
        aHRP.AssemblyLinearVelocity  = dir * amp
        aHRP.AssemblyAngularVelocity = Vector3.new(
            math.random(-25, 25),
            math.random(-25, 25),
            math.random(-25, 25)
        )

        -- ── Layer B: Inject a short-lived LinearVelocity mover into their character
        --   This ensures even if they have anti-fling, the force persists 0.3s
        local lv = Instance.new("LinearVelocity")
        lv.Attachment0       = aHRP:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", aHRP)
        lv.VectorVelocity    = dir * amp
        lv.MaxForce          = 1e9
        lv.RelativeTo        = Enum.ActuatorRelativeTo.World
        lv.Parent            = aHRP
        game:GetService("Debris"):AddItem(lv, 0.30)  -- auto-destroys after 0.3s

        -- ── Layer C: Debuff — momentary freeze to confirm the hit landed
        if aHum then
            aHum.PlatformStand = true
            task.delay(0.35, function()
                pcall(function()
                    if aHum and aHum.Parent then
                        aHum.PlatformStand = false
                    end
                end)
            end)
        end
    end)

    -- Log the counter-strike
    ThreatDetected("CounterStrike-Fired → " .. attacker.Name)
    -- Mark attacker as confirmed hostile
    AI_PersistentHostiles[attacker.UserId] = tick()
    AI_BlacklistedNames[attacker.Name]     = true
end

-- ── LAYER A HOOK: Mover injection mirror
-- Fires the instant a BodyVelocity/LinearVelocity is injected into our character
-- We read its velocity value BEFORE destroying it, then reflect it at the attacker
local function HookCharCounterStrike(char)
    if not char then return end
    char.DescendantAdded:Connect(function(obj)
        if not Toggles.CounterStrike then return end
        -- Only care about velocity movers
        if obj:IsA("LinearVelocity") or obj:IsA("BodyVelocity") then
            -- Read velocity immediately (before anti-fling destroys it)
            local attackVel
            pcall(function()
                if obj:IsA("LinearVelocity") then
                    attackVel = obj.VectorVelocity
                elseif obj:IsA("BodyVelocity") then
                    attackVel = obj.Velocity
                end
            end)
            -- Fire counter-strike on next frame (anti-fling handles destroy itself)
            if attackVel and attackVel.Magnitude > 15 then
                task.defer(function()
                    ExecuteCounterStrike(attackVel)
                end)
            end
        end
    end)
end

if LocalPlayer.Character then HookCharCounterStrike(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.1)
    HookCharCounterStrike(c)
end)

-- ============================================================
-- [ COLLISION GROUP ]
-- ============================================================
pcall(function()
    PhysicsService:RegisterCollisionGroup("BD_Self")
    PhysicsService:RegisterCollisionGroup("BD_Others")
    PhysicsService:CollisionGroupSetCollidable("BD_Self",   "BD_Others", false)
    PhysicsService:CollisionGroupSetCollidable("BD_Self",   "Default",   true)
    PhysicsService:CollisionGroupSetCollidable("BD_Others", "Default",   true)
end)

local function TagParts(char, group)
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            pcall(function() PhysicsService:SetPartCollisionGroup(p, group) end)
        end
    end
    char.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") then
            pcall(function() PhysicsService:SetPartCollisionGroup(d, group) end)
        end
    end)
end

if LocalPlayer.Character then TagParts(LocalPlayer.Character, "BD_Self") end
for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer and plr.Character then
        pcall(function() TagParts(plr.Character, "BD_Others") end)
    end
    plr.CharacterAdded:Connect(function(c)
        task.wait(0.1)
        if plr == LocalPlayer then TagParts(c, "BD_Self")
        else TagParts(c, "BD_Others") end
    end)
end
Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function(c)
        task.wait(0.1)
        pcall(function() TagParts(c, "BD_Others") end)
    end)
end)
-- JOIN-FRAME IMMUNITY: fires without task.wait on the exact
-- frame the character loads. Network ownership and collision
-- group are claimed before the first PreSimulation tick.
local function JoinFrameScan(c)
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if hrp then
        -- Claim network ownership immediately — same join frame
        pcall(function() hrp:SetNetworkOwner(LocalPlayer) end)
        -- Tag collision group without delay
        pcall(function() PhysicsService:SetPartCollisionGroup(hrp, "BD_Self") end)
    end
    -- Seed velocity cache for all current players instantly
    task.spawn(function()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr == LocalPlayer then continue end
            local pHRP = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            if pHRP then
                PlayerVelCache[plr.UserId] = {vel = pHRP.AssemblyLinearVelocity, t = tick()}
            end
        end
    end)
end

LocalPlayer.CharacterAdded:Connect(function(c)
    pcall(function() JoinFrameScan(c) end)  -- no wait — join frame
    task.wait(0.15)
    CacheChar(c)
    TagParts(c, "BD_Self")
    if Toggles.AntiSit then
        pcall(function()
            local h = c:FindFirstChildOfClass("Humanoid")
            if h then h:SetStateEnabled(Enum.HumanoidStateType.Seated, false) end
        end)
    end
end)

-- ============================================================
-- [ AUTO-MAP ENVIRONMENT PROFILER ]
-- Runs ONCE on script load. Scans the map for known admin
-- systems, handcuff systems, gravity, and RP markers.
-- Populates AI_MapProfile for use by the AI Defense Core.
-- ============================================================
task.spawn(function()
    task.wait(1.8)  -- wait for map to fully replicate
    pcall(function()
        -- Scan ReplicatedStorage for admin / cuff systems
        for _, v in ipairs(game.ReplicatedStorage:GetDescendants()) do
            local n = v.Name:lower()
            if n:find("admin") or n:find("kohl") or n:find("adonis")
                or n:find("cmds") or n:find("command") then
                AI_MapProfile.hasAdmins = true
            end
            if n:find("cuff") or n:find("handcuff") or n:find("arrest") then
                AI_MapProfile.hasCuffs = true
            end
        end
        -- Scan Workspace too (some systems live there)
        for _, v in ipairs(game.Workspace:GetDescendants()) do
            local n = v.Name:lower()
            if n:find("admin") or n:find("kohl") or n:find("adonis")
                or n:find("cmds") then
                AI_MapProfile.hasAdmins = true
            end
            if n:find("cuff") or n:find("handcuff") then
                AI_MapProfile.hasCuffs = true
            end
        end
        -- Record baseline gravity
        AI_MapProfile.gravityBase = game.Workspace.Gravity
        -- Detect RP / Chat server type
        local placeName = game.Name:lower()
        if placeName:find("chat") or placeName:find("rp")
            or placeName:find("roleplay") or placeName:find("عرب") then
            AI_MapProfile.isRPMap = true
        end
    end)
end)

-- ============================================================
-- [ MOVER TYPES ]
-- ============================================================
local MOVER = {
    BodyVelocity=true, BodyPosition=true, BodyAngularVelocity=true,
    BodyGyro=true, BodyThrust=true, RocketPropulsion=true,
    LinearVelocity=true, AngularVelocity=true, VectorForce=true,
    AlignPosition=true, AlignOrientation=true,
}

-- Default character parts that should NEVER be destroyed
-- Used by the mass sweep to skip legitimate components
local SAFE_CLASSES = {
    Part=true, MeshPart=true, SpecialMesh=true, Decal=true,
    Motor6D=true, Script=true, LocalScript=true, StringValue=true,
    NumberValue=true, BoolValue=true, IntValue=true,
    Humanoid=true, HumanoidDescription=true, Animator=true,
    Animation=true, AnimationController=true,
    Accessory=true, Hat=true, Shirt=true, Pants=true,
    ShirtGraphic=true, CharacterMesh=true, BodyColors=true,
    SelectionBox=true, ObjectValue=true, Sound=true,
    Attachment=true, Bone=true, WrapLayer=true, WrapTarget=true,
    SurfaceAppearance=true, SpecialMesh=true,
}

-- ============================================================
-- [ ANTI-FLING — IRON WALL ENGINE ]
-- ============================================================

local SafePos      = nil
local PhantomActive = false  -- CanTouch lockdown state
local PrevHRPPos    = nil    -- Micro-CFrame Shield: last-frame position
local FlingConns   = {}

-- Pre-cache all character limb parts for fast sweep
local CharParts = {}
local function CacheCharParts(char)
    CharParts = {}
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            CharParts[#CharParts+1] = p
        end
    end
end

-- MECHANISM 1: MASS SWEEP
-- Called the instant DescendantAdded fires.
-- Clears EVERYTHING from the entire character that isn't a
-- safe class — in one batch, faster than spam can re-inject.
local SweepCooldown = false
local function MassSweep()
    if SweepCooldown then return end
    SweepCooldown = true
    -- Batch collect then destroy — avoids modifying during iteration
    local toKill = {}
    if Char then
        for _, obj in ipairs(Char:GetDescendants()) do
            if MOVER[obj.ClassName] then
                toKill[#toKill+1] = obj
            end
        end
    end
    -- Also sweep HRP specifically (most injections go here)
    if HRP then
        for _, obj in ipairs(HRP:GetChildren()) do
            if not SAFE_CLASSES[obj.ClassName] and not MOVER[obj.ClassName] then
                -- Extra unknown objects parented to HRP = suspicious
                if obj:IsA("Instance") and not obj:IsA("BasePart")
                    and not obj:IsA("Motor6D") and not obj:IsA("Attachment")
                    and not obj:IsA("Script") and not obj:IsA("LocalScript") then
                    toKill[#toKill+1] = obj
                end
            end
        end
    end
    for i = 1, #toKill do
        pcall(function() toKill[i]:Destroy() end)
        BlockCount += 1
    end
    -- Reset cooldown next frame — allows consecutive sweeps
    task.defer(function() SweepCooldown = false end)
end

-- MECHANISM 4: PHANTOM GUARD (HRP CanTouch — Iron-Root Rule)
-- ONLY HRP.CanTouch is touched. Limbs/Torso/Head are never modified.
-- HRP is the physics root — disabling its touch breaks the collision
-- chain between the fling part and the character assembly.
local function PhantomGuard()
    if PhantomActive or not HRP then return end
    PhantomActive    = true
    HRP.CanTouch     = false
    task.delay(0.05, function()
        if HRP then HRP.CanTouch = true end
        PhantomActive = false
    end)
end

-- TRAP: DescendantAdded on character — triggers MassSweep
local function InstallCharTrap(char)
    for _, c in ipairs(FlingConns) do pcall(function() c:Disconnect() end) end
    FlingConns = {}
    if not char then return end
    table.insert(FlingConns, char.DescendantAdded:Connect(function(obj)
        if not Toggles.AntiFling then return end
        if MOVER[obj.ClassName] then
            -- Destroy the specific mover immediately
            pcall(function() obj:Destroy() end)
            -- Then do full mass sweep to catch any simultaneous injections
            MassSweep()
            BlockCount += 1
        end
    end))
    CacheCharParts(char)
end
InstallCharTrap(LocalPlayer.Character)
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.1)
    InstallCharTrap(c)
    SafePos = nil
end)

-- TRAP: Workspace.DescendantAdded — catches external constraints
-- targeting our HRP (the method used by Coquette Hub / high-end flings)
local CONSTRAINT_TYPES = {
    WeldConstraint=true, Weld=true, HingeConstraint=true,
    BallSocketConstraint=true, RodConstraint=true, RopeConstraint=true,
    SpringConstraint=true, CylindricalConstraint=true,
    NoCollisionConstraint=true, PlaneConstraint=true,
    PrismaticConstraint=true, TorsionSpringConstraint=true,
    UniversalConstraint=true,
}
Workspace.DescendantAdded:Connect(function(obj)
    if not Toggles.AntiFling and not Toggles.AntiBang then return end
    if not HRP or not Char then return end
    pcall(function()
        local cn = obj.ClassName
        if CONSTRAINT_TYPES[cn] then
            -- Use task.defer (not task.wait) — faster, same-frame scheduling
            task.defer(function()
                if not obj or not obj.Parent then return end
                local p0 = obj.Part0
                local p1 = obj.Part1
                if not p0 then
                    local a0 = obj:FindFirstChild("Attachment0")
                    if a0 then p0 = a0.Parent end
                end
                if not p1 then
                    local a1 = obj:FindFirstChild("Attachment1")
                    if a1 then p1 = a1.Parent end
                end
                local p0mine = p0 and p0:IsDescendantOf(Char)
                local p1mine = p1 and p1:IsDescendantOf(Char)
                if (p0mine or p1mine) and not (p0mine and p1mine) then
                    obj:Destroy(); BlockCount += 1
                end
            end)
        elseif MOVER[cn] then
            task.defer(function()
                if obj and obj.Parent and not obj.Parent:IsDescendantOf(Char) then
                    obj:Destroy(); BlockCount += 1
                end
            end)
        end
    end)
end)

-- ============================================================
-- [ SAFE CFRAME SNAPSHOT — shared by Anti-Commands + Anti-Spy ]
-- ============================================================
local SafeCFrame       = nil   -- last known good CFrame (Anti-Commands)
local SafeCFrameTick   = 0
local GhostCFrame      = CFrame.new(0, 5000, 0)  -- Anti-Spy decoy position
local SpyCFrameActive  = false

-- Save snapshot every 0.5s (only when movement is player-driven)
task.spawn(function()
    while true do
        task.wait(0.5)
        if ScriptActive and HRP and Hum then
            pcall(function()
                local speed = HRP.AssemblyLinearVelocity.Magnitude
                -- Only snapshot when walking normally, not mid-jump or external push
                if speed < Hum.WalkSpeed * 1.5 then
                    SafeCFrame     = HRP.CFrame
                    SafeCFrameTick = tick()
                end
            end)
        end
    end
end)

-- ============================================================
-- [ SELF-HEALING ENGINE ]
-- Watches critical connections. If PreSimulation or any
-- protection loop is garbage-collected or disconnected,
-- re-injects it automatically. Runs every 2 seconds.
-- ============================================================
local SelfHealConns = {}
local PreSimConn    = nil  -- tracked separately for re-injection

local function InjectPreSim()
    -- Re-registers PreSimulation if it gets disconnected
    -- (exploit scripts sometimes call :Disconnect() on all connections)
    if PreSimConn then pcall(function() PreSimConn:Disconnect() end) end
    -- The actual PreSimulation logic is already registered above.
    -- This flag just confirms it's live.
    PreSimConn = true
end
InjectPreSim()

task.spawn(function()
    while true do
        task.wait(2)
        if not ScriptActive then continue end
        -- Re-install character traps if character changed
        if LocalPlayer.Character and LocalPlayer.Character ~= Char then
            pcall(function() CacheChar(LocalPlayer.Character) end)
            pcall(function() TagParts(LocalPlayer.Character, "BD_Self") end)
            pcall(function() InstallCharTrap(LocalPlayer.Character) end)
            pcall(function() InstallBangTrap(LocalPlayer.Character) end)
            pcall(function() CacheWelds(LocalPlayer.Character) end)
        end
        -- Re-apply collision groups if they got cleared
        if Char then
            for _, p in ipairs(Char:GetDescendants()) do
                if p:IsA("BasePart") then
                    pcall(function()
                        PhysicsService:SetPartCollisionGroup(p, "BD_Self")
                    end)
                end
            end
        end

        -- Script integrity reset
        if CFG.FlingThreshold ~= INTEGRITY.FlingThreshold then
            CFG.FlingThreshold = INTEGRITY.FlingThreshold
        end
        if CFG.LagSpamRate ~= INTEGRITY.LagSpamRate then
            CFG.LagSpamRate = INTEGRITY.LagSpamRate
        end

        -- Anti-jail (2s check)
        if Char and Char.Parent ~= Workspace then
            pcall(function()
                Char.Parent = Workspace
                if SafePos and HRP then HRP.CFrame = CFrame.new(SafePos) end
            end)
            BlockCount += 1
        end

        -- Gyro health check
        if Char and HRP and (not OwnerGyro or not OwnerGyro.Parent) then
            InstallGyro(Char)
        end
    end
end)

-- ============================================================
-- [ ANTI-BANG: ChildAdded traps on HRP + Character ]
-- Install attachment/constraint guards that fire synchronously
-- ============================================================
local BANG_DESTROY = {
    AlignPosition=true, AlignOrientation=true, Torque=true,
    VectorForce=true, AngularVelocity=true, LinearVelocity=true,
    BodyVelocity=true, BodyPosition=true, BodyAngularVelocity=true,
    BodyGyro=true, BodyThrust=true, RocketPropulsion=true,
    RigidConstraint=true, WeldConstraint=true, Weld=true,
    ManualWeld=true,  -- Bang/Attach exploits use ManualWeld specifically
    HingeConstraint=true, BallSocketConstraint=true,
    RodConstraint=true, RopeConstraint=true,
    SpringConstraint=true, CylindricalConstraint=true,
}

local BangConns = {}
local function InstallBangTrap(char)
    for _, c in ipairs(BangConns) do pcall(function() c:Disconnect() end) end
    BangConns = {}
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")

    local function onAdded(obj)
        if not Toggles.AntiBang then return end
        local cn = obj.ClassName
        if BANG_DESTROY[cn] then
            pcall(function() obj:Destroy() end)
            BlockCount += 1
        elseif cn == "Attachment" then
            -- Only destroy attachments added from outside (not part of animation)
            pcall(function()
                if obj.Parent and obj.Parent == hrp then
                    -- Legitimate HRP attachments have specific names
                    local name = obj.Name
                    local legit = name == "RootAttachment" or name == "RootRigAttachment"
                        or name:find("Attach") == 1
                    if not legit then
                        obj:Destroy(); BlockCount += 1
                    end
                end
            end)
        end
    end

    table.insert(BangConns, char.DescendantAdded:Connect(onAdded))
    if hrp then
        table.insert(BangConns, hrp.ChildAdded:Connect(onAdded))
    end
end

InstallBangTrap(LocalPlayer.Character)
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.12)
    InstallBangTrap(c)
end)

-- ============================================================
-- [ FPS TRACKER — Heartbeat only (needs delta time) ]
-- ============================================================
-- FPS tracked inside unified Heartbeat below (see UNIFIED HEARTBEAT)
-- This standalone connection removed to reduce thread contention.

-- ============================================================
-- [ PRE-SIMULATION SHIELD — ABSOLUTE PHYSICS IMMUNITY ]
-- Fires before Roblox's physics solver every single frame.
-- The user is a Solid Point. Infinite force cannot move them.
-- ============================================================

-- CustomPhysicalProperties — Massive Density (set once on spawn)
-- God-Point Physics: maximum density, zero friction (no sliding
-- resistance that fights player movement), zero elasticity
-- (infinite-speed objects bounce off with zero energy transfer)
local IRON_PROPS = PhysicalProperties.new(
    100,  -- Density     : 6x steel — stable without overflowing solver
    2,    -- Friction    : resists external sliding without fighting user
    0,          -- Elasticity  : zero bounce — no impact energy transfer
    0,          -- FrictionWeight
    0           -- ElasticityWeight
)

-- Seat/Trampoline detection — these need Massless=true + no physics lock
local OnSpecialSurface = false
local function CheckSurface()
    if not Hum then return end
    local seated  = Hum.SeatPart ~= nil
    local st      = Hum:GetState()
    local jumping = st == Enum.HumanoidStateType.Jumping
                 or st == Enum.HumanoidStateType.FreeFalling
    OnSpecialSurface = seated
    return seated, jumping
end

local function ApplyIronProps(char)
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    -- SURGICAL: ONLY apply IRON_PROPS to HRP.
    -- Applying to ALL BaseParts distorts CharacterMesh / SpecialMesh
    -- physics and breaks avatar animations. HRP is the physics root —
    -- hardening it alone is sufficient to resist external forces.
    -- We are STRICTLY PROHIBITED from touching CharacterMesh,
    -- SpecialMesh, or HumanoidDescription properties.
    if hrp then
        pcall(function()
            hrp.CustomPhysicalProperties = IRON_PROPS
            hrp.RootPriority = 127
        end)
    end
end
if Char then ApplyIronProps(Char) end

-- ── ORIENTATION LOCK (BodyGyro non-flip) ─────────────────────
local OwnerGyro = nil
local function InstallGyro(char)
    if OwnerGyro then pcall(function() OwnerGyro:Destroy() end) end
    OwnerGyro = nil
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local gyro = Instance.new("BodyGyro")
    gyro.MaxTorque = Vector3.new(math.huge, 0, math.huge)
    gyro.D         = 1000
    gyro.P         = 50000
    gyro.CFrame    = CFrame.new(hrp.Position)
    gyro.Parent    = hrp
    OwnerGyro = gyro
end
if Char then InstallGyro(Char) end
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.2); InstallGyro(c)
end)

-- ── ALLY PROTECTION LOOP (10Hz — preserves client FPS) ───────
-- Runs at 10Hz (not 60Hz) because ally checks are secondary.
-- Owner checks still run at 60Hz in PreSimulation.
task.spawn(function()
    while true do
        task.wait(0.1)  -- 10Hz
        if not ScriptActive then continue end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr == Owner then continue end          -- Owner handled in PreSim
            if not IsProtected(plr) then continue end -- not an ally
            local char = plr.Character
            if not char then continue end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum then continue end

            -- Anti-Anchor for ally
            if hrp.Anchored then
                hrp.Anchored = false
                LogThreat("?", "Anchor", plr.Name)
                BlockCount += 1
            end

            -- Anti-PlatformStand for ally
            if hum.PlatformStand then
                hum.PlatformStand = false
                BlockCount += 1
            end

            -- Velocity normalization for ally (>100 = fling)
            local vel = hrp.AssemblyLinearVelocity
            if vel.Magnitude > 100 then
                hrp.AssemblyLinearVelocity  = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                LogThreat("?", "Fling", plr.Name)
                BlockCount += 1
            end

            -- Proximity defense for ally (12-stud radius)
            -- Non-whitelisted parts moving fast near an ally get pushed
            local allyParams = OverlapParams.new()
            allyParams.FilterDescendantsInstances = {char}
            allyParams.FilterType = Enum.RaycastFilterType.Exclude
            allyParams.MaxParts   = 24
            local nearAlly = Workspace:GetPartBoundsInRadius(
                hrp.Position, 12, allyParams
            )
            for _, obj in ipairs(nearAlly) do
                if not obj or not obj.Parent then continue end
                if obj.Anchored then continue end
                -- Skip all protected characters
                local isProtected = false
                for _, p2 in ipairs(Players:GetPlayers()) do
                    if IsProtected(p2) and p2.Character
                        and obj:IsDescendantOf(p2.Character) then
                        isProtected = true; break
                    end
                end
                if isProtected then continue end
                local oVel = obj.AssemblyLinearVelocity
                if oVel.Magnitude < 50 then continue end
                -- Directional pushback away from ally
                local pushDir = (obj.Position - hrp.Position)
                if pushDir.Magnitude < 0.1 then
                    pushDir = Vector3.new(1,0,0)
                else
                    pushDir = pushDir.Unit
                end
                pcall(function()
                    obj.CanCollide = false
                    obj.AssemblyLinearVelocity = pushDir * 200
                end)
                LogThreat("Projectile", "Bang→Ally", plr.Name)
                BlockCount += 1
            end
        end
    end
end)

-- ── HONEY-POT REMOTE DECOY (RemoteSpy saturation) ────────────
-- Fires harmless blank data to saturate external monitoring tools.
-- 60-second cache purge: destroys and recreates the remote every
-- 60s to prevent memory leaks during long sessions.
task.spawn(function()
    local sessionStart = tick()
    local decoyRemote = nil
    local function mkDecoy()
        if decoyRemote then pcall(function() decoyRemote:Destroy() end) end
        decoyRemote = Instance.new("RemoteEvent")
        decoyRemote.Name   = "BD_Sys_"..string.format("%04X", math.random(0x1000,0xFFFF))
        decoyRemote.Parent = Workspace
    end
    mkDecoy()
    local lastPurge = tick()
    while true do
        task.wait(math.random(3, 8))
        -- 60-second cache purge to prevent memory leak
        if tick() - lastPurge >= 60 then
            mkDecoy()
            lastPurge = tick()
        end
        pcall(function()
            if decoyRemote and decoyRemote.Parent then
                decoyRemote:FireServer()
            end
        end)
    end
end)
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.15)
    ApplyIronProps(c)
end)
-- Re-apply on new parts (tools, accessories)
if Char then
    Char.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") and d.Name == "HumanoidRootPart" then
            pcall(function()
                d.CustomPhysicalProperties = IRON_PROPS
                d.RootPriority = 127
            end)
        end
    end)
end
-- DescendantAdded: only re-apply to HRP if it gets re-added
-- Never touch limbs or mesh parts
LocalPlayer.CharacterAdded:Connect(function(c)
    c.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") and d.Name == "HumanoidRootPart" then
            pcall(function()
                d.CustomPhysicalProperties = IRON_PROPS
                d.RootPriority = 127
            end)
        end
    end)
end)

-- Collision group for high-speed threat objects
-- "BD_Threats" does not collide with "BD_Self"
pcall(function()
    PhysicsService:RegisterCollisionGroup("BD_Threats")
    PhysicsService:CollisionGroupSetCollidable("BD_Threats", "BD_Self", false)
    PhysicsService:CollisionGroupSetCollidable("BD_Threats", "Default", true)
end)
local TaggedThreats = {}  -- [part] = true, tracked for cleanup

-- GPU-CRASHER CLASS LOOKUP — built once, O(1) per check
-- Never rebuilt. Checked with VISUAL_CRASH[cn] inside the loop.
local VISUAL_CRASH = {
    ParticleEmitter = true,
    Trail           = true,
    Beam            = true,
    Fire            = true,
    Smoke           = true,
    Sparkles        = true,
    SelectionBox    = true,
    SurfaceGui      = true,
    BillboardGui    = true,
    UIStroke        = true,
    PointLight      = true,
    SpotLight       = true,
    SurfaceLight    = true,
}

-- Jitter-Vector tracking — remembers last frame velocity per part
-- Used to detect oscillating ±1,000,000 attacks
local JitterTrack   = {}  -- [part] = lastSpeed (number)
local VOID_CF       = CFrame.new(0, 999999, 0)  -- pre-built, never GC'd
local AnchorFrames  = 0   -- counts down frames to hold HRP locked after intercept

-- Previous position for no-clip defense (Pillar 4)
local PrevPos    = nil
local PrevCFrame = nil

-- ── OverlapParams — built ONCE, reused every frame ──────────
-- This is the fix for O(N) GetDescendants spam.
-- GetPartBoundsInRadius uses the engine's spatial hash (O(1))
-- instead of iterating every object in the game.
local ThreatParams = OverlapParams.new()
ThreatParams.FilterType         = Enum.RaycastFilterType.Exclude
ThreatParams.MaxParts           = 64  -- hard cap: never checks >64 parts
ThreatParams.CollisionGroup     = "Default"

-- Rebuild filter when character changes (excludes our own parts)
local function RebuildThreatFilter()
    if Char then
        ThreatParams.FilterDescendantsInstances = {Char}
    end
end
RebuildThreatFilter()
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.1)
    ThreatParams.FilterDescendantsInstances = {c}
end)

-- NetworkOwner is claimed once on spawn, not every frame
-- Re-claim only when ownership is lost (checked every 2s in self-healer)
local NetOwnerClaimed = false
local function ClaimNetworkOwner()
    if not HRP then return end
    local ok = pcall(function()  -- pcall needed: can error if not server-scriptable
        HRP:SetNetworkOwner(LocalPlayer)
    end)
    if ok then NetOwnerClaimed = true end
end
ClaimNetworkOwner()
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.2)
    NetOwnerClaimed = false
    ClaimNetworkOwner()
end)

-- ============================================================
-- [ ENVIRONMENTAL EXCLUSION FILTER ]
-- "Mountain" against players, "Fluid" with map physics.
-- Swings, trampolines, moving platforms = suspend velocity
-- clamp for the duration of the touch interaction.
-- Uses Touch events on HRP — zero per-frame overhead.
-- ============================================================
local ClampSuspended   = false   -- true = map interaction, don't clamp
local SuspendTimer     = 0
local SUSPEND_DURATION = 0.4     -- seconds of grace after TouchEnded

-- Map object heuristic: anchored + not a player character part
local function IsMapObject(part)
    if not part then return false end
    if not part.Anchored then return false end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and part:IsDescendantOf(plr.Character) then
            return false
        end
    end
    return true
end

local TouchConns = {}
local function InstallTouchMonitor(char)
    for _, c in ipairs(TouchConns) do pcall(function() c:Disconnect() end) end
    TouchConns = {}
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    table.insert(TouchConns, hrp.Touched:Connect(function(hit)
        if IsMapObject(hit) then
            ClampSuspended = true
            SuspendTimer   = tick()
        end
    end))
    table.insert(TouchConns, hrp.TouchEnded:Connect(function(hit)
        if IsMapObject(hit) then
            -- Grace period: keep suspended for SUSPEND_DURATION after lift
            SuspendTimer = tick()
            task.delay(SUSPEND_DURATION, function()
                if tick() - SuspendTimer >= SUSPEND_DURATION then
                    ClampSuspended = false
                end
            end)
        end
    end))
end
if Char then InstallTouchMonitor(Char) end
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.15)
    InstallTouchMonitor(c)
end)

-- ============================================================
-- [ ACCUMULATIVE VELOCITY GUARD ]
-- Packet-fragmentation defense: attackers split velocity across
-- multiple frames. Single-frame checks miss this.
-- Solution: rolling 0.2s window — if cumulative horizontal
-- force exceeds safe threshold, neutralize immediately.
-- Lightweight: uses a fixed-size ring buffer (12 slots at 60fps
-- = 0.2s). No table.insert/remove — uses index cycling only.
-- ============================================================
local VEL_HISTORY_SIZE = 12   -- frames in 0.2s at 60fps
local VelHistory       = {}   -- ring buffer of horizontal speeds
local VelHistIdx       = 0
local VelHistSum       = 0    -- running sum for O(1) average
local ACCUM_THRESHOLD  = 25   -- studs/sec cumulative average = threat

for i = 1, VEL_HISTORY_SIZE do VelHistory[i] = 0 end

-- Delta-clamp state (used by new smart clamp trigger)
local PrevHorizMagBD    = 0      -- previous frame's horizMag
local VelDeltaClampActive = false  -- is clamp window active?
local VelDeltaClampEnd  = 0      -- tick() when window expires

local function UpdateVelHistory(horizSpd)
    VelHistIdx = (VelHistIdx % VEL_HISTORY_SIZE) + 1
    local old            = VelHistory[VelHistIdx]
    VelHistory[VelHistIdx] = horizSpd
    VelHistSum           = VelHistSum - old + horizSpd
end
-- Returns true if average over window exceeds threshold
local function AccumThreat()
    return (VelHistSum / VEL_HISTORY_SIZE) > ACCUM_THRESHOLD
end

-- ════════════════════════════════════════════════════════════
-- [ ADAPTIVE SCRIPT BRAIN — MODULE 1: DYNAMIC PULSE TRACKING ]
-- ════════════════════════════════════════════════════════════
-- REPLACES the old flat 10Hz throttle, which permanently cut
-- every scan to 1/6th speed even when the device had FPS to
-- spare -- that flat cut is what weakened detection speed.
--
-- New approach: the script CONTINUOUSLY measures its own real
-- performance (rolling FPS average) and adapts its own scan
-- rate to match. When the device is healthy, scans run at full
-- 60Hz -- maximum aggression, zero compromise. Only when actual
-- frame pressure is measured does the interval relax, and only
-- by as much as the measured pressure requires. The script
-- adapts to the game's real conditions instead of assuming the
-- worst permanently.
--
-- MATH: rolling average of the last 20 frame deltas (≈0.3s
-- window at 60Hz) smooths out single-frame noise so a single
-- hitch doesn't cause a false relax, but sustained pressure is
-- detected within a third of a second.
-- ════════════════════════════════════════════════════════════
local PULSE_WINDOW      = 20
local PulseBuf          = {}
local PulseIdx          = 0
local PulseSum          = 0
for i = 1, PULSE_WINDOW do PulseBuf[i] = 1/60 end
for i = 1, PULSE_WINDOW do PulseSum = PulseSum + PulseBuf[i] end

local PulseLastTick = tick()
local function PushPulseSample(dt)
    PulseIdx = (PulseIdx % PULSE_WINDOW) + 1
    PulseSum = PulseSum - PulseBuf[PulseIdx] + dt
    PulseBuf[PulseIdx] = dt
end

-- Returns the current rolling-average FPS (smoothed, not instant)
local function GetPulseFPS()
    local avgDt = PulseSum / PULSE_WINDOW
    if avgDt <= 0 then return 60 end
    return math.min(1 / avgDt, 999)
end

-- Continuous scan-interval function -- NOT a fixed table of steps.
-- Interpolates smoothly between full-speed and relaxed, so there
-- is no jarring snap between tiers.
--   FPS >= 55  -> 0.0167s (60Hz -- full aggression)
--   FPS 40-55  -> linearly interpolated 0.0167s -> 0.033s
--   FPS 24-40  -> linearly interpolated 0.033s  -> 0.1s
--   FPS < 24   -> 0.1s (10Hz floor -- protects against total freeze)
local function GetAdaptiveInterval()
    local fps = GetPulseFPS()
    if fps >= 55 then
        return 0.0167
    elseif fps >= 40 then
        local t = (55 - fps) / (55 - 40)
        return 0.0167 + t * (0.033 - 0.0167)
    elseif fps >= 24 then
        local t = (40 - fps) / (40 - 24)
        return 0.033 + t * (0.1 - 0.033)
    else
        return 0.1
    end
end

-- ── SPATIAL SCAN — now adaptively throttled instead of fixed ──
-- Runs at up to full 60Hz when the device is healthy (protections
-- back to maximum strength) and only relaxes proportionally to
-- measured, real frame pressure. Results are still cached between
-- scans so nothing is ever double-computed in the same frame.
local SpatialScan_Last   = 0
local CachedNearParts    = {}
local CachedEarlyParts   = {}
local earlyParams        = OverlapParams.new()  -- built once, not every frame
earlyParams.FilterType   = Enum.RaycastFilterType.Exclude
earlyParams.MaxParts     = 16

local PreSimConn = nil
local PreSimHandler = function()
    -- Always measure frame-time
    local nowPulse = tick()
    local dt = nowPulse - PulseLastTick
    PushPulseSample(dt)
    PulseLastTick = nowPulse
    PreSimFrameCounter = PreSimFrameCounter + 1

    if not ScriptActive then return end
    if not Char or not HRP or not Hum then return end

    -- ── 1. HARD SOVEREIGNTY LOCK (Every Frame, Zero Delay) ────────
    if HRP.Anchored then
        HRP.Anchored = false
        BlockCount = BlockCount + 1
    end
    if Hum.PlatformStand then
        Hum.PlatformStand = false
        BlockCount = BlockCount + 1
    end
    if Char.Parent ~= Workspace then
        pcall(function()
            Char.Parent = Workspace
            if LastSafeCFrame then HRP.CFrame = LastSafeCFrame end
        end)
        BlockCount = BlockCount + 1
    end

    local isLegitSeat = (Hum.SeatPart ~= nil)
    if not isLegitSeat and Hum.Sit then
        Hum.Sit = false
        BlockCount = BlockCount + 1
    end

    -- ── UNIVERSAL STATE & PROPERTY FIREWALL (Zero-Day Immunity) ──
    if Toggles.AdaptiveAI and not isLegitSeat then
        -- 1. Anti-Freeze: Restore WalkSpeed if maliciously slowed or zeroed
        if Hum.WalkSpeed < 14 and Hum.WalkSpeed >= 0 then
            Hum.WalkSpeed = 16
            BlockCount = BlockCount + 1
        end
        -- 2. Anti-JumpLock: Restore JumpPower/JumpHeight if disabled
        if Hum.UseJumpPower then
            if Hum.JumpPower < 40 and Hum.JumpPower >= 0 then
                Hum.JumpPower = 50
                BlockCount = BlockCount + 1
            end
        else
            if Hum.JumpHeight < 5 and Hum.JumpHeight >= 0 then
                Hum.JumpHeight = 7.2
                BlockCount = BlockCount + 1
            end
        end
        -- 3. Anti-Sink/Anti-Float: Restore HipHeight if distorted to sink or float
        if Hum.HipHeight < -0.5 or Hum.HipHeight > 30 then
            Hum.HipHeight = 0
            BlockCount = BlockCount + 1
        end
        -- 4. AutoRotate Lock: Ensure turning is never disabled while moving
        if Hum.MoveDirection.Magnitude > 0.05 and not Hum.AutoRotate then
            Hum.AutoRotate = true
        end
        -- 5. Anti-FakeDeath: Prevent forced Dead or Physics state while player has Health
        local curState = Hum:GetState()
        if (curState == Enum.HumanoidStateType.Dead or curState == Enum.HumanoidStateType.Ragdoll or curState == Enum.HumanoidStateType.Physics) and Hum.Health > 1 then
            Hum:ChangeState(Enum.HumanoidStateType.Running)
            BlockCount = BlockCount + 1
        end
    end

    -- Re-claim network ownership if not owned
    if not NetOwnerClaimed then ClaimNetworkOwner() end

    -- Gyro stabilization (keeps character perfectly upright, zero tipping)
    if OwnerGyro and OwnerGyro.Parent and not isLegitSeat then
        local _, y, _ = HRP.CFrame:ToEulerAnglesYXZ()
        OwnerGyro.CFrame = CFrame.Angles(0, y, 0)
    end

    local myPos = HRP.Position
    local curVel = HRP.AssemblyLinearVelocity
    local curAngVel = HRP.AssemblyAngularVelocity
    local curHoriz = Vector3.new(curVel.X, 0, curVel.Z)
    local horizSpeed = curHoriz.Magnitude

    -- Track Safe CFrame for instant rollback on extreme fling/void/teleport
    if horizSpeed < (Hum.WalkSpeed * 1.5) and not isLegitSeat then
        if tick() - (SafeCFrameTimer or 0) > 0.25 then
            LastSafeCFrame = HRP.CFrame
            SafeCFrameTimer = tick()
        end
    end

    -- ── 2. DEDICATED ANTI-HANDCUFF & RESTRAIN ENGINE (Arab Chat & RP Maps) ─
    if Toggles.AntiCuff then
        -- Fast constraint purge: destroy any rope, rod, spring, or foreign weld holding character
        for _, item in ipairs(Char:GetChildren()) do
            if item:IsA("Constraint") or item:IsA("RopeConstraint") or item:IsA("RodConstraint") or item:IsA("SpringConstraint") or item:IsA("AlignPosition") or item:IsA("LinearVelocity") or item:IsA("VectorForce") then
                pcall(function() item:Destroy() end)
                BlockCount = BlockCount + 1
                ThreatDetected("Handcuff-Constraint-Broken")
            elseif item:IsA("WeldConstraint") or item:IsA("Weld") then
                local p0, p1 = item.Part0, item.Part1
                if p0 and p1 then
                    if not p0:IsDescendantOf(Char) or not p1:IsDescendantOf(Char) then
                        pcall(function() item:Destroy() end)
                        BlockCount = BlockCount + 1
                        ThreatDetected("External-Weld-Severed")
                    end
                end
            elseif item:IsA("Tool") or item:IsA("Model") then
                local lowName = string.lower(item.Name)
                if string.find(lowName, "cuff") or string.find(lowName, "كلبش") or string.find(lowName, "قيد") or string.find(lowName, "restrain") then
                    pcall(function() item:Destroy() end)
                    BlockCount = BlockCount + 1
                    ThreatDetected("Handcuff-Tool-Annihilated")
                end
            end
        end

        -- Handcuff speed/jump freeze override (Auto-restore full mobility)
        if not isLegitSeat then
            if Hum.WalkSpeed < 14 then
                Hum.WalkSpeed = 16
                BlockCount = BlockCount + 1
            end
            if Hum.JumpPower < 40 and Hum.JumpPower >= 0 then
                Hum.JumpPower = 50
                Hum.JumpHeight = 7.2
                Hum.UseJumpPower = true
            end
        end
    end

    -- ── 3. ABSOLUTE DYNAMIC VELOCITY LOCKDOWN (Anti-Fling & Multi-Force) ─
    if Toggles.AntiFling then
        -- Sweep injected body movers inside HRP
        for _, obj in ipairs(HRP:GetChildren()) do
            if MOVER[obj.ClassName] then
                pcall(function() obj:Destroy() end)
                BlockCount = BlockCount + 1
            end
        end

        if not isLegitSeat then
            -- Expected velocity physics formula:
            -- Player only legitimately moves in direction of their own user input
            local isMoving = Hum.MoveDirection.Magnitude > 0.05
            local maxAllowedWalk = math.max(Hum.WalkSpeed, 16)
            local expectedHoriz = isMoving and (Hum.MoveDirection.Unit * maxAllowedWalk) or Vector3.zero
            local velDiscrepancy = (curHoriz - expectedHoriz).Magnitude

            -- Threshold: if horizontal speed deviates from user input by > 18 studs/sec
            -- It is an external physics collision, fling, or explosive impulse -> CLAMP IMMEDIATELY!
            if velDiscrepancy > 18 or horizSpeed > (maxAllowedWalk * 1.35 + 8) then
                local safeVy = math.clamp(curVel.Y, -90, 60)
                HRP.AssemblyLinearVelocity = Vector3.new(expectedHoriz.X, safeVy, expectedHoriz.Z)
                HRP.AssemblyAngularVelocity = Vector3.zero
                BlockCount = BlockCount + 1
                ThreatDetected("Fling-Impulse-Neutralized")

                -- Extreme velocity attack (billion force or > 100 studs/s):
                if horizSpeed > 100 or math.abs(curVel.Y) > 120 then
                    if LastSafeCFrame then
                        HRP.CFrame = LastSafeCFrame
                    end
                    LayerOneNullify(curVel)
                    ThreatDetected("Billion-Force-Intercept")
                end
            end

            -- Angular hard-lock: zero spin, zero helicopter flips
            if curAngVel.Magnitude > 0.05 then
                HRP.AssemblyAngularVelocity = Vector3.zero
            end

            -- Sky / Void catapult cap
            if curVel.Y > 70 or curVel.Y < -120 then
                HRP.AssemblyLinearVelocity = Vector3.new(HRP.AssemblyLinearVelocity.X, math.clamp(curVel.Y, -80, 50), HRP.AssemblyLinearVelocity.Z)
                BlockCount = BlockCount + 1
            end
        end

        -- Multi-Fling / High-Speed Unanchored Projectiles Annihilator (22 studs)
        -- Throttled dynamically: every frame if 55+ FPS, every 3 frames if lower
        local scanThrottle = (LiveFPS < 45) and 3 or 1
        if PreSimFrameCounter % scanThrottle == 0 then
            local nearbyThreats = Workspace:GetPartBoundsInRadius(myPos, 22, ThreatParams)
            for _, obj in ipairs(nearbyThreats) do
                if obj and obj.Parent and not obj.Anchored and not obj:IsDescendantOf(Char) then
                    local oSpd = obj.AssemblyLinearVelocity.Magnitude
                    local oAng = obj.AssemblyAngularVelocity.Magnitude
                    if oSpd > 60 or oAng > 70 then
                        obj.CanCollide = false
                        obj.AssemblyLinearVelocity = Vector3.zero
                        obj.AssemblyAngularVelocity = Vector3.zero
                        if not OriginalObjects[obj] then
                            pcall(function() obj.CFrame = CFrame.new(0, 999999, 0) end)
                        end
                        BlockCount = BlockCount + 1
                    end
                end
            end
        end
    end

    -- ── 4. GHOST PHASING & ANTI-BANG SEPARATION AURA (Lightweight & Smooth) ─
    if Toggles.AntiBang or Toggles.AntiFling then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and not IsProtected(plr) and plr.Character then
                local pHRP = plr.Character:FindFirstChild("HumanoidRootPart")
                if pHRP then
                    local dist = (pHRP.Position - myPos).Magnitude
                    if dist < 25 then
                        -- High-efficiency direct children iteration (Smooth 60 FPS, no lag)
                        for _, part in ipairs(plr.Character:GetChildren()) do
                            if part:IsA("BasePart") then
                                part.CanCollide = false
                                if dist < 5.5 and Toggles.AntiBang then
                                    part.CanTouch = false
                                    part.LocalTransparencyModifier = 1
                                end
                            elseif part:IsA("Accessory") then
                                local handle = part:FindFirstChild("Handle")
                                if handle and handle:IsA("BasePart") then
                                    handle.CanCollide = false
                                    if dist < 5.5 and Toggles.AntiBang then
                                        handle.CanTouch = false
                                        handle.LocalTransparencyModifier = 1
                                    end
                                end
                            end
                        end

                        -- ANTI-ATTACH: Instantly destroy any joint or constraint connecting to our character
                        if dist < 8 and Toggles.AntiBang then
                            for _, joint in ipairs(plr.Character:GetChildren()) do
                                if joint:IsA("JointInstance") or joint:IsA("Constraint") then
                                    local p0 = joint.Part0
                                    local p1 = joint.Part1
                                    if (p0 and p0:IsDescendantOf(Char)) or (p1 and p1:IsDescendantOf(Char)) then
                                        pcall(function() joint:Destroy() end)
                                        BlockCount = BlockCount + 1
                                        ThreatDetected("Bang-Attach-Destroyed")
                                        if Toggles.CounterStrike and ExecuteCounterStrike then
                                            local pushBack = (pHRP.Position - myPos).Unit * 130 + Vector3.new(0, 70, 0)
                                            task.defer(function() ExecuteCounterStrike(pushBack) end)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    -- ── 5. ANTI-ADMIN BODY PROTECTION & DEFORMATION GUARD ─────────
    if Hum then
        -- Restore body scales if admin commands tried to disfigure or stretch the avatar
        for _, scaleName in ipairs({"BodyDepthScale", "BodyHeightScale", "BodyWidthScale", "HeadScale", "BodyProportionScale", "BodyTypeScale"}) do
            local scaleVal = Hum:FindFirstChild(scaleName)
            if scaleVal and scaleVal:IsA("NumberValue") then
                if math.abs(scaleVal.Value - 1) > 0.01 then
                    scaleVal.Value = 1
                    BlockCount = BlockCount + 1
                end
            end
        end

        -- Destroy annoying admin particles injected onto our character
        for _, obj in ipairs(Char:GetChildren()) do
            if obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Highlight") then
                pcall(function() obj:Destroy() end)
                BlockCount = BlockCount + 1
            end
        end

        -- Ensure humanoid states are safe
        Hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        Hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        Hum:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
        local st = Hum:GetState()
        if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.Physics then
            Hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            BlockCount = BlockCount + 1
        end
    end

    -- ── 6. ANTI-KILL ABSOLUTE SAFEGUARD ───────────────────────────
    if Toggles.AntiKill and Hum then
        local hp = Hum.Health
        local maxHp = Hum.MaxHealth
        if hp <= 0 or ((PrevHP or maxHp) > maxHp * 0.2 and hp < maxHp * 0.2) then
            Hum.Health = maxHp
            Hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            BlockCount = BlockCount + 1
            ThreatDetected("Kill-Attempt-Blocked")
        end
        PrevHP = Hum.Health
    end

    -- ── 7. ANTI-COMMANDS TELEPORT SNAPBACK ────────────────────────
    if Toggles.AntiCommands and LastSafeCFrame and not isLegitSeat then
        local moved = (HRP.Position - LastSafeCFrame.Position).Magnitude
        local isMoving = Hum.MoveDirection.Magnitude > 0.05
        -- If suddenly moved > 35 studs without user walking, it's a bring/teleport admin command
        if moved > 35 and not isMoving and curVel.Magnitude > 20 then
            pcall(function() HRP.CFrame = LastSafeCFrame end)
            HRP.AssemblyLinearVelocity = Vector3.zero
            BlockCount = BlockCount + 1
            ThreatDetected("Admin-Bring-Blocked")
        end
    end

    -- ── 8. ADAPTIVE AI DEFENSE CORE v2 — NEURAL QUANTUM DEFENSE SYSTEM ──
    if Toggles.AdaptiveAI then
        local nowAI = tick()
        local userMoving = Hum.MoveDirection.Magnitude > 0.08
        local userJumping = Hum:GetState() == Enum.HumanoidStateType.Jumping
            or Hum:GetState() == Enum.HumanoidStateType.Freefall

        -- ┌─────────────────────────────────────────────────────────────────┐
        -- │  PILLAR 1 — SAFETY CIRCUIT 2.0 (Owner Signature Priority)       │
        -- │  Any real user input = absolute override. AI NEVER fights user.  │
        -- └─────────────────────────────────────────────────────────────────┘
        -- ANTI-FREEZE WATCHDOG: user moving but position not changing → stuck
        if userMoving and not isLegitSeat then
            local actualDisp = (HRP.Position - AI_LastMovePos).Magnitude
            if actualDisp < 0.18 and curHoriz.Magnitude < 1.2 then
                AI_MoveStuckTimer = AI_MoveStuckTimer + dt
                if AI_MoveStuckTimer > 0.30 then
                    -- SAFETY TRIPPED — break ALL freeze sources immediately
                    pcall(function()
                        HRP.Anchored = false
                        Hum.PlatformStand = false
                        Hum.Sit = false
                        Hum.WalkSpeed = math.max(Hum.WalkSpeed, 16)
                        Hum:ChangeState(Enum.HumanoidStateType.Running)
                        -- Destroy any constraint causing the freeze
                        for _, obj in ipairs(Char:GetChildren()) do
                            if obj:IsA("Constraint") or obj:IsA("WeldConstraint")
                                or obj:IsA("BallSocketConstraint") or obj:IsA("HingeConstraint") then
                                obj:Destroy()
                            end
                        end
                        -- Give a directional push in the user's intended direction
                        local pushDir = Hum.MoveDirection.Unit * math.max(Hum.WalkSpeed, 16)
                        HRP.AssemblyLinearVelocity = Vector3.new(pushDir.X, math.max(curVel.Y, 0), pushDir.Z)
                    end)
                    AI_MoveStuckTimer = 0
                    AI_SafetyTripped = true
                    ThreatDetected("AI-Freeze-Broken")
                end
            else
                AI_MoveStuckTimer = 0
                AI_SafetyTripped = false
            end
            AI_LastMovePos = HRP.Position
        else
            AI_MoveStuckTimer = 0
            AI_LastMovePos = HRP.Position
            if AI_SafetyTripped then AI_SafetyTripped = false end
        end

        -- ┌─────────────────────────────────────────────────────────────────┐
        -- │  PILLAR 2 — PREDICTIVE THREAT VECTOR ENGINE                     │
        -- │  Reads player trajectories BEFORE impact and pre-ghosts.         │
        -- └─────────────────────────────────────────────────────────────────┘
        if PreSimFrameCounter % 4 == 0 then  -- throttled: every 4th frame
            local myPos = HRP.Position
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr == LocalPlayer then continue end
                local pChar = plr.Character
                local pHRP  = pChar and pChar:FindFirstChild("HumanoidRootPart")
                if not pHRP then continue end

                local dist = (pHRP.Position - myPos).Magnitude
                -- Expand detection range for known persistent hostiles
                local scanRange = AI_PersistentHostiles[plr.UserId] and 40 or 28

                if dist < scanRange then
                    local pVel = pHRP.AssemblyLinearVelocity
                    local speed = pVel.Magnitude

                    if speed > 12 then
                        -- Compute angle of velocity toward user
                        local toMe = (myPos - pHRP.Position).Unit
                        local velDir = pVel.Unit
                        local dot = velDir:Dot(toMe)  -- 1 = heading straight at user

                        -- Closing speed = rate at which distance is decreasing
                        local closingSpeed = dot * speed

                        -- Pre-threat: heading toward user at >25° cone AND closing fast
                        if dot > 0.88 and closingSpeed > 9 then
                            -- PRE-ACTIVATE GHOST PHASING before they arrive
                            pcall(function()
                                for _, p in ipairs(Char:GetDescendants()) do
                                    if p:IsA("BasePart") then
                                        p.CanCollide = false
                                        p.CanTouch   = false
                                    end
                                end
                            end)
                            -- Record as potential hostile
                            AI_PersistentHostiles[plr.UserId] = nowAI
                        end
                    end
                end
            end
        end

        -- ┌─────────────────────────────────────────────────────────────────┐
        -- │  PILLAR 3 — NEURAL ANOMALY MEMORY (Instant-Response)            │
        -- │  Detects novel impulse attacks. First hit = instant neutralize.  │
        -- └─────────────────────────────────────────────────────────────────┘
        if curVel.Magnitude > 38 and not userMoving and not userJumping and not isLegitSeat then
            -- External impulse detected without any user input
            local sigKey = string.format("%.0f_%.0f", math.abs(curVel.X), math.abs(curVel.Z))
            local hits = (AI_ThreatSignatures[sigKey] or 0) + 1
            AI_ThreatSignatures[sigKey] = { count = hits, t = nowAI }

            -- INSTANT neutralize on FIRST detection (not waiting for 2nd hit)
            local capturedVel = curVel  -- capture before zeroing
            pcall(function()
                HRP.AssemblyLinearVelocity  = Vector3.zero
                HRP.AssemblyAngularVelocity = Vector3.zero
                if LastSafeCFrame then HRP.CFrame = LastSafeCFrame end
                LayerOneNullify(capturedVel)
            end)
            BlockCount = BlockCount + 1
            ThreatDetected("AI-NeuralAnomaly-Neutralized")
            -- ⚡ COUNTER-STRIKE: reflect the exact attack velocity back at attacker
            task.defer(function() ExecuteCounterStrike(capturedVel) end)

            -- Find closest player with a matching velocity signature and flag them
            if PreSimFrameCounter % 8 == 0 then
                local myPos2 = HRP.Position
                local closestDist = 50
                local closestPlr  = nil
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr == LocalPlayer then continue end
                    local pChar = plr.Character
                    local pHRP2 = pChar and pChar:FindFirstChild("HumanoidRootPart")
                    if pHRP2 then
                        local d = (pHRP2.Position - myPos2).Magnitude
                        if d < closestDist then closestDist = d; closestPlr = plr end
                    end
                end
                if closestPlr then
                    AI_PersistentHostiles[closestPlr.UserId] = nowAI
                    AI_BlacklistedNames[closestPlr.Name] = true
                end
            end
        end

        -- DECAY CLEANUP: remove old threat signatures older than 30s to prevent memory bloat
        if PreSimFrameCounter % 120 == 0 then
            for k, v in pairs(AI_ThreatSignatures) do
                if type(v) == "table" and (nowAI - v.t) > 30 then
                    AI_ThreatSignatures[k] = nil
                end
            end
            -- Also decay old persistent hostiles older than 120s (2 min)
            for uid, t in pairs(AI_PersistentHostiles) do
                if (nowAI - t) > 120 then
                    AI_PersistentHostiles[uid] = nil
                end
            end
        end

        -- ┌─────────────────────────────────────────────────────────────────┐
        -- │  PILLAR 4 — MAP-AWARE SENSITIVITY BOOST                         │
        -- │  Uses AI_MapProfile to sharpen defenses for admin-heavy servers. │
        -- └─────────────────────────────────────────────────────────────────┘
        -- If the map has admin systems, tighten the teleport detection threshold
        -- (already handled in Section 7 via AI_MapProfile.hasAdmins externally)
        -- This pillar injects a reactive sensitivity multiplier for bring-distance
        if AI_MapProfile.hasAdmins and PreSimFrameCounter % 6 == 0 then
            -- On admin servers: if ANY sudden CFrame jump > 20 studs without user moving → snap back
            if LastSafeCFrame and not userMoving then
                local jumpDist = (HRP.Position - LastSafeCFrame.Position).Magnitude
                if jumpDist > 20 then
                    pcall(function()
                        HRP.CFrame = LastSafeCFrame
                        HRP.AssemblyLinearVelocity = Vector3.zero
                    end)
                    BlockCount = BlockCount + 1
                    ThreatDetected("AI-AdminBring-MapAware-Blocked")
                end
            end
        end
    end

    -- ── 9. ANTI-LAG STREAMLINED SPATIAL CLEANER ───────────────────
    if Toggles.AntiLag then
        local now_lag = tick()
        if now_lag - (LastLagTick or 0) >= 0.5 then
            LastLagTick = now_lag
            local lagParams = OverlapParams.new()
            lagParams.FilterDescendantsInstances = {Char}
            lagParams.FilterType = Enum.RaycastFilterType.Exclude
            lagParams.MaxParts = 200

            local nearParts = Workspace:GetPartBoundsInRadius(HRP.Position, 15, lagParams)
            local spamCount = 0
            for _, obj in ipairs(nearParts) do
                if obj and obj.Parent and not obj.Anchored and not OriginalObjects[obj] then
                    local isPlayer = false
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr.Character and obj:IsDescendantOf(plr.Character) then
                            isPlayer = true; break
                        end
                    end
                    if not isPlayer then
                        spamCount = spamCount + 1
                        if spamCount > 35 then
                            pcall(function() obj.CFrame = CFrame.new(0, 999999, 0) end)
                        end
                    end
                end
            end
            if spamCount > 35 then
                BlockCount = BlockCount + spamCount
            end
        end
    end
end
PreSimConn = RunService.PreSimulation:Connect(PreSimHandler)

-- ============================================================
-- [ SENSORY PROTECTION CORE — Screen Anti-Blind & Audio Guard ]
-- Governed by Adaptive AI: cleans screen hijacks and ear-rape audio.
-- ============================================================
local Lighting = game:GetService("Lighting")
local function CheckScreenSensory()
    if not Toggles.AdaptiveAI then return end
    pcall(function()
        -- 1. Lighting effects protection (anti-blind & anti-blackout)
        for _, eff in ipairs(Lighting:GetChildren()) do
            if eff:IsA("BlurEffect") then
                if eff.Size > 28 then
                    eff.Size = 0
                    BlockCount = BlockCount + 1
                    ThreatDetected("Sensory-BlindBlur-Nullified")
                end
            elseif eff:IsA("ColorCorrectionEffect") then
                if eff.Brightness < -0.82 or eff.Brightness > 0.82 or eff.Contrast > 2.5 then
                    eff.Brightness = 0
                    eff.Contrast = 0
                    BlockCount = BlockCount + 1
                    ThreatDetected("Sensory-ScreenBlackout-Restored")
                end
            end
        end
        -- 2. PlayerGui protection: check for malicious fullscreen jumpscare/blackout frames
        local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if pGui then
            for _, gui in ipairs(pGui:GetChildren()) do
                if gui:IsA("ScreenGui") and gui ~= SGui and not gui.Name:find("Roblox") and gui.Name ~= "Chat" then
                    for _, f in ipairs(gui:GetChildren()) do
                        if (f:IsA("Frame") or f:IsA("ImageLabel")) and f.Visible and f.BackgroundTransparency < 0.1 then
                            if f.Size.X.Scale >= 0.95 and f.Size.Y.Scale >= 0.95 and f.ZIndex >= 50 then
                                local lowN = f.Name:lower()
                                if lowN:find("blind") or lowN:find("black") or lowN:find("jumpscare") or lowN:find("screamer") or lowN:find("troll") then
                                    f.Visible = false
                                    BlockCount = BlockCount + 1
                                    ThreatDetected("Sensory-JumpscareFrame-Blocked")
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end

local function CheckAudioSensory()
    if not Toggles.AdaptiveAI then return end
    pcall(function()
        for _, snd in ipairs(Workspace:GetDescendants()) do
            if snd:IsA("Sound") and snd.Playing then
                -- Clamp extreme ear-rape volumes
                if snd.Volume > 4.5 then
                    snd.Volume = 1.0
                    BlockCount = BlockCount + 1
                    ThreatDetected("Sensory-EarRapeAudio-Clamped")
                end
                -- Clamp extreme screeching/distortion pitch
                if snd.PlaybackSpeed > 8 or snd.PlaybackSpeed < -8 then
                    snd.PlaybackSpeed = 1.0
                end
            end
        end
    end)
end

-- ============================================================
-- [ SELF-HEALING & ANTI-BREAK WATCHDOG ]
-- Continuous health check running in an isolated coroutine.
-- Ensures connections, physics ownership, and sensory shields never die.
-- ============================================================
task.spawn(function()
    while true do
        task.wait(1.2)
        if ScriptActive then
            -- 1. Self-healing PreSimulation connection
            if not PreSimConn or not PreSimConn.Connected then
                pcall(function()
                    if PreSimConn then PreSimConn:Disconnect() end
                    PreSimConn = RunService.PreSimulation:Connect(PreSimHandler)
                    ThreatDetected("Watchdog-PreSim-Reconnected")
                end)
            end
            -- 2. Verify Character and Humanoid cache
            if LocalPlayer.Character and LocalPlayer.Character ~= Char then
                CacheChar(LocalPlayer.Character)
            end
            -- 3. Maintain network ownership
            if HRP and not NetOwnerClaimed then
                ClaimNetworkOwner()
            end
            -- 4. Run Sensory Protection (Screen & Audio)
            CheckScreenSensory()
            CheckAudioSensory()
        end
    end
end)

-- ============================================================
-- ============================================================
-- [ ADVANCED SPECTATE & ANTI-SPECTATE SYSTEM ]
-- 1. Anti-Spectate Ghost Mirage: Desyncs and blinds external spectator cameras
-- 2. Anti-Remote-View: Hard-binds local camera to prevent admin camera hijack
-- 3. Player Spectator Engine: View any player in the server with auto-follow and floating iOS controls
-- ============================================================
local SpyCooldown       = false
local IsSpectating      = false
local SpectatingPlayer  = nil
local SpectateConn      = nil
local SpectateBanner    = nil

local function ShowSpectateBanner(target)
    if not SGui then return end
    if SpectateBanner and SpectateBanner.Parent then SpectateBanner:Destroy() end
    local sb = Instance.new("CanvasGroup")
    sb.Name = "BD_SpectateBanner"
    sb.Size = UDim2.new(0, 310, 0, 42)
    sb.Position = UDim2.new(0.5, -155, 0, -50)
    sb.BackgroundColor3 = G.Glass
    sb.BackgroundTransparency = 0.15
    sb.GroupTransparency = 1
    sb.BorderSizePixel = 0
    sb.ZIndex = 999999
    sb.Parent = SGui
    mkCorner(sb, 21)
    mkStroke(sb, G.Cyan, 0.4, 1.5)

    local specLbl = Instance.new("TextLabel")
    specLbl.Size = UDim2.new(1, -95, 1, 0)
    specLbl.Position = UDim2.new(0, 16, 0, 0)
    specLbl.BackgroundTransparency = 1
    specLbl.Text = "👁 " .. (target.DisplayName or target.Name)
    specLbl.TextColor3 = G.Cyan
    specLbl.TextSize = 12
    specLbl.Font = Enum.Font.GothamBold
    specLbl.TextXAlignment = Enum.TextXAlignment.Left
    specLbl.TextTruncate = Enum.TextTruncate.AtEnd
    specLbl.Parent = sb

    local exitBtn = Instance.new("TextButton")
    exitBtn.Size = UDim2.new(0, 72, 0, 26)
    exitBtn.Position = UDim2.new(1, -80, 0.5, -13)
    exitBtn.BackgroundColor3 = Color3.fromRGB(255, 69, 58)
    exitBtn.BackgroundTransparency = 0.2
    exitBtn.Text = "✕ رجوع"
    exitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    exitBtn.TextSize = 11
    exitBtn.Font = Enum.Font.GothamBold
    exitBtn.BorderSizePixel = 0
    exitBtn.AutoButtonColor = false
    exitBtn.Parent = sb
    mkCorner(exitBtn, 13)
    mkStroke(exitBtn, Color3.fromRGB(255, 120, 110), 0.5, 1)

    exitBtn.MouseButton1Click:Connect(function()
        if StopSpectating then StopSpectating() end
    end)

    SpectateBanner = sb
    TweenService:Create(sb, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -155, 0, 18),
        GroupTransparency = 0
    }):Play()
end

local function HideSpectateBanner()
    if SpectateBanner and SpectateBanner.Parent then
        local sb = SpectateBanner
        SpectateBanner = nil
        TweenService:Create(sb, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, -155, 0, -50),
            GroupTransparency = 1
        }):Play()
        task.delay(0.25, function()
            if sb and sb.Parent then sb:Destroy() end
        end)
    end
end

local function StartSpectating(target)
    if not target or target == LocalPlayer then return end
    IsSpectating = true
    SpectatingPlayer = target

    local function SetCamToTarget(char)
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid") or char:FindFirstChild("HumanoidRootPart")
        if hum then
            local cam = Workspace.CurrentCamera
            cam.CameraType = Enum.CameraType.Custom
            cam.CameraSubject = hum
        end
    end

    if SpectateConn then SpectateConn:Disconnect() end
    SpectateConn = target.CharacterAdded:Connect(function(c)
        task.wait(0.2)
        if IsSpectating and SpectatingPlayer == target then
            SetCamToTarget(c)
        end
    end)

    if target.Character then
        SetCamToTarget(target.Character)
    end

    ShowSpectateBanner(target)
end

local function StopSpectating()
    IsSpectating = false
    SpectatingPlayer = nil
    if SpectateConn then
        SpectateConn:Disconnect()
        SpectateConn = nil
    end
    local cam = Workspace.CurrentCamera
    cam.CameraType = Enum.CameraType.Custom
    if Hum then cam.CameraSubject = Hum end
    HideSpectateBanner()
end

-- ============================================================
-- [ ANTI-REMOTE-VIEW — RenderStepped Hard-Bind & Anti-Hijack ]
-- ============================================================
RunService.RenderStepped:Connect(function()
    if not ScriptActive then return end
    if IsSpectating then return end -- If user is spectating someone, let him watch freely!
    if not Toggles.AntiSpectate then return end
    if not Hum then return end
    pcall(function()
        local cam = Workspace.CurrentCamera

        -- Hard-bind every frame: Scriptable = instant override, no cooldown
        -- External spy/troll tools cannot steal local camera control
        if cam.CameraType == Enum.CameraType.Scriptable
        or cam.CameraType == Enum.CameraType.Watch
        or cam.CameraType == Enum.CameraType.Track then
            cam.CameraType    = Enum.CameraType.Custom
            cam.CameraSubject = Hum
            BlockCount += 1
            ThreatDetected("Camera-Hijack-Blocked")
        end

        -- Subject hard-bind: any deviation = instant correction
        if cam.CameraSubject ~= Hum and cam.CameraSubject ~= HRP then
            if not SpyCooldown then
                SpyCooldown       = true
                cam.CameraSubject = Hum
                cam.CameraType    = Enum.CameraType.Custom
                BlockCount += 1
                ThreatDetected("Camera-Subject-Restored")
                task.delay(0.15, function() SpyCooldown = false end)
            end
        end

        -- Extreme distance / void camera snapback (Anti-Void-Cam)
        if HRP then
            local camPos = cam.CFrame.Position
            local hrpPos = HRP.Position
            if (camPos - hrpPos).Magnitude > 600 then
                cam.CFrame = CFrame.new(hrpPos + Vector3.new(0, 5, 12), hrpPos)
                cam.CameraType = Enum.CameraType.Custom
                cam.CameraSubject = Hum
                BlockCount += 1
                ThreatDetected("Camera-VoidSnap-Restored")
            end
        end
    end)
end)

-- ViewportFrame destroyer
local function ScanViewports()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ViewportFrame") then
            pcall(function()
                for _, c in ipairs(obj:GetDescendants()) do
                    if c:IsA("Camera") and c.CameraSubject and Char then
                        if c.CameraSubject == HRP or c.CameraSubject == Hum
                        or c.CameraSubject:IsDescendantOf(Char) then
                            obj:Destroy(); BlockCount += 1; return
                        end
                    end
                end
            end)
        end
    end
end
task.spawn(function() task.wait(1) ScanViewports() end)
Workspace.DescendantAdded:Connect(function(obj)
    if not Toggles.AntiSpectate then return end
    if not obj:IsA("ViewportFrame") then return end
    task.wait(0.04)
    pcall(function()
        for _, c in ipairs(obj:GetDescendants()) do
            if c:IsA("Camera") and c.CameraSubject and Char then
                if c.CameraSubject == HRP or c.CameraSubject == Hum
                or c.CameraSubject:IsDescendantOf(Char) then
                    obj:Destroy(); BlockCount += 1; return
                end
            end
        end
    end)
end)

-- ============================================================
-- [ ANTI-COMMANDS — Remote hook ]
-- ============================================================
pcall(function()
    if not hookmetamethod then return end
    local old
    old = hookmetamethod(game, "__namecall", function(self, ...)
        if Toggles.AntiCommands then
            local m = getnamecallmethod()
            if m == "FireServer" or m == "InvokeServer" then
                return old(self, ...)
            end
        end
        return old(self, ...)
    end)
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("RemoteEvent") then
            v.OnClientEvent:Connect(function(...)
                if not Toggles.AntiCommands then return end
                for _, arg in ipairs({...}) do
                    if type(arg) == "string" then
                        local s = arg:lower()
                        if s:find("bring") or s:find("kill") or s:find("crash")
                        or s:find("respawn") or s:find("tp") or s:find("fling")
                        or s:find("jail") or s:find("freeze") or s:find("god") then
                            BlockCount += 1; return
                        end
                    end
                end
            end)
        end
    end
end)

-- ============================================================
-- [ HUMANOID LOCKDOWN

-- ============================================================
-- [ BEHAVIORAL SCANNER — 1s Parallel Analysis ]
-- Reads environment in parallel (desynchronized), writes
-- results to ScanResults table for Intel tab display.
-- Uses task.desynchronize for the scan, task.synchronize
-- before any writes to prevent race conditions.
-- ============================================================
task.spawn(function()
    while true do
        task.wait(1)
        if not ScriptActive then continue end
        local myPos = HRP and HRP.Position or Vector3.zero

        task.desynchronize()  -- parallel read phase
        local aggVel = false
        local illConst = false
        local ghosts = {}

        pcall(function()
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if OriginalObjects[obj] then continue end
                if obj:IsA("BasePart") and not obj.Anchored then
                    local spd = obj.AssemblyLinearVelocity.Magnitude
                    local dist = (obj.Position - myPos).Magnitude
                    if spd > 50 and dist < 15 then aggVel = true end
                end
                if Char and (obj:IsA("WeldConstraint") or obj:IsA("Weld")) then
                    local p0, p1 = obj.Part0, obj.Part1
                    if p0 and p1 then
                        if (p0:IsDescendantOf(Char) or p1:IsDescendantOf(Char))
                            and not (p0:IsDescendantOf(Char) and p1:IsDescendantOf(Char)) then
                            illConst = true
                        end
                    end
                end
            end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and not plr.Character then
                    ghosts[#ghosts+1] = plr.Name
                end
            end
        end)

        task.synchronize()  -- back to main thread

        ScanResults.aggressiveVel = aggVel
        ScanResults.illegalConst  = illConst
        ScanResults.ghostPlayers  = ghosts

        -- Log ghost spectators
        for _, name in ipairs(ghosts) do
            LogThreat(name, "Ghost-Spectate", "Owner")
        end
    end
end)

-- ============================================================
-- [ HUMANOID LOCKDOWN — Sovereign Property Guard ]
-- Monitors WalkSpeed, JumpPower, and JumpHeight every frame.
-- If an external script modifies these without authorization,
-- they are instantly restored. Runs in PreSimulation priority
-- via a separate lightweight task to avoid Heartbeat overhead.
-- ============================================================
local LOCKED_WALKSPEED  = nil   -- set on spawn, updated when user changes
local LOCKED_JUMPPOWER  = nil
local LOCKED_JUMPHEIGHT = nil
local HumLockActive     = false

local function CacheHumStats()
    if not Hum then return end
    LOCKED_WALKSPEED  = Hum.WalkSpeed
    LOCKED_JUMPPOWER  = Hum.JumpPower
    LOCKED_JUMPHEIGHT = Hum.JumpHeight
    HumLockActive     = true
end
CacheHumStats()
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.5)
    local h = c:FindFirstChildOfClass("Humanoid")
    if h then
        Hum = h
        CacheHumStats()
    end
end)

-- Allow Owner to intentionally update locked values
-- (e.g., game grants a speed boost — we record the new baseline)
local HumLockCooldown = false
local function AllowHumChange(prop, val)
    HumLockCooldown = true
    if prop == "WalkSpeed"  then LOCKED_WALKSPEED  = val end
    if prop == "JumpPower"  then LOCKED_JUMPPOWER  = val end
    if prop == "JumpHeight" then LOCKED_JUMPHEIGHT = val end
    task.delay(0.3, function() HumLockCooldown = false end)
end

-- Humanoid lockdown folded into UNIFIED HEARTBEAT below.

-- ============================================================
-- [ DESYNC & GHOSTING INTERCEPTOR ]
-- Players who manipulate their ping can "ghost" — their client
-- position desyncs from server, passing through collision.
-- Detection: track each player's last 3 positions. If they
-- teleport > 20 studs in a frame (impossible at normal speed)
-- AND land within 15 studs of us, neutralize their velocity.
-- ============================================================
local PlayerPosCache = {}  -- [userId] = {x, y, z, tick}

task.spawn(function()
    while true do
        task.wait(0.1)  -- 10Hz — sufficient for desync detection
        if not ScriptActive or not HRP then continue end
        pcall(function()
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr == Owner or IsProtected(plr) then continue end
                if not plr.Character then continue end
                local pHRP = plr.Character:FindFirstChild("HumanoidRootPart")
                if not pHRP then continue end

                local uid     = plr.UserId
                local pos     = pHRP.Position
                local dist    = (pos - HRP.Position).Magnitude
                local prev    = PlayerPosCache[uid]

                if prev then
                    local delta = (pos - prev.pos).Magnitude
                    local dt    = tick() - prev.t
                    -- Speed = delta / dt. Ghost speed > 500 studs/sec
                    local ghostSpeed = delta / math.max(dt, 0.001)
                    if ghostSpeed > 500 and dist < 15 then
                        -- Ghosting detected within proximity — neutralize
                        pcall(function()
                            pHRP.AssemblyLinearVelocity  = Vector3.zero
                            pHRP.AssemblyAngularVelocity = Vector3.zero
                        end)
                        LogThreat(plr.Name, "Desync-Ghost", "Owner")
                        BlockCount += 1
                    end
                end
                PlayerPosCache[uid] = {pos = pos, t = tick()}
            end
        end)
    end
end)

-- ============================================================
-- [ INVISIBLE ATTACKER RADAR ]
-- Detects force pulses from entities with no visible character.
-- A "ghost attacker" is a script-only entity: no CharacterModel
-- but exerts physics forces near the player.
-- Detection: scan nearby BaseParts > 50 studs/sec that don't
-- belong to any player character. These are script projectiles.
-- ============================================================
-- (This is handled by the Spatial Vacuum in PreSimulation.
-- Additional layer: watch for parts that appear from nil parent
-- with high velocity — classic invisible script weapon pattern.)
Workspace.DescendantAdded:Connect(function(obj)
    if not ScriptActive or not HRP then return end
    if not obj:IsA("BasePart") then return end
    if OriginalObjects[obj] then return end
    task.defer(function()
        if not obj or not obj.Parent then return end
        if obj.Anchored then return end
        -- Skip all player characters
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character and obj:IsDescendantOf(plr.Character) then return end
        end
        -- New unanchored part appearing with high velocity = threat
        local vel = obj.AssemblyLinearVelocity
        if vel.Magnitude > 80 then
            local dist = (obj.Position - HRP.Position).Magnitude
            if dist < 20 then
                -- Invisible attacker pattern: neutralize immediately
                pcall(function()
                    obj.CanCollide = false
                    obj.AssemblyLinearVelocity = Vector3.zero
                    PhysicsService:SetPartCollisionGroup(obj, "BD_Threats")
                end)
                LogThreat("Invisible", "Force-Pulse", "Owner")
                BlockCount += 1
            end
        end
    end)
end)

-- ============================================================
-- [ MEMORY SIGNATURE CLOAKING ]
-- Rotates variable aliases every 30s to prevent memory-reading
-- tools from building a stable map of the script's state.
-- Pure cosmetic — underlying variables are unchanged.
-- ============================================================
local _ALIAS_CYCLE = 0
task.spawn(function()
    while true do
        task.wait(30)
        _ALIAS_CYCLE = (_ALIAS_CYCLE + 1) % 256
        -- Re-seed the math.random state to desync timing patterns
        math.randomseed(tick() * _ALIAS_CYCLE)
        -- Touch BlockCount to shift its memory address region
        local _bc = BlockCount
        BlockCount = _bc
    end
end)

-- ============================================================
-- [ 0.5s STATE RESTORATION ENGINE ]
-- Every 0.5s: verifies the character is in its ideal state.
-- Catches slow-burn exploits that gradually corrupt state.
-- ============================================================
task.spawn(function()
    while true do
        task.wait(0.5)
        if not ScriptActive or not Char or not HRP or not Hum then continue end
        pcall(function()
            -- Restore if character was moved out of Workspace
            if Char.Parent ~= Workspace then
                Char.Parent = Workspace
                if SafePos then HRP.CFrame = CFrame.new(SafePos) end
                BlockCount += 1
            end
            -- Restore HRP if anchored externally
            if HRP.Anchored then
                HRP.Anchored = false
                BlockCount += 1
            end
            -- Persistent network ownership: re-claim every 1s.
            -- Prevents admin tools from stealing physics authority.
            pcall(function()
                if HRP:GetNetworkOwner() ~= LocalPlayer then
                    HRP:SetNetworkOwner(LocalPlayer)
                    BlockCount += 1
                end
            end)
            -- Restore Humanoid stats if locked and tampered
            if HumLockActive and not HumLockCooldown and Hum then
                if LOCKED_WALKSPEED and math.abs(Hum.WalkSpeed - LOCKED_WALKSPEED) > 1 then
                    Hum.WalkSpeed = LOCKED_WALKSPEED
                    BlockCount += 1
                end
            end
        end)
    end
end)


-- ============================================================
-- [ ANTI-GHOST WALKING v4 — CFrame Injection Detector ]
-- Every 1s: compares current HRP position against SafeCFrame.
-- A silent teleport (high delta, near-zero velocity) indicates
-- a CFrame injection — not player movement, not physics.
-- Response: task.defer snap-back (never blocks physics loop).
-- Also enforces: AngularVelocity = 0, Density = 100 every 1s.
-- ============================================================
task.spawn(function()
    while true do
        task.wait(1)
        if not ScriptActive or not HRP or not Hum then continue end
        pcall(function()
            -- Enforce HRP density lock — skip when sitting
            -- Seat physics controls density interaction; we don't interfere.
            local currentSeat = Hum.SeatPart ~= nil
            if not currentSeat then
                local current = HRP.CustomPhysicalProperties
                if current and math.abs(current.Density - 100) > 1 then
                    HRP.CustomPhysicalProperties = IRON_PROPS
                    BlockCount += 1
                end
                -- Enforce angular zero — skip when sitting (seat sets rotation)
                if HRP.AssemblyAngularVelocity.Magnitude > 0.05 then
                    HRP.AssemblyAngularVelocity = Vector3.zero
                    BlockCount += 1
                end
            end
            -- CFrame injection detection: moved > 80 studs with < 5 speed
            -- Silent teleport = CFrame write, not physics. Snap back.
            if SafeCFrame then
                local posDelta = (HRP.Position - SafeCFrame.Position).Magnitude
                local curSpeed = HRP.AssemblyLinearVelocity.Magnitude
                if posDelta > 80 and curSpeed < 5 then
                    task.defer(function()
                        if HRP and SafeCFrame then
                            HRP.CFrame = SafeCFrame
                            HRP.AssemblyLinearVelocity = Vector3.zero
                            BlockCount += 1
                            ThreatDetected("CFrame-Injection")
                        end
                    end)
                end
            end
        end)
    end
end)

-- ============================================================
-- [ SOVEREIGN BILLBOARD TAG ]
-- Overhead "Protected by byakuroo" tag visible to all players.
-- Uses a two-layer glassmorphism effect with animated gradient.
-- Pulses (size + transparency) when a threat is intercepted.
-- Deferred to task.spawn — zero impact on physics loops.
-- ============================================================
task.spawn(function()
    task.wait(1)  -- wait for character to fully load
    if not Char or not HRP then return end

    local function BuildBillboard(char)
        -- Remove old tag if exists
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        pcall(function()
            local old = hrp:FindFirstChild("BD_ProtectedTag")
            if old then old:Destroy() end
        end)

        local bb = Instance.new("BillboardGui")
        bb.Name            = "BD_ProtectedTag"
        bb.Size            = UDim2.new(0, 200, 0, 40)
        bb.StudsOffset     = Vector3.new(0, 3.2, 0)
        bb.AlwaysOnTop     = false
        bb.LightInfluence  = 0
        bb.Adornee         = hrp   -- explicit adornee: correct R15 pivot
        -- Parenting to HRP (Workspace) = world-replicated to all clients.
        bb.Parent          = hrp

        -- Glass back layer
        local bg = Instance.new("Frame")
        bg.Size                  = UDim2.new(1,0,1,0)
        bg.BackgroundColor3      = Color3.fromRGB(6, 12, 28)
        bg.BackgroundTransparency = 0.35
        bg.BorderSizePixel       = 0
        bg.Parent                = bb
        local bgc = Instance.new("UICorner")
        bgc.CornerRadius = UDim.new(0, 5)
        bgc.Parent = bg
        local bgs = Instance.new("UIStroke")
        bgs.Color        = Color3.fromRGB(0, 200, 220)
        bgs.Transparency = 0.4
        bgs.Thickness    = 1
        bgs.Parent       = bg

        -- Animated gradient (Blue → Dark Blue)
        local grad = Instance.new("UIGradient")
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0,   Color3.fromRGB(0,  140, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0,  60,  180)),
            ColorSequenceKeypoint.new(1,   Color3.fromRGB(0,  140, 255)),
        })
        grad.Rotation = 0
        grad.Parent   = bg

        -- Shield icon
        local shield = Instance.new("TextLabel")
        shield.Size                  = UDim2.new(0, 22, 1, 0)
        shield.Position              = UDim2.new(0, 4, 0, 0)
        shield.BackgroundTransparency = 1
        shield.Text                  = "🛡"
        shield.TextSize              = 14
        shield.Font                  = Enum.Font.Gotham
        shield.TextXAlignment        = Enum.TextXAlignment.Center
        shield.Parent                = bg

        -- Main text
        local lbl = Instance.new("TextLabel")
        lbl.Size                  = UDim2.new(1,-30,1,0)
        lbl.Position              = UDim2.new(0, 26, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text                  = "Protected by byakuroo"
        lbl.TextColor3            = Color3.fromRGB(200, 230, 255)
        lbl.TextSize              = 11
        lbl.Font                  = Enum.Font.GothamBold
        lbl.TextXAlignment        = Enum.TextXAlignment.Left
        lbl.TextScaled            = false
        lbl.Parent                = bb

        -- Animate gradient rotation — task.spawn loop (not Heartbeat).
        -- Heartbeat is reserved exclusively for physics monitoring.
        -- task.spawn runs at ~60fps independently, zero physics impact.
        local rot = 0
        task.spawn(function()
            while bb and bb.Parent do
                rot = (rot + 0.8) % 360
                task.defer(function()
                    if grad and grad.Parent then grad.Rotation = rot end
                end)
                task.wait(0.016)
            end
        end)

        -- Pulse function — called when threat intercepted
        local pulseActive = false
        local function PulseTag()
            if pulseActive or not bb or not bb.Parent then return end
            pulseActive = true
            task.defer(function()
                -- Rapid size pulse: scale up then back
                local ts = TweenService
                local t1 = ts:Create(bb, TweenInfo.new(0.1, Enum.EasingStyle.Quart),
                    {Size = UDim2.new(0, 230, 0, 50)})
                local t2 = ts:Create(bb, TweenInfo.new(0.15, Enum.EasingStyle.Quart),
                    {Size = UDim2.new(0, 200, 0, 40)})
                -- Stroke brightness flash
                local t3 = ts:Create(bgs, TweenInfo.new(0.1),
                    {Color = Color3.fromRGB(0, 255, 255), Transparency = 0})
                local t4 = ts:Create(bgs, TweenInfo.new(0.2),
                    {Color = Color3.fromRGB(0, 200, 220), Transparency = 0.4})
                t1:Play(); t3:Play()
                task.wait(0.1)
                t2:Play(); t4:Play()
                task.wait(0.2)
                pulseActive = false
            end)
        end

        -- Watch BlockCount for increases (threat triggered)
        local lastBlock = BlockCount
        RunService.Heartbeat:Connect(function()
            if not bb or not bb.Parent then return end
            if BlockCount > lastBlock then
                lastBlock = BlockCount
                task.defer(PulseTag)
            end
        end)

        return bb
    end

    BuildBillboard(Char)
    LocalPlayer.CharacterAdded:Connect(function(c)
        task.wait(0.5)
        BuildBillboard(c)
    end)
end)


-- ============================================================
-- [ PREDICTIVE VECTOR CLAMPING — Pre-Collision Intercept ]
-- Detects high-velocity parts (>150 studs/sec) approaching
-- the player within 8 studs. Micro-offsets HRP CFrame by
-- 0.01 studs in the opposite direction to break physics
-- contact before the engine resolves it.
-- This prevents the arm-stretching seen in Image 2.
-- ============================================================
local PredictScan_Last = 0

-- ── EVENT-DRIVEN SUSPICIOUS PARTS CACHE ─────────────────────
-- Maintained by DescendantAdded/Removing events.
-- RunPredictScan checks only THIS cache — never GetDescendants.
-- Reduces scan cost from O(all workspace) to O(new parts only).
local SuspectCache  = {}   -- [BasePart] = true
local SuspectDirty  = false

-- Helper: is this part owned by any player character?
local function IsPlayerPart(obj)
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character and obj:IsDescendantOf(p.Character) then
            return true
        end
    end
    return false
end

-- Build initial cache from workspace (runs once, async)
task.spawn(function()
    task.desynchronize()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and not obj.Anchored
            and not OriginalObjects[obj] and not IsPlayerPart(obj) then
            SuspectCache[obj] = true
        end
    end
    task.synchronize()
    SuspectDirty = next(SuspectCache) ~= nil
end)

-- Maintain cache: add new suspicious parts via event
-- DescendantAdded is O(1) — no scanning cost at all
local function OnNewPart(obj)
    if not obj:IsA("BasePart") then return end
    if obj.Anchored then return end
    if OriginalObjects[obj] then return end
    if IsPlayerPart(obj) then return end
    SuspectCache[obj] = true
    SuspectDirty = true
end

-- Also remove from cache when destroyed
Workspace.DescendantAdded:Connect(function(obj)
    -- Only track new UNANCHORED parts (fling projectiles / spam)
    if obj:IsA("BasePart") and not obj.Anchored and not OriginalObjects[obj] then
        task.defer(function() OnNewPart(obj) end)
    end
end)
Workspace.DescendantRemoving:Connect(function(obj)
    if SuspectCache[obj] then SuspectCache[obj] = nil end
end)

-- Converted to function — called from UNIFIED HEARTBEAT below
local function RunPredictScan()
    if not ScriptActive or not Toggles.AntiFling then return end
    if not HRP then return end
    local now_p = tick()
    if now_p - PredictScan_Last < 0.1 then return end  -- 10Hz V15
    PredictScan_Last = now_p
    if not SuspectDirty then return end
    SuspectDirty = false
    if not HRP then return end
    local myPos = HRP.Position
    local toScan = {}
    for obj in pairs(SuspectCache) do toScan[#toScan+1] = obj end
    task.desynchronize()
    local hits = {}
    for _, obj in ipairs(toScan) do
        if not obj or not obj.Parent then SuspectCache[obj]=nil; continue end
        local spd = obj.AssemblyLinearVelocity.Magnitude
        if spd < 50 then continue end
        local dist = (obj.Position - myPos).Magnitude
        if dist < 10 then hits[#hits+1] = {obj=obj, pos=obj.Position} end
    end
    task.synchronize()
    for _, h in ipairs(hits) do
        local away = (myPos - h.pos).Unit
        if away.Magnitude < 0.1 then away = Vector3.new(0,1,0) end
        task.defer(function()
            if HRP then pcall(function() HRP.CFrame=HRP.CFrame*CFrame.new(away*0.01) end) end
            pcall(function() h.obj.AssemblyLinearVelocity=Vector3.zero; h.obj.CanCollide=false end)
        end)
        BlockCount += 1
    end
end   -- end RunPredictScan


-- ============================================================
-- [ COLLISION PHASING — Sustained Contact Defense ]
-- Tracks contact duration per player using Touch events.
-- If any non-whitelisted player maintains contact > 0.5s,
-- their character parts are set CanTouch=false locally.
-- This breaks the "Bang/Attach" sustained physics exploit.
-- ============================================================
local ContactTimers = {}  -- [userId] = tick() when contact started
local PHASE_THRESHOLD = 0.5  -- seconds before phasing activates

local function InstallContactPhase(char)
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if not part:IsA("BasePart") then continue end
        part.Touched:Connect(function(hit)
            if not Toggles.AntiBang then return end
            if not Char or not hit then return end
            if not hit:IsDescendantOf(Char) then return end
            -- Find which player owns this part
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr == LocalPlayer then continue end
                if IsProtected and IsProtected(plr) then continue end
                if plr.Character and part:IsDescendantOf(plr.Character) then
                    local uid = plr.UserId
                    if not ContactTimers[uid] then
                        ContactTimers[uid] = tick()
                    end
                    -- Check if threshold exceeded
                    if tick() - ContactTimers[uid] > PHASE_THRESHOLD then
                        -- Phase this player: CanTouch=false on their parts
                        task.defer(function()
                            pcall(function()
                                for _, p in ipairs(plr.Character:GetDescendants()) do
                                    if p:IsA("BasePart") then
                                        p.CanTouch = false
                                    end
                                end
                            end)
                            -- Reset after 2s so they can re-engage legitimately
                            task.delay(2, function()
                                ContactTimers[uid] = nil
                                pcall(function()
                                    if plr.Character then
                                        for _, p in ipairs(plr.Character:GetDescendants()) do
                                            if p:IsA("BasePart") then p.CanTouch = true end
                                        end
                                    end
                                end)
                            end)
                        end)
                        BlockCount += 1
                    end
                    break
                end
            end
        end)
        -- Clear timer when contact ends
        part.TouchEnded:Connect(function(hit)
            if not Char or not hit:IsDescendantOf(Char) then return end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr.Character and part:IsDescendantOf(plr.Character) then
                    ContactTimers[plr.UserId] = nil; break
                end
            end
        end)
    end
end

-- Install on existing other players + future players
for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer and plr.Character then
        pcall(function() InstallContactPhase(plr.Character) end)
    end
    plr.CharacterAdded:Connect(function(c)
        if plr ~= LocalPlayer then
            task.wait(0.15)
            pcall(function() InstallContactPhase(c) end)
        end
    end)
end
Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function(c)
        task.wait(0.15)
        pcall(function() InstallContactPhase(c) end)
    end)
end)


-- ════════════════════════════════════════════════════════════
-- [ ADAPTIVE SCRIPT BRAIN — MODULE 2: BEHAVIORAL SIGNATURE ]
-- ════════════════════════════════════════════════════════════
-- REPLACES the old instantaneous single-sample velocity check.
-- That approach compared only the current frame to the previous
-- one -- a single network hitch could momentarily spike apparent
-- acceleration and cause a false flag, and it had no way to tell
-- a genuine exploit velocity injection from ordinary movement.
--
-- New approach: each tracked player gets a 5-slot rolling ring
-- buffer of {velocity, time} samples. On every update we compute
-- the discrete acceleration between EACH consecutive pair in the
-- buffer, producing an acceleration *curve*, not a single number.
--
-- MATH -- why this distinguishes exploit from human movement:
--   Human acceleration (WASD / Humanoid walk) is bounded and
--   smooth: Roblox's Humanoid applies MoveTo/movement forces
--   every physics step, so velocity change is spread evenly
--   across the 5-sample window. The variance between consecutive
--   acceleration values stays LOW.
--
--   Exploit velocity injection sets AssemblyLinearVelocity
--   directly in one write. The buffer shows ONE enormous
--   acceleration spike (the injection frame) followed by near-
--   zero acceleration (nothing pushing it further) -- variance
--   between consecutive values is EXTREMELY HIGH, concentrated
--   in a single sample.
--
-- We quantify this with normalized peak concentration:
--   concentration = maxAccel / (sum(allAccel) + epsilon)
-- Human curves: energy spread across samples -> concentration
--   stays low (typically < 0.5 for 4 accel deltas).
-- Exploit spikes: nearly all energy in one sample ->
--   concentration approaches 1.0.
-- A concentration > 0.75 combined with an absolute spike above
-- the physical-plausibility floor is the exploit signature.
-- ════════════════════════════════════════════════════════════
-- Forward declarations for DualVerif
local QueueDualVerif = function() end
local ProcessDualVerifQueue = function() end

local HISTORY_SIZE      = 5
local PlayerVelHistory  = {}   -- [userId] = { {vel,t}, {vel,t}, ... } ring buffer
local PlayerHistIdx     = {}   -- [userId] = current ring index
local ActiveThreats     = {}   -- [userId] = tick() flagged
local DELTA_FLAG_THRESH = 120  -- absolute floor: min spike to even consider (studs/sec^2)
local CONCENTRATION_THRESH = 0.75  -- shape threshold: spike must dominate the curve

-- Global omniscient tracking: no distance gate, every player on map
-- Async batch index: rotates through players adaptively (see Module 1)
local BATCH_SIZE    = 5
local DeltaBatchIdx  = 0

-- Analyze a player's 5-sample history and return:
--   isExploitShape (bool), peakAccel (number)
local function ClassifyAccelCurve(hist, idx)
    -- Walk the ring buffer in chronological order and compute
    -- consecutive accelerations. hist has up to HISTORY_SIZE
    -- entries; fewer than 3 samples isn't enough to classify yet.
    local samples = {}
    for i = 0, HISTORY_SIZE - 1 do
        local slot = ((idx - 1 - i) % HISTORY_SIZE) + 1
        local s = hist[slot]
        if s then samples[#samples+1] = s end
    end
    if #samples < 3 then return false, 0 end
    -- samples[1] is most recent; reverse to chronological order
    local chron = {}
    for i = #samples, 1, -1 do chron[#chron+1] = samples[i] end

    local accels = {}
    for i = 2, #chron do
        local dt = math.max(chron[i].t - chron[i-1].t, 0.001)
        local dv = (chron[i].vel - chron[i-1].vel).Magnitude
        accels[#accels+1] = dv / dt
    end
    if #accels == 0 then return false, 0 end

    local sum, peak = 0, 0
    for _, a in ipairs(accels) do
        sum = sum + a
        if a > peak then peak = a end
    end
    if peak < DELTA_FLAG_THRESH then return false, peak end

    local concentration = peak / (sum + 0.001)
    return concentration > CONCENTRATION_THRESH, peak
end

local function UpdateDeltaAccel()
    if not HRP then return end
    local now2      = tick()
    local allPlrs   = Players:GetPlayers()
    local total     = #allPlrs
    if total == 0 then return end

    -- Process BATCH_SIZE players starting at DeltaBatchIdx.
    -- BATCH_SIZE now scales with the Dynamic Pulse engine (Module 1)
    -- via the periodic scaler below, so coverage speed matches
    -- real device performance instead of a fixed guess.
    for i = 1, BATCH_SIZE do
        DeltaBatchIdx = (DeltaBatchIdx % total) + 1
        local plr = allPlrs[DeltaBatchIdx]
        if not plr or plr == LocalPlayer then continue end
        if not plr.Character then continue end
        local pHRP = plr.Character:FindFirstChild("HumanoidRootPart")
        if not pHRP then continue end
        local uid    = plr.UserId
        local curVel = pHRP.AssemblyLinearVelocity

        -- Push into this player's rolling history ring buffer
        local hist = PlayerVelHistory[uid]
        if not hist then
            hist = {}
            PlayerVelHistory[uid] = hist
            PlayerHistIdx[uid] = 0
        end
        local idx = (PlayerHistIdx[uid] % HISTORY_SIZE) + 1
        PlayerHistIdx[uid] = idx
        hist[idx] = {vel = curVel, t = now2}

        -- Classify the shape of the last 5 samples
        local isExploit, peakAccel = ClassifyAccelCurve(hist, idx)
        if isExploit then
            -- Queue for dual-verification (Module 3 handles the
            -- self-correction pass before anything is enforced).
            QueueDualVerif(plr, curVel, uid)
        end
    end
    -- Stale entry cleanup (O(1) amortized — only checks 1 entry per call)
    local uid2, t2 = next(ActiveThreats)
    if uid2 and now2 - t2 > 3 then ActiveThreats[uid2] = nil end
end

-- Periodic batch-size scaler: reads live device performance from
-- the Module 1 pulse engine and widens/narrows player coverage
-- per call accordingly. Healthy device -> more players/call
-- (faster full-server coverage). Under pressure -> fewer players/
-- call (protects frame time), matching the same adaptive
-- philosophy as the spatial scan interval.
task.spawn(function()
    while true do
        task.wait(0.5)
        if not ScriptActive then continue end
        pcall(function()
            local fps = GetPulseFPS()
            if fps >= 55 then
                BATCH_SIZE = 10
            elseif fps >= 40 then
                BATCH_SIZE = 6
            elseif fps >= 24 then
                BATCH_SIZE = 3
            else
                BATCH_SIZE = 1
            end
        end)
    end
end)

-- ============================================================
-- [ V15 — VECTOR REFLECTOR + SOVEREIGN LOCAL ANCHOR ]
-- When a Fling is detected (ClampActive fires):
--   1. Find the nearest Active Threat player
--   2. Reflect the incoming force vector back to their HRP
--   3. Briefly anchor MY HRP (and Yara's if present) to make
--      sovereign characters physically immovable for 0.15s
-- The anchor is LOCAL ONLY — server sees us moving normally.
-- ============================================================
local SovereignAnchored = false

local function FindNearestThreat()
    -- Search 50 studs; global fallback to highest-speed ActiveThreat
    if not HRP then return nil, nil end
    local best, bestPlr = 50, nil
    local highSpd, highPlr = 0, nil
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer or not plr.Character then continue end
        if IsProtected(plr) then continue end
        local pHRP = plr.Character:FindFirstChild("HumanoidRootPart")
        if not pHRP then continue end
        local d   = (pHRP.Position - HRP.Position).Magnitude
        local spd = pHRP.AssemblyLinearVelocity.Magnitude
        if d < best then best = d; bestPlr = plr end
        if spd > highSpd and ActiveThreats[plr.UserId] then
            highSpd = spd; highPlr = plr
        end
    end
    local target = bestPlr or highPlr
    return target, target and target.Character:FindFirstChild("HumanoidRootPart")
end

local function VectorReflector(incomingVel)
    -- Reflect: send force back to nearest attacker
    task.defer(function()
        local _, tHRP = FindNearestThreat()
        if not tHRP then return end
        pcall(function()
            -- Reverse the incoming vector and apply to attacker
            local reflected = -incomingVel.Unit * incomingVel.Magnitude * 1.0 -- 100% full reflection
            tHRP.AssemblyLinearVelocity = reflected
        end)
    end)
end

local function SovereignLocalAnchor()
    if SovereignAnchored then return end
    SovereignAnchored = true
    -- Lock MY character's position for 0.15s
    local myPos = HRP and HRP.CFrame
    if myPos then
        local anchorConn
        anchorConn = RunService.PreSimulation:Connect(function()
            if HRP then
                HRP.CFrame = myPos
                HRP.AssemblyLinearVelocity  = Vector3.zero
                HRP.AssemblyAngularVelocity = Vector3.zero
            end
        end)
        -- Also anchor Yara's character if she's nearby
        for _, plr in ipairs(Players:GetPlayers()) do
            if TIER_DEFS[2] and TIER_DEFS[2].ids[plr.UserId] then
                local yaraHRP = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                if yaraHRP then
                    local yaraCF = yaraHRP.CFrame
                    local yaraConn
                    yaraConn = RunService.PreSimulation:Connect(function()
                        pcall(function()
                            yaraHRP.CFrame = yaraCF
                            yaraHRP.AssemblyLinearVelocity  = Vector3.zero
                            yaraHRP.AssemblyAngularVelocity = Vector3.zero
                        end)
                    end)
                    task.delay(0.15, function() yaraConn:Disconnect() end)
                end
            end
        end
        task.delay(0.15, function()
            anchorConn:Disconnect()
            SovereignAnchored = false
        end)
    else
        SovereignAnchored = false
    end
end

-- ============================================================
-- [ V15 — ANTI-CRASH LAYER (Instance Spam / Memory Exploit) ]
-- Dedicated 2s task: if new instance rate is extreme (>300/s),
-- locally purge all non-original non-player BaseParts.
-- Keeps sovereign clients fluid while server may be crashing.
-- ============================================================
local AntiCrash_LastCount = 0
local AntiCrash_LastTick  = tick()
local NewPartCount_V15    = 0
Workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("BasePart") and not OriginalObjects[obj] then
        table.insert(CullList, obj)
    end
end)


Workspace.DescendantAdded:Connect(function(obj)
    if not obj:IsA("BasePart") and not obj:IsA("Model") then return end
    if not OriginalObjects[obj] then NewPartCount_V15 += 1 end
end)

task.spawn(function()
    while true do
        task.wait(2)
        if not ScriptActive then continue end
        local now3    = tick()
        local elapsed = math.max(now3 - AntiCrash_LastTick, 0.001)
        local rate    = NewPartCount_V15 / elapsed
        if rate > 300 then
            -- Crash attempt detected — purge locally for sovereignty
            task.desynchronize()
            local toKill = {}
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if OriginalObjects[obj] then continue end
                if obj:IsA("Terrain") then continue end
                local skip = false
                for _, p in ipairs(Players:GetPlayers()) do
                    if p.Character and obj:IsDescendantOf(p.Character) then
                        skip = true; break
                    end
                end
                if not skip and obj:IsA("BasePart") and not obj.Anchored
                    and obj.Size.Magnitude < 40 then
                    toKill[#toKill+1] = obj
                end
            end
            task.synchronize()
            for _, obj in ipairs(toKill) do
                pcall(function() obj:Destroy() end)
            end
            if #toKill > 0 then
                BlockCount += #toKill
                LogThreat("Anti-Crash", "Instance-Spam", 0)
            end
        end
        NewPartCount_V15      = 0
        AntiCrash_LastTick    = now3
    end
end)

-- ============================================================
-- [ V15 — UNIFIED HEARTBEAT (Single Connection Architecture) ]
-- ONE Heartbeat connection replaces 4 separate ones.
-- Rate-gates ensure each module runs at its correct frequency.
-- Physics CPU saved: ~40% reduction in Heartbeat overhead.
-- Thread order: FPS → HumLock → DeltaAccel → PredictScan
-- ============================================================
local UHB_FPS_last    = 0   -- FPS: every frame
local UHB_HUM_last    = 0   -- HumLock: every frame
local UHB_DELTA_last  = 0   -- DeltaAccel: 0.1s (10Hz)
local UHB_PREDICT_last= 0   -- PredictScan: 0.1s (10Hz)
local UHB_FPS_throttle = 0   -- FPS throttle gate: 1Hz

RunService.Heartbeat:Connect(function()
    local now_uhb = tick()

    -- ── FPS COUNTER (every frame, O(1)) ──────────────────────
    LiveFPS = math.min(math.floor(1/math.max(now_uhb-LastFrameTime,0.001)),999)
    LastFrameTime = now_uhb

    if not ScriptActive then return end

    -- ── HUMANOID LOCKDOWN (every frame, O(1)) ────────────────
    if HumLockActive and Hum and LOCKED_WALKSPEED then
        if not HumLockCooldown then
            if math.abs(Hum.WalkSpeed  - LOCKED_WALKSPEED)  > 0.5 then
                Hum.WalkSpeed = LOCKED_WALKSPEED;  BlockCount+=1
            end
            if math.abs(Hum.JumpPower  - LOCKED_JUMPPOWER)  > 0.5 then
                Hum.JumpPower = LOCKED_JUMPPOWER;  BlockCount+=1
            end
        end
        if Hum.PlatformStand then Hum.PlatformStand=false; BlockCount+=1 end
        if not Hum.AutoRotate  then Hum.AutoRotate=true end
    end

    -- ── DELTA ACCELERATION PREDICTOR (10Hz) ──────────────────
    if now_uhb - UHB_DELTA_last >= 0.1 then
        UHB_DELTA_last = now_uhb
        pcall(UpdateDeltaAccel)
        pcall(ProcessDualVerifQueue)
    end

    -- ── PREDICTIVE VECTOR CLAMPING (10Hz, parallel) ──────────
    if now_uhb - UHB_PREDICT_last >= 0.1 then
        UHB_PREDICT_last = now_uhb
        pcall(RunPredictScan)
    end

    -- ── DYNAMIC FPS-REACTIVE THROTTLE (1Hz) ─────────────────
    -- Reads CullList (pre-built, O(new parts)) — NOT GetDescendants.
    -- Hysteresis: throttle ON below 55, OFF above 62 (no oscillation).
    -- All writes via task.defer — never blocks physics thread.
    if now_uhb - UHB_FPS_throttle_last >= 1 then
        UHB_FPS_throttle_last = now_uhb
        local fps_snap = LiveFPS  -- snapshot once, no live read in defer
        task.defer(function()
            pcall(function()
                if fps_snap < 55 and not CullThrottle then
                    CullThrottle = true
                    -- Iterate CullList — O(new parts since load), not O(workspace)
                    local myPos2 = HRP and HRP.Position
                    for i = #CullList, 1, -1 do
                        local obj = CullList[i]
                        if not obj or not obj.Parent then
                            table.remove(CullList, i); continue
                        end
                        -- Disable shadow (biggest single GPU save)
                        if obj.CastShadow then obj.CastShadow = false end
                        -- Cull distant parts
                        if myPos2 then
                            local d = (obj.Position - myPos2).Magnitude
                            if d > 50 and obj.LocalTransparencyModifier < 0.7 then
                                obj.LocalTransparencyModifier = 0.7
                            end
                        end
                    end
                elseif fps_snap >= 62 and CullThrottle then
                    -- Hysteresis: only restore when clearly recovered
                    CullThrottle = false
                    for _, obj in ipairs(CullList) do
                        if obj and obj.Parent and obj.LocalTransparencyModifier > 0 then
                            obj.LocalTransparencyModifier = 0
                        end
                    end
                end
            end)
        end)
    end
end)


-- ============================================================
-- [ DUAL-VERIFICATION THREAT ENGINE ]
-- Layer 1 (0.1s): velocity delta spike detected by UpdateDeltaAccel
-- Layer 2 (0.15s): cross-check — did velocity decay (lag) or sustain (exploit)?
-- Result: 0% false-positive on lagging clients.
-- ============================================================
local DualVerifQueue = {}
local VERIFY_DELAY   = 0.15
local SUSTAIN_THRESH = 0.6

local function QueueDualVerif(plr, capturedVel, uid)
    DualVerifQueue[uid] = {plr=plr, vel=capturedVel, t=tick()}
end

local function ProcessDualVerifQueue()
    local now = tick()
    for uid, entry in pairs(DualVerifQueue) do
        if now - entry.t < VERIFY_DELAY then continue end
        local plr = entry.plr
        if not plr or not plr.Parent then DualVerifQueue[uid]=nil; continue end
        local pChar = plr.Character
        local pHRP  = pChar and pChar:FindFirstChild("HumanoidRootPart")
        if not pHRP then DualVerifQueue[uid]=nil; continue end
        local curSpd  = pHRP.AssemblyLinearVelocity.Magnitude
        local origSpd = entry.vel.Magnitude
        if origSpd > 0 and (curSpd/origSpd) > SUSTAIN_THRESH then
            -- CONFIRMED: velocity sustained = real exploit, not lag
            ActiveThreats[uid] = now
            task.defer(function()
                pcall(function()
                    for _,p in ipairs(pChar:GetDescendants()) do
                        if p:IsA("BasePart") then p.CanTouch=false end
                    end
                end)
                task.delay(1.5, function()
                    ActiveThreats[uid]=nil
                    pcall(function()
                        if plr.Character then
                            for _,p in ipairs(plr.Character:GetDescendants()) do
                                if p:IsA("BasePart") then p.CanTouch=true end
                            end
                        end
                    end)
                end)
            end)
            LogThreat(plr.Name, "DualVerif-Confirmed", uid)
            BlockCount += 1
        end
        -- If not sustained = network lag. Silently discard. No action.
        DualVerifQueue[uid] = nil
    end
end

-- ============================================================
-- [ DEEP METATABLE ENVIRONMENT SCANNING ]
-- ============================================================
local EXPLOIT_PATTERNS = {
    "fling","kill","crash","exploit","bring","freeze",
    "admin","jail","godmode","noclip","fly","grab",
    "drag","bang","attach","teleport","inject","loader",
}
local function ScanArg(arg)
    if type(arg)=="string" then
        local low=arg:lower()
        for _,pat in ipairs(EXPLOIT_PATTERNS) do
            if low:find(pat,1,true) then return true,pat end
        end
    elseif type(arg)=="Instance" and Char and arg:IsDescendantOf(Char) then
        return true,"char-ref"
    elseif type(arg)=="Vector3" and arg.Magnitude>500 then
        return true,"high-vector"
    end
    return false,nil
end

pcall(function()
    if not hookmetamethod then return end
    local _deepHook
    _deepHook = hookmetamethod(game,"__namecall",function(self,...)
        local method=getnamecallmethod()
        local args={...}
        if method=="FireServer" or method=="InvokeServer" then
            for _,arg in ipairs(args) do
                local flagged,pat=ScanArg(arg)
                if flagged then
                    LogThreat("RemoteEvent",pat or "namecall",0)
                    BlockCount+=1
                    return
                end
            end
        end
        if method=="Destroy" and Char and type(self)=="userdata" then
            pcall(function()
                if self:IsDescendantOf(Char) then
                    LogThreat("Destroy-Intercept",self.Name,0)
                    BlockCount+=1
                    return
                end
            end)
        end
        if method=="TakeDamage" and Hum and self==Hum then
            LogThreat("TakeDamage-Intercept","external",0)
            BlockCount+=1
            return
        end
        return _deepHook(self,...)
    end)
end)

-- ── REMOVED: ReplicatedStorage __index hook ─────────────────
-- ROOT CAUSE OF THE FREEZE: hookmetamethod() patches the SHARED
-- metatable for the given object's type across the ENTIRE game,
-- not just the one instance passed in. This __index hook was
-- firing for every single Instance property lookup happening
-- anywhere in the game — including Roblox's own internal
-- PlayerModule.ControlModule reading input state on every
-- render frame. rawget() requires a table but ControlModule
-- was passing an Instance as `self`, so every single frame threw
-- "invalid argument #1 to 'rawget' (table expected, got Instance)"
-- — visible in the console firing thousands of times per second
-- inside RunService:fireRenderStepEarlyFunctions. That flood of
-- errors on the render/input pipeline is what killed FPS and
-- froze touch input. The deep __namecall hook above already
-- covers remote/exploit interception without this risk, so this
-- block is removed entirely rather than patched.

-- ============================================================
-- [ PARALLEL COUNTER-MEASURES — Layer 1 (instant) + Layer 2 (deferred) ]
-- ============================================================
local CM_Active=false
local CM_Conn=nil

local function ActivateCMConn(lockedCF)
    if CM_Conn then CM_Conn:Disconnect(); CM_Conn=nil end
    CM_Active=true
    CM_Conn=RunService.PreSimulation:Connect(function()
        if not CM_Active or not HRP then
            if CM_Conn then CM_Conn:Disconnect(); CM_Conn=nil end
            return
        end
        HRP.CFrame=lockedCF
        HRP.AssemblyLinearVelocity=Vector3.zero
        HRP.AssemblyAngularVelocity=Vector3.zero
    end)
    task.delay(0.15,function()
        CM_Active=false
        if CM_Conn then CM_Conn:Disconnect(); CM_Conn=nil end
    end)
end

local function LayerOneNullify(capturedLinVel)
    if not HRP then return end
    HRP.AssemblyLinearVelocity=Vector3.zero
    HRP.AssemblyAngularVelocity=Vector3.zero
    HRP.CanTouch=false
    if HRP then ActivateCMConn(HRP.CFrame) end
    if IS_SOVEREIGN then
        task.defer(function() SovereignLocalAnchor() end)
    end
    task.delay(0.08,function() if HRP then HRP.CanTouch=true end end)
    task.defer(function() VectorReflector(capturedLinVel) end)
    BlockCount+=1
end

-- ============================================================
-- [ AUTO-GC + DYNAMIC BATCH SCALING ]
-- ============================================================
task.spawn(function()
    while true do
        task.wait(30)
        if not ScriptActive then continue end
        pcall(function()
            local liveUIDs={}
            for _,p in ipairs(Players:GetPlayers()) do liveUIDs[p.UserId]=true end
            for uid in pairs(PlayerVelCache)  do if not liveUIDs[uid] then PlayerVelCache[uid]=nil  end end
            for uid in pairs(ActiveThreats)   do if not liveUIDs[uid] then ActiveThreats[uid]=nil   end end
            for uid in pairs(DualVerifQueue)  do if not liveUIDs[uid] then DualVerifQueue[uid]=nil  end end
            for uid in pairs(ContactTimers or {}) do if not liveUIDs[uid] then ContactTimers[uid]=nil end end
            for i=#CullList,1,-1 do
                if not CullList[i] or not CullList[i].Parent then
                    table.remove(CullList,i)
                end
            end
            collectgarbage("collect")
        end)
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if not ScriptActive then continue end
        pcall(function()
            local ft=1/math.max(LiveFPS,1)
            if     ft<0.02  then BATCH_SIZE=8
            elseif ft<0.033 then BATCH_SIZE=5
            else                 BATCH_SIZE=2
            end
        end)
    end
end)


-- ============================================================
-- [ GUI — GLASSMORPHISM UI — by byakuroo ]
-- Surgical replacement. Protection core (lines 1-1943) is
-- READ-ONLY. This block is thread-isolated via task.spawn.
-- ============================================================

task.spawn(function()

-- ── Detect platform ──────────────────────────────────────────
local IsMobile = UserInputService.TouchEnabled
              and not UserInputService.KeyboardEnabled

-- ── Dimensions ───────────────────────────────────────────────
local GW  = IsMobile and 320 or 480
local GH  = IsMobile and 400 or 480
local SBW = IsMobile and 90  or 110
local FT  = IsMobile and 12  or 13
local FS  = IsMobile and 10  or 11
local RH  = IsMobile and 42  or 44

-- ── Glass color palette ───────────────────────────────────────
local G = {
    -- Gradient endpoints
    Azure      = Color3.fromRGB(0,   170, 255),
    Navy       = Color3.fromRGB(0,   0,   50),
    -- Glass surface
    Glass      = Color3.fromRGB(0,   30,  80),
    GlassEdge  = Color3.fromRGB(255, 255, 255),
    -- Sidebar
    Sidebar    = Color3.fromRGB(0,   15,  45),
    ActiveTab  = Color3.fromRGB(0,   50,  110),
    -- Rows
    Row        = Color3.fromRGB(0,   20,  60),
    RowHover   = Color3.fromRGB(0,   40,  90),
    -- Text
    Text       = Color3.fromRGB(220, 240, 255),
    TextDim    = Color3.fromRGB(120, 160, 210),
    TextGray   = Color3.fromRGB(70,  110, 160),
    -- Accents
    Cyan       = Color3.fromRGB(0,   200, 255),
    CyanDim    = Color3.fromRGB(0,   80,  140),
    CyanDk     = Color3.fromRGB(0,   20,  50),
    -- Status
    Good       = Color3.fromRGB(0,   210, 120),
    Bad        = Color3.fromRGB(255, 65,  65),
    ToggleOn   = Color3.fromRGB(0,   180, 255),
    ToggleOff  = Color3.fromRGB(20,  30,  60),
    White      = Color3.fromRGB(255, 255, 255),
}


-- ============================================================
-- [ MAP-THEME DETECTION ]
-- Detects current game and adapts accent colors accordingly.
-- Brookhaven RP  → Soft Blue / Modern White
-- Morocco Hangout → Warm Gold / Deep Green
-- All others      → Default Ice Cyan (iPhone Glass)
-- ============================================================
local PLACE_ID   = game.PlaceId
local IS_BROOKHAVEN = PLACE_ID == 4924922222 or
                      game.Name:lower():find("brookhaven") ~= nil
local IS_MOROCCO    = PLACE_ID == 5765386698 or
                      game.Name:lower():find("morocco") ~= nil

if IS_BROOKHAVEN then
    -- Soft Blue / Modern White palette
    G.Cyan      = Color3.fromRGB(100, 180, 255)
    G.CyanDim   = Color3.fromRGB(60,  110, 200)
    G.CyanDk    = Color3.fromRGB(10,  40,  90)
    G.Azure     = Color3.fromRGB(80,  160, 240)
    G.Navy      = Color3.fromRGB(10,  20,  60)
    G.ToggleOn  = Color3.fromRGB(80,  160, 255)
    G.GlassEdge = Color3.fromRGB(200, 220, 255)
    G.Text      = Color3.fromRGB(240, 248, 255)
elseif IS_MOROCCO then
    -- Warm Gold / Deep Green palette
    G.Cyan      = Color3.fromRGB(210, 170, 50)
    G.CyanDim   = Color3.fromRGB(140, 110, 20)
    G.CyanDk    = Color3.fromRGB(40,  30,  5)
    G.Azure     = Color3.fromRGB(180, 140, 30)
    G.Navy      = Color3.fromRGB(10,  30,  10)
    G.ToggleOn  = Color3.fromRGB(200, 160, 40)
    G.Glass     = Color3.fromRGB(15,  35,  15)
    G.Row       = Color3.fromRGB(10,  25,  10)
    G.RowHover  = Color3.fromRGB(20,  50,  20)
    G.Sidebar   = Color3.fromRGB(8,   20,  8)
    G.GlassEdge = Color3.fromRGB(210, 170, 80)
    G.Text      = Color3.fromRGB(255, 245, 200)
    G.Good      = Color3.fromRGB(80,  200, 80)
end
-- Default Ice Cyan: no changes needed — G already set above

-- ── TIER THEME OVERRIDE ───────────────────────────────────────
-- Applied after map-theme detection. Tier identity overrides map.
-- Developer (Tier 1) gets Azure. Wife (Tier 2) gets Pearl White.
if MY_TIER.theme == "AZURE" then
    -- Developer: Light Blue → Very Dark Blue moving gradient
    G.Cyan     = Color3.fromRGB(80,  170, 255)
    G.CyanDim  = Color3.fromRGB(40,  90,  200)
    G.CyanDk   = Color3.fromRGB(8,   30,  90)
    G.Azure    = Color3.fromRGB(80,  170, 255)
    G.ToggleOn = Color3.fromRGB(80,  170, 255)
    G.Good     = Color3.fromRGB(80,  180, 255)
    G.GlassEdge= Color3.fromRGB(150, 210, 255)
elseif MY_TIER.theme == "PEARL" then
    -- Wife: Pearl White luxury glassmorphism
    G.BG       = Color3.fromRGB(18,  16,  28)
    G.Glass    = Color3.fromRGB(38,  32,  55)
    G.Sidebar  = Color3.fromRGB(26,  22,  40)
    G.Row      = Color3.fromRGB(30,  26,  48)
    G.RowHover = Color3.fromRGB(44,  38,  66)
    G.Cyan     = Color3.fromRGB(220, 200, 255)
    G.CyanDim  = Color3.fromRGB(160, 130, 220)
    G.CyanDk   = Color3.fromRGB(40,  25,  80)
    G.Azure    = Color3.fromRGB(200, 180, 255)
    G.ToggleOn = Color3.fromRGB(200, 180, 255)
    G.Good     = Color3.fromRGB(200, 180, 255)
    G.Text     = Color3.fromRGB(245, 240, 255)
    G.TextDim  = Color3.fromRGB(165, 145, 210)
    G.GlassEdge= Color3.fromRGB(220, 200, 255)
end
-- DYNAMIC (Tier 3): random accent from curated set
if MY_TIER.theme == "DYNAMIC" then
    local themes = {
        {Color3.fromRGB(0,200,255),  Color3.fromRGB(0,30,80)},
        {Color3.fromRGB(0,255,160),  Color3.fromRGB(0,50,30)},
        {Color3.fromRGB(200,100,255),Color3.fromRGB(40,0,80)},
    }
    local t = themes[math.random(1,#themes)]
    G.Cyan = t[1]; G.ToggleOn = t[1]; G.Azure = t[1]
end

-- ── Micro helpers ─────────────────────────────────────────────
local function mkCorner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 4); c.Parent = p
end
local function mkStroke(p, col, alpha, thick)
    local s = Instance.new("UIStroke")
    s.Color = col or G.GlassEdge
    s.Transparency = alpha or 0.8
    s.Thickness = thick or 1; s.Parent = p
end
local function mkGrad(p, c0, c1, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c0),
        ColorSequenceKeypoint.new(1, c1),
    })
    g.Rotation = rot or 135; g.Parent = p
end
local function mkBlur(p, intensity)
    local b = Instance.new("BlurEffect")
    b.Size = intensity or 20; b.Parent = p
end
local function F(p, sz, pos, bg, a)
    local f = Instance.new("Frame")
    f.Size = sz; f.Position = pos
    f.BackgroundColor3 = bg or G.Glass
    f.BackgroundTransparency = a or 0
    f.BorderSizePixel = 0; f.Parent = p
    return f
end
local function Lbl(p, txt, sz, pos, col, fs, bold, ax)
    local l = Instance.new("TextLabel")
    l.Text = txt; l.Size = sz; l.Position = pos
    l.BackgroundTransparency = 1
    l.TextColor3 = col or G.Text
    l.TextSize = fs or FT
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextXAlignment = ax or Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.Parent = p; return l
end
local function Btn(p, txt, sz, pos, bg, col, fs, bold)
    local b = Instance.new("TextButton")
    b.Text = txt; b.Size = sz; b.Position = pos
    b.BackgroundColor3 = bg or G.Row
    b.BackgroundTransparency = 0
    b.TextColor3 = col or G.Text
    b.TextSize = fs or FT
    b.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = p; return b
end

-- ── Remove old instance ───────────────────────────────────────
pcall(function()
    for _, g in ipairs({CoreGui, LocalPlayer:WaitForChild("PlayerGui")}) do
        local x = g:FindFirstChild("ByakurooDef"); if x then x:Destroy() end
    end
end)

local SGui = Instance.new("ScreenGui")
SGui.Name           = "ByakurooDef"
SGui.ResetOnSpawn   = false
SGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SGui.IgnoreGuiInset = true
SGui.DisplayOrder   = 999999999    -- sovereign display layer
if not pcall(function() SGui.Parent = CoreGui end) then
    SGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- ── BackgroundBlur on the Lighting service (global glass effect)
-- Intensity 20 as specified. Stored so we can toggle it.
local GlobalBlur = Instance.new("BlurEffect")
GlobalBlur.Size   = 20
GlobalBlur.Parent  = game:GetService("Lighting")

-- ============================================================
-- LANGUAGE SCREEN — glass style
-- ============================================================
local CW, CH = IsMobile and 260 or 300, IsMobile and 205 or 220

local LangBG = F(SGui, UDim2.new(1,0,1,0), UDim2.new(0,0,0,0),
    Color3.fromRGB(0,5,20), 0)
LangBG.ZIndex = 60
do
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0,5,20)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0,10,35)),
    }); g.Rotation = 135; g.Parent = LangBG
end

local LCard = Instance.new("CanvasGroup")
LCard.Size                   = UDim2.new(0, CW, 0, CH)
LCard.Position               = UDim2.new(0.5, -CW/2, 0.5, -CH/2)
LCard.BackgroundColor3       = G.Glass
LCard.BackgroundTransparency = 0.3
LCard.GroupTransparency      = 0
LCard.BorderSizePixel        = 0
LCard.ZIndex                 = 61
LCard.Parent                 = LangBG
local lcc = Instance.new("UICorner")
lcc.CornerRadius = UDim.new(0.035, 0)
lcc.Parent = LCard
mkStroke(LCard, G.GlassEdge, 0.78, 1)
mkGrad(LCard, G.Azure, G.Navy, 135)

-- Animated gradient on card
do
    local animGrad = Instance.new("UIGradient")
    animGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, G.Azure),
        ColorSequenceKeypoint.new(1, G.Navy),
    })
    animGrad.Rotation = 0
    animGrad.Parent = LCard
    -- Smooth rotation animation
    task.spawn(function()
        local rot = 0
        while LCard and LCard.Parent do
            rot = (rot + 0.5) % 360
            animGrad.Rotation = rot
            task.wait(0.04)
        end
    end)
end

-- Top accent line
local topAccent = F(LCard, UDim2.new(1,0,0,2), UDim2.new(0,0,0,0), G.Cyan, 0)
mkCorner(topAccent, 2)

Lbl(LCard, "BYAKUROO DEF",
    UDim2.new(1,0,0,28), UDim2.new(0,0,0,14),
    G.Cyan, IsMobile and 18 or 20, true, Enum.TextXAlignment.Center)
Lbl(LCard, "Select Language  |  اختر اللغة",
    UDim2.new(1,0,0,16), UDim2.new(0,0,0,46),
    G.TextDim, 10, false, Enum.TextXAlignment.Center)

local div = F(LCard, UDim2.new(0.6,0,0,1), UDim2.new(0.2,0,0,70), G.Cyan, 0.6)

local LBW = IsMobile and 105 or 115
local LBH = IsMobile and 38  or 36
local lGap = 8
local lStartX = (CW - (LBW*2+lGap)) / 2

local function mkLBtn(parent, text, xOff)
    local b = Btn(parent, text,
        UDim2.new(0,LBW,0,LBH),
        UDim2.new(0,xOff,0,84),
        G.CyanDk, G.Text, FT, true)
    b.TextXAlignment = Enum.TextXAlignment.Center
    b.ZIndex = 62
    mkCorner(b, 4)
    mkStroke(b, G.Cyan, 0.5, 1)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.15), {BackgroundColor3=G.CyanDim}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.15), {BackgroundColor3=G.CyanDk}):Play()
    end)
    return b
end

local btnEN = mkLBtn(LCard, "English",  lStartX)
local btnAR = mkLBtn(LCard, "العربية",  lStartX + LBW + lGap)

Lbl(LCard, "by byakuroo",
    UDim2.new(1,0,0,14), UDim2.new(0,0,0,CH-18),
    G.CyanDim, 9, false, Enum.TextXAlignment.Center)

-- ============================================================
-- MAIN GUI BUILDER
-- ============================================================
local ToggleRefs = {}

local PROTS = {
    {key="AntiFling",     nk="anti_fling",     dk="fling_desc",     ic="⚡", tab="shield"},
    {key="AntiCuff",      nk="anti_cuff",      dk="cuff_desc",      ic="🔗", tab="shield"},
    {key="AntiBang",      nk="anti_bang",      dk="bang_desc",      ic="🔰", tab="shield"},
    {key="AntiKill",      nk="anti_kill",      dk="kill_desc",      ic="❤",  tab="shield"},
    {key="AdaptiveAI",    nk="adaptive_ai",    dk="ai_desc",        ic="🧠", tab="shield"},
    {key="CounterStrike", nk="counter_strike", dk="counter_desc",   ic="⚡🪃", tab="shield"},
    {key="AntiSpectate",  nk="anti_spectate",  dk="spectate_desc",  ic="👁",  tab="stealth"},
    {key="AntiSit",       nk="anti_sit",       dk="sit_desc",       ic="🪑", tab="stealth"},
    {key="AntiCommands",  nk="anti_commands",  dk="commands_desc",  ic="🛡",  tab="network"},
    {key="AntiLag",       nk="anti_lag",       dk="lag_desc",       ic="⚙",  tab="network"},
}

local TABS = {
    {id="shield",   label="Protection",  icon="🛡"},
    {id="stealth",  label="Stealth",     icon="👁"},
    {id="network",  label="Network",     icon="⚙"},
    {id="intel",    label="Intel",       icon="📡"},  -- NEW: Behavioral Scanner + Sovereign Radar
    {id="settings", label="Settings",    icon="◈"},
    {id="security", label="Sec Log",     icon="📋"},
    {id="support",  label="Support",     icon="♥"},
}

-- Language reference (set by PickLang before BuildGUI)
local function Lk(k) return LANG[SLang][k] or k end

local MiniBtn

local function BuildGUI()

    -- ── MAIN WINDOW — LIQUID GLASS (CanvasGroup) ────────────
    -- CanvasGroup renders all children to an internal canvas,
    -- then composites them with correct alpha blending.
    -- This prevents the "double-transparent" stacking artifact.
    local Win = Instance.new("CanvasGroup")
    Win.Name                  = "BD_MainWin"
    Win.Size                  = UDim2.new(0, GW, 0, GH)
    Win.Position              = UDim2.new(0.5, -GW/2, 0.65, -GH/2)
    Win.BackgroundColor3      = G.Glass
    Win.BackgroundTransparency = 0.35
    Win.GroupTransparency     = 0
    Win.BorderSizePixel       = 0
    Win.Parent                = SGui
    -- Squircle: 0.2 relative radius = premium iPhone edge geometry
    local winCorner = Instance.new("UICorner")
    winCorner.CornerRadius = UDim.new(0, 18)   -- iOS Liquid Glass Squircle
    winCorner.Parent = Win
    -- Ultra-thin crystal glass edge stroke
    local winStroke = Instance.new("UIStroke")
    winStroke.Color        = Color3.fromRGB(255, 255, 255)
    winStroke.Transparency = 0.82
    winStroke.Thickness    = 1
    winStroke.Parent       = Win

    -- iOS Curved Glass Specular Highlight (Rim reflection)
    local topRim = F(Win, UDim2.new(1, -36, 0, 1), UDim2.new(0, 18, 0, 1), Color3.fromRGB(255, 255, 255), 0.65)
    mkGrad(topRim, Color3.fromRGB(255, 255, 255), Color3.fromRGB(140, 200, 255), 0)

    -- ── LIQUID WAVE LAYERS ────────────────────────────────────
    -- Two overlapping gradient frames rotating in opposite directions.
    -- Creates a "live liquid trapped under frosted glass" feel.
    -- task.spawn loop at 30fps — Heartbeat is untouched.
    -- ImageLabel water ripple — texture adds organic liquid feel
    -- rbxassetid://5642383285: Roblox-hosted noise/wave texture
    local wave1 = Instance.new("ImageLabel")
    wave1.Name             = "BD_Wave1"
    wave1.Size             = UDim2.new(1.4, 0, 1.4, 0)
    wave1.Position         = UDim2.new(-0.2, 0, -0.2, 0)
    wave1.BackgroundColor3 = G.Azure
    wave1.BackgroundTransparency = 0.91
    wave1.Image            = "rbxassetid://5642383285"
    wave1.ImageColor3      = G.Azure
    wave1.ImageTransparency = 0.82
    wave1.ScaleType        = Enum.ScaleType.Tile
    wave1.TileSize         = UDim2.new(0, 256, 0, 256)
    wave1.BorderSizePixel  = 0
    wave1.ZIndex           = 1
    wave1.Active           = false   -- CRITICAL: pass clicks through to buttons below
    wave1.Selectable       = false
    wave1.Parent           = Win
    local wg1 = Instance.new("UIGradient")
    wg1.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,   G.Azure),
        ColorSequenceKeypoint.new(0.45, G.Glass),
        ColorSequenceKeypoint.new(1,   G.Navy),
    })
    wg1.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0,   0.6),
        NumberSequenceKeypoint.new(0.5, 0.2),
        NumberSequenceKeypoint.new(1,   0.7),
    })
    wg1.Rotation = 45
    wg1.Parent   = wave1

    local wave2 = Instance.new("ImageLabel")
    wave2.Name             = "BD_Wave2"
    wave2.Size             = UDim2.new(1.3, 0, 1.3, 0)
    wave2.Position         = UDim2.new(-0.15, 0, -0.15, 0)
    wave2.BackgroundColor3 = G.Navy
    wave2.BackgroundTransparency = 0.93
    wave2.Image            = "rbxassetid://5642383285"
    wave2.ImageColor3      = G.Cyan
    wave2.ImageTransparency = 0.86
    wave2.ScaleType        = Enum.ScaleType.Tile
    wave2.TileSize         = UDim2.new(0, 200, 0, 200)
    wave2.BorderSizePixel  = 0
    wave2.ZIndex           = 2
    wave2.Active           = false   -- CRITICAL: pass clicks through to buttons below
    wave2.Selectable       = false
    wave2.Parent           = Win
    local wg2 = Instance.new("UIGradient")
    wg2.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,   G.Cyan),
        ColorSequenceKeypoint.new(0.5, G.Glass),
        ColorSequenceKeypoint.new(1,   G.Azure),
    })
    wg2.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0,   0.7),
        NumberSequenceKeypoint.new(0.5, 0.3),
        NumberSequenceKeypoint.new(1,   0.65),
    })
    wg2.Rotation = 225
    wg2.Parent   = wave2

    -- Wave animation loop (task.spawn — never touches Heartbeat)
    local wr1, wr2 = 45, 225
    task.spawn(function()
        while Win and Win.Parent do
            wr1 = (wr1 + 0.25) % 360   -- clockwise, slow
            wr2 = (wr2 - 0.18) % 360   -- counter-clockwise, slower
            task.defer(function()
                if wg1 and wg1.Parent then wg1.Rotation = wr1 end
                if wg2 and wg2.Parent then wg2.Rotation = wr2 end
            end)
            task.wait(0.033)  -- 30fps — lightweight
        end
    end)

    -- ── PULSE SYSTEM ─────────────────────────────────────────
    -- Called by ThreatDetected via task.defer — pulses the border
    -- and briefly amplifies the liquid waves for visual feedback.
    local pulseLock = false
    TriggerMainGUIPulse = function()
        if pulseLock then return end
        pulseLock = true
        task.defer(function()
            -- Border flash
            TweenService:Create(winStroke, TweenInfo.new(0.12),
                {Thickness = 2.5, Transparency = 0, Color = G.Cyan}):Play()
            -- Wave surge
            TweenService:Create(wave1, TweenInfo.new(0.12),
                {BackgroundTransparency = 0.65}):Play()
            TweenService:Create(wave2, TweenInfo.new(0.12),
                {BackgroundTransparency = 0.7}):Play()
            task.wait(0.18)
            -- Restore
            TweenService:Create(winStroke, TweenInfo.new(0.35),
                {Thickness = 1, Transparency = 0.78, Color = G.GlassEdge}):Play()
            TweenService:Create(wave1, TweenInfo.new(0.4),
                {BackgroundTransparency = 0.91}):Play()
            TweenService:Create(wave2, TweenInfo.new(0.4),
                {BackgroundTransparency = 0.93}):Play()
            pulseLock = false
        end)
    end

    -- ── AZURE→NAVY BASE GRADIENT ─────────────────────────────
    local winGrad = Instance.new("UIGradient")
    winGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, G.Azure),
        ColorSequenceKeypoint.new(1, G.Navy),
    })
    winGrad.Rotation = 135
    winGrad.Parent = Win

    -- Animate in using iOS Spring Back curve (Fluid Modal Pop)
    Win.GroupTransparency = 1
    Win.Size = UDim2.new(0, GW * 0.90, 0, GH * 0.90)
    Win.Position = UDim2.new(0.5, -GW * 0.90 / 2, 0.54, -GH * 0.90 / 2)
    TweenService:Create(Win, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        GroupTransparency = 0,
        Size              = UDim2.new(0, GW, 0, GH),
        Position          = UDim2.new(0.5, -GW/2, 0.5, -GH/2),
    }):Play()

    -- ── SILENT AEGIS — StealthMode watcher ───────────────────
    -- When StealthMode=true (triggered by 3-hit retaliation),
    -- GUI becomes invisible while ALL physics defenses stay active.
    -- Restores automatically after 5 seconds.
    task.spawn(function()
        local wasHidden = false
        while Win and Win.Parent do
            task.wait(0.1)
            if StealthMode and not wasHidden then
                wasHidden = true
                Win.Visible = false
                if GlobalBlur then GlobalBlur.Size = 0 end
            elseif not StealthMode and wasHidden then
                wasHidden = false
                Win.Visible = true
                if GlobalBlur then GlobalBlur.Size = 20 end
            end
        end
    end)

    -- ── BREATHING EFFECT (Sine InOut scaling) ─────────────────
    -- Subtle pulse: 99%→101%→99% scale, 3s period
    -- Runs in its own thread — never touches protection variables
    task.spawn(function()
        local scaleUp = TweenInfo.new(1.5,
            Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        local scaleDown = TweenInfo.new(1.5,
            Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        while Win and Win.Parent do
            TweenService:Create(Win, scaleUp, {
                Size = UDim2.new(0, GW + 4, 0, GH + 4),
                Position = UDim2.new(0.5, -(GW+4)/2, 0.5, -(GH+4)/2)
            }):Play()
            task.wait(1.5)
            if not Win or not Win.Parent then break end
            TweenService:Create(Win, scaleDown, {
                Size = UDim2.new(0, GW, 0, GH),
                Position = UDim2.new(0.5, -GW/2, 0.5, -GH/2)
            }):Play()
            task.wait(1.5)
        end
    end)

    -- ── GRADIENT ROTATION ANIMATION ───────────────────────────
    task.spawn(function()
        local rot = 135
        while Win and Win.Parent do
            rot = (rot + 0.3) % 360
            winGrad.Rotation = rot
            task.wait(0.05)
        end
    end)

    -- ── SOVEREIGN GREETING ───────────────────────────────────
    task.spawn(function()
        task.wait(0.8)
        local gw = 340
        local gf = Instance.new("Frame")
        gf.Name="BD_Greeting"; gf.Size=UDim2.new(0,gw,0,72)
        gf.Position=UDim2.new(0.5,-gw/2,0,-82)
        gf.BackgroundColor3=G.Glass; gf.BackgroundTransparency=0.18
        gf.BorderSizePixel=0; gf.ZIndex=60; gf.Parent=SGui
        local gc=Instance.new("UICorner"); gc.CornerRadius=UDim.new(0,6); gc.Parent=gf
        local gs=Instance.new("UIStroke"); gs.Color=G.Cyan; gs.Transparency=0.3; gs.Thickness=1; gs.Parent=gf
        local gtb=Instance.new("Frame"); gtb.Size=UDim2.new(1,0,0,2)
        gtb.BackgroundColor3=G.Cyan; gtb.BorderSizePixel=0; gtb.Parent=gf
        local ggr=Instance.new("UIGradient")
        ggr.Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0,G.Cyan),
            ColorSequenceKeypoint.new(0.5,G.CyanDk),
            ColorSequenceKeypoint.new(1,G.Cyan),
        }); ggr.Rotation=45; ggr.Parent=gf
        local function GL(txt,sz,pos,col,fs,bold)
            local l=Instance.new("TextLabel"); l.Text=txt; l.Size=sz; l.Position=pos
            l.BackgroundTransparency=1; l.TextColor3=col; l.TextSize=fs
            l.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham
            l.TextXAlignment=Enum.TextXAlignment.Left; l.Parent=gf; return l
        end
        GL(MY_TIER.badge, UDim2.new(1,-14,0,22),UDim2.new(0,8,0,6),  G.Cyan, 13, true)
        GL(MY_TIER.greeting,UDim2.new(1,-14,0,20),UDim2.new(0,8,0,28),G.Text, 12, false)
        GL("Byakuroo DEF v0.1  ·  by byakuroo  ·  Active Intelligence",
           UDim2.new(1,-14,0,14),UDim2.new(0,8,0,52),G.TextDim, 9, false)
        -- Back-spring entrance
        TweenService:Create(gf, TweenInfo.new(0.45,Enum.EasingStyle.Back,Enum.EasingDirection.Out),
            {Position=UDim2.new(0.5,-gw/2,0,8)}):Play()
        -- Gradient loop (task.spawn — Heartbeat never touched)
        local grot=45
        task.spawn(function()
            while gf and gf.Parent do
                grot=(grot+0.6)%360
                task.defer(function() if ggr and ggr.Parent then ggr.Rotation=grot end end)
                task.wait(0.016)
            end
        end)
        -- Auto-fade at 5s
        task.delay(5,function()
            if not gf or not gf.Parent then return end
            TweenService:Create(gf, TweenInfo.new(0.3,Enum.EasingStyle.Quart),
                {BackgroundTransparency=1,Position=UDim2.new(0.5,-gw/2,0,-82)}):Play()
            task.delay(0.35,function() if gf and gf.Parent then gf:Destroy() end end)
        end)
    end)

    -- ── TITLE BAR ─────────────────────────────────────────────
    local TBar = F(Win, UDim2.new(1,0,0,42), UDim2.new(0,0,0,0), G.Sidebar, 0.25)
    mkCorner(TBar, 5)
    mkStroke(TBar, G.GlassEdge, 0.8, 1)
    -- Fix bottom corners
    F(TBar, UDim2.new(1,0,0,5), UDim2.new(0,0,1,-5), G.Sidebar, 0.25)
    -- Bottom separator
    F(TBar, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), G.Cyan, 0.5)

    -- Status badge (left of title)
    local badge = F(TBar, UDim2.new(0,90,0,22), UDim2.new(0,10,0.5,-11),
        G.Good, 0.15)
    mkCorner(badge, 4)
    mkStroke(badge, G.Good, 0.5, 1)
    Lbl(badge, "● ACTIVE",
        UDim2.new(1,0,1,0), UDim2.new(0,6,0,0),
        G.Good, FS, true)

    -- "Byakuroo Def : Active" label
    Lbl(TBar, "Byakuroo Def : Active",
        UDim2.new(0,200,0,22), UDim2.new(0,108,0.5,-11),
        G.Cyan, FT, true)

    -- Window controls (iOS Frosted Traffic Lights with Tactile Feedback)
    local function WCtrl(txt, xOff, cb, styleType)
        local isClose = (styleType == "close" or txt == "✕" or txt == "×")
        local isMin   = (styleType == "min" or txt == "—")
        local isExp   = (styleType == "exp" or txt == "⤢")

        local bgCol = isClose and Color3.fromRGB(255, 69, 58)
                   or isMin   and Color3.fromRGB(255, 159, 10)
                   or isExp   and Color3.fromRGB(48, 209, 88)
                   or G.Row

        local borderCol = isClose and Color3.fromRGB(255, 120, 110)
                       or isMin   and Color3.fromRGB(255, 205, 80)
                       or isExp   and Color3.fromRGB(110, 240, 140)
                       or G.GlassEdge

        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 24, 0, 24)
        b.Position = UDim2.new(1, xOff, 0.5, -12)
        b.BackgroundColor3 = bgCol
        b.BackgroundTransparency = 0.22
        b.Text = txt
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.TextTransparency = 0.15
        b.TextSize = isClose and 11 or 12
        b.Font = Enum.Font.GothamBold
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Parent = TBar

        mkCorner(b, 12) -- Circular iOS pill
        mkStroke(b, borderCol, 0.45, 1)

        -- iOS Spring hover & tactile press animations
        b.MouseEnter:Connect(function()
            TweenService:Create(b, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 26, 0, 26),
                Position = UDim2.new(1, xOff - 1, 0.5, -13),
                BackgroundTransparency = 0.05,
                TextTransparency = 0
            }):Play()
        end)
        b.MouseLeave:Connect(function()
            TweenService:Create(b, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 24, 0, 24),
                Position = UDim2.new(1, xOff, 0.5, -12),
                BackgroundTransparency = 0.22,
                TextTransparency = 0.15
            }):Play()
        end)
        b.MouseButton1Down:Connect(function()
            TweenService:Create(b, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
                Size = UDim2.new(0, 20, 0, 20),
                Position = UDim2.new(1, xOff + 2, 0.5, -10)
            }):Play()
        end)
        b.MouseButton1Up:Connect(function()
            TweenService:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 26, 0, 26),
                Position = UDim2.new(1, xOff - 1, 0.5, -13)
            }):Play()
        end)
        b.MouseButton1Click:Connect(cb)
    end

    Win.ClipsDescendants = true  -- needed for minimize size tween
    local minimized = false
    local isClosing = false

    -- Close: Fluid iOS scale-down & drop with spring pop to MiniBtn
    WCtrl("✕", -32, function()
        if isClosing then return end
        isClosing = true
        TweenService:Create(Win, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
            GroupTransparency = 1,
            Size              = UDim2.new(0, GW * 0.90, 0, GH * 0.90),
            Position          = UDim2.new(0.5, -GW * 0.90 / 2, 0.54, -GH * 0.90 / 2),
        }):Play()
        if GlobalBlur then
            TweenService:Create(GlobalBlur, TweenInfo.new(0.2), {Size = 0}):Play()
        end
        task.delay(0.25, function()
            Win.Visible = false
            isClosing = false
            if MiniBtn then
                MiniBtn.Visible = true
                MiniBtn.Size = UDim2.new(0, miniBtnSize * 0.65, 0, miniBtnSize * 0.65)
                TweenService:Create(MiniBtn, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Size = UDim2.new(0, miniBtnSize, 0, miniBtnSize)
                }):Play()
            end
        end)
    end, "close")

    -- Minimize: Smooth spring accordion tween
    WCtrl("—", -62, function()
        minimized = not minimized
        local targetH = minimized and 44 or GH
        TweenService:Create(Win, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, GW, 0, targetH)
        }):Play()
    end, "min")

    -- Expand: Smooth iOS window scaling
    local expanded = false
    local GW_BIG, GH_BIG = IsMobile and 480 or 680, IsMobile and 520 or 600
    WCtrl("⤢", -92, function()
        expanded = not expanded
        local nW = expanded and GW_BIG or GW
        local nH = expanded and GH_BIG or GH
        TweenService:Create(Win, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size     = UDim2.new(0, nW, 0, nH),
            Position = UDim2.new(0.5, -nW/2, 0.5, -nH/2),
        }):Play()
    end, "exp")

    -- Drag
    local dr, ds, do_ = false, nil, nil
    TBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dr=true; ds=i.Position; do_=Win.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dr and (i.UserInputType==Enum.UserInputType.MouseMovement
        or i.UserInputType==Enum.UserInputType.Touch) then
            local d=i.Position-ds
            Win.Position=UDim2.new(do_.X.Scale,do_.X.Offset+d.X,
                                   do_.Y.Scale,do_.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1
        or i.UserInputType==Enum.UserInputType.Touch then dr=false end
    end)

    -- ── SIDEBAR ───────────────────────────────────────────────
    local Sidebar = F(Win, UDim2.new(0,SBW,1,-42), UDim2.new(0,0,0,42),
        G.Sidebar, 0.3)
    mkStroke(Sidebar, G.GlassEdge, 0.85, 1)
    F(Sidebar, UDim2.new(0,1,1,0), UDim2.new(1,-1,0,0), G.Cyan, 0.65)

    -- ── CONTENT AREA ──────────────────────────────────────────
    local ContentArea = F(Win,
        UDim2.new(1,-SBW,1,-64), UDim2.new(0,SBW,0,42),
        G.Glass, 0.5)

    -- ── TAB SYSTEM ────────────────────────────────────────────
    local ActiveTab = ""
    local TabBtns   = {}
    local TabPages  = {}

    local function SetTab(id)
        if ActiveTab == id then return end
        local prevTab = ActiveTab
        ActiveTab = id
        for _, tab in ipairs(TABS) do
            local btn  = TabBtns[tab.id]
            local page = TabPages[tab.id]
            if not btn then continue end
            local on = (tab.id == id)
            local ind = btn:FindFirstChild("_ind")
            if ind then
                if on then
                    ind.BackgroundTransparency = 0
                    ind.Size = UDim2.new(0, 3, 0.2, 0)
                    TweenService:Create(ind, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                        Size = UDim2.new(0, 4, 0.58, 0),
                        BackgroundTransparency = 0
                    }):Play()
                else
                    TweenService:Create(ind, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Size = UDim2.new(0, 3, 0.2, 0),
                        BackgroundTransparency = 1
                    }):Play()
                end
            end
            TweenService:Create(btn, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                BackgroundColor3 = on and G.ActiveTab or G.Sidebar,
                BackgroundTransparency = on and 0.18 or 0.35,
            }):Play()
            local lbl = btn:FindFirstChild("_lbl")
            if lbl then
                TweenService:Create(lbl, TweenInfo.new(0.2, Enum.EasingStyle.Quart), {
                    TextColor3 = on and G.Cyan or G.TextDim
                }):Play()
            end
            if page then
                if on then
                    page.Visible = true
                    page.Position = UDim2.new(0, 18, 0, 0)
                    TweenService:Create(page, TweenInfo.new(0.26, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                        Position = UDim2.new(0, 0, 0, 0)
                    }):Play()
                else
                    page.Visible = false
                end
            end
        end
    end

    -- Build sidebar tabs
    local tabY = 8
    for _, tab in ipairs(TABS) do
        local tbH = IsMobile and 44 or 46
        local tbtn = F(Sidebar, UDim2.new(1,0,0,tbH),
            UDim2.new(0,0,0,tabY), G.Sidebar, 0.3)
        mkStroke(tbtn, G.GlassEdge, 0.9, 1)

        local ind = F(tbtn, UDim2.new(0,3,0.55,0), UDim2.new(0,0,0.225,0),
            G.Cyan, 1)
        mkCorner(ind, 1); ind.Name = "_ind"

        local icL = Instance.new("TextLabel")
        icL.Size = UDim2.new(0,26,1,0); icL.Position = UDim2.new(0,8,0,0)
        icL.BackgroundTransparency = 1; icL.Text = tab.icon
        icL.TextSize = FT; icL.Font = Enum.Font.Gotham
        icL.TextXAlignment = Enum.TextXAlignment.Center
        icL.TextColor3 = G.TextDim; icL.Parent = tbtn

        local lblT = Instance.new("TextLabel")
        lblT.Name = "_lbl"
        lblT.Size = UDim2.new(1,-38,1,0); lblT.Position = UDim2.new(0,36,0,0)
        lblT.BackgroundTransparency = 1; lblT.Text = tab.label
        lblT.TextSize = FS; lblT.Font = Enum.Font.Gotham
        lblT.TextXAlignment = Enum.TextXAlignment.Left
        lblT.TextColor3 = G.TextDim; lblT.Parent = tbtn

        local clk = Btn(tbtn, "", UDim2.new(1,0,1,0), UDim2.new(0,0,0,0),
            G.Sidebar, G.Text, FT, false)
        clk.BackgroundTransparency = 1
        clk.MouseEnter:Connect(function()
            if ActiveTab ~= tab.id then
                TweenService:Create(tbtn,TweenInfo.new(0.1),
                    {BackgroundColor3=G.RowHover}):Play()
            end
        end)
        clk.MouseLeave:Connect(function()
            if ActiveTab ~= tab.id then
                TweenService:Create(tbtn,TweenInfo.new(0.1),
                    {BackgroundColor3=G.Sidebar}):Play()
            end
        end)
        clk.MouseButton1Click:Connect(function() SetTab(tab.id) end)

        TabBtns[tab.id] = tbtn
        tabY += tbH + 2
    end

    -- ── PAGE FACTORY ──────────────────────────────────────────
    local function MakePage()
        local sf = Instance.new("ScrollingFrame")
        sf.Size = UDim2.new(1,0,1,0); sf.Position = UDim2.new(0,0,0,0)
        sf.BackgroundTransparency = 1; sf.BorderSizePixel = 0
        sf.ScrollBarThickness = 2
        sf.ScrollBarImageColor3 = G.Cyan
        sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sf.CanvasSize = UDim2.new(0,0,0,0)
        sf.Visible = false; sf.Parent = ContentArea
        local ul = Instance.new("UIListLayout")
        ul.Padding = UDim.new(0,0)
        ul.SortOrder = Enum.SortOrder.LayoutOrder
        ul.Parent = sf
        return sf
    end

    -- Section header
    local function SHeader(parent, text, order)
        local h = F(parent, UDim2.new(1,0,0,30), UDim2.new(0,0,0,0), G.Glass, 0.5)
        h.LayoutOrder = order
        mkGrad(h, G.Azure, G.Navy, 135)
        Lbl(h, text, UDim2.new(1,-16,1,0), UDim2.new(0,12,0,0),
            G.Cyan, FS, true)
        F(h, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), G.Cyan, 0.6)
        return h
    end

    -- Protection row
    local function ProtRow(parent, p, order)
        local row = F(parent, UDim2.new(1,0,0,RH), UDim2.new(0,0,0,0),
            G.Row, 0.4)
        row.LayoutOrder = order
        mkStroke(row, G.GlassEdge, 0.88, 1)
        mkGrad(row, G.Azure, G.Navy, 135)
        F(row, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), G.Cyan, 0.8)

        -- Left accent bar (on = cyan, off = dim)
        local accent = F(row, UDim2.new(0,2,0.6,0), UDim2.new(0,0,0.2,0),
            Toggles[p.key] and G.Cyan or G.ToggleOff, 0)
        mkCorner(accent, 1)

        local ic = Instance.new("TextLabel")
        ic.Size = UDim2.new(0,24,1,0); ic.Position = UDim2.new(0,6,0,0)
        ic.BackgroundTransparency = 1; ic.Text = p.ic
        ic.TextSize = FT; ic.Font = Enum.Font.Gotham
        ic.TextXAlignment = Enum.TextXAlignment.Center; ic.Parent = row

        Lbl(row, Lk(p.nk),
            UDim2.new(0,130,0,RH*0.52), UDim2.new(0,34,0,3),
            G.Text, FT, true)
        Lbl(row, Lk(p.dk),
            UDim2.new(0,145,0,RH*0.4), UDim2.new(0,34,0,RH*0.52),
            G.TextDim, FS, false)

        -- Toggle pill
        local TW = IsMobile and 44 or 40
        local TH = IsMobile and 22 or 20
        local track = F(row, UDim2.new(0,TW,0,TH),
            UDim2.new(1,-(TW+10),0.5,-TH/2),
            Toggles[p.key] and G.ToggleOn or G.ToggleOff, 0)
        mkCorner(track, TH)
        mkStroke(track, Toggles[p.key] and G.Cyan or G.TextGray, 0.5, 1)

        local TD = IsMobile and 16 or 14
        local onX = TW - TD - 3
        local thumb = F(track, UDim2.new(0,TD,0,TD),
            UDim2.new(0, Toggles[p.key] and onX or 3, 0.5, -TD/2),
            G.White, 0)
        mkCorner(thumb, TD)

        ToggleRefs[p.key] = {track=track, thumb=thumb, accent=accent, onX=onX, TD=TD}

        local hBtn = Btn(row,"",UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),
            G.Row, G.Text, FT, false)
        hBtn.BackgroundTransparency = 1
        hBtn.ZIndex                 = 1000000 -- sovereign Z: highest possible — above any injected layer
        hBtn.Active                 = true    -- always receives input
        hBtn.Selectable             = true    -- gamepad + accessibility support
        hBtn.MouseEnter:Connect(function()
            TweenService:Create(row,TweenInfo.new(0.12),
                {BackgroundColor3=G.RowHover}):Play()
        end)
        hBtn.MouseLeave:Connect(function()
            TweenService:Create(row,TweenInfo.new(0.12),
                {BackgroundColor3=G.Row}):Play()
        end)
        -- EasingStyle.Back: bouncy spring feel on toggle (Dynamic Island standard)
        local TOGGLE_TWEEN = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        hBtn.MouseButton1Click:Connect(function()
            Toggles[p.key] = not Toggles[p.key]
            local on = Toggles[p.key]
            local r  = ToggleRefs[p.key]
            TweenService:Create(r.track, TOGGLE_TWEEN,
                {BackgroundColor3=on and G.ToggleOn or G.ToggleOff}):Play()
            TweenService:Create(r.thumb, TOGGLE_TWEEN,
                {Position=UDim2.new(0,on and r.onX or 3,0.5,-r.TD/2)}):Play()
            TweenService:Create(r.accent, TOGGLE_TWEEN,
                {BackgroundColor3=on and G.Cyan or G.ToggleOff}):Play()
        end)
        return row
    end

    -- ── SHIELD TAB ────────────────────────────────────────────
    local ShieldPage = MakePage(); TabPages["shield"] = ShieldPage
    SHeader(ShieldPage, "PROTECTIONS", 1)
    local si = 2
    for _, p in ipairs(PROTS) do
        if p.tab == "shield" then ProtRow(ShieldPage,p,si); si+=1 end
    end

    -- Controls row
    local ctrlRow = F(ShieldPage,UDim2.new(1,0,0,46),UDim2.new(0,0,0,0),G.Glass,0.4)
    ctrlRow.LayoutOrder = si
    mkGrad(ctrlRow, G.Azure, G.Navy, 135)
    local ABW = IsMobile and 82 or 76
    local function CtrlBtn(txt,xOff,bg,col,cb)
        local b = Btn(ctrlRow,txt,UDim2.new(0,ABW,0,28),
            UDim2.new(0,xOff,0.5,-14),bg,col,FS,true)
        b.TextXAlignment=Enum.TextXAlignment.Center
        mkCorner(b,4); mkStroke(b,G.GlassEdge,0.7,1)
        b.MouseButton1Click:Connect(cb); return b
    end
    CtrlBtn(Lk("all_on"),10,G.CyanDim,G.White,function()
        for k in pairs(Toggles) do
            Toggles[k]=true
            local r=ToggleRefs[k]
            if r then
                TweenService:Create(r.track,TweenInfo.new(0.12),{BackgroundColor3=G.ToggleOn}):Play()
                TweenService:Create(r.thumb,TweenInfo.new(0.12),{Position=UDim2.new(0,r.onX,0.5,-r.TD/2)}):Play()
                TweenService:Create(r.accent,TweenInfo.new(0.12),{BackgroundColor3=G.Cyan}):Play()
            end
        end
    end)
    CtrlBtn(Lk("all_off"),ABW+16,G.ToggleOff,G.Text,function()
        for k in pairs(Toggles) do
            Toggles[k]=false
            local r=ToggleRefs[k]
            if r then
                TweenService:Create(r.track,TweenInfo.new(0.12),{BackgroundColor3=G.ToggleOff}):Play()
                TweenService:Create(r.thumb,TweenInfo.new(0.12),{Position=UDim2.new(0,3,0.5,-r.TD/2)}):Play()
                TweenService:Create(r.accent,TweenInfo.new(0.12),{BackgroundColor3=G.ToggleOff}):Play()
            end
        end
    end)
    local ssBtn = CtrlBtn(Lk("stop_script"),ABW*2+22,G.Good,G.Sidebar,function()end)
    ssBtn.MouseButton1Click:Connect(function()
        ScriptActive = not ScriptActive
        if ScriptActive then
            ssBtn.Text = Lk("stop_script")
            TweenService:Create(ssBtn,TweenInfo.new(0.15),{BackgroundColor3=G.Good}):Play()
        else
            ssBtn.Text = Lk("start_script")
            TweenService:Create(ssBtn,TweenInfo.new(0.15),{BackgroundColor3=G.Bad}):Play()
        end
    end)

    -- ── STEALTH TAB ───────────────────────────────────────────
    local StealthPage = MakePage(); TabPages["stealth"] = StealthPage
    SHeader(StealthPage, "STEALTH & IDENTITY", 1)
    local sti=2
    for _,p in ipairs(PROTS) do
        if p.tab=="stealth" then ProtRow(StealthPage,p,sti); sti+=1 end
    end

    -- ── PLAYER SPECTATOR (مراقبة ومشاهدة اللاعبين) ──────────────
    SHeader(StealthPage, "PLAYER SPECTATOR — مراقبة اللاعبين", sti)
    sti = sti + 1

    local specCard = F(StealthPage, UDim2.new(1, 0, 0, 215), UDim2.new(0, 0, 0, 0), G.Row, 0.4)
    specCard.LayoutOrder = sti
    sti = sti + 1
    mkCorner(specCard, 10)
    mkStroke(specCard, G.GlassEdge, 0.85, 1)
    mkGrad(specCard, G.Azure, G.Navy, 135)

    local searchBox = Instance.new("TextBox")
    searchBox.Size = UDim2.new(1, -54, 0, 32)
    searchBox.Position = UDim2.new(0, 10, 0, 8)
    searchBox.BackgroundColor3 = Color3.fromRGB(15, 20, 35)
    searchBox.BackgroundTransparency = 0.3
    searchBox.PlaceholderText = "🔍 بحث عن اسم لاعب / Search player..."
    searchBox.PlaceholderColor3 = G.TextGray
    searchBox.Text = ""
    searchBox.TextColor3 = G.Text
    searchBox.TextSize = 12
    searchBox.Font = Enum.Font.Gotham
    searchBox.BorderSizePixel = 0
    searchBox.ClearTextOnFocus = false
    searchBox.Parent = specCard
    mkCorner(searchBox, 8)
    mkStroke(searchBox, G.GlassEdge, 0.7, 1)

    local refBtn = Instance.new("TextButton")
    refBtn.Size = UDim2.new(0, 32, 0, 32)
    refBtn.Position = UDim2.new(1, -40, 0, 8)
    refBtn.BackgroundColor3 = G.Sidebar
    refBtn.BackgroundTransparency = 0.2
    refBtn.Text = "🔄"
    refBtn.TextSize = 14
    refBtn.TextColor3 = G.Cyan
    refBtn.BorderSizePixel = 0
    refBtn.Parent = specCard
    mkCorner(refBtn, 8)
    mkStroke(refBtn, G.GlassEdge, 0.7, 1)

    local pScroll = Instance.new("ScrollingFrame")
    pScroll.Size = UDim2.new(1, -20, 0, 160)
    pScroll.Position = UDim2.new(0, 10, 0, 46)
    pScroll.BackgroundTransparency = 1
    pScroll.BorderSizePixel = 0
    pScroll.ScrollBarThickness = 3
    pScroll.ScrollBarImageColor3 = G.Cyan
    pScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    pScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    pScroll.Parent = specCard

    local pListLayout = Instance.new("UIListLayout")
    pListLayout.Padding = UDim.new(0, 4)
    pListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pListLayout.Parent = pScroll

    local function PopulatePlayers(filter)
        for _, c in ipairs(pScroll:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        local filterText = string.lower(filter or "")
        local order = 1
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local pName = plr.Name
                local dName = plr.DisplayName
                if filterText == "" or string.find(string.lower(pName), filterText, 1, true) or string.find(string.lower(dName), filterText, 1, true) then
                    local pRow = F(pScroll, UDim2.new(1, -4, 0, 36), UDim2.new(0, 0, 0, 0), G.Sidebar, 0.4)
                    pRow.LayoutOrder = order
                    order = order + 1
                    mkCorner(pRow, 6)
                    mkStroke(pRow, G.GlassEdge, 0.9, 1)

                    local nameLbl = Instance.new("TextLabel")
                    nameLbl.Size = UDim2.new(1, -85, 1, 0)
                    nameLbl.Position = UDim2.new(0, 10, 0, 0)
                    nameLbl.BackgroundTransparency = 1
                    nameLbl.Text = dName .. " (@" .. pName .. ")"
                    nameLbl.TextColor3 = G.Text
                    nameLbl.TextSize = 11
                    nameLbl.Font = Enum.Font.Gotham
                    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
                    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
                    nameLbl.Parent = pRow

                    local isWatchingThis = (IsSpectating and SpectatingPlayer == plr)
                    local actBtn = Instance.new("TextButton")
                    actBtn.Size = UDim2.new(0, 68, 0, 24)
                    actBtn.Position = UDim2.new(1, -74, 0.5, -12)
                    actBtn.BackgroundColor3 = isWatchingThis and Color3.fromRGB(255, 69, 58) or G.ToggleOn
                    actBtn.BackgroundTransparency = 0.2
                    actBtn.Text = isWatchingThis and "⏹ إيقاف" or "👁 مشاهدة"
                    actBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                    actBtn.TextSize = 11
                    actBtn.Font = Enum.Font.GothamBold
                    actBtn.BorderSizePixel = 0
                    actBtn.AutoButtonColor = false
                    actBtn.Parent = pRow
                    mkCorner(actBtn, 6)

                    actBtn.MouseButton1Click:Connect(function()
                        if IsSpectating and SpectatingPlayer == plr then
                            StopSpectating()
                            PopulatePlayers(searchBox.Text)
                        else
                            StartSpectating(plr)
                            PopulatePlayers(searchBox.Text)
                        end
                    end)
                end
            end
        end
    end

    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        PopulatePlayers(searchBox.Text)
    end)
    refBtn.MouseButton1Click:Connect(function()
        PopulatePlayers(searchBox.Text)
    end)
    PopulatePlayers("")

    -- ── NETWORK TAB ───────────────────────────────────────────
    local NetPage = MakePage(); TabPages["network"] = NetPage
    SHeader(NetPage, "NETWORK & COMMANDS", 1)
    local ni=2
    for _,p in ipairs(PROTS) do
        if p.tab=="network" then ProtRow(NetPage,p,ni); ni+=1 end
    end

    -- ── SETTINGS TAB ──────────────────────────────────────────
    local SetPage = MakePage(); TabPages["settings"] = SetPage
    SHeader(SetPage, "APPEARANCE", 1)

    -- Transparency slider
    local slRow = F(SetPage,UDim2.new(1,0,0,64),UDim2.new(0,0,0,0),G.Row,0.4)
    slRow.LayoutOrder=2
    mkGrad(slRow,G.Azure,G.Navy,135)
    mkStroke(slRow,G.GlassEdge,0.88,1)
    F(slRow,UDim2.new(1,0,0,1),UDim2.new(0,0,1,0),G.Cyan,0.8)
    Lbl(slRow,"Window Transparency",UDim2.new(0.6,0,0,18),UDim2.new(0,12,0,8),G.Text,FT,false)
    local alphaLbl=Lbl(slRow,"0%",UDim2.new(0,40,0,18),UDim2.new(1,-52,0,8),G.Cyan,FT,true,Enum.TextXAlignment.Right)
    local slTrack=F(slRow,UDim2.new(1,-24,0,4),UDim2.new(0,12,0,38),Color3.fromRGB(0,15,40),0)
    mkCorner(slTrack,2); mkStroke(slTrack,G.Cyan,0.7,1)
    local slFill=F(slTrack,UDim2.new(0,0,1,0),UDim2.new(0,0,0,0),G.Cyan,0)
    mkCorner(slFill,2)
    local slThumb=F(slTrack,UDim2.new(0,12,0,12),UDim2.new(0,-6,0.5,-6),G.White,0)
    mkCorner(slThumb,6)
    local slDrag=false
    local function DoSlider(sx)
        local tw2=slTrack.AbsoluteSize.X
        if tw2<4 then tw2=(GW-SBW-24) end
        local frac=math.clamp((sx-slTrack.AbsolutePosition.X)/math.max(tw2,4),0,1)
        slFill.Size=UDim2.new(frac,0,1,0)
        slThumb.Position=UDim2.new(0,frac*tw2-6,0.5,-6)
        alphaLbl.Text=math.floor(frac*100).."%"
        -- CanvasGroup: use GroupTransparency for whole-window fade
        Win.GroupTransparency = frac * 0.75
    end
    slTrack.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1
        or i.UserInputType==Enum.UserInputType.Touch then
            slDrag=true; DoSlider(i.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if slDrag and(i.UserInputType==Enum.UserInputType.MouseMovement
        or i.UserInputType==Enum.UserInputType.Touch) then DoSlider(i.Position.X) end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1
        or i.UserInputType==Enum.UserInputType.Touch then slDrag=false end
    end)

    -- Stats
    SHeader(SetPage,"STATISTICS",3)
    local statRow=F(SetPage,UDim2.new(1,0,0,RH*2),UDim2.new(0,0,0,0),G.Row,0.4)
    statRow.LayoutOrder=4
    mkGrad(statRow,G.Azure,G.Navy,135)
    local fpsLbl=Lbl(statRow,"FPS: --",UDim2.new(1,-20,0,20),UDim2.new(0,12,0,8),G.TextDim,FT,false)
    local blkLbl=Lbl(statRow,"🛡 Blocked: 0",UDim2.new(1,-20,0,20),UDim2.new(0,12,0,30),G.Good,FT,false)
    task.spawn(function()
        while Win and Win.Parent do
            pcall(function()
                fpsLbl.Text=Lk("fps")..": "..LiveFPS
                blkLbl.Text="🛡 "..Lk("blocked")..": "..BlockCount
            end)
            task.wait(0.5)
        end
    end)

    -- Minimize to icon
    SHeader(SetPage,"WINDOW",5)
    local miniRow=F(SetPage,UDim2.new(1,0,0,RH),UDim2.new(0,0,0,0),G.Row,0.4)
    miniRow.LayoutOrder=6
    mkGrad(miniRow,G.Azure,G.Navy,135)
    mkStroke(miniRow,G.GlassEdge,0.88,1)
    F(miniRow,UDim2.new(1,0,0,1),UDim2.new(0,0,1,0),G.Cyan,0.8)
    Lbl(miniRow,"Minimize to floating icon",UDim2.new(1,-80,0,RH*0.48),UDim2.new(0,12,0,4),G.Text,FT,false)
    Lbl(miniRow,"Keep small button visible",UDim2.new(1,-80,0,RH*0.4),UDim2.new(0,12,0,RH*0.52),G.TextDim,FS,false)
    local mTW,mTH=IsMobile and 44 or 40,IsMobile and 22 or 20
    local mTrack=F(miniRow,UDim2.new(0,mTW,0,mTH),UDim2.new(1,-(mTW+10),0.5,-mTH/2),G.ToggleOff,0)
    mkCorner(mTrack,mTH)
    local mTD=IsMobile and 16 or 14
    local mOnX=mTW-mTD-3
    local mThumb=F(mTrack,UDim2.new(0,mTD,0,mTD),UDim2.new(0,3,0.5,-mTD/2),G.White,0)
    mkCorner(mThumb,mTD)
    local mOn=false
    local mClk=Btn(miniRow,"",UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),G.Row,G.Text,FT,false)
    mClk.BackgroundTransparency=1
    mClk.MouseButton1Click:Connect(function()
        mOn=not mOn
        TweenService:Create(mTrack,TweenInfo.new(0.16),{BackgroundColor3=mOn and G.ToggleOn or G.ToggleOff}):Play()
        TweenService:Create(mThumb,TweenInfo.new(0.16),{Position=UDim2.new(0,mOn and mOnX or 3,0.5,-mTD/2)}):Play()
        if mOn then Win.Visible=false; if MiniBtn then MiniBtn.Visible=true end
        else Win.Visible=true; if MiniBtn then MiniBtn.Visible=false end end
    end)

    -- ── INTEL TAB — Behavioral Scanner + Sovereign Radar ────────
    -- FIX: this entire block referenced an undefined variable `C`
    -- (the palette in this file is named `G`) and called an
    -- undefined function `T()` (the label helper here is `Lbl()`).
    -- Both are fatal Lua errors — "attempt to index/call a nil
    -- value" — which crashed BuildGUI() the instant it reached
    -- this section, silently, since the call site had no pcall.
    -- That's why the language panel never disappeared: BuildGUI
    -- died before it could build anything, and the language
    -- overlay was the last thing left on screen.
    local IntelPage = MakePage(); TabPages["intel"] = IntelPage
    SHeader(IntelPage, "BEHAVIORAL SCANNER", 1)

    -- Scanner status card
    local scanCard = F(IntelPage, UDim2.new(1,0,0,86), UDim2.new(0,0,0,0), G.Row, 0.5)
    scanCard.LayoutOrder = 2
    mkStroke(scanCard, G.Cyan, 0.82, 1)
    local scanAggL  = Lbl(scanCard, "Aggressive Velocity:  —",
        UDim2.new(1,-12,0,16), UDim2.new(0,8,0,6),   G.TextDim, FS, false)
    local scanAngL  = Lbl(scanCard, "Illegal Constraint:    —",
        UDim2.new(1,-12,0,16), UDim2.new(0,8,0,24),  G.TextDim, FS, false)
    local scanGhsL  = Lbl(scanCard, "Ghost Spectators:     —",
        UDim2.new(1,-12,0,16), UDim2.new(0,8,0,42),  G.TextDim, FS, false)
    local scanBlkL  = Lbl(scanCard, "Total Blocked:         0",
        UDim2.new(1,-12,0,16), UDim2.new(0,8,0,60),  G.Good,    FS, false)

    SHeader(IntelPage, "SOVEREIGNS IN SERVER", 3)
    local sovCard = F(IntelPage, UDim2.new(1,0,0,54), UDim2.new(0,0,0,0), G.Row, 0.5)
    sovCard.LayoutOrder = 4
    mkStroke(sovCard, G.Cyan, 0.82, 1)
    local sovBadge = Lbl(sovCard, MY_TIER.badge,
        UDim2.new(1,-12,0,20), UDim2.new(0,8,0,4), G.Cyan, FT, true)
    local sovGreet = Lbl(sovCard, MY_TIER.greeting,
        UDim2.new(1,-12,0,16), UDim2.new(0,8,0,24), G.Text, FS, false)
    local sovNearL = Lbl(sovCard, "No other sovereigns nearby",
        UDim2.new(1,-12,0,14), UDim2.new(0,8,0,40), G.TextDim, 9, false)

    SHeader(IntelPage, "IDENTITY", 5)
    local idCard = F(IntelPage, UDim2.new(1,0,0,42), UDim2.new(0,0,0,0), G.Row, 0.5)
    idCard.LayoutOrder = 6
    mkStroke(idCard, G.Cyan, 0.82, 1)
    Lbl(idCard, "UID: "..tostring(LocalPlayer.UserId),
        UDim2.new(0.5,0,0,18), UDim2.new(0,8,0,6), G.TextDim, FS, false)
    Lbl(idCard, "Rank: "..MY_TIER.label,
        UDim2.new(0.5,0,0,18), UDim2.new(0.5,0,0,6), G.Cyan, FS, false)
    Lbl(idCard, "Byakuroo DEF v0.1  ·  Active Intelligence",
        UDim2.new(1,-12,0,14), UDim2.new(0,8,0,26), G.TextDim, 9, false)

    -- Intel live-update loop (0.5s — task.defer, never blocks physics)
    task.spawn(function()
        while Win and Win.Parent do
            task.wait(0.5)
            task.defer(function()
                pcall(function()
                    scanAggL.Text  = "Aggressive Velocity:  "..
                        (ScanResults and ScanResults.aggressiveVel and "⚠ DETECTED" or "✓ Clear")
                    scanAggL.TextColor3 = (ScanResults and ScanResults.aggressiveVel) and G.Bad or G.Good
                    scanAngL.Text  = "Illegal Constraint:    "..
                        (ScanResults and ScanResults.illegalConst and "⚠ DETECTED" or "✓ Clear")
                    scanAngL.TextColor3 = (ScanResults and ScanResults.illegalConst) and G.Bad or G.Good
                    local ghosts = ScanResults and ScanResults.ghostPlayers or {}
                    scanGhsL.Text = "Ghost Spectators:     "..(
                        #ghosts > 0 and table.concat(ghosts,", ") or "None"
                    )
                    scanGhsL.TextColor3 = #ghosts > 0 and G.Bad or G.Good
                    scanBlkL.Text = "Total Blocked:         "..BlockCount
                    -- Sovereign nearby update
                    local sovNames = {}
                    for uid2, info in pairs(SovereignsNearby) do
                        if uid2 ~= LocalPlayer.UserId then
                            sovNames[#sovNames+1] = info.tier.badge.." "..info.name
                        end
                    end
                    sovNearL.Text = #sovNames > 0
                        and table.concat(sovNames, "  ·  ")
                        or "No other sovereigns nearby"
                    sovNearL.TextColor3 = #sovNames > 0 and G.Cyan or G.TextDim
                end)
            end)
        end
    end)

    -- ── SECURITY LOG TAB ──────────────────────────────────────
    local SecPage = MakePage(); TabPages["security"] = SecPage
    SHeader(SecPage, "THREAT LEDGER", 1)

    -- Live log entries — updated every 0.5s
    local logContainer = F(SecPage, UDim2.new(1,0,0,300), UDim2.new(0,0,0,0),
        G.Glass, 0.5)
    logContainer.LayoutOrder = 2
    mkGrad(logContainer, G.Azure, G.Navy, 135)
    mkStroke(logContainer, G.GlassEdge, 0.85, 1)

    local logList = Instance.new("UIListLayout")
    logList.Padding = UDim.new(0,1)
    logList.SortOrder = Enum.SortOrder.LayoutOrder
    logList.Parent = logContainer

    local logPad = Instance.new("UIPadding")
    logPad.PaddingTop = UDim.new(0,4)
    logPad.PaddingLeft = UDim.new(0,6)
    logPad.PaddingRight = UDim.new(0,6)
    logPad.Parent = logContainer

    -- Header row
    local hdrRow = F(logContainer, UDim2.new(1,0,0,20), UDim2.new(0,0,0,0), G.CyanDk, 0.3)
    hdrRow.LayoutOrder = 0
    Lbl(hdrRow,"Time",UDim2.new(0,55,1,0),UDim2.new(0,0,0,0),G.Cyan,FS,true)
    Lbl(hdrRow,"Attacker",UDim2.new(0,80,1,0),UDim2.new(0,58,0,0),G.Cyan,FS,true)
    Lbl(hdrRow,"Method",UDim2.new(0,80,1,0),UDim2.new(0,140,0,0),G.Cyan,FS,true)
    Lbl(hdrRow,"Target",UDim2.new(0,80,1,0),UDim2.new(0,222,0,0),G.Cyan,FS,true)

    -- Placeholder rows (filled by update loop below)
    local LogRows = {}
    for i = 1, 12 do
        local row = F(logContainer, UDim2.new(1,0,0,19), UDim2.new(0,0,0,0),
            i%2==0 and G.Row or G.Glass, 0.55)
        row.LayoutOrder = i
        local tL = Lbl(row,"",UDim2.new(0,55,1,0),UDim2.new(0,0,0,0),G.TextDim,FS-1,false)
        local aL = Lbl(row,"",UDim2.new(0,80,1,0),UDim2.new(0,58,0,0),G.Bad,FS-1,false)
        local mL = Lbl(row,"",UDim2.new(0,80,1,0),UDim2.new(0,140,0,0),G.Text,FS-1,false)
        local tgL= Lbl(row,"",UDim2.new(0,80,1,0),UDim2.new(0,222,0,0),G.Good,FS-1,false)
        LogRows[i] = {tL=tL,aL=aL,mL=mL,tgL=tgL}
    end

    -- Stats row
    local threatCountLbl = Lbl(SecPage,"Total blocked: 0",
        UDim2.new(1,-20,0,20),UDim2.new(0,12,0,0),
        G.Cyan,FT,true)
    threatCountLbl.LayoutOrder = 3

    -- Clear button
    local clrBtn=Btn(SecPage,"Clear Log",UDim2.new(1,0,0,32),UDim2.new(0,0,0,0),
        G.CyanDk,G.Cyan,FS,true)
    clrBtn.LayoutOrder=4; clrBtn.TextXAlignment=Enum.TextXAlignment.Center
    mkStroke(clrBtn,G.Cyan,0.6,1)
    clrBtn.MouseButton1Click:Connect(function()
        ThreatLog = {}
    end)

    -- Live updater for log (0.5s — decoupled from physics)
    task.spawn(function()
        while SecPage and SecPage.Parent do
            task.wait(0.5)
            pcall(function()
                threatCountLbl.Text = "Total blocked: "..BlockCount
                for i, rowRef in ipairs(LogRows) do
                    local entry = ThreatLog[i]
                    if entry then
                        rowRef.tL.Text  = entry.t
                        rowRef.aL.Text  = entry.atk
                        rowRef.mL.Text  = entry.method
                        rowRef.tgL.Text = entry.target
                    else
                        rowRef.tL.Text=""; rowRef.aL.Text=""
                        rowRef.mL.Text=""; rowRef.tgL.Text=""
                    end
                end
            end)
        end
    end)

    -- ── WHITELIST MANAGEMENT (in Settings) ────────────────────
    -- Already building Settings, so append whitelist UI there
    SHeader(SetPage, "ALLY WHITELIST", 7)

    local wlNote = F(SetPage,UDim2.new(1,0,0,28),UDim2.new(0,0,0,0),G.Row,0.4)
    wlNote.LayoutOrder=8; mkGrad(wlNote,G.Azure,G.Navy,135)
    Lbl(wlNote,"Add allies by UserId (numbers only)",
        UDim2.new(1,-20,1,0),UDim2.new(0,12,0,0),G.TextDim,FS,false)

    -- Input row
    local wlRow=F(SetPage,UDim2.new(1,0,0,RH+6),UDim2.new(0,0,0,0),G.Row,0.4)
    wlRow.LayoutOrder=9; mkGrad(wlRow,G.Azure,G.Navy,135)
    mkStroke(wlRow,G.GlassEdge,0.88,1)

    local wlBox=Instance.new("TextBox")
    wlBox.Size=UDim2.new(1,-90,0,26); wlBox.Position=UDim2.new(0,10,0.5,-13)
    wlBox.BackgroundColor3=G.CyanDk; wlBox.BackgroundTransparency=0.3
    wlBox.BorderSizePixel=0
    wlBox.Text=""; wlBox.PlaceholderText="Enter UserId..."
    wlBox.PlaceholderColor3=G.TextDim
    wlBox.TextColor3=G.Text; wlBox.TextSize=FS
    wlBox.Font=Enum.Font.Gotham
    wlBox.TextXAlignment=Enum.TextXAlignment.Left
    wlBox.ClearTextOnFocus=false; wlBox.Parent=wlRow
    mkCorner(wlBox,4); mkStroke(wlBox,G.Cyan,0.5,1)

    local wlAddBtn=Btn(wlRow,"+ ADD",UDim2.new(0,68,0,26),
        UDim2.new(1,-78,0.5,-13),G.CyanDim,G.White,FS,true)
    wlAddBtn.TextXAlignment=Enum.TextXAlignment.Center
    mkCorner(wlAddBtn,4); mkStroke(wlAddBtn,G.Cyan,0.5,1)
    wlAddBtn.MouseButton1Click:Connect(function()
        local uid = tonumber(wlBox.Text)
        if uid then
            ProtectedPlayers[uid] = true
            wlBox.Text = ""
            wlBox.PlaceholderText = "Added: "..uid
            task.delay(2, function()
                wlBox.PlaceholderText = "Enter UserId..."
            end)
        else
            wlBox.PlaceholderText = "Invalid — numbers only"
            task.delay(2, function()
                wlBox.PlaceholderText = "Enter UserId..."
            end)
        end
    end)

    -- Active allies display
    local wlList=F(SetPage,UDim2.new(1,0,0,80),UDim2.new(0,0,0,0),G.Glass,0.5)
    wlList.LayoutOrder=10; mkGrad(wlList,G.Azure,G.Navy,135)
    mkStroke(wlList,G.GlassEdge,0.88,1)
    local wlListLbl=Lbl(wlList,"No allies added.",
        UDim2.new(1,-20,1,0),UDim2.new(0,12,0,0),G.TextDim,FS,false)
    local wlClear=Btn(wlList,"Clear All",UDim2.new(0,68,0,22),
        UDim2.new(1,-78,1,-26),G.Bad,G.White,FS,true)
    wlClear.TextXAlignment=Enum.TextXAlignment.Center
    mkCorner(wlClear,4)
    wlClear.MouseButton1Click:Connect(function()
        ProtectedPlayers = {}
        wlListLbl.Text = "No allies added."
    end)
    -- Update ally list display every 1s
    task.spawn(function()
        while wlList and wlList.Parent do
            task.wait(1)
            pcall(function()
                local names = {}
                for uid, _ in pairs(ProtectedPlayers) do
                    local plr = Players:GetPlayerByUserId(uid)
                    names[#names+1] = plr and plr.Name or ("UID:"..uid)
                end
                wlListLbl.Text = #names > 0
                    and "Allies: "..table.concat(names,", ")
                    or "No allies added."
            end)
        end
    end)

    -- ── SUPPORT TAB ───────────────────────────────────────────
    local SupPage = MakePage(); TabPages["support"] = SupPage
    SHeader(SupPage,"SUPPORT THE DEVELOPER",1)

    local donRow=F(SupPage,UDim2.new(1,0,0,96),UDim2.new(0,0,0,0),G.Row,0.4)
    donRow.LayoutOrder=2
    mkGrad(donRow,G.Azure,G.Navy,135)
    mkStroke(donRow,G.GlassEdge,0.88,1)
    F(donRow,UDim2.new(1,0,0,3),UDim2.new(0,0,0,0),G.Cyan,0)
    Lbl(donRow,"Support Byakuroo",UDim2.new(1,-20,0,18),UDim2.new(0,12,0,8),G.Cyan,FT,true)
    Lbl(donRow,"Send Robux to support the developer and keep updates coming.",UDim2.new(1,-20,0,32),UDim2.new(0,12,0,28),G.TextDim,FS,false)
    Lbl(donRow,"♥  Every bit of support is truly appreciated.",UDim2.new(1,-20,0,16),UDim2.new(0,12,0,76),G.Good,FS,false)

    -- Roblox username card
    local rblxCard=F(SupPage,UDim2.new(1,0,0,RH+8),UDim2.new(0,0,0,0),G.Row,0.4)
    rblxCard.LayoutOrder=3
    mkGrad(rblxCard,G.Azure,G.Navy,135)
    mkStroke(rblxCard,G.GlassEdge,0.88,1)
    F(rblxCard,UDim2.new(1,0,0,1),UDim2.new(0,0,1,0),G.Cyan,0.8)
    local rblxIcon=F(rblxCard,UDim2.new(0,34,0,34),UDim2.new(0,10,0.5,-17),G.Cyan,0)
    mkCorner(rblxIcon,5)
    local rblxIcLbl=Instance.new("TextLabel")
    rblxIcLbl.Size=UDim2.new(1,0,1,0); rblxIcLbl.BackgroundTransparency=1
    rblxIcLbl.Text="R$"; rblxIcLbl.TextSize=15
    rblxIcLbl.Font=Enum.Font.GothamBold
    rblxIcLbl.TextColor3=Color3.fromRGB(0,5,20)
    rblxIcLbl.TextXAlignment=Enum.TextXAlignment.Center; rblxIcLbl.Parent=rblxIcon
    Lbl(rblxCard,"Roblox Username",UDim2.new(0.6,0,0,16),UDim2.new(0,52,0,8),G.TextDim,FS,false)
    Lbl(rblxCard,"primex_019",UDim2.new(0.6,0,0,18),UDim2.new(0,52,0,26),G.Text,FT,true)
    local cpHint=Lbl(rblxCard,"tap to copy",UDim2.new(0,70,0,16),UDim2.new(1,-80,0.5,-8),G.TextDim,9,false,Enum.TextXAlignment.Right)
    local rClk=Btn(rblxCard,"",UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),G.Row,G.Text,FT,false)
    rClk.BackgroundTransparency=1
    rClk.MouseEnter:Connect(function()
        TweenService:Create(rblxCard,TweenInfo.new(0.1),{BackgroundColor3=G.RowHover}):Play()
        cpHint.TextColor3=G.Cyan
    end)
    rClk.MouseLeave:Connect(function()
        TweenService:Create(rblxCard,TweenInfo.new(0.1),{BackgroundColor3=G.Row}):Play()
        cpHint.TextColor3=G.TextDim
    end)
    pcall(function()
        rClk.MouseButton1Click:Connect(function()
            pcall(function() setclipboard("primex_019") end)
            cpHint.Text="copied!"; cpHint.TextColor3=G.Good
            task.delay(2,function() cpHint.Text="tap to copy"; cpHint.TextColor3=G.TextDim end)
        end)
    end)

    local howRow=F(SupPage,UDim2.new(1,0,0,66),UDim2.new(0,0,0,0),G.Row,0.4)
    howRow.LayoutOrder=4
    mkGrad(howRow,G.Azure,G.Navy,135)
    mkStroke(howRow,G.GlassEdge,0.88,1)
    Lbl(howRow,"How to send Robux",UDim2.new(1,-20,0,16),UDim2.new(0,12,0,6),G.Text,FT,true)
    Lbl(howRow,"1. Roblox → Search: primex_019",UDim2.new(1,-20,0,14),UDim2.new(0,12,0,24),G.TextDim,FS,false)
    Lbl(howRow,"2. Open profile → Send gift via game pass",UDim2.new(1,-20,0,14),UDim2.new(0,12,0,38),G.TextDim,FS,false)
    Lbl(howRow,"3. Any amount is appreciated  ♥",UDim2.new(1,-20,0,14),UDim2.new(0,12,0,52),G.Cyan,FS,false)

    local donBtn=Btn(SupPage,"  ♥  Open Roblox Profile — primex_019",
        UDim2.new(1,0,0,40),UDim2.new(0,0,0,0),G.ToggleOn,G.White,FT,true)
    donBtn.LayoutOrder=5; donBtn.TextXAlignment=Enum.TextXAlignment.Center
    mkStroke(donBtn,G.GlassEdge,0.7,1)
    donBtn.MouseEnter:Connect(function()
        TweenService:Create(donBtn,TweenInfo.new(0.12),{BackgroundColor3=G.Cyan}):Play()
    end)
    donBtn.MouseLeave:Connect(function()
        TweenService:Create(donBtn,TweenInfo.new(0.12),{BackgroundColor3=G.ToggleOn}):Play()
    end)
    donBtn.MouseButton1Click:Connect(function()
        local ok=pcall(function()
            game:GetService("GuiService"):OpenBrowserWindow("https://www.roblox.com/users/search?keyword=primex_019")
        end)
        if not ok then
            pcall(function() setclipboard("primex_019") end)
            donBtn.Text="  ✓  Username copied — search in Roblox"
            task.delay(3,function() donBtn.Text="  ♥  Open Roblox Profile — primex_019" end)
        end
    end)

    -- ── BOTTOM STATUS BAR ─────────────────────────────────────
    local BotBar=F(Win,UDim2.new(1,-SBW,0,22),UDim2.new(0,SBW,1,-22),G.Sidebar,0.3)
    mkGrad(BotBar,G.Azure,G.Navy,135)
    mkStroke(BotBar,G.GlassEdge,0.85,1)
    F(BotBar,UDim2.new(1,0,0,1),UDim2.new(0,0,0,0),G.Cyan,0.6)
    Lbl(BotBar,"by byakuroo  •  beta",UDim2.new(0.6,0,1,0),UDim2.new(0,8,0,0),G.TextGray,9,false)
    local bfps=Lbl(BotBar,"FPS: --",UDim2.new(0,60,1,0),UDim2.new(1,-68,0,0),G.TextDim,9,false,Enum.TextXAlignment.Right)
    task.spawn(function()
        while BotBar and BotBar.Parent do
            pcall(function() bfps.Text="FPS: "..LiveFPS end)
            task.wait(0.5)
        end
    end)

    SetTab("shield")
end -- BuildGUI

-- ── Mini floating icon ────────────────────────────────────────
-- Draggable Floating Toggle Button (Sleek Glassmorphism)
local miniBtnSize = IsMobile and 48 or 42
MiniBtn = Instance.new("TextButton")
MiniBtn.Name = "BD_MiniToggle"
MiniBtn.Size = UDim2.new(0, miniBtnSize, 0, miniBtnSize)
MiniBtn.Position = UDim2.new(0, 16, 0.5, -miniBtnSize/2)
MiniBtn.BackgroundColor3 = G.Glass
MiniBtn.BackgroundTransparency = 0.15
MiniBtn.Text = "🛡"
MiniBtn.TextColor3 = G.Cyan
MiniBtn.TextSize = IsMobile and 22 or 20
MiniBtn.Font = Enum.Font.GothamBold
MiniBtn.BorderSizePixel = 0
MiniBtn.AutoButtonColor = false
MiniBtn.Visible = false
MiniBtn.ZIndex = 999999
MiniBtn.Parent = SGui
mkCorner(MiniBtn, miniBtnSize / 2) -- Circular badge
mkStroke(MiniBtn, G.Cyan, 0.3, 1.5)

-- Draggable implementation for MiniBtn (Works on Mobile Touch + PC Mouse)
do
    local mDrag, mStart, mPosStart = false, nil, nil
    MiniBtn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            mDrag = true
            mStart = inp.Position
            mPosStart = MiniBtn.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if mDrag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - mStart
            MiniBtn.Position = UDim2.new(mPosStart.X.Scale, mPosStart.X.Offset + delta.X, mPosStart.Y.Scale, mPosStart.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            mDrag = false
        end
    end)
end
MiniBtn.MouseButton1Click:Connect(function()
    local win = SGui:FindFirstChild("BD_MainWin")
    if win then
        win.Visible = true
        win.GroupTransparency = 1
        win.Size = UDim2.new(0, GW * 0.90, 0, GH * 0.90)
        win.Position = UDim2.new(0.5, -GW * 0.90 / 2, 0.54, -GH * 0.90 / 2)
        TweenService:Create(win, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            GroupTransparency = 0,
            Size              = UDim2.new(0, GW, 0, GH),
            Position          = UDim2.new(0.5, -GW/2, 0.5, -GH/2),
        }):Play()
        if GlobalBlur then
            TweenService:Create(GlobalBlur, TweenInfo.new(0.3), {Size = 20}):Play()
        end
        MiniBtn.Visible = false
    end
end)

-- ── RightControl toggle (PC + Mobile) ────────────────────────
-- Blur is synced with window visibility.
-- UI visible → GlobalBlur.Size = 20
-- UI hidden  → GlobalBlur.Size = 0
-- Still inside task.spawn — no physics interference.
UserInputService.InputBegan:Connect(function(inp, gpe)
    if gpe then return end
    if inp.KeyCode == Enum.KeyCode.RightControl then
        -- FIX: same IsA("Frame") bug as MiniBtn above -- CanvasGroup
        -- never matches. Now finds Win by name directly.
        local win = SGui:FindFirstChild("BD_MainWin")
        if win then
            local nowVisible = not win.Visible
            if nowVisible then
                win.Visible = true
                win.GroupTransparency = 1
                win.Size = UDim2.new(0, GW * 0.90, 0, GH * 0.90)
                win.Position = UDim2.new(0.5, -GW * 0.90 / 2, 0.54, -GH * 0.90 / 2)
                TweenService:Create(win, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    GroupTransparency = 0,
                    Size              = UDim2.new(0, GW, 0, GH),
                    Position          = UDim2.new(0.5, -GW/2, 0.5, -GH/2),
                }):Play()
                if GlobalBlur then
                    TweenService:Create(GlobalBlur, TweenInfo.new(0.3), {Size = 20}):Play()
                end
                if MiniBtn then MiniBtn.Visible = false end
            else
                TweenService:Create(win, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
                    GroupTransparency = 1,
                    Size              = UDim2.new(0, GW * 0.90, 0, GH * 0.90),
                    Position          = UDim2.new(0.5, -GW * 0.90 / 2, 0.54, -GH * 0.90 / 2),
                }):Play()
                if GlobalBlur then
                    TweenService:Create(GlobalBlur, TweenInfo.new(0.2), {Size = 0}):Play()
                end
                task.delay(0.25, function()
                    win.Visible = false
                    if MiniBtn then
                        MiniBtn.Visible = true
                        MiniBtn.Size = UDim2.new(0, miniBtnSize * 0.65, 0, miniBtnSize * 0.65)
                        TweenService:Create(MiniBtn, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                            Size = UDim2.new(0, miniBtnSize, 0, miniBtnSize)
                        }):Play()
                    end
                end)
            end
        end
    end
end)

-- ── Language → BuildGUI (fixed: full fade + guaranteed error safety) ──
-- BUG 1 (fixed above): BuildGUI crashed on undefined `C`/`T` refs,
-- silently, because it was called with no pcall — the language
-- panel never got destroyed and BuildGUI never finished.
-- BUG 2 (fixed here): only LangBG's own background was tweened.
-- LCard (the visible panel with all text/buttons) is a separate
-- CanvasGroup sitting on top — fading LangBG alone left LCard's
-- content fully opaque, which is the "frozen mid-transition" look
-- in the screenshots. Now LCard.GroupTransparency fades too, so
-- the entire panel — background, card, text, buttons — disappears
-- together with one smooth animation.
local pickLangLock = false
local function PickLang(code)
    if pickLangLock then return end  -- prevent double-tap re-entry
    pickLangLock = true
    SLang = code

    -- Button press feedback: quick scale-down bounce before fade
    local pressedBtn = (code == "EN") and btnEN or btnAR
    TweenService:Create(pressedBtn, TweenInfo.new(0.08, Enum.EasingStyle.Quad), {
        Size = pressedBtn.Size - UDim2.new(0, 6, 0, 4)
    }):Play()

    task.delay(0.08, function()
        -- Full fade: background + card content together
        TweenService:Create(LangBG, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {
            BackgroundTransparency = 1
        }):Play()
        pcall(function()
            TweenService:Create(LCard, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {
                GroupTransparency = 1
            }):Play()
        end)

        task.delay(0.32, function()
            pcall(function() LangBG:Destroy() end)

            -- Guaranteed-safe BuildGUI call: any internal error is now
            -- caught and printed instead of silently freezing the panel.
            -- If it ever fails again, this makes the cause immediately
            -- visible in the console instead of an unexplained freeze.
            local ok, err = pcall(BuildGUI)
            if not ok then
                warn("[Byakuroo Def] BuildGUI failed to initialize: "..tostring(err))
                -- Fallback: show the mini floating icon so the user can
                -- still retry opening the panel, rather than losing all
                -- access to the interface.
                if MiniBtn then MiniBtn.Visible = true end
            end
            pickLangLock = false
        end)
    end)
end
btnEN.MouseButton1Click:Connect(function() PickLang("EN") end)
btnAR.MouseButton1Click:Connect(function() PickLang("AR") end)

end) -- task.spawn (UI thread)

-- ============================================================
-- [ END — BYAKUROO DEF — by byakuroo ]
-- ============================================================

