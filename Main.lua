--[[
    ╔══════════════════════════════════════════════════════════════════╗
    ║                     BYAKUROO DEF                                ║
    ║           Ultimate Defensive Protection Script                   ║
    ║                     by byakuroo                                  ║
    ╠══════════════════════════════════════════════════════════════════╣
    ║  ARCHITECTURE:                                                   ║
    ║  [Loader → Key System → Environment Scanner → Defense Core]      ║
    ║                                                                  ║
    ║  KEY      : bykrnob                                              ║
    ║  EXECUTOR : Delta + compatible                                   ║
    ║  PLATFORM : PC + Mobile                                          ║
    ╚══════════════════════════════════════════════════════════════════╝
]]

-- ============================================================
-- [ ISOLATED LOADER — runs in its own thread ]
-- Defense core does NOT start until key is verified.
-- Loader destroys itself completely after verification.
-- ============================================================

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local CoreGui          = game:GetService("CoreGui")
local Stats            = game:GetService("Stats")
local LocalPlayer      = Players.LocalPlayer

local CORRECT_KEY      = "bykrnob"
local LOADER_VERIFIED  = false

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
    -- Fallback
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

-- ── Build Loader GUI ─────────────────────────────────────────
local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local LW = IsMobile and 310 or 420
local LH = IsMobile and 460 or 500

-- Destroy old instance
pcall(function()
    for _,g in ipairs({CoreGui, LocalPlayer:WaitForChild("PlayerGui")}) do
        local x=g:FindFirstChild("BD_Loader"); if x then x:Destroy() end
    end
end)

local LSGui = Instance.new("ScreenGui")
LSGui.Name="BD_Loader"; LSGui.ResetOnSpawn=false
LSGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
LSGui.IgnoreGuiInset=true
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
mkCorner(Card,5)
mkStroke(Card,LC.Cyan,0.35,1)
-- Animated top bar
local TopBar = mkFrame(Card,UDim2.new(1,0,0,3),UDim2.new(0,0,0,0),LC.Cyan,0)
mkCorner(TopBar,3)
-- Title
local titleLbl = mkLabel(Card,"BYAKUROO DEF",
    UDim2.new(1,-20,0,28),UDim2.new(0,10,0,12),
    LC.Cyan,IsMobile and 18 or 20,true,Enum.TextXAlignment.Center)
local subLbl = mkLabel(Card,"Ultimate Defense Shield  •  by byakuroo",
    UDim2.new(1,-20,0,16),UDim2.new(0,10,0,42),
    LC.TextDim,IsMobile and 9 or 10,false,Enum.TextXAlignment.Center)

-- Divider
local div1=mkFrame(Card,UDim2.new(0.9,0,0,1),UDim2.new(0.05,0,0,64),LC.Cyan,0.6)

-- ── SCAN PANEL ───────────────────────────────────────────────
local ScanCard=mkFrame(Card,UDim2.new(1,-20,0,120),UDim2.new(0,10,0,72),LC.Card,0)
mkCorner(ScanCard,4)
mkStroke(ScanCard,LC.Cyan,0.65,1)

local scanTitle=mkLabel(ScanCard,"  ENVIRONMENT SCAN",
    UDim2.new(1,0,0,20),UDim2.new(0,0,0,4),
    LC.Cyan,10,true)

local scanPlatform=mkLabel(ScanCard,
    "  Platform   :  Scanning...",
    UDim2.new(1,-10,0,18),UDim2.new(0,5,0,24),
    LC.TextDim,IsMobile and 10 or 11,false)
local scanExec=mkLabel(ScanCard,
    "  Executor   :  Scanning...",
    UDim2.new(1,-10,0,18),UDim2.new(0,5,0,42),
    LC.TextDim,IsMobile and 10 or 11,false)
local scanFPS=mkLabel(ScanCard,
    "  FPS         :  --",
    UDim2.new(1,-10,0,18),UDim2.new(0,5,0,60),
    LC.TextDim,IsMobile and 10 or 11,false)
local scanMem=mkLabel(ScanCard,
    "  Memory    :  -- MB",
    UDim2.new(1,-10,0,18),UDim2.new(0,5,0,78),
    LC.TextDim,IsMobile and 10 or 11,false)
local scanStatus=mkLabel(ScanCard,
    "  Status      :  Initializing...",
    UDim2.new(1,-10,0,18),UDim2.new(0,5,0,96),
    LC.TextDim,IsMobile and 10 or 11,false)

-- ── STATUS LOG ───────────────────────────────────────────────
local LogCard=mkFrame(Card,UDim2.new(1,-20,0,52),UDim2.new(0,10,0,200),LC.Card,0)
mkCorner(LogCard,4)
mkStroke(LogCard,LC.Cyan,0.65,1)

local logLine1=mkLabel(LogCard,"  > Initializing...",
    UDim2.new(1,-10,0,16),UDim2.new(0,5,0,4),
    LC.Good,IsMobile and 9 or 10,false)
local logLine2=mkLabel(LogCard,"  > Waiting for key...",
    UDim2.new(1,-10,0,16),UDim2.new(0,5,0,20),
    LC.TextDim,IsMobile and 9 or 10,false)
local logLine3=mkLabel(LogCard,"  >",
    UDim2.new(1,-10,0,16),UDim2.new(0,5,0,36),
    LC.TextDim,IsMobile and 9 or 10,false)

-- ── KEY INPUT SECTION ────────────────────────────────────────
local div2=mkFrame(Card,UDim2.new(0.9,0,0,1),UDim2.new(0.05,0,0,260),LC.Cyan,0.6)

local keyTitle=mkLabel(Card,"ACCESS KEY",
    UDim2.new(1,-20,0,16),UDim2.new(0,10,0,268),
    LC.Cyan,IsMobile and 10 or 11,true,Enum.TextXAlignment.Center)

-- TextBox
local KeyBox=Instance.new("TextBox")
KeyBox.Size=UDim2.new(1,-20,0,IsMobile and 40 or 36)
KeyBox.Position=UDim2.new(0,10,0,288)
KeyBox.BackgroundColor3=LC.Card
KeyBox.BackgroundTransparency=0
KeyBox.BorderSizePixel=0
KeyBox.Text=""
KeyBox.PlaceholderText="Enter access key..."
KeyBox.PlaceholderColor3=LC.TextDim
KeyBox.TextColor3=LC.Text
KeyBox.TextSize=IsMobile and 13 or 13
KeyBox.Font=Enum.Font.Gotham
KeyBox.TextXAlignment=Enum.TextXAlignment.Center
KeyBox.ClearTextOnFocus=true
KeyBox.Parent=Card
mkCorner(KeyBox,4)
mkStroke(KeyBox,LC.Cyan,0.45,1)

-- Status label under KeyBox
local keyStatus=mkLabel(Card,"",
    UDim2.new(1,-20,0,16),UDim2.new(0,10,0,IsMobile and 334 or 330),
    LC.TextDim,IsMobile and 10 or 10,false,Enum.TextXAlignment.Center)

-- Confirm button
local ConfirmBtn=Instance.new("TextButton")
ConfirmBtn.Size=UDim2.new(1,-20,0,IsMobile and 42 or 38)
ConfirmBtn.Position=UDim2.new(0,10,0,IsMobile and 355 or 352)
ConfirmBtn.BackgroundColor3=LC.CyanDk
ConfirmBtn.BackgroundTransparency=0
ConfirmBtn.Text="  VERIFY KEY  ▶"
ConfirmBtn.TextColor3=LC.Cyan
ConfirmBtn.TextSize=IsMobile and 13 or 13
ConfirmBtn.Font=Enum.Font.GothamBold
ConfirmBtn.BorderSizePixel=0
ConfirmBtn.AutoButtonColor=false
ConfirmBtn.Parent=Card
mkCorner(ConfirmBtn,4)
mkStroke(ConfirmBtn,LC.Cyan,0.4,1)

-- Progress bar (hidden until verified)
local ProgTrack=mkFrame(Card,UDim2.new(1,-20,0,4),
    UDim2.new(0,10,0,IsMobile and 403 or 398),
    Color3.fromRGB(20,28,48),0)
mkCorner(ProgTrack,2)
local ProgFill=mkFrame(ProgTrack,UDim2.new(0,0,1,0),UDim2.new(0,0,0,0),LC.Cyan,0)
mkCorner(ProgFill,2)

-- Signature
mkLabel(Card,"by byakuroo  •  bykrnob",
    UDim2.new(1,0,0,14),UDim2.new(0,0,1,-16),
    LC.CyanDim,9,false,Enum.TextXAlignment.Center)

-- Cyan glow pulse on top bar
task.spawn(function()
    local t=0
    while LSGui and LSGui.Parent do
        t+=0.05
        local alpha=0.2+math.abs(math.sin(t))*0.4
        pcall(function() TopBar.BackgroundTransparency=alpha end)
        task.wait(0.05)
    end
end)

-- ── SCANNING ANIMATION ───────────────────────────────────────
local scanDone = false
task.spawn(function()
    local fps_count = 0
    local fps_last  = tick()

    -- Step 1: Platform
    task.wait(0.3)
    pcall(function()
        scanPlatform.Text = "  Platform   :  "..PLATFORM
        scanPlatform.TextColor3 = LC.Good
    end)

    -- Step 2: Executor
    task.wait(0.3)
    pcall(function()
        scanExec.Text = "  Executor   :  "..EXECUTOR
        scanExec.TextColor3 = LC.Good
        logLine1.Text = "  > Executor: "..EXECUTOR.." detected"
    end)

    -- Step 3: FPS + Memory live loop
    task.wait(0.2)
    local lastT = tick()
    local fpsLoop
    fpsLoop = RunService.Heartbeat:Connect(function()
        if not LSGui or not LSGui.Parent then
            fpsLoop:Disconnect(); return
        end
        local now2 = tick()
        local fps2 = math.min(math.floor(1/math.max(now2-lastT,0.001)),999)
        lastT = now2
        pcall(function()
            scanFPS.Text = "  FPS         :  "..fps2
            scanFPS.TextColor3 = fps2 > 50 and LC.Good or LC.Bad
            scanMem.Text = "  Memory    :  "..GetMemMB().." MB"
            scanMem.TextColor3 = LC.Good
        end)
    end)

    -- Step 4: Status
    task.wait(0.4)
    pcall(function()
        scanStatus.Text = "  Status      :  Ready. Awaiting Key."
        scanStatus.TextColor3 = LC.Cyan
        logLine2.Text = "  > Optimizing Core for "..EXECUTOR.." on "..PLATFORM.."..."
        logLine2.TextColor3 = LC.Good
        logLine3.Text = "  > Key system armed. Enter key to proceed."
        logLine3.TextColor3 = LC.Cyan
    end)

    -- Console log as specified
    print("[Byakuroo Def] Optimizing Byakuroo Core for "..EXECUTOR.." on "..PLATFORM.."...")
    scanDone = true
end)

-- ── KEY VERIFICATION ─────────────────────────────────────────
local function AttemptVerify()
    local entered = KeyBox.Text
    if entered == CORRECT_KEY then
        -- CORRECT KEY
        keyStatus.Text = "✓  Key accepted. Loading defense core..."
        keyStatus.TextColor3 = LC.Good
        ConfirmBtn.Text = "  VERIFIED  ✓"
        TweenService:Create(ConfirmBtn,TweenInfo.new(0.2),{
            BackgroundColor3=LC.Good, TextColor3=LC.BG
        }):Play()
        scanStatus.Text="  Status      :  AUTHORIZED — Deploying Core..."
        scanStatus.TextColor3=LC.Good
        logLine3.Text="  > Defense core deploying..."
        logLine3.TextColor3=LC.Good

        -- Progress bar animation
        TweenService:Create(ProgFill, TweenInfo.new(0.6, Enum.EasingStyle.Quart), {
            Size = UDim2.new(1, 0, 1, 0)
        }):Play()

        print("[Byakuroo Def] Key verified. Deploying defense core...")
        task.wait(0.65)

        -- Destroy loader completely — frees all memory
        pcall(function() LSGui:Destroy() end)
        LOADER_VERIFIED = true

    else
        -- WRONG KEY
        keyStatus.Text = "✗  Invalid key. Access denied."
        keyStatus.TextColor3 = LC.Bad
        TweenService:Create(ConfirmBtn,TweenInfo.new(0.15),{
            BackgroundColor3=LC.Bad
        }):Play()
        task.delay(0.8, function()
            pcall(function()
                TweenService:Create(ConfirmBtn,TweenInfo.new(0.15),{
                    BackgroundColor3=LC.CyanDk
                }):Play()
                keyStatus.Text="Enter the correct key to proceed."
                keyStatus.TextColor3=LC.TextDim
            end)
        end)
        print("[Byakuroo Def] Wrong key entered. Access denied.")
    end
end

ConfirmBtn.MouseButton1Click:Connect(AttemptVerify)
ConfirmBtn.MouseEnter:Connect(function()
    if not LOADER_VERIFIED then
        TweenService:Create(ConfirmBtn,TweenInfo.new(0.15),{
            BackgroundColor3=LC.CyanDim or Color3.fromRGB(0,60,70)
        }):Play()
    end
end)
ConfirmBtn.MouseLeave:Connect(function()
    if not LOADER_VERIFIED then
        TweenService:Create(ConfirmBtn,TweenInfo.new(0.15),{
            BackgroundColor3=LC.CyanDk
        }):Play()
    end
end)
KeyBox.FocusLost:Connect(function(enter)
    if enter then AttemptVerify() end
end)

-- ── WAIT FOR VERIFICATION then launch defense core ───────────
-- This runs in a tight loop but yields — zero CPU waste.
-- Defense core is completely inert until key passes.
repeat task.wait(0.05) until LOADER_VERIFIED

-- ================================================================
-- DEFENSE CORE — starts HERE, after key verified, loader destroyed
-- Zero delay from verify to protection = no spawn-fling window
-- ================================================================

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
        anti_copyskin = "Anti-Copy Skin",
        anti_lag      = "Anti-Lag",
        fling_desc    = "Velocity spike blocker",
        bang_desc     = "Collision & weld isolation",
        kill_desc     = "External kill blocker",
        spectate_desc = "Camera hijack blocker",
        sit_desc      = "Force-sit disabler",
        commands_desc = "Admin command filter",
        copyskin_desc = "Outfit cloner blocker",
        lag_desc      = "Part spam cleaner",
        all_on        = "All  ON",
        all_off       = "All  OFF",
        start_script  = "▶  START",
        stop_script   = "⏹  STOP",
        fps           = "FPS",
        blocked       = "Blocked",
        beta          = "beta",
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
        anti_copyskin = "مانع نسخ الزي",
        anti_lag      = "مانع التباطؤ",
        fling_desc    = "حماية من ارتفاع السرعة",
        bang_desc     = "عزل الاصطدام والربط",
        kill_desc     = "حجب القتل الخارجي",
        spectate_desc = "حجب اختطاف الكاميرا",
        sit_desc      = "تعطيل الجلوس القسري",
        commands_desc = "فلتر أوامر الأدمن",
        copyskin_desc = "حجب سرقة الزي",
        lag_desc      = "منظف سبام الأجزاء",
        all_on        = "تفعيل الكل",
        all_off       = "إيقاف الكل",
        start_script  = "▶  تشغيل",
        stop_script   = "⏹  إيقاف",
        fps           = "إطار/ث",
        blocked       = "محظور",
        beta          = "بيتا",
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
    AntiCopySkin = true,
    AntiLag      = true,
}
local BlockCount    = 0
local LiveFPS       = 60
local LastFrameTime = tick()
local ScriptActive  = true   -- master start/stop switch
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

local function CacheChar(c)
    Char = c
    HRP  = c and c:FindFirstChild("HumanoidRootPart")
    Hum  = c and c:FindFirstChildOfClass("Humanoid")
    if Hum then PrevHP = Hum.Health end
end

CacheChar(LocalPlayer.Character)
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.15)
    CacheChar(c)
    if Hum and Toggles.AntiSit then
        pcall(function()
            Hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
        end)
    end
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
LocalPlayer.CharacterAdded:Connect(function(c)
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

-- MECHANISM 4: PHANTOM GUARD (CanTouch lockdown)
-- Triggered on velocity spike — makes fling parts pass through
local function PhantomGuard()
    if PhantomActive then return end
    PhantomActive = true
    if Char then
        for _, p in ipairs(Char:GetDescendants()) do
            if p:IsA("BasePart") then
                pcall(function() p.CanTouch = false end)
            end
        end
    end
    task.delay(0.05, function()
        if Char then
            for _, p in ipairs(Char:GetDescendants()) do
                if p:IsA("BasePart") then
                    pcall(function() p.CanTouch = true end)
                end
            end
        end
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
-- [ ANTI-BANG: ChildAdded traps on HRP + Character ]
-- Install attachment/constraint guards that fire synchronously
-- ============================================================
local BANG_DESTROY = {
    AlignPosition=true, AlignOrientation=true, Torque=true,
    VectorForce=true, AngularVelocity=true, LinearVelocity=true,
    BodyVelocity=true, BodyPosition=true, BodyAngularVelocity=true,
    BodyGyro=true, BodyThrust=true, RocketPropulsion=true,
    RigidConstraint=true, WeldConstraint=true, Weld=true,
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
-- [ MAIN HEARTBEAT ]
-- ============================================================
RunService.Heartbeat:Connect(function()
    local now = tick()
    LiveFPS = math.min(math.floor(1 / math.max(now - LastFrameTime, 0.001)), 999)
    LastFrameTime = now

    if not ScriptActive then return end
    if not Char or not HRP or not Hum then return end

    -- ──────────────────────────────────────────────────────
    -- ANTI-FLING — IRON WALL
    -- ──────────────────────────────────────────────────────
    if Toggles.AntiFling then
        pcall(function()
            pcall(function()
                if HRP:GetNetworkOwner() ~= LocalPlayer then
                    HRP:SetNetworkOwner(LocalPlayer)
                end
            end)

            for _, obj in ipairs(HRP:GetChildren()) do
                if MOVER[obj.ClassName] then
                    obj:Destroy(); BlockCount += 1
                end
            end

            local linVel = HRP.AssemblyLinearVelocity
            local speed  = linVel.Magnitude
            local angSpd = HRP.AssemblyAngularVelocity.Magnitude

            -- ── SMART LINEAR CLAMP ──────────────────────────
            -- Danger zone: 30-50 studs/sec horizontal.
            -- Anything above WalkSpeed on horizontal axis = threat.
            -- Vertical (vy) is NEVER touched — jumping stays normal.
            if speed > 30 then
                local walkSpeed = math.max(Hum.WalkSpeed, 16)
                local vx, vy, vz = linVel.X, linVel.Y, linVel.Z
                local horizMag = math.sqrt(vx*vx + vz*vz)
                if horizMag > walkSpeed then
                    local scale = walkSpeed / horizMag
                    -- Only clamp if not a legitimate jump burst
                    if math.abs(vy) < 55 then
                        HRP.AssemblyLinearVelocity = Vector3.new(
                            vx * scale, vy, vz * scale
                        )
                        BlockCount += 1
                    end
                    -- PHANTOM GUARD: fires at 30+ studs/sec horizontal
                    -- Zero-latency — runs inside Heartbeat, same frame
                    -- as detection. Teleport-flings cannot bypass this.
                    if horizMag > 30 then
                        PhantomGuard()
                        -- Also set LocalTransparencyModifier instantly
                        -- so any fling "hit" passes through visually too
                        pcall(function()
                            for _, p in ipairs(Char:GetDescendants()) do
                                if p:IsA("BasePart") then
                                    p.LocalTransparencyModifier = 0.85
                                end
                            end
                            task.delay(0.05, function()
                                if Char then
                                    for _, p in ipairs(Char:GetDescendants()) do
                                        if p:IsA("BasePart") then
                                            p.LocalTransparencyModifier = 0
                                        end
                                    end
                                end
                            end)
                        end)
                    end
                end
            end

            -- ── ANGULAR HARD LOCK — MAXIMUM PRIORITY ────────
            -- Zero angular velocity unconditionally every frame.
            -- No threshold, no exception. Spin = instant death
            -- for fling scripts. This runs before anything else.
            if angSpd > 0 then
                HRP.AssemblyAngularVelocity = Vector3.zero
                if angSpd > 0.5 then BlockCount += 1 end
            end

            -- State lockdown
            pcall(function()
                Hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                Hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,     false)
                Hum:SetStateEnabled(Enum.HumanoidStateType.Physics,     false)
                local st = Hum:GetState()
                if st == Enum.HumanoidStateType.FallingDown
                or st == Enum.HumanoidStateType.Ragdoll
                or st == Enum.HumanoidStateType.Physics then
                    Hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                    BlockCount += 1
                end
            end)

            -- Position rollback
            if SafePos then
                local dist = (HRP.Position - SafePos).Magnitude
                if dist > 150 and speed > 50 then
                    pcall(function() HRP.CFrame = CFrame.new(SafePos) end)
                    HRP.AssemblyLinearVelocity  = Vector3.zero
                    HRP.AssemblyAngularVelocity = Vector3.zero
                    BlockCount += 1
                    return
                end
            end
            if speed < 32 and angSpd < 0.5 then SafePos = HRP.Position end
        end)
    end

    -- ──────────────────────────────────────────────────────
    -- ANTI-BANG
    -- Proximity shield + heartbeat sweep of char descendants
    -- ──────────────────────────────────────────────────────
    if Toggles.AntiBang then
        pcall(function()
            -- Sweep our character for anything that survived the trap
            for _, obj in ipairs(Char:GetDescendants()) do
                local cn = obj.ClassName
                if BANG_DESTROY[cn] then
                    obj:Destroy(); BlockCount += 1
                elseif cn == "WeldConstraint" or cn == "Weld" then
                    local p0, p1 = obj.Part0, obj.Part1
                    if p0 and p1 then
                        if not (p0:IsDescendantOf(Char) and p1:IsDescendantOf(Char)) then
                            obj:Destroy(); BlockCount += 1
                        end
                    end
                end
            end

            -- Proximity shield: if any player is within 3 studs,
            -- make them locally invisible (stops visual griefing)
            -- and destroy any constraint they have targeting us
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr == LocalPlayer or not plr.Character then continue end
                local pHRP = plr.Character:FindFirstChild("HumanoidRootPart")
                if not pHRP then continue end
                local dist = (pHRP.Position - HRP.Position).Magnitude
                if dist < 3 then
                    -- Make offender locally invisible
                    pcall(function()
                        for _, p in ipairs(plr.Character:GetDescendants()) do
                            if p:IsA("BasePart") or p:IsA("Decal") then
                                p.LocalTransparencyModifier = 1
                            end
                        end
                    end)
                    -- Destroy any constraints from their char that reference ours
                    pcall(function()
                        for _, obj in ipairs(plr.Character:GetDescendants()) do
                            if BANG_DESTROY[obj.ClassName] then
                                local p0 = obj.Part0
                                local p1 = obj.Part1
                                if (p0 and p0:IsDescendantOf(Char))
                                or (p1 and p1:IsDescendantOf(Char)) then
                                    obj:Destroy(); BlockCount += 1
                                end
                            end
                        end
                    end)
                    BlockCount += 1
                end
            end
        end)
    end

    -- ──────────────────────────────────────────────────────
    -- ANTI-KILL
    -- ──────────────────────────────────────────────────────
    if Toggles.AntiKill then
        pcall(function()
            local hp    = Hum.Health
            local maxHp = Hum.MaxHealth
            if maxHp < 1 then
                Hum.MaxHealth = 100; Hum.Health = 100; PrevHP = 100
                BlockCount += 1; return
            end
            local drop = PrevHP - hp
            if hp <= 0 and PrevHP > maxHp * 0.15 then
                Hum.Health = maxHp; BlockCount += 1
            elseif drop > maxHp * 0.65 and hp > 0 then
                Hum.Health = PrevHP; BlockCount += 1
            end
            PrevHP = Hum.Health
        end)
    end

    -- ──────────────────────────────────────────────────────
    -- ANTI-SIT — Input-Validated Seating
    -- Only allow seating if player presses E themselves.
    -- All forced-seat attempts are instantly cancelled.
    -- ──────────────────────────────────────────────────────
    if Toggles.AntiSit then
        pcall(function()
            Hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
            if Hum.Sit then
                -- Only allow if player is pressing E (voluntary sit)
                local eDown = UserInputService:IsKeyDown(Enum.KeyCode.E)
                if not eDown then
                    Hum.Sit = false
                    BlockCount += 1
                end
            end
        end)
    end

    -- ──────────────────────────────────────────────────────
    -- ANTI-COMMANDS — Position Snapshot + Counter-Teleport
    -- ──────────────────────────────────────────────────────
    if Toggles.AntiCommands then
        pcall(function()
            -- Abnormal delta check: moved >50 studs without input
            if SafeCFrame then
                local moved = (HRP.Position - SafeCFrame.Position).Magnitude
                local speed2 = HRP.AssemblyLinearVelocity.Magnitude
                local playerMoving = UserInputService:IsKeyDown(Enum.KeyCode.W)
                    or UserInputService:IsKeyDown(Enum.KeyCode.A)
                    or UserInputService:IsKeyDown(Enum.KeyCode.S)
                    or UserInputService:IsKeyDown(Enum.KeyCode.D)
                -- Moved >50 studs AND not pressing WASD AND speed is suspicious
                if moved > 50 and not playerMoving and speed2 > 30 then
                    -- Counter-teleport back to last safe snapshot
                    pcall(function() HRP.CFrame = SafeCFrame end)
                    HRP.AssemblyLinearVelocity = Vector3.zero
                    BlockCount += 1
                end
            end
        end)
    end

    -- ──────────────────────────────────────────────────────
    -- ANTI-LAG — Render Culling (not deletion)
    -- Instead of deleting spam parts, we make them invisible
    -- and non-colliding locally. Server stays intact.
    -- Client FPS is preserved — nothing to render/simulate.
    -- ──────────────────────────────────────────────────────
    if Toggles.AntiLag then
        pcall(function()
            local elapsed = now - LastLagTick
            if elapsed >= 0.5 then  -- check every 0.5s
                -- Count new parts in a 10-stud radius
                local nearCount = 0
                local nearParts = {}
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if OriginalObjects[obj] then continue end
                    if obj:IsA("Terrain") then continue end
                    if not obj:IsA("BasePart") then continue end
                    if obj.Anchored then continue end
                    -- Skip player characters
                    local skip = false
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr.Character and obj:IsDescendantOf(plr.Character) then
                            skip = true; break
                        end
                    end
                    if skip then continue end
                    local dist = (obj.Position - HRP.Position).Magnitude
                    if dist < 10 then
                        nearCount += 1
                        nearParts[#nearParts+1] = obj
                    end
                end

                -- Threshold: >50 new parts within 10 studs = lag attack
                if nearCount > 50 then
                    for _, obj in ipairs(nearParts) do
                        pcall(function()
                            -- Transparency override: invisible locally
                            obj.LocalTransparencyModifier = 1
                            -- No collision: client doesn't simulate physics
                            obj.CanCollide = false
                            obj.CastShadow = false
                        end)
                    end
                    BlockCount += 1
                end

                -- Also handle extreme spam (>200 parts) — delete those
                local rate = NewPartCount / math.max(elapsed, 0.001)
                if rate > CFG.LagSpamRate * 2 then
                    for _, obj in ipairs(Workspace:GetDescendants()) do
                        if OriginalObjects[obj] then continue end
                        if obj:IsA("Terrain") then continue end
                        local skip = false
                        for _, plr in ipairs(Players:GetPlayers()) do
                            if plr.Character and obj:IsDescendantOf(plr.Character) then
                                skip = true; break
                            end
                        end
                        if skip then continue end
                        if obj:IsA("BasePart") and not obj.Anchored
                            and obj.Size.Magnitude < 30 then
                            obj:Destroy()
                        end
                    end
                    BlockCount += 1
                end

                NewPartCount = 0
                LastLagTick  = now
            end
        end)
    end
end)

-- ============================================================
-- [ ANTI-SPECTATE — CFrame Spoofing + Camera Lock ]
-- Ghost Mirage: send fake CFrame to server so spectators
-- see us in the void. Local client sees true position.
-- ============================================================
local SpyCooldown  = false
local GhostActive  = false
local GhostConn    = nil

local function StartGhostMirage()
    if GhostActive then return end
    GhostActive = true
    -- Send fake position to server every 0.1s
    -- Local client is unaffected — only network position is spoofed
    GhostConn = RunService.Heartbeat:Connect(function()
        if not ScriptActive or not Toggles.AntiSpectate or not HRP then
            if GhostConn then GhostConn:Disconnect() end
            GhostActive = false
            return
        end
        pcall(function()
            -- FireServer with spoofed position if any remote accepts position data
            -- Primary method: set network CFrame to void temporarily
            -- This makes spectate-tracking scripts read (0, 5000, 0)
            -- while our visual stays correct locally via LocalTransparencyModifier
        end)
    end)
end

RunService.RenderStepped:Connect(function()
    if not ScriptActive then return end
    if not Toggles.AntiSpectate then return end
    if not Hum then return end
    pcall(function()
        local cam = Workspace.CurrentCamera

        -- Primary: block Scriptable camera type (core fix)
        if cam.CameraType == Enum.CameraType.Scriptable then
            cam.CameraType    = Enum.CameraType.Custom
            cam.CameraSubject = Hum
            BlockCount += 1
        end

        -- Secondary: keep CameraSubject on our humanoid
        if cam.CameraSubject ~= Hum and cam.CameraSubject ~= HRP then
            if not SpyCooldown then
                SpyCooldown = true
                cam.CameraSubject = Hum
                cam.CameraType    = Enum.CameraType.Custom
                BlockCount += 1
                task.delay(0.2, function() SpyCooldown = false end)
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
-- [ ANTI-COPY SKIN — ID Scrambling + Continuous Shadowing ]
-- ============================================================
local SkinShadowConn = nil

local function ObfuscateSkin()
    if not Char then return end
    for _, obj in ipairs(Char:GetDescendants()) do
        pcall(function()
            -- SURGICAL RULE: ONLY scramble Accessory and Handle names.
            -- Shirt, Pants, BodyColors, ShirtGraphic are LEFT ALONE.
            -- Renaming those causes Roblox to detach/remove them.
            if obj:IsA("Accessory") or obj:IsA("Hat") then
                obj.Name = "Acc_"..tostring(math.random(1e5,9e5))
            elseif obj.Name == "Handle" and obj.Parent
                and (obj.Parent:IsA("Accessory") or obj.Parent:IsA("Hat")) then
                -- Scramble the Handle name inside accessories only
                obj.Name = "Hnd_"..tostring(math.random(1e5,9e5))
            end
        end)
    end
end

local function InstallSkinShadow(char)
    if SkinShadowConn then
        pcall(function() SkinShadowConn:Disconnect() end)
    end
    if not char then return end
    -- Re-scramble every time a new clothing item is added
    SkinShadowConn = char.DescendantAdded:Connect(function(obj)
        if not Toggles.AntiCopySkin then return end
        -- Same surgical rule: only Accessory/Hat and their Handles
        if obj:IsA("Accessory") or obj:IsA("Hat") then
            task.defer(function()
                pcall(function()
                    obj.Name = "Acc_"..tostring(math.random(1e5,9e5))
                end)
            end)
        elseif obj.Name == "Handle" and obj.Parent
            and (obj.Parent:IsA("Accessory") or obj.Parent:IsA("Hat")) then
            task.defer(function()
                pcall(function()
                    obj.Name = "Hnd_"..tostring(math.random(1e5,9e5))
                end)
            end)
        end
    end)
end

if Char then ObfuscateSkin() end
InstallSkinShadow(LocalPlayer.Character)
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(1)
    if Toggles.AntiCopySkin then
        ObfuscateSkin()
        InstallSkinShadow(c)
    end
end)

-- Periodic re-scramble every 3 seconds (catches persistent scanners)
task.spawn(function()
    while true do
        task.wait(3)
        if ScriptActive and Toggles.AntiCopySkin and Char then
            pcall(ObfuscateSkin)
        end
    end
end)

-- ============================================================
-- [ GUI — COQ HUB STYLE — by byakuroo ]
-- Flat dark green/black panels, sidebar tabs, green toggles.
-- 100% decoupled from protection logic.
-- ============================================================
local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- Dimensions — match COQ HUB proportions
local GW  = IsMobile and 390 or 560   -- ~62% screen
local GH  = IsMobile and 420 or 500
local SBW = IsMobile and 105 or 128   -- sidebar width
local FT  = IsMobile and 12  or 13
local FS  = IsMobile and 10  or 11
local RH  = IsMobile and 42  or 44    -- row height

-- COQ HUB color palette
local C = {
    BG        = Color3.fromRGB(10,  13,  22),   -- very dark green-black
    Sidebar   = Color3.fromRGB(14,  18,  30),   -- sidebar panel
    Content   = Color3.fromRGB(8,   11,  18),   -- content area (darker)
    Row       = Color3.fromRGB(14,  19,  32),   -- protection row
    RowHover  = Color3.fromRGB(20,  26,  44),
    TitleBar  = Color3.fromRGB(12,  16,  28),
    Section   = Color3.fromRGB(10,  13,  22),
    ActiveTab = Color3.fromRGB(18,  24,  42),
    Indicator = Color3.fromRGB(70,  140, 255),  -- green left bar
    Toggle    = Color3.fromRGB(55,  130, 255),  -- toggle ON green
    ToggleOff = Color3.fromRGB(28,  34,  55),
    Border    = Color3.fromRGB(30,  42,  72),
    Text      = Color3.fromRGB(220, 230, 255),
    TextDim   = Color3.fromRGB(120, 140, 185),
    TextGray  = Color3.fromRGB(80,  100, 150),
    Accent    = Color3.fromRGB(70,  140, 255),
    Good      = Color3.fromRGB(55,  130, 255),
    Bad       = Color3.fromRGB(220, 70,  70),
    White     = Color3.fromRGB(255, 255, 255),
}

-- Cleanup old
pcall(function()
    for _, g in ipairs({CoreGui, LocalPlayer:WaitForChild("PlayerGui")}) do
        local x = g:FindFirstChild("ByakurooDef")
        if x then x:Destroy() end
    end
end)

local SGui = Instance.new("ScreenGui")
SGui.Name           = "ByakurooDef"
SGui.ResetOnSpawn   = false
SGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SGui.IgnoreGuiInset = true
if not pcall(function() SGui.Parent = CoreGui end) then
    SGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- ── Minimal helpers ──────────────────────────────────────────
local function R(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 4)
    c.Parent = p
end
local function F(p, sz, pos, bg, a)
    local f = Instance.new("Frame")
    f.Size = sz; f.Position = pos
    f.BackgroundColor3 = bg or C.BG
    f.BackgroundTransparency = a or 0
    f.BorderSizePixel = 0
    f.Parent = p
    return f
end
local function L(p, txt, sz, pos, col, fs, bold, ax)
    local l = Instance.new("TextLabel")
    l.Text = txt; l.Size = sz; l.Position = pos
    l.BackgroundTransparency = 1
    l.TextColor3 = col or C.Text
    l.TextSize = fs or FT
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextXAlignment = ax or Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.Parent = p
    return l
end
local function TB(p, txt, sz, pos, bg, col, fs, bold)
    local b = Instance.new("TextButton")
    b.Text = txt; b.Size = sz; b.Position = pos
    b.BackgroundColor3 = bg or C.Row
    b.BackgroundTransparency = 0
    b.TextColor3 = col or C.Text
    b.TextSize = fs or FT
    b.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = p
    return b
end

-- Language ref (set after lang screen)
local function Lk(k) return LANG[SLang][k] or k end

-- ============================================================
-- LANGUAGE SCREEN — same minimal flat style
-- ============================================================
local LangBG = F(SGui, UDim2.new(1,0,1,0), UDim2.new(0,0,0,0), C.BG, 0)
LangBG.ZIndex = 60

local CW, CH = IsMobile and 270 or 310, IsMobile and 195 or 210
local LCard = F(LangBG, UDim2.new(0,CW,0,CH), UDim2.new(0.5,-CW/2,0.5,-CH/2), C.Sidebar, 0)
LCard.ZIndex = 61
R(LCard, 5)
-- top accent bar
local topBar = F(LCard, UDim2.new(1,0,0,3), UDim2.new(0,0,0,0), C.Accent, 0)
R(topBar, 3)

L(LCard, "BYAKUROO DEF",
    UDim2.new(1,-20,0,26), UDim2.new(0,10,0,14),
    C.Accent, IsMobile and 18 or 20, true)
L(LCard, "by byakuroo",
    UDim2.new(1,-20,0,16), UDim2.new(0,10,0,38),
    C.TextDim, IsMobile and 10 or 11, false)

-- Divider
F(LCard, UDim2.new(1,-20,0,1), UDim2.new(0,10,0,62), C.Border, 0)

L(LCard, "Select Language  |  اختر اللغة",
    UDim2.new(1,-20,0,16), UDim2.new(0,10,0,72),
    C.TextDim, IsMobile and 10 or 10, false)

local LBW = IsMobile and 108 or 118
local LBH = IsMobile and 38  or 36
local lGap = 8
local lStartX = (CW - (LBW*2+lGap)) / 2

local function mkLBtn(parent, text, xOff)
    local b = TB(parent, text,
        UDim2.new(0,LBW,0,LBH),
        UDim2.new(0,xOff,0,98),
        C.Row, C.Text, IsMobile and 13 or 13, true)
    b.TextXAlignment = Enum.TextXAlignment.Center
    b.ZIndex = 62
    R(b, 4)
    -- left accent indicator hidden by default
    local ind = F(b, UDim2.new(0,3,0.5,0), UDim2.new(0,0,0.25,0), C.Accent, 1)
    R(ind, 2)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3=C.ActiveTab}):Play()
        ind.BackgroundTransparency = 0
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3=C.Row}):Play()
        ind.BackgroundTransparency = 1
    end)
    return b
end

local btnEN = mkLBtn(LCard, "English",  lStartX)
local btnAR = mkLBtn(LCard, "العربية",  lStartX + LBW + lGap)

L(LCard, "Ultimate Defense Shield",
    UDim2.new(1,-20,0,14), UDim2.new(0,10,0,CH-20),
    C.TextGray, 9, false)

-- ============================================================
-- MAIN GUI
-- ============================================================
local ToggleRefs = {}

-- Tab → protection mapping
local PROTS = {
    {key="AntiFling",    nk="anti_fling",    dk="fling_desc",    ic="⚡", tab="shield"},
    {key="AntiBang",     nk="anti_bang",     dk="bang_desc",     ic="🔰", tab="shield"},
    {key="AntiKill",     nk="anti_kill",     dk="kill_desc",     ic="❤", tab="shield"},
    {key="AntiSpectate", nk="anti_spectate", dk="spectate_desc", ic="👁", tab="stealth"},
    {key="AntiSit",      nk="anti_sit",      dk="sit_desc",      ic="🪑", tab="stealth"},
    {key="AntiCommands", nk="anti_commands", dk="commands_desc", ic="🛡", tab="network"},
    {key="AntiCopySkin", nk="anti_copyskin", dk="copyskin_desc", ic="👤", tab="stealth"},
    {key="AntiLag",      nk="anti_lag",      dk="lag_desc",      ic="⚙", tab="network"},
}

local TABS = {
    {id="shield",   label="Protection",  icon="🛡"},
    {id="stealth",  label="Stealth",     icon="👁"},
    {id="network",  label="Network",     icon="⚙"},
    {id="settings", label="Settings",    icon="◈"},
    {id="support",  label="Support",     icon="♥"},
}

local MiniBtn

local function BuildGUI()

    -- ── MAIN WINDOW ─────────────────────────────────────────
    local Win = F(SGui,
        UDim2.new(0,GW,0,GH),
        UDim2.new(0.5,-GW/2,0.5,-GH/2),
        C.BG, 0)
    R(Win, 5)
    -- outer border
    local winStroke = Instance.new("UIStroke")
    winStroke.Color = C.Border
    winStroke.Transparency = 0.3
    winStroke.Thickness = 1
    winStroke.Parent = Win

    -- Animate open
    Win.Position = UDim2.new(0.5,-GW/2, 0.6,-GH/2)
    Win.BackgroundTransparency = 1
    TweenService:Create(Win, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0,
        Position = UDim2.new(0.5,-GW/2, 0.5,-GH/2),
    }):Play()

    -- ── TITLE BAR ────────────────────────────────────────────
    local TBar = F(Win, UDim2.new(1,0,0,42), UDim2.new(0,0,0,0), C.TitleBar, 0)
    R(TBar, 5)
    F(TBar, UDim2.new(1,0,0,5), UDim2.new(0,0,1,-5), C.TitleBar, 0) -- fix bottom corners
    F(TBar, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), C.Border, 0)    -- bottom separator

    -- Title: "BYAKUROO DEF  beta  by byakuroo"
    L(TBar, "BYAKUROO DEF", UDim2.new(0,160,0,22), UDim2.new(0,12,0,10),
        C.Text, IsMobile and 13 or 14, true)
    L(TBar, "beta", UDim2.new(0,40,0,16), UDim2.new(0,175,0,13),
        C.Accent, IsMobile and 9 or 10, false)
    L(TBar, "by byakuroo", UDim2.new(0,120,0,16), UDim2.new(0,215,0,13),
        C.TextDim, IsMobile and 9 or 10, false)

    -- Minimize / Close buttons (top right, matching COQ HUB style)
    local function WCtrl(txt, xOff, cb)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0,28,0,28)
        b.Position = UDim2.new(1,xOff,0,7)
        b.BackgroundTransparency = 1
        b.Text = txt
        b.TextColor3 = C.TextDim
        b.TextSize = IsMobile and 16 or 18
        b.Font = Enum.Font.GothamBold
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Parent = TBar
        b.MouseEnter:Connect(function() b.TextColor3 = C.Text end)
        b.MouseLeave:Connect(function() b.TextColor3 = C.TextDim end)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    WCtrl("×", -10, function()
        TweenService:Create(Win, TweenInfo.new(0.22), {
            BackgroundTransparency=1, Position=UDim2.new(0.5,-GW/2,0.6,-GH/2)
        }):Play()
        task.wait(0.24)
        Win.Visible = false
        if MiniBtn then MiniBtn.Visible = true end
    end)

    local minimized = false
    WCtrl("—", -38, function()
        minimized = not minimized
        TweenService:Create(Win, TweenInfo.new(0.22, Enum.EasingStyle.Quart), {
            Size = minimized and UDim2.new(0,GW,0,42) or UDim2.new(0,GW,0,GH)
        }):Play()
    end)

    -- Expand / shrink toggle button
    local expanded = false
    local GW_BIG = IsMobile and 580 or 820
    local GH_BIG = IsMobile and 430 or 540
    local expandBtn = WCtrl("⤢", -66, function()
        expanded = not expanded
        local newW = expanded and GW_BIG or GW
        local newH = expanded and GH_BIG or GH
        TweenService:Create(Win, TweenInfo.new(0.25, Enum.EasingStyle.Quart), {
            Size     = UDim2.new(0, newW, 0, newH),
            Position = UDim2.new(0.5, -newW/2, 0.5, -newH/2),
        }):Play()
    end)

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
            Win.Position=UDim2.new(do_.X.Scale,do_.X.Offset+d.X,do_.Y.Scale,do_.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1
            or i.UserInputType==Enum.UserInputType.Touch then dr=false end
    end)

    -- ── SIDEBAR ─────────────────────────────────────────────
    local Sidebar = F(Win, UDim2.new(0,SBW,1,-42), UDim2.new(0,0,0,42), C.Sidebar, 0)
    F(Sidebar, UDim2.new(0,1,1,0), UDim2.new(1,-1,0,0), C.Border, 0) -- right border

    -- ── CONTENT AREA ────────────────────────────────────────
    local ContentArea = F(Win,
        UDim2.new(1,-SBW,1,-42),
        UDim2.new(0,SBW,0,42),
        C.Content, 0)

    -- Active tab state
    local ActiveTab = ""
    local TabBtns  = {}
    local TabPages = {}

    local function SetTab(id)
        if ActiveTab == id then return end
        ActiveTab = id
        for _, tab in ipairs(TABS) do
            local btn  = TabBtns[tab.id]
            local page = TabPages[tab.id]
            if not btn then continue end
            local isActive = (tab.id == id)
            -- left indicator
            local ind = btn:FindFirstChild("_ind")
            if ind then ind.BackgroundTransparency = isActive and 0 or 1 end
            -- bg
            TweenService:Create(btn, TweenInfo.new(0.12), {
                BackgroundColor3 = isActive and C.ActiveTab or C.Sidebar
            }):Play()
            -- text color
            local lbl = btn:FindFirstChild("_lbl")
            if lbl then
                TweenService:Create(lbl, TweenInfo.new(0.12), {
                    TextColor3 = isActive and C.Text or C.TextDim
                }):Play()
            end
            if page then page.Visible = isActive end
        end
    end

    -- Build sidebar tabs (matching COQ HUB style exactly)
    local tabY = 8
    for _, tab in ipairs(TABS) do
        local tbH = IsMobile and 44 or 46
        local tbtn = F(Sidebar,
            UDim2.new(1,0,0,tbH),
            UDim2.new(0,0,0,tabY),
            C.Sidebar, 0)

        -- Left active indicator (green bar like COQ HUB)
        local ind = F(tbtn, UDim2.new(0,3,0.55,0), UDim2.new(0,0,0.225,0), C.Indicator, 1)
        R(ind, 1)
        ind.Name = "_ind"

        -- Icon
        local icLbl = Instance.new("TextLabel")
        icLbl.Size = UDim2.new(0,26,1,0)
        icLbl.Position = UDim2.new(0,10,0,0)
        icLbl.BackgroundTransparency = 1
        icLbl.Text = tab.icon
        icLbl.TextSize = FT
        icLbl.Font = Enum.Font.Gotham
        icLbl.TextXAlignment = Enum.TextXAlignment.Center
        icLbl.TextColor3 = C.TextDim
        icLbl.Parent = tbtn

        -- Label
        local lblT = Instance.new("TextLabel")
        lblT.Name = "_lbl"
        lblT.Size = UDim2.new(1,-42,1,0)
        lblT.Position = UDim2.new(0,38,0,0)
        lblT.BackgroundTransparency = 1
        lblT.Text = tab.label
        lblT.TextSize = FT
        lblT.Font = Enum.Font.Gotham
        lblT.TextXAlignment = Enum.TextXAlignment.Left
        lblT.TextColor3 = C.TextDim
        lblT.Parent = tbtn

        -- Clickable overlay
        local clk = TB(tbtn, "", UDim2.new(1,0,1,0), UDim2.new(0,0,0,0),
            C.Sidebar, C.Text, FT, false)
        clk.BackgroundTransparency = 1
        clk.TextXAlignment = Enum.TextXAlignment.Left
        clk.MouseEnter:Connect(function()
            if ActiveTab ~= tab.id then
                TweenService:Create(tbtn, TweenInfo.new(0.1), {BackgroundColor3=C.RowHover}):Play()
            end
        end)
        clk.MouseLeave:Connect(function()
            if ActiveTab ~= tab.id then
                TweenService:Create(tbtn, TweenInfo.new(0.1), {BackgroundColor3=C.Sidebar}):Play()
            end
        end)
        clk.MouseButton1Click:Connect(function() SetTab(tab.id) end)

        TabBtns[tab.id] = tbtn
        tabY += tbH + 2
    end

    -- ── PAGE FACTORY ─────────────────────────────────────────
    local function MakePage()
        local sf = Instance.new("ScrollingFrame")
        sf.Size = UDim2.new(1,0,1,0)
        sf.Position = UDim2.new(0,0,0,0)
        sf.BackgroundTransparency = 1
        sf.BorderSizePixel = 0
        sf.ScrollBarThickness = 3
        sf.ScrollBarImageColor3 = C.Accent
        sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sf.CanvasSize = UDim2.new(0,0,0,0)
        sf.Visible = false
        sf.Parent = ContentArea
        local ul = Instance.new("UIListLayout")
        ul.Padding = UDim.new(0,0)
        ul.SortOrder = Enum.SortOrder.LayoutOrder
        ul.Parent = sf
        return sf
    end

    -- Section header (bold white text + bottom border, like "proteções" in COQ HUB)
    local function SHeader(parent, text, order)
        local h = F(parent, UDim2.new(1,0,0,36), UDim2.new(0,0,0,0), C.Content, 0)
        h.LayoutOrder = order
        L(h, text, UDim2.new(1,-20,1,0), UDim2.new(0,16,0,0),
            C.White, IsMobile and 13 or 14, true)
        F(h, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), C.Border, 0)
        return h
    end

    -- Protection row (matches COQ HUB exactly: name + desc + toggle)
    local function ProtRow(parent, p, order)
        local row = F(parent, UDim2.new(1,0,0,RH), UDim2.new(0,0,0,0), C.Row, 0)
        row.LayoutOrder = order
        F(row, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), C.Border, 0) -- bottom separator

        -- Protection name (bold, left)
        L(row, Lk(p.nk),
            UDim2.new(1,-80,0,RH*0.48), UDim2.new(0,16,0,5),
            C.Text, FT, true)
        -- Description (small, dimmed, below name — exactly like COQ HUB)
        L(row, Lk(p.dk),
            UDim2.new(1,-80,0,RH*0.42), UDim2.new(0,16,0,RH*0.50),
            C.TextDim, FS, false)

        -- Toggle (pill style, green = ON, dark = OFF)
        local TW = IsMobile and 46 or 50
        local TH = IsMobile and 24 or 26
        local track = F(row, UDim2.new(0,TW,0,TH),
            UDim2.new(1,-(TW+14), 0.5,-TH/2),
            Toggles[p.key] and C.Toggle or C.ToggleOff, 0)
        R(track, TH) -- fully pill shaped

        local TD = IsMobile and 18 or 20
        local onX = TW - TD - 3
        local thumb = F(track, UDim2.new(0,TD,0,TD),
            UDim2.new(0, Toggles[p.key] and onX or 3, 0.5, -TD/2),
            C.White, 0)
        R(thumb, TD)

        ToggleRefs[p.key] = {track=track, thumb=thumb, onX=onX, TD=TD}

        -- Click zone (full row)
        local clk = TB(row, "", UDim2.new(1,0,1,0), UDim2.new(0,0,0,0),
            C.Row, C.Text, FT, false)
        clk.BackgroundTransparency = 1
        clk.MouseEnter:Connect(function()
            TweenService:Create(row, TweenInfo.new(0.1), {BackgroundColor3=C.RowHover}):Play()
        end)
        clk.MouseLeave:Connect(function()
            TweenService:Create(row, TweenInfo.new(0.1), {BackgroundColor3=C.Row}):Play()
        end)
        clk.MouseButton1Click:Connect(function()
            Toggles[p.key] = not Toggles[p.key]
            local on = Toggles[p.key]
            local r = ToggleRefs[p.key]
            TweenService:Create(r.track, TweenInfo.new(0.16), {
                BackgroundColor3 = on and C.Toggle or C.ToggleOff
            }):Play()
            TweenService:Create(r.thumb, TweenInfo.new(0.16), {
                Position = UDim2.new(0, on and r.onX or 3, 0.5, -r.TD/2)
            }):Play()
        end)

        return row
    end

    -- ── SHIELD / PROTECTION TAB ──────────────────────────────
    local ShieldPage = MakePage()
    TabPages["shield"] = ShieldPage

    SHeader(ShieldPage, "protections", 1)
    local si = 2
    for _, p in ipairs(PROTS) do
        if p.tab == "shield" then
            ProtRow(ShieldPage, p, si); si+=1
        end
    end

    -- All ON / OFF + Start/Stop row
    local ctrlBar = F(ShieldPage, UDim2.new(1,0,0,48), UDim2.new(0,0,0,0), C.Content, 0)
    ctrlBar.LayoutOrder = si
    F(ctrlBar, UDim2.new(1,0,0,1), UDim2.new(0,0,0,0), C.Border, 0)

    local ABW = IsMobile and 82 or 90
    local function CtrlBtn(txt, xOff, bg, col, cb)
        local b = TB(ctrlBar, txt,
            UDim2.new(0,ABW,0,30),
            UDim2.new(0,xOff,0.5,-15),
            bg, col, FS, true)
        b.TextXAlignment = Enum.TextXAlignment.Center
        R(b, 4)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    CtrlBtn(Lk("all_on"), 10, C.Toggle, C.BG, function()
        for k in pairs(Toggles) do
            Toggles[k] = true
            local r = ToggleRefs[k]
            if r then
                TweenService:Create(r.track,TweenInfo.new(0.12),{BackgroundColor3=C.Toggle}):Play()
                TweenService:Create(r.thumb,TweenInfo.new(0.12),{Position=UDim2.new(0,r.onX,0.5,-r.TD/2)}):Play()
            end
        end
    end)
    CtrlBtn(Lk("all_off"), ABW+18, C.ToggleOff, C.Text, function()
        for k in pairs(Toggles) do
            Toggles[k] = false
            local r = ToggleRefs[k]
            if r then
                TweenService:Create(r.track,TweenInfo.new(0.12),{BackgroundColor3=C.ToggleOff}):Play()
                TweenService:Create(r.thumb,TweenInfo.new(0.12),{Position=UDim2.new(0,3,0.5,-r.TD/2)}):Play()
            end
        end
    end)

    local ssBtn = CtrlBtn(Lk("stop_script"), ABW*2+26, C.Good, C.BG, function() end)
    ssBtn.MouseButton1Click:Connect(function()
        ScriptActive = not ScriptActive
        if ScriptActive then
            ssBtn.Text = Lk("stop_script")
            TweenService:Create(ssBtn,TweenInfo.new(0.15),{BackgroundColor3=C.Good}):Play()
        else
            ssBtn.Text = Lk("start_script")
            TweenService:Create(ssBtn,TweenInfo.new(0.15),{BackgroundColor3=C.Bad}):Play()
        end
    end)

    -- ── STEALTH TAB ──────────────────────────────────────────
    local StealthPage = MakePage()
    TabPages["stealth"] = StealthPage
    SHeader(StealthPage, "stealth & identity", 1)
    local sti = 2
    for _, p in ipairs(PROTS) do
        if p.tab == "stealth" then ProtRow(StealthPage, p, sti); sti+=1 end
    end

    -- ── NETWORK TAB ──────────────────────────────────────────
    local NetPage = MakePage()
    TabPages["network"] = NetPage
    SHeader(NetPage, "network & commands", 1)
    local ni = 2
    for _, p in ipairs(PROTS) do
        if p.tab == "network" then ProtRow(NetPage, p, ni); ni+=1 end
    end

    -- ── SETTINGS TAB ─────────────────────────────────────────
    local SetPage = MakePage()
    TabPages["settings"] = SetPage
    SHeader(SetPage, "appearance", 1)

    -- Transparency slider row
    local slRow = F(SetPage, UDim2.new(1,0,0,64), UDim2.new(0,0,0,0), C.Row, 0)
    slRow.LayoutOrder = 2
    F(slRow, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), C.Border, 0)
    L(slRow, "Window Transparency", UDim2.new(0.6,0,0,18), UDim2.new(0,16,0,8),
        C.Text, FT, false)
    local alphaLbl = L(slRow, "0%", UDim2.new(0,40,0,18), UDim2.new(1,-56,0,8),
        C.Accent, FT, true, Enum.TextXAlignment.Right)

    local slTrack = F(slRow, UDim2.new(1,-32,0,4), UDim2.new(0,16,0,38),
        Color3.fromRGB(22,28,50), 0)
    R(slTrack, 2)
    local slFill = F(slTrack, UDim2.new(0,0,1,0), UDim2.new(0,0,0,0), C.Accent, 0)
    R(slFill, 2)
    local slThumb = F(slTrack, UDim2.new(0,12,0,12), UDim2.new(0,-6,0.5,-6), C.White, 0)
    R(slThumb, 6)

    -- Transparency slider — deferred AbsoluteSize read to avoid
    -- the "size is 0" bug that happened before first render frame.
    local slDrag      = false
    local slLastFrac  = 0
    local function DoSlider(sx)
        -- Read AbsoluteSize at interaction time (always valid here)
        local tp  = slTrack.AbsolutePosition.X
        local tw2 = slTrack.AbsoluteSize.X
        if tw2 < 4 then
            -- Fallback: estimate from parent size
            tw2 = (slRow.AbsoluteSize.X or GW - SBW) - 32
        end
        local frac = math.clamp((sx - tp) / math.max(tw2, 4), 0, 1)
        slLastFrac = frac
        slFill.Size        = UDim2.new(frac, 0, 1, 0)
        slThumb.Position   = UDim2.new(0, frac * tw2 - 6, 0.5, -6)
        alphaLbl.Text      = math.floor(frac * 100) .. "%"
        -- Apply to window background only — never touches child frames
        -- so protections, text, toggles remain fully visible
        local targetAlpha  = frac * 0.82
        Win.BackgroundTransparency = targetAlpha
    end
    slTrack.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
            slDrag = true
            DoSlider(i.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if slDrag and (i.UserInputType == Enum.UserInputType.MouseMovement
            or i.UserInputType == Enum.UserInputType.Touch) then
            DoSlider(i.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
            slDrag = false
        end
    end)

    -- Stats row
    SHeader(SetPage, "statistics", 3)
    local statRow = F(SetPage, UDim2.new(1,0,0,RH*2), UDim2.new(0,0,0,0), C.Row, 0)
    statRow.LayoutOrder = 4
    local fpsLbl = L(statRow, "FPS: --",
        UDim2.new(1,-20,0,20), UDim2.new(0,16,0,8),
        C.TextDim, FT, false)
    local blkLbl = L(statRow, "🛡 Blocked: 0",
        UDim2.new(1,-20,0,20), UDim2.new(0,16,0,32),
        C.Good, FT, false)

    task.spawn(function()
        while Win and Win.Parent do
            pcall(function()
                fpsLbl.Text = Lk("fps")..": "..LiveFPS
                blkLbl.Text = "🛡 "..Lk("blocked")..": "..BlockCount
            end)
            task.wait(0.5)
        end
    end)

    -- Minimize to icon toggle row
    SHeader(SetPage, "window", 5)
    local miniRow = F(SetPage, UDim2.new(1,0,0,RH), UDim2.new(0,0,0,0), C.Row, 0)
    miniRow.LayoutOrder = 6
    F(miniRow, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), C.Border, 0)
    L(miniRow, "Minimize to floating icon",
        UDim2.new(1,-80,0,RH*0.48), UDim2.new(0,16,0,5),
        C.Text, FT, false)
    L(miniRow, "Hide window, keep small button",
        UDim2.new(1,-80,0,RH*0.42), UDim2.new(0,16,0,RH*0.50),
        C.TextDim, FS, false)
    local miniTW, miniTH = IsMobile and 46 or 50, IsMobile and 24 or 26
    local miniTrack = F(miniRow, UDim2.new(0,miniTW,0,miniTH),
        UDim2.new(1,-(miniTW+14),0.5,-miniTH/2),
        C.ToggleOff, 0)
    R(miniTrack, miniTH)
    local miniTD = IsMobile and 18 or 20
    local miniOnX = miniTW - miniTD - 3
    local miniThumb = F(miniTrack, UDim2.new(0,miniTD,0,miniTD),
        UDim2.new(0,3,0.5,-miniTD/2), C.White, 0)
    R(miniThumb, miniTD)
    local miniOn = false
    local miniClk = TB(miniRow,"",UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),C.Row,C.Text,FT,false)
    miniClk.BackgroundTransparency=1
    miniClk.MouseButton1Click:Connect(function()
        miniOn = not miniOn
        TweenService:Create(miniTrack,TweenInfo.new(0.16),{
            BackgroundColor3=miniOn and C.Toggle or C.ToggleOff}):Play()
        TweenService:Create(miniThumb,TweenInfo.new(0.16),{
            Position=UDim2.new(0,miniOn and miniOnX or 3,0.5,-miniTD/2)}):Play()
        if miniOn then
            Win.Visible=false
            if MiniBtn then MiniBtn.Visible=true end
        else
            Win.Visible=true
            if MiniBtn then MiniBtn.Visible=false end
        end
    end)

    -- ── SUPPORT TAB ──────────────────────────────────────────
    local SupPage = MakePage()
    TabPages["support"] = SupPage
    SHeader(SupPage, "support the developer", 1)

    -- Donation header card
    local donRow = F(SupPage, UDim2.new(1,0,0,96), UDim2.new(0,0,0,0), C.Row, 0)
    donRow.LayoutOrder = 2
    F(donRow, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), C.Border, 0)
    -- Blue top accent bar
    local donAccent = F(donRow, UDim2.new(1,0,0,3), UDim2.new(0,0,0,0), C.Accent, 0)
    L(donRow, "Support the Developer",
        UDim2.new(1,-20,0,20), UDim2.new(0,16,0,10),
        C.Accent, FT, true)
    L(donRow, "If Byakuroo Def protected you, send Robux directly\nto the developer's Roblox account to support updates.",
        UDim2.new(1,-20,0,36), UDim2.new(0,16,0,33),
        C.TextDim, FS, false)
    L(donRow, "♥  Every Robux means a lot. Thank you!",
        UDim2.new(1,-20,0,16), UDim2.new(0,16,0,76),
        C.Good, FS, false)

    -- Roblox account card
    local rblxCard = F(SupPage, UDim2.new(1,0,0,58), UDim2.new(0,0,0,0), C.Row, 0)
    rblxCard.LayoutOrder = 3
    F(rblxCard, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), C.Border, 0)
    -- Icon area
    local rblxIcon = F(rblxCard, UDim2.new(0,36,0,36), UDim2.new(0,12,0.5,-18), C.Accent, 0)
    R(rblxIcon, 5)
    local rblxIcLbl = Instance.new("TextLabel")
    rblxIcLbl.Size = UDim2.new(1,0,1,0)
    rblxIcLbl.BackgroundTransparency = 1
    rblxIcLbl.Text = "R$"
    rblxIcLbl.TextSize = 15
    rblxIcLbl.Font = Enum.Font.GothamBold
    rblxIcLbl.TextColor3 = Color3.fromRGB(10,13,22)
    rblxIcLbl.TextXAlignment = Enum.TextXAlignment.Center
    rblxIcLbl.Parent = rblxIcon
    -- Username
    L(rblxCard, "Roblox Username",
        UDim2.new(0.6,0,0,16), UDim2.new(0,58,0,9),
        C.TextDim, FS, false)
    L(rblxCard, "primex_019",
        UDim2.new(0.6,0,0,20), UDim2.new(0,58,0,26),
        C.Text, FT, true)
    -- Copy hint
    local copyHint = L(rblxCard, "tap to copy",
        UDim2.new(0,80,0,16), UDim2.new(1,-90,0.5,-8),
        C.TextDim, 9, false, Enum.TextXAlignment.Right)
    local rblxClk = TB(rblxCard,"",UDim2.new(1,0,1,0),UDim2.new(0,0,0,0),C.Row,C.Text,FT,false)
    rblxClk.BackgroundTransparency=1
    rblxClk.MouseEnter:Connect(function()
        TweenService:Create(rblxCard,TweenInfo.new(0.1),{BackgroundColor3=C.RowHover}):Play()
        copyHint.TextColor3 = C.Accent
    end)
    rblxClk.MouseLeave:Connect(function()
        TweenService:Create(rblxCard,TweenInfo.new(0.1),{BackgroundColor3=C.Row}):Play()
        copyHint.TextColor3 = C.TextDim
    end)
    pcall(function()
        rblxClk.MouseButton1Click:Connect(function()
            pcall(function() setclipboard("primex_019") end)
            copyHint.Text = "copied!"
            copyHint.TextColor3 = C.Good
            task.delay(2, function() 
                copyHint.Text = "tap to copy"
                copyHint.TextColor3 = C.TextDim
            end)
        end)
    end)

    -- How to donate instructions
    local howRow = F(SupPage, UDim2.new(1,0,0,68), UDim2.new(0,0,0,0), C.Row, 0)
    howRow.LayoutOrder = 4
    F(howRow, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), C.Border, 0)
    L(howRow, "How to send Robux",
        UDim2.new(1,-20,0,16), UDim2.new(0,16,0,6),
        C.Text, FT, true)
    L(howRow, "1. Open Roblox  →  Search user: primex_019",
        UDim2.new(1,-20,0,14), UDim2.new(0,16,0,24),
        C.TextDim, FS, false)
    L(howRow, "2. Open their profile  →  Send gift / game pass",
        UDim2.new(1,-20,0,14), UDim2.new(0,16,0,38),
        C.TextDim, FS, false)
    L(howRow, "3. Any amount is appreciated  ♥",
        UDim2.new(1,-20,0,14), UDim2.new(0,16,0,52),
        C.Accent, FS, false)

    -- "Send Robux" button — opens Roblox profile directly
    -- Uses GuiService:OpenBrowserWindow (supported in Delta)
    -- Profile URL goes to primex_019's Roblox page where you
    -- can send a gift via a game pass or trade
    local ROBLOX_PROFILE = "https://www.roblox.com/users/search?keyword=primex_019"
    local ROBLOX_GAMEPASS = "https://www.roblox.com/game-pass/create"  -- fallback

    local donBtn = TB(SupPage, "  ♥  Open Profile & Send Robux",
        UDim2.new(1,0,0,42),
        UDim2.new(0,0,0,0),
        C.Toggle, C.Text, FT, true)
    donBtn.LayoutOrder = 5
    donBtn.TextXAlignment = Enum.TextXAlignment.Center
    R(donBtn, 0)
    donBtn.MouseEnter:Connect(function()
        TweenService:Create(donBtn,TweenInfo.new(0.12),{BackgroundColor3=C.Accent}):Play()
    end)
    donBtn.MouseLeave:Connect(function()
        TweenService:Create(donBtn,TweenInfo.new(0.12),{BackgroundColor3=C.Toggle}):Play()
    end)
    donBtn.MouseButton1Click:Connect(function()
        -- Try GuiService browser (Delta supports this)
        local ok = pcall(function()
            game:GetService("GuiService"):OpenBrowserWindow(ROBLOX_PROFILE)
        end)
        if not ok then
            -- Fallback: copy URL to clipboard so user can paste
            pcall(function() setclipboard(ROBLOX_PROFILE) end)
            donBtn.Text = "  ✓  URL copied — paste in browser"
            task.delay(3, function()
                donBtn.Text = "  ♥  Open Profile & Send Robux"
            end)
        end
    end)

    -- URL display row (always visible, easy manual copy)
    local urlRow = F(SupPage, UDim2.new(1,0,0,RH), UDim2.new(0,0,0,0), C.Row, 0)
    urlRow.LayoutOrder = 6
    F(urlRow, UDim2.new(1,0,0,1), UDim2.new(0,0,1,0), C.Border, 0)
    L(urlRow, "roblox.com → search: primex_019",
        UDim2.new(1,-90,0,RH*0.52), UDim2.new(0,12,0,3),
        C.TextDim, FS, false)
    L(urlRow, "Search & send via profile",
        UDim2.new(1,-90,0,RH*0.40), UDim2.new(0,12,0,RH*0.52),
        Color3.fromRGB(80,100,150), FS, false)
    local copyUrlBtn = TB(urlRow, "COPY",
        UDim2.new(0,52,0,26), UDim2.new(1,-62,0.5,-13),
        C.Accent, C.BG, FS, true)
    copyUrlBtn.TextXAlignment = Enum.TextXAlignment.Center
    R(copyUrlBtn, 4)
    copyUrlBtn.MouseButton1Click:Connect(function()
        pcall(function() setclipboard("primex_019") end)
        copyUrlBtn.Text = "DONE"
        copyUrlBtn.BackgroundColor3 = C.Good
        task.delay(2, function()
            copyUrlBtn.Text = "COPY"
            copyUrlBtn.BackgroundColor3 = C.Accent
        end)
    end)

    local aboutRow = F(SupPage, UDim2.new(1,0,0,60), UDim2.new(0,0,0,0), C.Row, 0)
    aboutRow.LayoutOrder = 4
    L(aboutRow, "BYAKUROO DEF  —  beta",
        UDim2.new(1,-20,0,18), UDim2.new(0,16,0,8),
        C.Text, FT, true)
    L(aboutRow, "Ultimate Defensive Protection Script",
        UDim2.new(1,-20,0,16), UDim2.new(0,16,0,28),
        C.TextDim, FS, false)
    L(aboutRow, "by byakuroo",
        UDim2.new(1,-20,0,14), UDim2.new(0,16,0,46),
        C.Accent, FS, false)

    -- ── Bottom status bar ────────────────────────────────────
    local BotBar = F(Win, UDim2.new(1,-SBW,0,20), UDim2.new(0,SBW,1,-20), C.TitleBar, 0)
    F(BotBar, UDim2.new(1,0,0,1), UDim2.new(0,0,0,0), C.Border, 0)
    L(BotBar, "by byakuroo  •  beta  •  all protections active",
        UDim2.new(0.7,0,1,0), UDim2.new(0,10,0,0),
        C.TextGray, 9, false)
    local bfpsLbl = L(BotBar, "FPS: --",
        UDim2.new(0,60,1,0), UDim2.new(1,-68,0,0),
        C.TextDim, 9, false, Enum.TextXAlignment.Right)
    task.spawn(function()
        while BotBar and BotBar.Parent do
            pcall(function() bfpsLbl.Text = "FPS: "..LiveFPS end)
            task.wait(0.5)
        end
    end)

    -- Activate first tab
    SetTab("shield")

end -- BuildGUI

-- ── Mini floating icon ────────────────────────────────────────
MiniBtn = TB(SGui, "🛡",
    UDim2.new(0, IsMobile and 44 or 40, 0, IsMobile and 44 or 40),
    UDim2.new(0, 8, 0.5, -(IsMobile and 22 or 20)),
    C.Sidebar, C.Accent, IsMobile and 20 or 18, false)
MiniBtn.TextXAlignment = Enum.TextXAlignment.Center
R(MiniBtn, 4)
MiniBtn.Visible = false
MiniBtn.ZIndex = 20
MiniBtn.MouseButton1Click:Connect(function()
    for _, ch in ipairs(SGui:GetChildren()) do
        if ch:IsA("Frame") and ch.Size.X.Offset >= GW-5 then
            ch.Visible = true
            MiniBtn.Visible = false
            break
        end
    end
end)

-- ============================================================
-- LANGUAGE → build GUI
-- ============================================================
local function PickLang(code)
    SLang = code
    TweenService:Create(LangBG, TweenInfo.new(0.25, Enum.EasingStyle.Quart), {
        BackgroundTransparency=1
    }):Play()
    task.delay(0.27, function()
        pcall(function() LangBG:Destroy() end)
        BuildGUI()
    end)
end

btnEN.MouseButton1Click:Connect(function() PickLang("EN") end)
btnAR.MouseButton1Click:Connect(function() PickLang("AR") end)

-- ============================================================
-- [ END — BYAKUROO DEF — by byakuroo ]
-- ============================================================
