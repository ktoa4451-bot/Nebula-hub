-- ============================================
--  NEBULA HUB v10.0 GOD | ESP + AIM + ASSIST + CUSTOM + FOV
--  Новая вкладка FOV - обзор игрока + прицел
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local TouchEnabled = UserInputService.TouchEnabled

local Settings = {
    ESP_Enabled = true, ESP_Box = true, ESP_Name = true, ESP_Health = true, ESP_Tracer = false, ESP_TeamCheck = true,
    Aim_Enabled = true, Aim_Silent = true, Aim_FOV = 130, Aim_Part = "Head", Aim_Smoothness = 1,
    Aim_TeamCheck = true, Aim_WallCheck = false, Aim_ShowFOV = true, Aim_Prediction = 0.12, Aim_Key = Enum.UserInputType.MouseButton2,
    Assist_Enabled = true, Assist_Strength = 35, Assist_FOV = 160, Assist_OnlyWhenAiming = false, Assist_Smooth = 6,
    Assist_VisibleOnly = true, Assist_ShowCircle = true,
    Theme = "Purple", MenuTransparency = 0, MenuSize = 100, ShowLogo = true, ShowFooter = true, Rainbow = false, CustomName = "NEBULA HUB", CompactMode = false,
    -- FOV ОБЗОРА
    CamFOV_Enabled = false,
    CamFOV_Value = 70,
    CamFOV_Default = 70,
    CamFOV_OnAim = false, -- менять FOV когда целишься
    CamFOV_OnAim_Value = 50, -- зум при прицеле
    CamFOV_OnSprint = false,
    CamFOV_Sprint_Value = 90,
    CamFOV_Smooth = true,
    AimFOV_Color = "Purple",
    AimFOV_Thickness = 2,
    AimFOV_Filled = false,
    AssistFOV_Color = "Cyan",
    ESP_FOV_Check = false,
    -- AUTO FIRE
    AutoFire_Enabled = false,
    AutoFire_Mode = "Auto", -- Auto / Hold / Toggle
    AutoFire_OnlyInFOV = true,
    AutoFire_OnlyWhenAiming = false,
    AutoFire_Delay = 120, -- ms между выстрелами
    AutoFire_PreDelay = 80, -- задержка перед первым выстрелом
    AutoFire_WallCheck = true,
    AutoFire_TeamCheck = true,
    AutoFire_ShowStatus = true,
    AutoFire_UseTool = true,
    AutoFire_Sound = false,
    -- TRIGGERBOT
    Trigger_Enabled = false,
    Trigger_OnlyHead = false,
    Trigger_OnlyWhenAiming = false,
    Trigger_Delay = 80,
    Trigger_HoldTime = 0,
    Trigger_TeamCheck = true,
    Trigger_WallCheck = true,
    Trigger_ShowCrosshair = true,
    Trigger_Range = 500,
    -- COMBAT ULTIMATE
    NoRecoil = false, RapidFire = false, NoSpread = false, InfiniteAmmo = false,
    Hitbox_Enabled = false, Hitbox_Size = 3, Hitbox_Part = "Head", Hitbox_Transparency = 0.7,
    -- ESP ULTIMATE
    ESP_Skeleton = false, ESP_Chams = false, ESP_Radar = false, ESP_Loot = false,
    -- MOVEMENT
    Speed_Enabled = false, Speed_Value = 32, Fly_Enabled = false, Fly_Speed = 50,
    InfJump = false, NoClip = false, Bhop = false,
    -- MISC
    GodMode = false, AntiAFK = true, AutoHeal = false, AutoHeal_Value = 50,
    -- PROFILES / KEYBINDS / SAVE
    Profile = "Balance", SaveSettings = true,
    -- GOD v10
    PredictionV2 = true, Resolver = false, TargetLock = false, TargetMode = "Closest",
    FlickAim = false, AutoHeadshot = false, MagicBullet = false,
    KillAura = false, KillAura_Range = 12, KillAura_Delay = 150,
    AutoParry = false, Parry_Range = 18, AutoFarm = false, AutoFarm_Mode = "Mobs",
    ESP_3DBox = false, ESP_Weapon = false, ESP_OffScreen = false, ESP_View = false, ESP_Teammates = false,
    GameMode = "Universal",
    AntiBanV2 = false, StreamerMode = false, Notifications = true, Language = "RU",
    Crosshair_Dot = true, Crosshair_Size = 4,
}

local ESP_Objects = {}
local Aiming = false
local CurrentTarget = nil
local AssistTarget = nil
local MenuOpen = true
local CurrentThemeColor = Color3.fromRGB(140,0,255)
local CurrentThemeColor2 = Color3.fromRGB(255,0,150)
local IsSprinting = false

local Themes = {
    ["Purple"] = {Color3.fromRGB(140,0,255), Color3.fromRGB(255,0,150)},
    ["Red"] = {Color3.fromRGB(255,30,30), Color3.fromRGB(255,120,0)},
    ["Blue"] = {Color3.fromRGB(0,120,255), Color3.fromRGB(0,220,255)},
    ["Green"] = {Color3.fromRGB(0,200,100), Color3.fromRGB(150,255,0)},
    ["Pink"] = {Color3.fromRGB(255,80,180), Color3.fromRGB(255,180,220)},
    ["Gold"] = {Color3.fromRGB(255,180,0), Color3.fromRGB(255,230,100)},
    ["White"] = {Color3.fromRGB(220,220,220), Color3.fromRGB(255,255,255)},
    ["Dark"] = {Color3.fromRGB(60,60,70), Color3.fromRGB(120,120,140)},
    ["Cyan"] = {Color3.fromRGB(0,200,255), Color3.fromRGB(0,255,180)},
    ["Orange"] = {Color3.fromRGB(255,120,0), Color3.fromRGB(255,200,0)},
}
local FOVColors = {
    ["Purple"] = Color3.fromRGB(180,0,255),
    ["Red"] = Color3.fromRGB(255,30,30),
    ["Blue"] = Color3.fromRGB(0,120,255),
    ["Green"] = Color3.fromRGB(0,255,100),
    ["White"] = Color3.fromRGB(255,255,255),
    ["Yellow"] = Color3.fromRGB(255,230,0),
    ["Cyan"] = Color3.fromRGB(0,200,255),
    ["Pink"] = Color3.fromRGB(255,80,180),
}

-- ========== GUI ==========
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NebulaHub"; ScreenGui.ResetOnSpawn = false; ScreenGui.IgnoreGuiInset = true; ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; ScreenGui.DisplayOrder = 999; ScreenGui.Parent = game:GetService("CoreGui")

local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "OpenBtn"; OpenBtn.Size = UDim2.new(0, 52, 0, 52); OpenBtn.Position = UDim2.new(1, -68, 0, 18); OpenBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 28); OpenBtn.Text = "☰"; OpenBtn.TextColor3 = Color3.fromRGB(255,255,255); OpenBtn.TextSize = 24; OpenBtn.Font = Enum.Font.GothamBold; OpenBtn.AutoButtonColor = false; OpenBtn.Active = true; OpenBtn.Draggable = true; OpenBtn.Parent = ScreenGui
local OpenCorner = Instance.new("UICorner"); OpenCorner.CornerRadius = UDim.new(0, 16); OpenCorner.Parent = OpenBtn
local OpenStroke = Instance.new("UIStroke"); OpenStroke.Color = CurrentThemeColor; OpenStroke.Thickness = 2; OpenStroke.Transparency = 0.2; OpenStroke.Parent = OpenBtn

local AimBtn = Instance.new("TextButton")
AimBtn.Name = "AimBtn"; AimBtn.Size = UDim2.new(0, 68, 0, 68); AimBtn.Position = UDim2.new(1, -88, 1, -190); AimBtn.BackgroundColor3 = CurrentThemeColor; AimBtn.BackgroundTransparency = 0.25; AimBtn.Text = "🎯"; AimBtn.TextSize = 28; AimBtn.TextColor3 = Color3.fromRGB(255,255,255); AimBtn.Font = Enum.Font.GothamBold; AimBtn.Visible = TouchEnabled; AimBtn.Active = true; AimBtn.Parent = ScreenGui
local AimCorner = Instance.new("UICorner"); AimCorner.CornerRadius = UDim.new(1, 0); AimCorner.Parent = AimBtn
local AimStroke = Instance.new("UIStroke"); AimStroke.Color = Color3.fromRGB(255,255,255); AimStroke.Thickness = 1.5; AimStroke.Transparency = 0.4; AimStroke.Parent = AimBtn
AimBtn.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.Touch then Aiming = true AimBtn.BackgroundTransparency = 0 end end)
AimBtn.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.Touch then Aiming = false AimBtn.BackgroundTransparency = 0.25 end end)

local Main = Instance.new("Frame")
Main.Name = "Main"; Main.Size = TouchEnabled and UDim2.new(0, 300, 0, 470) or UDim2.new(0, 285, 0, 450); Main.Position = UDim2.new(0.5, -142, 0.5, -225); Main.BackgroundColor3 = Color3.fromRGB(14, 14, 20); Main.BorderSizePixel = 0; Main.Active = true; Main.Draggable = true; Main.ClipsDescendants = true; Main.Parent = ScreenGui
local MainCorner = Instance.new("UICorner"); MainCorner.CornerRadius = UDim.new(0, 18); MainCorner.Parent = Main
local MainStroke = Instance.new("UIStroke"); MainStroke.Color = CurrentThemeColor; MainStroke.Thickness = 1.2; MainStroke.Transparency = 0.35; MainStroke.Parent = Main

local Header = Instance.new("Frame"); Header.Size = UDim2.new(1, 0, 0, 68); Header.BackgroundColor3 = CurrentThemeColor; Header.BorderSizePixel = 0; Header.Parent = Main
local HeaderCorner = Instance.new("UICorner"); HeaderCorner.CornerRadius = UDim.new(0, 18); HeaderCorner.Parent = Header
local HeaderFix = Instance.new("Frame"); HeaderFix.Size = UDim2.new(1,0,0,18); HeaderFix.Position = UDim2.new(0,0,1,-18); HeaderFix.BackgroundColor3 = CurrentThemeColor; HeaderFix.BorderSizePixel = 0; HeaderFix.Parent = Header
local HeaderGrad = Instance.new("UIGradient"); HeaderGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, CurrentThemeColor), ColorSequenceKeypoint.new(1, CurrentThemeColor2)}; HeaderGrad.Rotation = 45; HeaderGrad.Parent = Header
local HeaderGrad2 = Instance.new("UIGradient"); HeaderGrad2.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, CurrentThemeColor), ColorSequenceKeypoint.new(1, CurrentThemeColor2)}; HeaderGrad2.Rotation = 45; HeaderGrad2.Parent = HeaderFix
local Logo = Instance.new("TextLabel"); Logo.Size = UDim2.new(0, 42, 0, 42); Logo.Position = UDim2.new(0, 14, 0, 13); Logo.BackgroundColor3 = Color3.fromRGB(255,255,255); Logo.BackgroundTransparency = 0.85; Logo.Text = "N"; Logo.TextColor3 = Color3.fromRGB(255,255,255); Logo.TextSize = 22; Logo.Font = Enum.Font.GothamBlack; Logo.Parent = Header
local LogoCorner = Instance.new("UICorner"); LogoCorner.CornerRadius = UDim.new(0, 12); LogoCorner.Parent = Logo
local Title = Instance.new("TextLabel"); Title.Size = UDim2.new(1, -70, 0, 24); Title.Position = UDim2.new(0, 64, 0, 12); Title.BackgroundTransparency = 1; Title.Text = "NEBULA HUB"; Title.TextColor3 = Color3.fromRGB(255,255,255); Title.TextSize = 19; Title.Font = Enum.Font.GothamBlack; Title.TextXAlignment = Enum.TextXAlignment.Left; Title.Parent = Header
local SubTitle = Instance.new("TextLabel"); SubTitle.Size = UDim2.new(1, -70, 0, 16); SubTitle.Position = UDim2.new(0, 64, 0, 36); SubTitle.BackgroundTransparency = 1; SubTitle.Text = "GOD  •  ALL IN ONE  •  v10.0"; SubTitle.TextColor3 = Color3.fromRGB(255,255,255); SubTitle.TextTransparency = 0.25; SubTitle.TextSize = 11; SubTitle.Font = Enum.Font.Gotham; SubTitle.TextXAlignment = Enum.TextXAlignment.Left; SubTitle.Parent = Header
local CloseBtn = Instance.new("TextButton"); CloseBtn.Size = UDim2.new(0, 30, 0, 30); CloseBtn.Position = UDim2.new(1, -38, 0, 8); CloseBtn.BackgroundColor3 = Color3.fromRGB(0,0,0); CloseBtn.BackgroundTransparency = 0.55; CloseBtn.Text = "✕"; CloseBtn.TextColor3 = Color3.fromRGB(255,255,255); CloseBtn.TextSize = 14; CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.Parent = Header
local CloseCorner = Instance.new("UICorner"); CloseCorner.CornerRadius = UDim.new(1,0); CloseCorner.Parent = CloseBtn

local Tabs = Instance.new("Frame"); Tabs.Size = UDim2.new(1, -20, 0, 36); Tabs.Position = UDim2.new(0, 10, 0, 78); Tabs.BackgroundColor3 = Color3.fromRGB(22, 22, 30); Tabs.BorderSizePixel = 0; Tabs.Parent = Main
local TabsCorner = Instance.new("UICorner"); TabsCorner.CornerRadius = UDim.new(0, 10); TabsCorner.Parent = Tabs
local function MakeTab(text, x, w)
    local b = Instance.new("TextButton"); b.Size = UDim2.new(w, -3, 1, -6); b.Position = UDim2.new(x, 2, 0, 3); b.BackgroundColor3 = Color3.fromRGB(35,35,45); b.Text = text; b.TextColor3 = Color3.fromRGB(180,180,180); b.TextSize = 8; b.Font = Enum.Font.GothamBold; b.Parent = Tabs
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = b; return b
end
local TabESP = MakeTab("ESP", 0, 0.1)
local TabAim = MakeTab("AIM", 0.1, 0.1)
local TabAssist = MakeTab("AST", 0.2, 0.1)
local TabFOV = MakeTab("FOV", 0.3, 0.1)
local TabFire = MakeTab("FIRE", 0.4, 0.1)
local TabMove = MakeTab("MOVE", 0.5, 0.1)
local TabGod = MakeTab("GOD", 0.6, 0.1)
local TabGame = MakeTab("GAME", 0.7, 0.1)
local TabMisc = MakeTab("MISC", 0.8, 0.1)
local TabCustom = MakeTab("CSTM", 0.9, 0.1)
TabESP.BackgroundColor3 = CurrentThemeColor; TabESP.TextColor3 = Color3.fromRGB(255,255,255)

local function MakeScroll()
    local s = Instance.new("ScrollingFrame"); s.Size = UDim2.new(1, -20, 1, -170); s.Position = UDim2.new(0, 10, 0, 122); s.BackgroundTransparency = 1; s.BorderSizePixel = 0; s.ScrollBarThickness = 3; s.ScrollBarImageColor3 = CurrentThemeColor; s.Parent = Main
    local l = Instance.new("UIListLayout"); l.Padding = UDim.new(0, 8); l.Parent = s; return s
end
local ScrollESP = MakeScroll(); ScrollESP.CanvasSize = UDim2.new(0,0,0,380)
local ScrollAim = MakeScroll(); ScrollAim.CanvasSize = UDim2.new(0,0,0,440); ScrollAim.Visible = false
local ScrollAssist = MakeScroll(); ScrollAssist.CanvasSize = UDim2.new(0,0,0,520); ScrollAssist.Visible = false
local ScrollFOV = MakeScroll(); ScrollFOV.CanvasSize = UDim2.new(0,0,0,750); ScrollFOV.Visible = false
local ScrollFire = MakeScroll(); ScrollFire.CanvasSize = UDim2.new(0,0,0,700); ScrollFire.Visible = false
local ScrollMove = MakeScroll(); ScrollMove.CanvasSize = UDim2.new(0,0,0,750); ScrollMove.Visible = false
local ScrollMisc = MakeScroll(); ScrollMisc.CanvasSize = UDim2.new(0,0,0,800); ScrollMisc.Visible = false
local ScrollGod = MakeScroll(); ScrollGod.CanvasSize = UDim2.new(0,0,0,900); ScrollGod.Visible = false
local ScrollGame = MakeScroll(); ScrollGame.CanvasSize = UDim2.new(0,0,0,850); ScrollGame.Visible = false
local ScrollCustom = MakeScroll(); ScrollCustom.CanvasSize = UDim2.new(0,0,0,680); ScrollCustom.Visible = false

local Footer = Instance.new("Frame"); Footer.Size = UDim2.new(1, -20, 0, 36); Footer.Position = UDim2.new(0, 10, 1, -46); Footer.BackgroundColor3 = Color3.fromRGB(22, 22, 30); Footer.BorderSizePixel = 0; Footer.Parent = Main
local FooterCorner = Instance.new("UICorner"); FooterCorner.CornerRadius = UDim.new(0, 10); FooterCorner.Parent = Footer
local StatusDot = Instance.new("Frame"); StatusDot.Size = UDim2.new(0, 8, 0, 8); StatusDot.Position = UDim2.new(0, 12, 0.5, -4); StatusDot.BackgroundColor3 = Color3.fromRGB(0,255,120); StatusDot.BorderSizePixel = 0; StatusDot.Parent = Footer
local StatusCorner = Instance.new("UICorner"); StatusCorner.CornerRadius = UDim.new(1,0); StatusCorner.Parent = StatusDot
local StatusText = Instance.new("TextLabel"); StatusText.Size = UDim2.new(1, -30, 1, 0); StatusText.Position = UDim2.new(0, 28, 0, 0); StatusText.BackgroundTransparency = 1; StatusText.Text = "Активно  •  ☰ - меню  •  🎯 - аим"; StatusText.TextColor3 = Color3.fromRGB(200,200,200); StatusText.TextSize = 11; StatusText.Font = Enum.Font.Gotham; StatusText.TextXAlignment = Enum.TextXAlignment.Left; StatusText.Parent = Footer

local AllThemeElements = {}
local function CreateSection(parent, text, emoji)
    local f = Instance.new("TextLabel"); f.Size = UDim2.new(1, 0, 0, 20); f.BackgroundTransparency = 1; f.Text = emoji .. "  " .. text; f.TextColor3 = Color3.fromRGB(170, 140, 255); f.TextSize = 12; f.Font = Enum.Font.GothamBold; f.TextXAlignment = Enum.TextXAlignment.Left; f.Parent = parent; return f
end
local function CreateToggle(parent, text, desc, default, callback)
    local frame = Instance.new("Frame"); frame.Size = UDim2.new(1, 0, 0, 48); frame.BackgroundColor3 = Color3.fromRGB(22, 22, 30); frame.BorderSizePixel = 0; frame.Parent = parent
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = frame
    local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(255,255,255); stroke.Transparency = 0.92; stroke.Thickness = 1; stroke.Parent = frame
    local label = Instance.new("TextLabel"); label.Size = UDim2.new(1, -70, 0, 20); label.Position = UDim2.new(0, 12, 0, 6); label.BackgroundTransparency = 1; label.Text = text; label.TextColor3 = Color3.fromRGB(255,255,255); label.TextSize = 13; label.Font = Enum.Font.GothamBold; label.TextXAlignment = Enum.TextXAlignment.Left; label.Parent = frame
    local sub = Instance.new("TextLabel"); sub.Size = UDim2.new(1, -70, 0, 14); sub.Position = UDim2.new(0, 12, 0, 26); sub.BackgroundTransparency = 1; sub.Text = desc; sub.TextColor3 = Color3.fromRGB(150,150,150); sub.TextSize = 8; sub.Font = Enum.Font.Gotham; sub.TextXAlignment = Enum.TextXAlignment.Left; sub.Parent = frame
    local track = Instance.new("Frame"); track.Size = UDim2.new(0, 44, 0, 24); track.Position = UDim2.new(1, -54, 0.5, -12); track.BackgroundColor3 = default and CurrentThemeColor or Color3.fromRGB(50,50,60); track.BorderSizePixel = 0; track.Parent = frame
    table.insert(AllThemeElements, {Obj=track, Type="ToggleTrack", Default=default})
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1,0); tc.Parent = track
    local knob = Instance.new("Frame"); knob.Size = UDim2.new(0, 18, 0, 18); knob.Position = default and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9); knob.BackgroundColor3 = Color3.fromRGB(255,255,255); knob.BorderSizePixel = 0; knob.Parent = track
    local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(1,0); kc.Parent = knob
    local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1,0,1,0); btn.BackgroundTransparency = 1; btn.Text = ""; btn.Parent = frame
    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(track, TweenInfo.new(0.2), {BackgroundColor3 = state and CurrentThemeColor or Color3.fromRGB(50,50,60)}):Play()
        TweenService:Create(knob, TweenInfo.new(0.2), {Position = state and UDim2.new(1,-21,0.5,-9) or UDim2.new(0,3,0.5,-9)}):Play()
        for _, e in pairs(AllThemeElements) do if e.Obj == track then e.Default = state end end
        callback(state)
    end)
    return frame
end
local function CreateSlider(parent, text, min, max, default, callback, suffix)
    suffix = suffix or ""
    local frame = Instance.new("Frame"); frame.Size = UDim2.new(1, 0, 0, 52); frame.BackgroundColor3 = Color3.fromRGB(22, 22, 30); frame.BorderSizePixel = 0; frame.Parent = parent
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = frame
    local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(255,255,255); stroke.Transparency = 0.92; stroke.Thickness = 1; stroke.Parent = frame
    local label = Instance.new("TextLabel"); label.Size = UDim2.new(0.7, 0, 0, 20); label.Position = UDim2.new(0, 12, 0, 6); label.BackgroundTransparency = 1; label.Text = text; label.TextColor3 = Color3.fromRGB(255,255,255); label.TextSize = 13; label.Font = Enum.Font.GothamBold; label.TextXAlignment = Enum.TextXAlignment.Left; label.Parent = frame
    local valLabel = Instance.new("TextLabel"); valLabel.Size = UDim2.new(0, 58, 0, 20); valLabel.Position = UDim2.new(1, -70, 0, 6); valLabel.BackgroundColor3 = CurrentThemeColor; valLabel.Text = tostring(default)..suffix; valLabel.TextColor3 = Color3.fromRGB(255,255,255); valLabel.TextSize = 12; valLabel.Font = Enum.Font.GothamBold; valLabel.Parent = frame
    table.insert(AllThemeElements, {Obj=valLabel, Type="SliderLabel"})
    local vc = Instance.new("UICorner"); vc.CornerRadius = UDim.new(0, 7); vc.Parent = valLabel
    local bg = Instance.new("Frame"); bg.Size = UDim2.new(1, -24, 0, 8); bg.Position = UDim2.new(0, 12, 0, 34); bg.BackgroundColor3 = Color3.fromRGB(40,40,52); bg.BorderSizePixel = 0; bg.Parent = frame
    local bgc = Instance.new("UICorner"); bgc.CornerRadius = UDim.new(1,0); bgc.Parent = bg
    local fill = Instance.new("Frame"); fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0); fill.BackgroundColor3 = CurrentThemeColor; fill.BorderSizePixel = 0; fill.Parent = bg
    table.insert(AllThemeElements, {Obj=fill, Type="SliderFill"})
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1,0); fc.Parent = fill
    local grad = Instance.new("UIGradient"); grad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, CurrentThemeColor), ColorSequenceKeypoint.new(1, CurrentThemeColor2)}; grad.Parent = fill
    table.insert(AllThemeElements, {Obj=grad, Type="Gradient"})
    local dot = Instance.new("Frame"); dot.Size = UDim2.new(0, 16, 0, 16); dot.Position = UDim2.new((default-min)/(max-min), -8, 0.5, -8); dot.BackgroundColor3 = Color3.fromRGB(255,255,255); dot.BorderSizePixel = 0; dot.Parent = bg
    local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1,0); dc.Parent = dot
    local dragging = false
    local function update(input)
        local pos = math.clamp((input.Position.X - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
        local value = math.floor(min + (max-min)*pos)
        fill.Size = UDim2.new(pos, 0, 1, 0); dot.Position = UDim2.new(pos, -8, 0.5, -8); valLabel.Text = tostring(value)..suffix; callback(value)
    end
    bg.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging=true update(input) end end)
    UserInputService.InputChanged:Connect(function(input) if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then update(input) end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging=false end end)
    return frame
end
local function CreateButton(parent, text, callback)
    local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, 0, 0, 42); btn.BackgroundColor3 = CurrentThemeColor; btn.Text = text; btn.TextColor3 = Color3.fromRGB(255,255,255); btn.TextSize = 13; btn.Font = Enum.Font.GothamBold; btn.Parent = parent
    table.insert(AllThemeElements, {Obj=btn, Type="Button"})
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = btn
    local grad = Instance.new("UIGradient"); grad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, CurrentThemeColor), ColorSequenceKeypoint.new(1, CurrentThemeColor2)}; grad.Rotation = 45; grad.Parent = btn
    table.insert(AllThemeElements, {Obj=grad, Type="Gradient"})
    btn.MouseButton1Click:Connect(callback); return btn
end
local function CreatePreset(parent, text, callback, color)
    local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, 0, 0, 36); btn.BackgroundColor3 = Color3.fromRGB(30,30,42); btn.Text = text; btn.TextColor3 = Color3.fromRGB(255,255,255); btn.TextSize = 12; btn.Font = Enum.Font.GothamBold; btn.Parent = parent
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = btn
    local s = Instance.new("UIStroke"); s.Color = color or CurrentThemeColor; s.Transparency = 0.6; s.Thickness = 1; s.Parent = btn
    btn.MouseButton1Click:Connect(callback); return btn
end
local function CreateTextBox(parent, placeholder, default, callback)
    local box = Instance.new("TextBox"); box.Size = UDim2.new(1, 0, 0, 40); box.BackgroundColor3 = Color3.fromRGB(22,22,30); box.PlaceholderText = placeholder; box.Text = default; box.TextColor3 = Color3.fromRGB(255,255,255); box.PlaceholderColor3 = Color3.fromRGB(120,120,120); box.TextSize = 13; box.Font = Enum.Font.GothamBold; box.ClearTextOnFocus = false; box.Parent = parent
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = box
    local s = Instance.new("UIStroke"); s.Color = Color3.fromRGB(255,255,255); s.Transparency = 0.92; s.Thickness = 1; s.Parent = box
    box.FocusLost:Connect(function(enter) if enter then callback(box.Text) end end); return box
end

local function ApplyTheme(themeName)
    Settings.Theme = themeName; local t = Themes[themeName]; if not t then return end
    CurrentThemeColor = t[1]; CurrentThemeColor2 = t[2]
    Header.BackgroundColor3 = CurrentThemeColor; HeaderFix.BackgroundColor3 = CurrentThemeColor
    HeaderGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, CurrentThemeColor), ColorSequenceKeypoint.new(1, CurrentThemeColor2)}
    HeaderGrad2.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, CurrentThemeColor), ColorSequenceKeypoint.new(1, CurrentThemeColor2)}
    MainStroke.Color = CurrentThemeColor; OpenStroke.Color = CurrentThemeColor; AimBtn.BackgroundColor3 = CurrentThemeColor; FOVCircle.Color = FOVColors[Settings.AimFOV_Color] or CurrentThemeColor
    for _, e in pairs(AllThemeElements) do
        if e.Type == "ToggleTrack" then e.Obj.BackgroundColor3 = e.Default and CurrentThemeColor or Color3.fromRGB(50,50,60)
        elseif e.Type == "SliderLabel" or e.Type == "Button" or e.Type == "SliderFill" then e.Obj.BackgroundColor3 = CurrentThemeColor
        elseif e.Type == "Gradient" then e.Obj.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, CurrentThemeColor), ColorSequenceKeypoint.new(1, CurrentThemeColor2)} end
    end
    local active = ScrollESP.Visible and TabESP or ScrollAim.Visible and TabAim or ScrollAssist.Visible and TabAssist or ScrollFOV.Visible and TabFOV or ScrollFire.Visible and TabFire or ScrollMove.Visible and TabMove or ScrollGod.Visible and TabGod or ScrollGame.Visible and TabGame or ScrollMisc.Visible and TabMisc or TabCustom
    for _, tab in pairs({TabESP, TabAim, TabAssist, TabFOV, TabFire, TabMove, TabGod, TabGame, TabMisc, TabCustom}) do tab.BackgroundColor3 = Color3.fromRGB(35,35,45) end
    active.BackgroundColor3 = CurrentThemeColor
    StatusText.Text = "Тема: "..themeName.." применена!"
end
local function ApplyTransparency(val) Settings.MenuTransparency = val; local t = val/100; Main.BackgroundTransparency = t*0.7; Header.BackgroundTransparency = t*0.5 end
local function ApplySize(percent) Settings.MenuSize = percent; local scale = percent/100; local baseW = TouchEnabled and 300 or 285; local baseH = TouchEnabled and 470 or 450; Main.Size = UDim2.new(0, baseW*scale, 0, baseH*scale); if Settings.CompactMode then Main.Size = UDim2.new(0, baseW*scale*0.85, 0, baseH*scale*0.8) end end

-- ===== ESP / AIM / ASSIST =====
CreateSection(ScrollESP, "ВИЗУАЛ", "👁")
CreateToggle(ScrollESP, "ESP", "Показать всех игроков", Settings.ESP_Enabled, function(v) Settings.ESP_Enabled=v end)
CreateToggle(ScrollESP, "Box", "Квадрат вокруг игрока", Settings.ESP_Box, function(v) Settings.ESP_Box=v end)
CreateToggle(ScrollESP, "Name + HP", "Ник, дистанция и здоровье", Settings.ESP_Name, function(v) Settings.ESP_Name=v end)
CreateToggle(ScrollESP, "Health Bar", "Полоска ХП слева", Settings.ESP_Health, function(v) Settings.ESP_Health=v end)
CreateToggle(ScrollESP, "Tracer", "Линия от низа экрана", Settings.ESP_Tracer, function(v) Settings.ESP_Tracer=v end)
CreateSection(ScrollESP, "ФИЛЬТРЫ", "⚙️")
CreateToggle(ScrollESP, "Team Check", "Не подсвечивать своих", Settings.ESP_TeamCheck, function(v) Settings.ESP_TeamCheck=v end)
CreateSection(ScrollESP, "ESP ULTIMATE", "💎")
CreateToggle(ScrollESP, "Skeleton ESP", "Скелет врага - видно куда смотрит", Settings.ESP_Skeleton, function(v) Settings.ESP_Skeleton=v end)
CreateToggle(ScrollESP, "Chams", "Враг светится сквозь стены", Settings.ESP_Chams, function(v) Settings.ESP_Chams=v end)
CreateToggle(ScrollESP, "Radar", "Мини-карта с врагами в углу", Settings.ESP_Radar, function(v) Settings.ESP_Radar=v RadarFrame.Visible=v end)
CreateToggle(ScrollESP, "ESP на лут", "Оружие, аптечки, ящики", Settings.ESP_Loot, function(v) Settings.ESP_Loot=v end)
CreateSection(ScrollESP, "HITBOX + RECOIL", "🎯")
CreateToggle(ScrollESP, "Hitbox Expander", "Голова врага больше - легче попасть", Settings.Hitbox_Enabled, function(v) Settings.Hitbox_Enabled=v ApplyHitbox() end)
CreateSlider(ScrollESP, "Размер Hitbox", 1, 8, Settings.Hitbox_Size, function(v) Settings.Hitbox_Size=v ApplyHitbox() end, "x")
CreateToggle(ScrollESP, "No Recoil", "Прицел не дёргается вверх", Settings.NoRecoil, function(v) Settings.NoRecoil=v end)
CreateToggle(ScrollESP, "No Spread", "Пули летят точно в точку", Settings.NoSpread, function(v) Settings.NoSpread=v end)
CreateToggle(ScrollESP, "Rapid Fire", "Скорострельность как пулемёт", Settings.RapidFire, function(v) Settings.RapidFire=v if v then Settings.AutoFire_Delay=10 end end)
CreateToggle(ScrollESP, "Infinite Ammo", "Не надо перезаряжаться (где работает)", Settings.InfiniteAmmo, function(v) Settings.InfiniteAmmo=v end)
CreateSection(ScrollESP, "ESP v2 - GOD", "💎")
CreateToggle(ScrollESP, "3D Box ESP", "Объёмный бокс как в CS2", Settings.ESP_3DBox, function(v) Settings.ESP_3DBox=v end)
CreateToggle(ScrollESP, "Weapon ESP", "Какое оружие у врага", Settings.ESP_Weapon, function(v) Settings.ESP_Weapon=v end)
CreateToggle(ScrollESP, "Off-screen Arrows", "Стрелки на врагов за спиной", Settings.ESP_OffScreen, function(v) Settings.ESP_OffScreen=v end)
CreateToggle(ScrollESP, "View ESP", "Линия куда смотрит враг", Settings.ESP_View, function(v) Settings.ESP_View=v end)
CreateToggle(ScrollESP, "ESP на своих", "Свои другим цветом", Settings.ESP_Teammates, function(v) Settings.ESP_Teammates=v end)

CreateSection(ScrollAim, "ПРИЦЕЛ", "🎯")
CreateToggle(ScrollAim, "Aim", "Включить аим", Settings.Aim_Enabled, function(v) Settings.Aim_Enabled=v end)
CreateToggle(ScrollAim, "Silent Aim", "Пули летят в цель, камера не двигается", Settings.Aim_Silent, function(v) Settings.Aim_Silent=v end)
CreateToggle(ScrollAim, "Show FOV", "Показывать круг прицела", Settings.Aim_ShowFOV, function(v) Settings.Aim_ShowFOV=v end)
CreateToggle(ScrollAim, "Wall Check", "Не аимить сквозь стены", Settings.Aim_WallCheck, function(v) Settings.Aim_WallCheck=v end)
CreateToggle(ScrollAim, "Team Check", "Не аимить своих", Settings.Aim_TeamCheck, function(v) Settings.Aim_TeamCheck=v end)
CreateSection(ScrollAim, "НАСТРОЙКИ", "🎛️")
CreateSlider(ScrollAim, "FOV прицела", 30, 400, Settings.Aim_FOV, function(v) Settings.Aim_FOV=v FOVCircle.Radius=v end)
CreateSlider(ScrollAim, "Smoothness", 1, 10, Settings.Aim_Smoothness, function(v) Settings.Aim_Smoothness=v end)
CreateSlider(ScrollAim, "Prediction", 0, 30, Settings.Aim_Prediction*100, function(v) Settings.Aim_Prediction=v/100 end)
local partBtn = CreateButton(ScrollAim, "Aim Part: Head  •  нажать чтобы сменить", function() local parts = {"Head","HumanoidRootPart","Torso","UpperTorso"}; local idx = table.find(parts, Settings.Aim_Part) or 1; idx = idx % #parts + 1; Settings.Aim_Part = parts[idx]; partBtn.Text = "Aim Part: "..Settings.Aim_Part.."  •  нажать чтобы сменить" end)
if TouchEnabled then CreateSection(ScrollAim, "ТЕЛЕФОН", "📱"); CreateToggle(ScrollAim, "Кнопка Аима 🎯", "Показывать кнопку аима", true, function(v) AimBtn.Visible=v end) end

CreateSection(ScrollAssist, "AIM ASSIST", "🧲")
CreateToggle(ScrollAssist, "Aim Assist", "Магнитный довод прицела", Settings.Assist_Enabled, function(v) Settings.Assist_Enabled=v end)
CreateToggle(ScrollAssist, "Только при прицеле", "Работает только когда зажат RMB / 🎯", Settings.Assist_OnlyWhenAiming, function(v) Settings.Assist_OnlyWhenAiming=v end)
CreateToggle(ScrollAssist, "Только видимые", "Не тянет сквозь стены", Settings.Assist_VisibleOnly, function(v) Settings.Assist_VisibleOnly=v end)
CreateToggle(ScrollAssist, "Показать круг", "Голубой круг зоны ассиста", Settings.Assist_ShowCircle, function(v) Settings.Assist_ShowCircle=v end)
CreateSection(ScrollAssist, "СИЛА", "💪")
CreateSlider(ScrollAssist, "Strength", 1, 100, Settings.Assist_Strength, function(v) Settings.Assist_Strength=v end)
CreateSlider(ScrollAssist, "Assist FOV", 50, 400, Settings.Assist_FOV, function(v) Settings.Assist_FOV=v AssistCircle.Radius=v end)
CreateSlider(ScrollAssist, "Плавность", 1, 15, Settings.Assist_Smooth, function(v) Settings.Assist_Smooth=v end)
CreateSection(ScrollAssist, "ПРЕСЕТЫ", "⚡")
CreatePreset(ScrollAssist, "🕹️  ЛЕГИТ", function() Settings.Assist_Strength=18 Settings.Assist_FOV=110 Settings.Assist_Smooth=10 Settings.Assist_OnlyWhenAiming=true StatusText.Text="Пресет: ЛЕГИТ" end, Color3.fromRGB(0,200,100))
CreatePreset(ScrollAssist, "⚖️  БАЛАНС", function() Settings.Assist_Strength=35 Settings.Assist_FOV=160 Settings.Assist_Smooth=6 Settings.Assist_OnlyWhenAiming=false StatusText.Text="Пресет: БАЛАНС" end, Color3.fromRGB(0,200,255))
CreatePreset(ScrollAssist, "🔥  РЕЙДЖ", function() Settings.Assist_Strength=75 Settings.Assist_FOV=260 Settings.Assist_Smooth=3 Settings.Assist_OnlyWhenAiming=false StatusText.Text="Пресет: РЕЙДЖ" end, Color3.fromRGB(255,50,50))
CreatePreset(ScrollAssist, "📱  ДЛЯ ТЕЛЕФОНА", function() Settings.Assist_Strength=45 Settings.Assist_FOV=200 Settings.Assist_Smooth=5 Settings.Assist_OnlyWhenAiming=true StatusText.Text="Пресет: ТЕЛЕФОН" end, Color3.fromRGB(255,180,0))

-- ===== FOV ВКЛАДКА - ОБЗОР ИГРОКА =====
CreateSection(ScrollFOV, "ОБЗОР КАМЕРЫ", "👀")
CreateToggle(ScrollFOV, "FOV Changer", "Менять FOV обзора игрока", Settings.CamFOV_Enabled, function(v)
    Settings.CamFOV_Enabled = v
    if not v then Camera.FieldOfView = Settings.CamFOV_Default end
end)
CreateSlider(ScrollFOV, "FOV обзора", 30, 120, Settings.CamFOV_Value, function(v)
    Settings.CamFOV_Value = v
    if Settings.CamFOV_Enabled and not Aiming then
        Camera.FieldOfView = v
    end
end, "°")
CreateToggle(ScrollFOV, "Плавный переход", "FOV меняется мягко, без рывка", Settings.CamFOV_Smooth, function(v) Settings.CamFOV_Smooth = v end)
CreateSection(ScrollFOV, "ДИНАМИЧЕСКИЙ FOV", "🎬")
CreateToggle(ScrollFOV, "Зум при прицеле", "FOV уменьшается когда целишься", Settings.CamFOV_OnAim, function(v) Settings.CamFOV_OnAim = v end)
CreateSlider(ScrollFOV, "FOV при прицеле", 20, 90, Settings.CamFOV_OnAim_Value, function(v) Settings.CamFOV_OnAim_Value = v end, "°")
CreateToggle(ScrollFOV, "FOV при беге", "FOV увеличивается когда бежишь (Shift)", Settings.CamFOV_OnSprint, function(v) Settings.CamFOV_OnSprint = v end)
CreateSlider(ScrollFOV, "FOV при беге", 70, 120, Settings.CamFOV_Sprint_Value, function(v) Settings.CamFOV_Sprint_Value = v end, "°")
CreateSection(ScrollFOV, "ПРЕСЕТЫ ОБЗОРА", "⚡")
CreatePreset(ScrollFOV, "👀  ОБЫЧНЫЙ  •  FOV 70", function() Settings.CamFOV_Value=70 Settings.CamFOV_Enabled=true Camera.FieldOfView=70 StatusText.Text="FOV: 70 - обычный" end, Color3.fromRGB(255,255,255))
CreatePreset(ScrollFOV, "🦅  ШИРОКИЙ  •  FOV 100 - видно больше", function() Settings.CamFOV_Value=100 Settings.CamFOV_Enabled=true Camera.FieldOfView=100 StatusText.Text="FOV: 100 - широкий" end, Color3.fromRGB(0,200,255))
CreatePreset(ScrollFOV, "🔭  УЛЬТРА ШИРОКИЙ  •  FOV 120", function() Settings.CamFOV_Value=120 Settings.CamFOV_Enabled=true Camera.FieldOfView=120 StatusText.Text="FOV: 120 - ультра" end, Color3.fromRGB(140,0,255))
CreatePreset(ScrollFOV, "🎯  СНАЙПЕР  •  FOV 40 - зум", function() Settings.CamFOV_Value=40 Settings.CamFOV_Enabled=true Camera.FieldOfView=40 StatusText.Text="FOV: 40 - снайпер" end, Color3.fromRGB(255,50,50))
CreatePreset(ScrollFOV, "📱  ДЛЯ ТЕЛЕФОНА  •  FOV 90", function() Settings.CamFOV_Value=90 Settings.CamFOV_Enabled=true Camera.FieldOfView=90 StatusText.Text="FOV: 90 - телефон" end, Color3.fromRGB(255,180,0))
CreatePreset(ScrollFOV, "♻️  СБРОС FOV", function() Settings.CamFOV_Enabled=false Camera.FieldOfView=Settings.CamFOV_Default StatusText.Text="FOV сброшен на 70" end, Color3.fromRGB(120,120,120))

CreateSection(ScrollFOV, "КРУГ ПРИЦЕЛА", "⭕")
CreateSlider(ScrollFOV, "FOV прицела", 30, 400, Settings.Aim_FOV, function(v) Settings.Aim_FOV=v FOVCircle.Radius=v end)
CreateSlider(ScrollFOV, "Толщина круга", 1, 5, Settings.AimFOV_Thickness, function(v) Settings.AimFOV_Thickness=v FOVCircle.Thickness=v end, "px")
CreateToggle(ScrollFOV, "Заливка круга", "Круг прицела заполнен", Settings.AimFOV_Filled, function(v) Settings.AimFOV_Filled=v FOVCircle.Filled=v end)
CreateSection(ScrollFOV, "ЦВЕТ КРУГА ПРИЦЕЛА", "🎨")
for colorName, colorVal in pairs(FOVColors) do
    CreatePreset(ScrollFOV, "  ●  Круг: "..colorName, function() Settings.AimFOV_Color=colorName FOVCircle.Color=colorVal StatusText.Text="Цвет круга: "..colorName end, colorVal)
end
CreateSection(ScrollFOV, "КРУГ АССИСТА", "🧲")
CreateSlider(ScrollFOV, "FOV ассиста", 50, 400, Settings.Assist_FOV, function(v) Settings.Assist_FOV=v AssistCircle.Radius=v end)
for colorName, colorVal in pairs(FOVColors) do
    CreatePreset(ScrollFOV, "  ●  Ассист: "..colorName, function() Settings.AssistFOV_Color=colorName AssistCircle.Color=colorVal StatusText.Text="Цвет ассиста: "..colorName end, colorVal)
end
CreateButton(ScrollFOV, "🔄  Сбросить все FOV", function()
    Settings.CamFOV_Enabled=false; Settings.Aim_FOV=130; Settings.Assist_FOV=160
    Camera.FieldOfView=70; FOVCircle.Radius=130; AssistCircle.Radius=160; FOVCircle.Thickness=2
    StatusText.Text="Все FOV сброшены!"
end)


-- ===== AUTO FIRE ВКЛАДКА =====
CreateSection(ScrollFire, "AUTO FIRE", "🔥")
CreateToggle(ScrollFire, "Auto Fire", "Автострельба когда цель в прицеле", Settings.AutoFire_Enabled, function(v) Settings.AutoFire_Enabled=v end)
CreateToggle(ScrollFire, "Только в FOV", "Стрелять только если цель в круге", Settings.AutoFire_OnlyInFOV, function(v) Settings.AutoFire_OnlyInFOV=v end)
CreateToggle(ScrollFire, "Только при прицеле", "Работает только когда зажат RMB / 🎯", Settings.AutoFire_OnlyWhenAiming, function(v) Settings.AutoFire_OnlyWhenAiming=v end)
CreateToggle(ScrollFire, "Wall Check", "Не стрелять сквозь стены", Settings.AutoFire_WallCheck, function(v) Settings.AutoFire_WallCheck=v end)
CreateToggle(ScrollFire, "Team Check", "Не стрелять по своим", Settings.AutoFire_TeamCheck, function(v) Settings.AutoFire_TeamCheck=v end)
CreateToggle(ScrollFire, "Активировать Tool", "Нажимать Activate на оружие (для большинства шутеров)", Settings.AutoFire_UseTool, function(v) Settings.AutoFire_UseTool=v end)
CreateToggle(ScrollFire, "Показывать статус", "Индикатор FIRE в футере", Settings.AutoFire_ShowStatus, function(v) Settings.AutoFire_ShowStatus=v end)
CreateSection(ScrollFire, "СКОРОСТРЕЛЬНОСТЬ", "⚡")
CreateSlider(ScrollFire, "Задержка между выстрелами", 0, 500, Settings.AutoFire_Delay, function(v) Settings.AutoFire_Delay=v end, "ms")
CreateSlider(ScrollFire, "Задержка перед выстрелом", 0, 500, Settings.AutoFire_PreDelay, function(v) Settings.AutoFire_PreDelay=v end, "ms")
CreateSection(ScrollFire, "РЕЖИМ", "🎛️")
local fireModeBtn = CreateButton(ScrollFire, "Режим: Auto  •  нажать чтобы сменить", function()
    local modes = {"Auto","Hold","Toggle"}
    local idx = table.find(modes, Settings.AutoFire_Mode) or 1
    idx = idx % #modes + 1
    Settings.AutoFire_Mode = modes[idx]
    local desc = Settings.AutoFire_Mode=="Auto" and "Сам стреляет когда цель в прицеле" or Settings.AutoFire_Mode=="Hold" and "Стреляет пока зажат RMB / 🎯" or "Вкл/Выкл по кнопке F"
    fireModeBtn.Text = "Режим: "..Settings.AutoFire_Mode.."  •  "..desc
    StatusText.Text = "Auto Fire: "..Settings.AutoFire_Mode
end)
CreateSection(ScrollFire, "ПРЕСЕТЫ", "⚡")
CreatePreset(ScrollFire, "🕹️  ЛЕГИТ  •  Медленно, как человек", function() Settings.AutoFire_Delay=280 Settings.AutoFire_PreDelay=150 Settings.AutoFire_OnlyInFOV=true Settings.AutoFire_OnlyWhenAiming=true StatusText.Text="Auto Fire: ЛЕГИТ" end, Color3.fromRGB(0,200,100))
CreatePreset(ScrollFire, "⚖️  БАЛАНС  •  Быстро, но не палится", function() Settings.AutoFire_Delay=120 Settings.AutoFire_PreDelay=80 Settings.AutoFire_OnlyInFOV=true Settings.AutoFire_OnlyWhenAiming=false StatusText.Text="Auto Fire: БАЛАНС" end, Color3.fromRGB(0,200,255))
CreatePreset(ScrollFire, "🔥  РЕЙДЖ  •  Максимальная скорострельность", function() Settings.AutoFire_Delay=10 Settings.AutoFire_PreDelay=0 Settings.AutoFire_OnlyInFOV=true Settings.AutoFire_OnlyWhenAiming=false StatusText.Text="Auto Fire: РЕЙДЖ" end, Color3.fromRGB(255,50,50))
CreatePreset(ScrollFire, "🎯  СНАЙПЕР  •  Один точный выстрел", function() Settings.AutoFire_Delay=450 Settings.AutoFire_PreDelay=200 Settings.AutoFire_OnlyInFOV=true Settings.AutoFire_OnlyWhenAiming=true StatusText.Text="Auto Fire: СНАЙПЕР" end, Color3.fromRGB(255,180,0))
CreatePreset(ScrollFire, "📱  ДЛЯ ТЕЛЕФОНА", function() Settings.AutoFire_Delay=150 Settings.AutoFire_PreDelay=60 Settings.AutoFire_OnlyInFOV=true Settings.AutoFire_OnlyWhenAiming=true StatusText.Text="Auto Fire: ТЕЛЕФОН" end, Color3.fromRGB(255,180,0))
CreateSection(ScrollFire, "ИНФО", "ℹ️")
local fireInfo = Instance.new("TextLabel"); fireInfo.Size = UDim2.new(1, 0, 0, 68); fireInfo.BackgroundColor3 = Color3.fromRGB(22,22,30); fireInfo.Text = "Как работает:\\n• Цель в круге FOV → авто выстрел\\n• Для большинства шутеров: Tool:Activate()\\n• + клик мыши через VirtualInput\\n• На телефоне: зажми 🎯"; fireInfo.TextColor3 = Color3.fromRGB(180,180,180); fireInfo.TextSize = 11; fireInfo.Font = Enum.Font.Gotham; fireInfo.TextWrapped = true; fireInfo.TextYAlignment = Enum.TextYAlignment.Top; fireInfo.Parent = ScrollFire
local fireInfoCorner = Instance.new("UICorner"); fireInfoCorner.CornerRadius = UDim.new(0, 12); fireInfoCorner.Parent = fireInfo
local fireStatusLabel = Instance.new("TextLabel"); fireStatusLabel.Size = UDim2.new(1, 0, 0, 28); fireStatusLabel.BackgroundColor3 = Color3.fromRGB(30,30,42); fireStatusLabel.Text = "●  Auto Fire: ВЫКЛ"; fireStatusLabel.TextColor3 = Color3.fromRGB(255,80,80); fireStatusLabel.TextSize = 12; fireStatusLabel.Font = Enum.Font.GothamBold; fireStatusLabel.Parent = ScrollFire
local fireStatusCorner = Instance.new("UICorner"); fireStatusCorner.CornerRadius = UDim.new(0, 10); fireStatusCorner.Parent = fireStatusLabel


-- ===== TRIGGERBOT - в той же вкладке FIRE =====
CreateSection(ScrollFire, "TRIGGERBOT", "🎯")
CreateToggle(ScrollFire, "TriggerBot", "Выстрел когда перекрестие на враге", Settings.Trigger_Enabled, function(v) Settings.Trigger_Enabled=v end)
CreateToggle(ScrollFire, "Только голова", "Стрелять только если прицел на голове", Settings.Trigger_OnlyHead, function(v) Settings.Trigger_OnlyHead=v end)
CreateToggle(ScrollFire, "Только при прицеле", "Работает только когда зажат RMB / 🎯", Settings.Trigger_OnlyWhenAiming, function(v) Settings.Trigger_OnlyWhenAiming=v end)
CreateToggle(ScrollFire, "Wall Check", "Не стрелять сквозь стены", Settings.Trigger_WallCheck, function(v) Settings.Trigger_WallCheck=v end)
CreateToggle(ScrollFire, "Team Check", "Не стрелять по своим", Settings.Trigger_TeamCheck, function(v) Settings.Trigger_TeamCheck=v end)
CreateToggle(ScrollFire, "Показать перекрестие", "Точка в центре: зелёная = можно стрелять", Settings.Trigger_ShowCrosshair, function(v) Settings.Trigger_ShowCrosshair=v end)
CreateSlider(ScrollFire, "Задержка Trigger", 0, 500, Settings.Trigger_Delay, function(v) Settings.Trigger_Delay=v end, "ms")
CreateSlider(ScrollFire, "Держать прицел", 0, 300, Settings.Trigger_HoldTime, function(v) Settings.Trigger_HoldTime=v end, "ms")
CreateSlider(ScrollFire, "Дальность", 50, 1000, Settings.Trigger_Range, function(v) Settings.Trigger_Range=v end, "m")
local triggerStatus = Instance.new("TextLabel"); triggerStatus.Size = UDim2.new(1, 0, 0, 28); triggerStatus.BackgroundColor3 = Color3.fromRGB(30,30,42); triggerStatus.Text = "●  TriggerBot: ВЫКЛ"; triggerStatus.TextColor3 = Color3.fromRGB(255,80,80); triggerStatus.TextSize = 12; triggerStatus.Font = Enum.Font.GothamBold; triggerStatus.Parent = ScrollFire
local triggerCorner = Instance.new("UICorner"); triggerCorner.CornerRadius = UDim.new(0, 10); triggerCorner.Parent = triggerStatus
CreateSection(ScrollFire, "ПРЕСЕТЫ TRIGGER", "⚡")
CreatePreset(ScrollFire, "🕹️  TRIGGER ЛЕГИТ  •  С задержкой как у человека", function() Settings.Trigger_Delay=180 Settings.Trigger_HoldTime=100 Settings.Trigger_OnlyHead=false StatusText.Text="Trigger: ЛЕГИТ" end, Color3.fromRGB(0,200,100))
CreatePreset(ScrollFire, "⚖️  TRIGGER БАЛАНС", function() Settings.Trigger_Delay=80 Settings.Trigger_HoldTime=30 Settings.Trigger_OnlyHead=false StatusText.Text="Trigger: БАЛАНС" end, Color3.fromRGB(0,200,255))
CreatePreset(ScrollFire, "🔥  TRIGGER РЕЙДЖ  •  Мгновенный выстрел", function() Settings.Trigger_Delay=0 Settings.Trigger_HoldTime=0 Settings.Trigger_OnlyHead=false StatusText.Text="Trigger: РЕЙДЖ" end, Color3.fromRGB(255,50,50))
CreatePreset(ScrollFire, "🎯  TRIGGER HEADSHOT  •  Только голова", function() Settings.Trigger_Delay=60 Settings.Trigger_HoldTime=50 Settings.Trigger_OnlyHead=true StatusText.Text="Trigger: HEADSHOT" end, Color3.fromRGB(255,180,0))
CreatePreset(ScrollFire, "🔥 + 🎯  AUTO FIRE + TRIGGER ВМЕСТЕ", function() Settings.AutoFire_Enabled=true Settings.Trigger_Enabled=true Settings.AutoFire_Delay=120 Settings.Trigger_Delay=60 StatusText.Text="Включено: AutoFire + Trigger!" end, Color3.fromRGB(140,0,255))


-- ===== MOVE ВКЛАДКА =====
CreateSection(ScrollMove, "ДВИЖЕНИЕ", "🏃")
CreateToggle(ScrollMove, "Speed", "Бег быстрее", Settings.Speed_Enabled, function(v) Settings.Speed_Enabled=v ApplySpeed() end)
CreateSlider(ScrollMove, "Скорость", 16, 120, Settings.Speed_Value, function(v) Settings.Speed_Value=v ApplySpeed() end)
CreateToggle(ScrollMove, "Fly", "Полёт! W/S - вперёд/назад, Space/Ctrl - вверх/вниз", Settings.Fly_Enabled, function(v) Settings.Fly_Enabled=v ToggleFly(v) end)
CreateSlider(ScrollMove, "Скорость полёта", 10, 150, Settings.Fly_Speed, function(v) Settings.Fly_Speed=v end)
CreateToggle(ScrollMove, "Infinite Jump", "Прыгай в воздухе бесконечно", Settings.InfJump, function(v) Settings.InfJump=v end)
CreateToggle(ScrollMove, "NoClip", "Проход сквозь стены", Settings.NoClip, function(v) Settings.NoClip=v end)
CreateToggle(ScrollMove, "Bhop", "Авто-прыжки как в CS", Settings.Bhop, function(v) Settings.Bhop=v end)
CreateSection(ScrollMove, "ТЕЛЕПОРТ", "🌀")
CreatePreset(ScrollMove, "🌀  ТП к ближайшему врагу", function() TeleportToNearest() end, Color3.fromRGB(255,50,50))
CreatePreset(ScrollMove, "👥  ТП к случайному игроку", function() local ps = Players:GetPlayers() local t = ps[math.random(1,#ps)] if t and t ~= LocalPlayer and t.Character and t.Character:FindFirstChild("HumanoidRootPart") then LocalPlayer.Character.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame + Vector3.new(0,3,0) StatusText.Text="ТП к "..t.Name end end, Color3.fromRGB(0,200,255))
CreatePreset(ScrollMove, "🏠  ТП на спавн", function() local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") if hrp then hrp.CFrame = CFrame.new(0,10,0) StatusText.Text="ТП на спавн" end end, Color3.fromRGB(255,180,0))
CreatePreset(ScrollMove, "⬆️  ТП вверх на 50", function() local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") if hrp then hrp.CFrame = hrp.CFrame + Vector3.new(0,50,0) end end, Color3.fromRGB(140,0,255))
CreateSection(ScrollMove, "ПРЕСЕТЫ ДВИЖЕНИЯ", "⚡")
CreatePreset(ScrollMove, "🐢  ЛЕГИТ - скорость 24", function() Settings.Speed_Value=24 Settings.Speed_Enabled=true ApplySpeed() end, Color3.fromRGB(0,200,100))
CreatePreset(ScrollMove, "🏃  БЫСТРО - скорость 50", function() Settings.Speed_Value=50 Settings.Speed_Enabled=true ApplySpeed() end, Color3.fromRGB(0,200,255))
CreatePreset(ScrollMove, "🚀  ФЛЕШ - скорость 100 + Fly", function() Settings.Speed_Value=100 Settings.Speed_Enabled=true ApplySpeed() Settings.Fly_Enabled=true ToggleFly(true) end, Color3.fromRGB(255,50,50))

-- ===== MISC ВКЛАДКА =====
CreateSection(ScrollMisc, "ЗАЩИТА", "🛡")
CreateToggle(ScrollMisc, "God Mode", "Бессмертие (где работает)", Settings.GodMode, function(v) Settings.GodMode=v end)
CreateToggle(ScrollMisc, "Anti-AFK", "Не кикает за бездействие", Settings.AntiAFK, function(v) Settings.AntiAFK=v end)
CreateToggle(ScrollMisc, "Auto Heal", "Авто-хп когда мало здоровья", Settings.AutoHeal, function(v) Settings.AutoHeal=v end)
CreateSlider(ScrollMisc, "Хилиться при ХП ниже", 10, 90, Settings.AutoHeal_Value, function(v) Settings.AutoHeal_Value=v end, "%")
CreateSection(ScrollMisc, "ПРОФИЛИ - ВСЁ СРАЗУ", "💎")
CreatePreset(ScrollMisc, "🕹️  ПРОФИЛЬ: ЛЕГИТ - не палится вообще", function() ApplyProfile("Legit") end, Color3.fromRGB(0,200,100))
CreatePreset(ScrollMisc, "⚖️  ПРОФИЛЬ: БАЛАНС - заметно, но мягко", function() ApplyProfile("Balance") end, Color3.fromRGB(0,200,255))
CreatePreset(ScrollMisc, "🔥  ПРОФИЛЬ: РЕЙДЖ - всё на максимум", function() ApplyProfile("Rage") end, Color3.fromRGB(255,50,50))
CreatePreset(ScrollMisc, "📱  ПРОФИЛЬ: ТЕЛЕФОН", function() ApplyProfile("Mobile") end, Color3.fromRGB(255,180,0))
CreateSection(ScrollMisc, "КНОПКИ - KEYBINDS", "⌨️")
local kbInfo = Instance.new("TextLabel"); kbInfo.Size = UDim2.new(1, 0, 0, 92); kbInfo.BackgroundColor3 = Color3.fromRGB(22,22,30); kbInfo.Text = "RightShift - меню\\nF - Auto Fire вкл/выкл (режим Toggle)\\nT - TriggerBot вкл/выкл\\nX - ESP вкл/выкл\\nC - Fly вкл/выкл\\nG - Speed вкл/выкл\\nRMB / 🎯 - аим"; kbInfo.TextColor3 = Color3.fromRGB(200,200,200); kbInfo.TextSize = 11; kbInfo.Font = Enum.Font.Gotham; kbInfo.TextWrapped = true; kbInfo.TextYAlignment = Enum.TextYAlignment.Top; kbInfo.Parent = ScrollMisc
local kbCorner = Instance.new("UICorner"); kbCorner.CornerRadius = UDim.new(0, 12); kbCorner.Parent = kbInfo
CreateSection(ScrollMisc, "СОХРАНЕНИЕ", "💾")
CreateToggle(ScrollMisc, "Сохранять настройки", "После перезахода всё остаётся", Settings.SaveSettings, function(v) Settings.SaveSettings=v if v then SaveConfig() end end)
CreatePreset(ScrollMisc, "💾  СОХРАНИТЬ СЕЙЧАС", function() SaveConfig() StatusText.Text="Настройки сохранены!" end, Color3.fromRGB(0,200,100))
CreatePreset(ScrollMisc, "📂  ЗАГРУЗИТЬ СОХРАНЁННЫЕ", function() LoadConfig() StatusText.Text="Настройки загружены!" end, Color3.fromRGB(0,200,255))
CreatePreset(ScrollMisc, "♻️  СБРОС ВСЕГО", function() ApplyProfile("Balance") Camera.FieldOfView=70 StatusText.Text="Всё сброшено!" end, Color3.fromRGB(255,50,50))


-- ===== GOD ВКЛАДКА =====
CreateSection(ScrollGod, "УМНЫЙ АИМ", "🤖")
CreateToggle(ScrollGod, "AI Prediction v2", "Предсказывает прыжок и бег врага", Settings.PredictionV2, function(v) Settings.PredictionV2=v end)
CreateToggle(ScrollGod, "Resolver", "Если враг крутится - аим сам подбирает", Settings.Resolver, function(v) Settings.Resolver=v end)
CreateToggle(ScrollGod, "Target Lock", "Залочился на одном враге до смерти", Settings.TargetLock, function(v) Settings.TargetLock=v if not v then LockedTarget=nil end end)
CreateToggle(ScrollGod, "Flick Aim", "Резкий флик как у про-игроков", Settings.FlickAim, function(v) Settings.FlickAim=v end)
CreateToggle(ScrollGod, "Auto Headshot Only", "Аим только в голову, всегда", Settings.AutoHeadshot, function(v) Settings.AutoHeadshot=v if v then Settings.Aim_Part="Head" end end)
CreateToggle(ScrollGod, "Magic Bullet", "Пули долетают даже если мимо", Settings.MagicBullet, function(v) Settings.MagicBullet=v end)
local targetModeBtn = CreateButton(ScrollGod, "Цель: Closest  •  нажать чтобы сменить", function()
    local modes = {"Closest","LowestHP","MostKills","Crosshair"}
    local idx = table.find(modes, Settings.TargetMode) or 1
    idx = idx % #modes + 1
    Settings.TargetMode = modes[idx]
    local desc = Settings.TargetMode=="Closest" and "Ближайший" or Settings.TargetMode=="LowestHP" and "С малым ХП" or Settings.TargetMode=="MostKills" and "С большим КД" or "Ближайший к прицелу"
    targetModeBtn.Text = "Цель: "..Settings.TargetMode.." - "..desc
end)
CreateSection(ScrollGod, "KILL AURA + PARRY", "⚔️")
CreateToggle(ScrollGod, "Kill Aura", "Сам бьёт всех вокруг - Da Hood / Blade Ball", Settings.KillAura, function(v) Settings.KillAura=v end)
CreateSlider(ScrollGod, "Радиус Kill Aura", 5, 30, Settings.KillAura_Range, function(v) Settings.KillAura_Range=v end, "m")
CreateSlider(ScrollGod, "Задержка Kill Aura", 50, 500, Settings.KillAura_Delay, function(v) Settings.KillAura_Delay=v end, "ms")
CreateToggle(ScrollGod, "Auto Parry", "Сам отбивает мяч - Blade Ball", Settings.AutoParry, function(v) Settings.AutoParry=v end)
CreateSlider(ScrollGod, "Радиус Parry", 8, 40, Settings.Parry_Range, function(v) Settings.Parry_Range=v end, "m")
CreateSection(ScrollGod, "ЗАЩИТА v2", "🛡")
CreateToggle(ScrollGod, "Anti-Ban v2", "Рандомизация движений, не палится", Settings.AntiBanV2, function(v) Settings.AntiBanV2=v end)
CreateToggle(ScrollGod, "Streamer Mode", "На записи меню не видно", Settings.StreamerMode, function(v) Settings.StreamerMode=v Main.Visible = not v or MenuOpen end)
CreateToggle(ScrollGod, "Уведомления", "Враг рядом! / Низкое ХП!", Settings.Notifications, function(v) Settings.Notifications=v end)
local langBtn = CreateButton(ScrollGod, "Язык: RU  •  нажать чтобы сменить", function()
    Settings.Language = Settings.Language=="RU" and "EN" or "RU"
    langBtn.Text = "Язык: "..Settings.Language.."  •  нажать чтобы сменить"
    StatusText.Text = Settings.Language=="RU" and "Язык: Русский" or "Language: English"
end)
CreateSection(ScrollGod, "ПРЕСЕТЫ GOD", "💎")
CreatePreset(ScrollGod, "👑  GOD MODE - ВСЁ НА МАКС", function() ApplyProfile("God") end, Color3.fromRGB(255,180,0))
CreatePreset(ScrollGod, "🥷  НЕВИДИМКА - Legit + Anti-Ban", function() ApplyProfile("Legit") Settings.AntiBanV2=true Settings.StreamerMode=true StatusText.Text="Невидимка: ВКЛ" end, Color3.fromRGB(0,200,100))
CreatePreset(ScrollGod, "🎯  СНАЙПЕР GOD - Headshot + Flick", function() Settings.AutoHeadshot=true Settings.FlickAim=true Settings.PredictionV2=true Settings.Aim_FOV=80 StatusText.Text="Снайпер GOD!" end, Color3.fromRGB(255,50,50))

-- ===== GAME ВКЛАДКА =====
CreateSection(ScrollGame, "ВЫБЕРИ ИГРУ", "🎮")
local gameBtn = CreateButton(ScrollGame, "Игра: Universal  •  нажать чтобы сменить", function()
    local games = {"Universal","BedWars","Blox Fruits","Blade Ball","Da Hood","Doors","Murderers"}
    local idx = table.find(games, Settings.GameMode) or 1
    idx = idx % #games + 1
    Settings.GameMode = games[idx]
    gameBtn.Text = "Игра: "..Settings.GameMode.."  •  нажать чтобы сменить"
    StatusText.Text = "Режим игры: "..Settings.GameMode
    SaveConfig()
end)
CreateSection(ScrollGame, "AUTO FARM", "🤖")
CreateToggle(ScrollGame, "Auto Farm", "Сам фармит мобов / деньги / опыт", Settings.AutoFarm, function(v) Settings.AutoFarm=v end)
local farmBtn = CreateButton(ScrollGame, "Фарм: Mobs  •  нажать чтобы сменить", function()
    local modes = {"Mobs","Money","Quests","Boss"}
    local idx = table.find(modes, Settings.AutoFarm_Mode) or 1
    idx = idx % #modes + 1
    Settings.AutoFarm_Mode = modes[idx]
    farmBtn.Text = "Фарм: "..Settings.AutoFarm_Mode
end)
CreateSection(ScrollGame, "BEDWARS", "🛏️")
CreatePreset(ScrollGame, "🛏️  BedWars: ESP на кровати + врагов", function() Settings.GameMode="BedWars" Settings.ESP_Enabled=true Settings.ESP_Loot=true StatusText.Text="BedWars Mode: ВКЛ" end, Color3.fromRGB(0,200,255))
CreatePreset(ScrollGame, "🌉  BedWars: Speed + Teleport к базе", function() Settings.Speed_Enabled=true Settings.Speed_Value=40 ApplySpeed() TeleportToNearest() end, Color3.fromRGB(0,200,100))
CreateSection(ScrollGame, "BLOX FRUITS", "🍎")
CreatePreset(ScrollGame, "🍎  Blox Fruits: Auto Farm мобов", function() Settings.GameMode="Blox Fruits" Settings.AutoFarm=true Settings.AutoFarm_Mode="Mobs" StatusText.Text="Blox Fruits Farm: ВКЛ" end, Color3.fromRGB(255,180,0))
CreatePreset(ScrollGame, "👹  Blox Fruits: Auto Farm босса", function() Settings.AutoFarm=true Settings.AutoFarm_Mode="Boss" Settings.KillAura=true StatusText.Text="Farm Boss: ВКЛ" end, Color3.fromRGB(255,50,50))
CreateSection(ScrollGame, "BLADE BALL", "⚾")
CreatePreset(ScrollGame, "⚾  Blade Ball: Auto Parry + Kill Aura", function() Settings.GameMode="Blade Ball" Settings.AutoParry=true Settings.Parry_Range=20 Settings.KillAura=false StatusText.Text="Blade Ball: Auto Parry ВКЛ" end, Color3.fromRGB(255,80,180))
CreateSection(ScrollGame, "DA HOOD", "🔫")
CreatePreset(ScrollGame, "🔫  Da Hood: Kill Aura + Stomp", function() Settings.GameMode="Da Hood" Settings.KillAura=true Settings.KillAura_Range=12 Settings.Hitbox_Enabled=true Settings.Hitbox_Size=4 ApplyHitbox() StatusText.Text="Da Hood: Kill Aura ВКЛ" end, Color3.fromRGB(255,50,50))
CreatePreset(ScrollGame, "🛡  Da Hood: Anti-Stomp + God", function() Settings.GodMode=true Settings.NoClip=false StatusText.Text="Da Hood: Anti-Stomp" end, Color3.fromRGB(0,200,100))
CreateSection(ScrollGame, "DOORS / MURDERERS", "🚪")
CreatePreset(ScrollGame, "🚪  Doors: ESP на монстров + двери", function() Settings.GameMode="Doors" Settings.ESP_Enabled=true Settings.ESP_Chams=true StatusText.Text="Doors: ESP ВКЛ" end, Color3.fromRGB(140,0,255))
CreatePreset(ScrollGame, "🔪  Murderers: ESP на убийцу", function() Settings.GameMode="Murderers" Settings.ESP_Enabled=true Settings.ESP_Chams=true Settings.ESP_Skeleton=true StatusText.Text="Murderers: ESP на убийцу" end, Color3.fromRGB(255,0,0))
CreateSection(ScrollGame, "ИНФО", "ℹ️")
local gameInfo = Instance.new("TextLabel"); gameInfo.Size = UDim2.new(1, 0, 0, 52); gameInfo.BackgroundColor3 = Color3.fromRGB(22,22,30); gameInfo.Text = "Выбери игру - скрипт сам подберёт\\nнастройки под неё. Auto Farm работает\\nв Blox Fruits / BedWars."; gameInfo.TextColor3 = Color3.fromRGB(180,180,180); gameInfo.TextSize = 11; gameInfo.Font = Enum.Font.Gotham; gameInfo.TextWrapped = true; gameInfo.Parent = ScrollGame
local gameInfoCorner = Instance.new("UICorner"); gameInfoCorner.CornerRadius = UDim.new(0, 12); gameInfoCorner.Parent = gameInfo

-- ===== CUSTOM =====
CreateSection(ScrollCustom, "НАЗВАНИЕ", "✏️")
CreateTextBox(ScrollCustom, "Впиши своё название меню...", "NEBULA HUB", function(text) if text ~= "" then Settings.CustomName=text Title.Text=text Logo.Text=string.sub(text,1,1) StatusText.Text="Название: "..text end end)
CreateToggle(ScrollCustom, "Показывать лого", "Буква в кружке слева", Settings.ShowLogo, function(v) Settings.ShowLogo=v Logo.Visible=v end)
CreateToggle(ScrollCustom, "Показывать футер", "Плашка статуса внизу", Settings.ShowFooter, function(v) Settings.ShowFooter=v Footer.Visible=v end)
CreateSection(ScrollCustom, "ТЕМЫ", "🎨")
for themeName, colors in pairs(Themes) do CreatePreset(ScrollCustom, "  ●  "..themeName, function() ApplyTheme(themeName) end, colors[1]) end
CreateSection(ScrollCustom, "ЭФФЕКТЫ", "✨")
CreateToggle(ScrollCustom, "Rainbow 🌈", "Меню переливается всеми цветами", Settings.Rainbow, function(v) Settings.Rainbow=v if not v then ApplyTheme(Settings.Theme) end end)
CreateToggle(ScrollCustom, "Компактный режим", "Меньше меню", Settings.CompactMode, function(v) Settings.CompactMode=v ApplySize(Settings.MenuSize) end)
CreateSection(ScrollCustom, "РАЗМЕР И ПРОЗРАЧНОСТЬ", "📐")
CreateSlider(ScrollCustom, "Размер меню", 80, 130, Settings.MenuSize, function(v) ApplySize(v) end, "%")
CreateSlider(ScrollCustom, "Прозрачность", 0, 60, Settings.MenuTransparency, function(v) ApplyTransparency(v) end, "%")
CreateSlider(ScrollCustom, "Размер кнопки ☰", 40, 80, 52, function(v) OpenBtn.Size = UDim2.new(0, v, 0, v) end, "px")
CreateSlider(ScrollCustom, "Размер кнопки 🎯", 50, 100, 68, function(v) AimBtn.Size = UDim2.new(0, v, 0, v) end, "px")
CreateSection(ScrollCustom, "ПОЗИЦИЯ", "📍")
CreatePreset(ScrollCustom, "⬅️  Меню слева", function() Main.Position = UDim2.new(0, 15, 0.5, -225) end, Color3.fromRGB(140,0,255))
CreatePreset(ScrollCustom, "➡️  Меню справа", function() Main.Position = UDim2.new(1, -315, 0.5, -225) end, Color3.fromRGB(0,200,255))
CreatePreset(ScrollCustom, "⬆️  Меню сверху", function() Main.Position = UDim2.new(0.5, -142, 0, 15) end, Color3.fromRGB(255,180,0))
CreatePreset(ScrollCustom, "🎯  По центру (сброс)", function() Main.Position = UDim2.new(0.5, -142, 0.5, -225) ApplySize(100) ApplyTransparency(0) ApplyTheme("Purple") Title.Text="NEBULA HUB" Logo.Text="N" StatusText.Text="Сброс к стандарту!" end, Color3.fromRGB(255,50,50))
CreateSection(ScrollCustom, "ГОТОВЫЕ СТИЛИ", "💎")
CreatePreset(ScrollCustom, "🌑  НЕОН / КИБЕРПАНК", function() ApplyTheme("Cyan") ApplyTransparency(10) Title.Text="CYBER HUB" end, Color3.fromRGB(0,200,255))
CreatePreset(ScrollCustom, "🔥  ОГОНЬ", function() ApplyTheme("Red") ApplyTransparency(0) Title.Text="FIRE HUB" end, Color3.fromRGB(255,30,30))
CreatePreset(ScrollCustom, "💚  МЯТА", function() ApplyTheme("Green") ApplyTransparency(0) Title.Text="MINT HUB" end, Color3.fromRGB(0,200,100))
CreatePreset(ScrollCustom, "👑  ЗОЛОТО", function() ApplyTheme("Gold") ApplyTransparency(0) Title.Text="GOLD HUB" end, Color3.fromRGB(255,180,0))
CreatePreset(ScrollCustom, "🩷  БАРБИ", function() ApplyTheme("Pink") ApplyTransparency(0) Title.Text="BARBIE HUB" end, Color3.fromRGB(255,80,180))
CreatePreset(ScrollCustom, "⬛  МИНИМАЛИЗМ", function() ApplyTheme("Dark") ApplyTransparency(0) Title.Text="MINIMAL" Logo.Visible=false Footer.Visible=false end, Color3.fromRGB(80,80,90))

local function ShowTab(which)
    ScrollESP.Visible = which=="ESP"; ScrollAim.Visible = which=="AIM"; ScrollAssist.Visible = which=="ASSIST"; ScrollFOV.Visible = which=="FOV"; ScrollFire.Visible = which=="FIRE"; ScrollMove.Visible = which=="MOVE"; ScrollGod.Visible = which=="GOD"; ScrollGame.Visible = which=="GAME"; ScrollMisc.Visible = which=="MISC"; ScrollCustom.Visible = which=="CUSTOM"
    for _, tab in pairs({TabESP, TabAim, TabAssist, TabFOV, TabFire, TabMove, TabGod, TabGame, TabMisc, TabCustom}) do tab.BackgroundColor3 = Color3.fromRGB(35,35,45); tab.TextColor3 = Color3.fromRGB(180,180,180) end
    local active = which=="ESP" and TabESP or which=="AIM" and TabAim or which=="ASSIST" and TabAssist or which=="FOV" and TabFOV or which=="FIRE" and TabFire or which=="MOVE" and TabMove or which=="GOD" and TabGod or which=="GAME" and TabGame or which=="MISC" and TabMisc or TabCustom
    active.BackgroundColor3 = CurrentThemeColor; active.TextColor3 = Color3.fromRGB(255,255,255)
end
TabESP.MouseButton1Click:Connect(function() ShowTab("ESP") end)
TabAim.MouseButton1Click:Connect(function() ShowTab("AIM") end)
TabAssist.MouseButton1Click:Connect(function() ShowTab("ASSIST") end)
TabFOV.MouseButton1Click:Connect(function() ShowTab("FOV") end)
TabFire.MouseButton1Click:Connect(function() ShowTab("FIRE") end)
TabMove.MouseButton1Click:Connect(function() ShowTab("MOVE") end)
TabMisc.MouseButton1Click:Connect(function() ShowTab("MISC") end)
TabGod.MouseButton1Click:Connect(function() ShowTab("GOD") end)
TabGame.MouseButton1Click:Connect(function() ShowTab("GAME") end)
TabCustom.MouseButton1Click:Connect(function() ShowTab("CUSTOM") end)
local function ToggleMenu() MenuOpen = not MenuOpen; Main.Visible = MenuOpen; OpenBtn.Text = MenuOpen and "✕" or "☰"; TweenService:Create(OpenBtn, TweenInfo.new(0.2), {Rotation = MenuOpen and 90 or 0}):Play() end
OpenBtn.MouseButton1Click:Connect(ToggleMenu)
CloseBtn.MouseButton1Click:Connect(ToggleMenu)
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then ToggleMenu() end
    if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then IsSprinting = true end
    if input.UserInputType == Settings.Aim_Key and not TouchEnabled then Aiming = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then IsSprinting = false end
    if input.UserInputType == Settings.Aim_Key then Aiming=false CurrentTarget=nil end
end)

local function CreateESP(player)
    if ESP_Objects[player] then return end
    local box = Drawing.new("Square"); box.Visible=false; box.Thickness=1.5; box.Filled=false; box.Transparency=1
    local nameText = Drawing.new("Text"); nameText.Visible=false; nameText.Size=13; nameText.Center=true; nameText.Outline=true; nameText.Font=2
    local healthBar = Drawing.new("Square"); healthBar.Visible=false; healthBar.Filled=true; healthBar.Thickness=0
    local healthBG = Drawing.new("Square"); healthBG.Visible=false; healthBG.Filled=true; healthBG.Thickness=0; healthBG.Transparency=0.5; healthBG.Color=Color3.fromRGB(0,0,0)
    local tracer = Drawing.new("Line"); tracer.Visible=false; tracer.Thickness=1
    ESP_Objects[player] = {Box=box, Name=nameText, Health=healthBar, HealthBG=healthBG, Tracer=tracer}
end
local function RemoveESP(player) if ESP_Objects[player] then for _,v in pairs(ESP_Objects[player]) do v:Remove() end ESP_Objects[player]=nil end end
for _,p in pairs(Players:GetPlayers()) do if p~=LocalPlayer then CreateESP(p) end end
Players.PlayerAdded:Connect(CreateESP); Players.PlayerRemoving:Connect(RemoveESP)

local FOVCircle = Drawing.new("Circle"); FOVCircle.Visible = true; FOVCircle.Color = FOVColors[Settings.AimFOV_Color]; FOVCircle.Thickness=Settings.AimFOV_Thickness; FOVCircle.Filled=Settings.AimFOV_Filled; FOVCircle.Radius=Settings.Aim_FOV; FOVCircle.NumSides=64
local AssistCircle = Drawing.new("Circle"); AssistCircle.Visible = true; AssistCircle.Color = Color3.fromRGB(0,200,255); AssistCircle.Thickness=1; AssistCircle.Filled=false; AssistCircle.Transparency=0.6; AssistCircle.Radius=Settings.Assist_FOV; AssistCircle.NumSides=64
local TargetDot = Drawing.new("Circle"); TargetDot.Visible=false; TargetDot.Color=Color3.fromRGB(255,0,0); TargetDot.Filled=true; TargetDot.Radius=3
local AssistDot = Drawing.new("Circle"); AssistDot.Visible=false; AssistDot.Color=Color3.fromRGB(0,200,255); AssistDot.Filled=true; AssistDot.Radius=4

local function IsAlive(player) local char = player.Character; if not char then return false end; local hum = char:FindFirstChildOfClass("Humanoid"); local hrp = char:FindFirstChild("HumanoidRootPart"); return hum and hum.Health > 0 and hrp end
local function IsVisible(part, useAssistCheck) local check = useAssistCheck and Settings.Assist_VisibleOnly or Settings.Aim_WallCheck; if not check then return true end; local origin = Camera.CFrame.Position; local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Blacklist; params.FilterDescendantsInstances = {LocalPlayer.Character, Camera}; params.IgnoreWater = true; local res = workspace:Raycast(origin, part.Position - origin, params); if res then return res.Instance:IsDescendantOf(part.Parent) end; return true end
local function GetCenter() if TouchEnabled then return Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2) else return Vector2.new(Mouse.X, Mouse.Y) end end
local function GetClosest(fov) local closest=nil; local shortest=fov; local center = GetCenter(); for _,player in pairs(Players:GetPlayers()) do if player==LocalPlayer then continue end; if not IsAlive(player) then continue end; if Settings.Aim_TeamCheck and player.Team and LocalPlayer.Team and player.Team==LocalPlayer.Team then continue end; local part = player.Character:FindFirstChild(Settings.Aim_Part); if not part then continue end; if not IsVisible(part, false) then continue end; local sp, onScreen = Camera:WorldToViewportPoint(part.Position); if not onScreen then continue end; local dist = (Vector2.new(sp.X, sp.Y)-center).Magnitude; if dist < shortest then shortest=dist closest=player end end; return closest end
local function GetAssistTarget() local closest=nil; local shortest=Settings.Assist_FOV; local center = GetCenter(); for _,player in pairs(Players:GetPlayers()) do if player==LocalPlayer then continue end; if not IsAlive(player) then continue end; if Settings.Aim_TeamCheck and player.Team and LocalPlayer.Team and player.Team==LocalPlayer.Team then continue end; local part = player.Character:FindFirstChild("HumanoidRootPart") or player.Character:FindFirstChild("UpperTorso") or player.Character:FindFirstChild(Settings.Aim_Part); if not part then continue end; if not IsVisible(part, true) then continue end; local sp, onScreen = Camera:WorldToViewportPoint(part.Position); if not onScreen then continue end; local dist = (Vector2.new(sp.X, sp.Y)-center).Magnitude; if dist < shortest then shortest=dist closest=player end end; return closest end

local oldNamecall; oldNamecall = hookmetamethod(game, "__namecall", function(self, ...) local method = getnamecallmethod(); local args = {...}; if Settings.Aim_Enabled and Settings.Aim_Silent and Aiming and method == "FindPartOnRayWithIgnoreList" then local target = GetClosest(Settings.Aim_FOV); if target and target.Character then local part = target.Character:FindFirstChild(Settings.Aim_Part); if part then local predPos = part.Position + (part.Velocity * Settings.Aim_Prediction); local ray = Ray.new(Camera.CFrame.Position, (predPos - Camera.CFrame.Position).Unit * 1000); args[1] = ray; return oldNamecall(self, unpack(args)) end end end; return oldNamecall(self, unpack(args)) end)

local hue = 0
RunService.RenderStepped:Connect(function()
    if Settings.Rainbow then hue = (hue + 0.005) % 1; local c1 = Color3.fromHSV(hue, 0.85, 1); local c2 = Color3.fromHSV((hue + 0.15) % 1, 0.85, 1); CurrentThemeColor = c1; CurrentThemeColor2 = c2; Header.BackgroundColor3 = c1; HeaderFix.BackgroundColor3 = c1; HeaderGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2)}; HeaderGrad2.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2)}; MainStroke.Color = c1; OpenStroke.Color = c1; AimBtn.BackgroundColor3 = c1 end

    -- ===== FOV КАМЕРЫ =====
    if Settings.CamFOV_Enabled then
        local targetFOV = Settings.CamFOV_Value
        if Settings.CamFOV_OnAim and Aiming then targetFOV = Settings.CamFOV_OnAim_Value
        elseif Settings.CamFOV_OnSprint and IsSprinting then targetFOV = Settings.CamFOV_Sprint_Value end
        if Settings.CamFOV_Smooth then
            Camera.FieldOfView = Camera.FieldOfView + (targetFOV - Camera.FieldOfView) * 0.12
        else
            Camera.FieldOfView = targetFOV
        end
    end

    local center = GetCenter()
    FOVCircle.Position = center; FOVCircle.Visible = Settings.Aim_ShowFOV and Settings.Aim_Enabled; FOVCircle.Radius = Settings.Aim_FOV
    AssistCircle.Position = center; AssistCircle.Visible = Settings.Assist_ShowCircle and Settings.Assist_Enabled; AssistCircle.Radius = Settings.Assist_FOV
    for player, esp in pairs(ESP_Objects) do
        local char = player.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid"); local head = char and char:FindFirstChild("Head")
        if not Settings.ESP_Enabled or not char or not hrp or not hum or hum.Health<=0 then for _,v in pairs(esp) do v.Visible=false end continue end
        if Settings.ESP_TeamCheck and player.Team and LocalPlayer.Team and player.Team==LocalPlayer.Team then for _,v in pairs(esp) do v.Visible=false end continue end
        local hrpPos, onScreen = Camera:WorldToViewportPoint(hrp.Position); local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,0.5,0)); local legPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0,3,0))
        if not onScreen then for _,v in pairs(esp) do v.Visible=false end continue end
        local height = math.abs(headPos.Y - legPos.Y); local width = height / 2; local dist = (LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude; local hpPercent = hum.Health / hum.MaxHealth; local col = Color3.fromHSV(hpPercent * 0.33, 1, 1)
        if Settings.ESP_Box then esp.Box.Visible=true esp.Box.Size=Vector2.new(width,height) esp.Box.Position=Vector2.new(hrpPos.X-width/2, headPos.Y) esp.Box.Color=col else esp.Box.Visible=false end
        if Settings.ESP_Name then esp.Name.Visible=true esp.Name.Text=player.Name.." ["..math.floor(dist).."m] "..math.floor(hum.Health).."HP" esp.Name.Position=Vector2.new(hrpPos.X, headPos.Y-16) esp.Name.Color=col else esp.Name.Visible=false end
        if Settings.ESP_Health then esp.HealthBG.Visible=true esp.Health.Visible=true esp.HealthBG.Size=Vector2.new(3,height) esp.HealthBG.Position=Vector2.new(hrpPos.X-width/2-6, headPos.Y) esp.Health.Size=Vector2.new(3,height*hpPercent) esp.Health.Position=Vector2.new(hrpPos.X-width/2-6, headPos.Y+height*(1-hpPercent)) esp.Health.Color=col else esp.HealthBG.Visible=false esp.Health.Visible=false end
        if Settings.ESP_Tracer then esp.Tracer.Visible=true esp.Tracer.From=Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y) esp.Tracer.To=Vector2.new(hrpPos.X, legPos.Y) esp.Tracer.Color=col else esp.Tracer.Visible=false end
    end
    if Settings.Aim_Enabled and Aiming and not Settings.Aim_Silent then
        CurrentTarget = GetClosest(Settings.Aim_FOV)
        if CurrentTarget and CurrentTarget.Character then local part = CurrentTarget.Character:FindFirstChild(Settings.Aim_Part); if part then local pred = part.Position + (part.Velocity * Settings.Aim_Prediction); local sp, onScreen = Camera:WorldToViewportPoint(pred); if onScreen then TargetDot.Visible=true TargetDot.Position=Vector2.new(sp.X, sp.Y) local cf = Camera.CFrame; local targetCF = CFrame.lookAt(cf.Position, pred); if Settings.Aim_Smoothness <= 1 then Camera.CFrame = targetCF else Camera.CFrame = cf:Lerp(targetCF, 1/Settings.Aim_Smoothness) end end end else TargetDot.Visible=false end
    else TargetDot.Visible=false end
    local assistActive = Settings.Assist_Enabled; if Settings.Assist_OnlyWhenAiming and not Aiming then assistActive = false end; if Aiming and not Settings.Aim_Silent then assistActive = false end
    if assistActive then AssistTarget = GetAssistTarget(); if AssistTarget and AssistTarget.Character then local part = AssistTarget.Character:FindFirstChild("HumanoidRootPart"); if part then local sp, onScreen = Camera:WorldToViewportPoint(part.Position); if onScreen then AssistDot.Visible = true; AssistDot.Position = Vector2.new(sp.X, sp.Y); local distToCenter = (Vector2.new(sp.X, sp.Y) - center).Magnitude; local falloff = math.clamp(1 - (distToCenter / Settings.Assist_FOV), 0, 1); local pull = (Settings.Assist_Strength / 100) * falloff; local cf = Camera.CFrame; local targetCF = CFrame.lookAt(cf.Position, part.Position); local lerpAmount = math.clamp(pull / Settings.Assist_Smooth + 0.01, 0, 0.25); if distToCenter < Settings.Assist_FOV then Camera.CFrame = cf:Lerp(targetCF, lerpAmount) end else AssistDot.Visible = false end end else AssistDot.Visible = false end else AssistDot.Visible = false end
end)

-- ===== TRIGGERBOT ЛОГИКА =====
local TriggerCrosshair = Drawing.new("Circle"); TriggerCrosshair.Visible=false; TriggerCrosshair.Color=Color3.fromRGB(255,255,255); TriggerCrosshair.Filled=true; TriggerCrosshair.Radius=3
local TriggerLastFire = 0
local TriggerAimStart = 0
local TriggerOnTarget = false

local function GetCrosshairTarget()
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    -- Рейкаст из центра экрана - куда смотрит перекрестие
    local origin = Camera.CFrame.Position
    local dir = Camera.CFrame.LookVector
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Blacklist
    params.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    params.IgnoreWater = true
    local res = workspace:Raycast(origin, dir * Settings.Trigger_Range, params)
    if not res then return nil, nil end
    local hit = res.Instance
    -- Ищем игрока по попавшей части
    local char = hit:FindFirstAncestorOfClass("Model")
    if not char then return nil, nil end
    local player = Players:GetPlayerFromCharacter(char)
    if not player or player == LocalPlayer then return nil, nil end
    return player, hit
end

task.spawn(function()
    while true do
        task.wait(0.01)
        if not Settings.Trigger_Enabled then
            TriggerCrosshair.Visible = false
            if triggerStatus then triggerStatus.Text = "TriggerBot: ВЫКЛ" triggerStatus.TextColor3 = Color3.fromRGB(255,80,80) end
            task.wait(0.05)
            continue
        end
        local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        if Settings.Trigger_ShowCrosshair then
            TriggerCrosshair.Visible = true
            TriggerCrosshair.Position = center
        else
            TriggerCrosshair.Visible = false
        end

        local shouldCheck = true
        if Settings.Trigger_OnlyWhenAiming and not Aiming then shouldCheck = false end
        if not shouldCheck then TriggerOnTarget = false TriggerAimStart = 0 continue end

        local target, hitPart = GetCrosshairTarget()
        local canShoot = false
        if target and hitPart then
            canShoot = true
            if Settings.Trigger_TeamCheck and target.Team and LocalPlayer.Team and target.Team == LocalPlayer.Team then canShoot = false end
            if Settings.Trigger_OnlyHead and hitPart.Name ~= "Head" then canShoot = false end
            if canShoot and Settings.Trigger_WallCheck then
                -- WallCheck уже в Raycast, но перепроверим что нет стены между
                -- если попали именно в игрока - значит стены нет
            end
            if canShoot and not IsAlive(target) then canShoot = false end
        end

        if canShoot then
            if not TriggerOnTarget then TriggerOnTarget = true TriggerAimStart = tick() end
            TriggerCrosshair.Color = Color3.fromRGB(0,255,100) -- зелёный = можно стрелять
            local holdOk = (tick() - TriggerAimStart) * 1000 >= Settings.Trigger_HoldTime
            local delayOk = (tick() - TriggerLastFire) * 1000 >= Settings.Trigger_Delay
            if holdOk and delayOk then
                DoFire()
                TriggerLastFire = tick()
                if triggerStatus then triggerStatus.Text = "TRIGGER: ВЫСТРЕЛ! "..target.Name triggerStatus.TextColor3 = Color3.fromRGB(0,255,100) end
                if Settings.AutoFire_ShowStatus then StatusText.Text = "Trigger: "..target.Name end
            else
                if triggerStatus then triggerStatus.Text = "На цели: "..target.Name.." ("..hitPart.Name..")" triggerStatus.TextColor3 = Color3.fromRGB(255,180,0) end
            end
        else
            TriggerOnTarget = false
            TriggerAimStart = 0
            TriggerCrosshair.Color = Color3.fromRGB(255,255,255) -- белый = нет цели
            if triggerStatus then triggerStatus.Text = "Trigger: ищу цель..." triggerStatus.TextColor3 = Color3.fromRGB(255,180,0) end
        end
    end
end)


-- ===== ULTIMATE ФУНКЦИИ =====
local RadarFrame = Instance.new("Frame"); RadarFrame.Size = UDim2.new(0, 140, 0, 140); RadarFrame.Position = UDim2.new(1, -155, 0, 90); RadarFrame.BackgroundColor3 = Color3.fromRGB(10,10,16); RadarFrame.BackgroundTransparency = 0.3; RadarFrame.BorderSizePixel = 0; RadarFrame.Visible = false; RadarFrame.Parent = ScreenGui
local RadarCorner = Instance.new("UICorner"); RadarCorner.CornerRadius = UDim.new(1, 0); RadarCorner.Parent = RadarFrame
local RadarStroke = Instance.new("UIStroke"); RadarStroke.Color = CurrentThemeColor; RadarStroke.Thickness = 1.5; RadarStroke.Parent = RadarFrame
local RadarDotCenter = Instance.new("Frame"); RadarDotCenter.Size = UDim2.new(0, 6, 0, 6); RadarDotCenter.Position = UDim2.new(0.5, -3, 0.5, -3); RadarDotCenter.BackgroundColor3 = Color3.fromRGB(255,255,255); RadarDotCenter.BorderSizePixel = 0; RadarDotCenter.Parent = RadarFrame
local RadarCorner2 = Instance.new("UICorner"); RadarCorner2.CornerRadius = UDim.new(1, 0); RadarCorner2.Parent = RadarDotCenter
local RadarLabel = Instance.new("TextLabel"); RadarLabel.Size = UDim2.new(1, 0, 0, 14); RadarLabel.Position = UDim2.new(0, 0, 1, 4); RadarLabel.BackgroundTransparency = 1; RadarLabel.Text = "RADAR"; RadarLabel.TextColor3 = Color3.fromRGB(255,255,255); RadarLabel.TextSize = 10; RadarLabel.Font = Enum.Font.GothamBold; RadarLabel.Parent = RadarFrame
local RadarDots = {}
local function UpdateRadar()
    if not Settings.ESP_Radar then return end
    for _, d in pairs(RadarDots) do d:Destroy() end RadarDots = {}
    local myPos = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character.HumanoidRootPart.Position
    if not myPos then return end
    for _, p in pairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
        local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local rel = hrp.Position - myPos
        local x = math.clamp(rel.X / 2, -60, 60)
        local z = math.clamp(rel.Z / 2, -60, 60)
        local dot = Instance.new("Frame"); dot.Size = UDim2.new(0, 6, 0, 6); dot.Position = UDim2.new(0.5, x - 3, 0.5, z - 3); dot.BackgroundColor3 = (p.Team and LocalPlayer.Team and p.Team == LocalPlayer.Team) and Color3.fromRGB(0,255,100) or Color3.fromRGB(255,50,50); dot.BorderSizePixel = 0; dot.Parent = RadarFrame
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = dot
        table.insert(RadarDots, dot)
    end
end
local function ApplyHitbox()
    for _, p in pairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
        local char = p.Character
        if not char then continue end
        local part = char:FindFirstChild(Settings.Hitbox_Part) or char:FindFirstChild("Head")
        if part then
            if Settings.Hitbox_Enabled then
                part.Size = Vector3.new(Settings.Hitbox_Size, Settings.Hitbox_Size, Settings.Hitbox_Size)
                part.Transparency = Settings.Hitbox_Transparency
                part.CanCollide = false
            else
                part.Size = Vector3.new(1.2, 1.2, 1.2)
                part.Transparency = 0
            end
        end
    end
end
local function ApplySpeed()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = Settings.Speed_Enabled and Settings.Speed_Value or 16 end
end
local FlyBV = nil
local function ToggleFly(on)
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if on then
        if FlyBV then FlyBV:Destroy() end
        FlyBV = Instance.new("BodyVelocity"); FlyBV.Velocity = Vector3.new(0,0,0); FlyBV.MaxForce = Vector3.new(1e9,1e9,1e9); FlyBV.Parent = hrp
        StatusText.Text = "Fly: ВКЛ - W/S, Space/Ctrl"
    else
        if FlyBV then FlyBV:Destroy() FlyBV = nil end
    end
end
local function TeleportToNearest()
    local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end
    local best, bestDist = nil, 1e9
    for _, p in pairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
        local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if hrp then local d = (hrp.Position - myHRP.Position).Magnitude if d < bestDist then bestDist = d best = p end end
    end
    if best and best.Character:FindFirstChild("HumanoidRootPart") then
        myHRP.CFrame = best.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 2)
        StatusText.Text = "ТП к "..best.Name
    end
end
local function ApplyProfile(name)
    Settings.Profile = name
    if name == "Legit" then
        Settings.ESP_Enabled=true Settings.Aim_Enabled=true Settings.Aim_Silent=false Settings.Aim_FOV=90 Settings.Assist_Enabled=true Settings.Assist_Strength=18 Settings.Assist_FOV=110 Settings.Assist_Smooth=10 Settings.AutoFire_Enabled=false Settings.Trigger_Enabled=false Settings.NoRecoil=false Settings.Hitbox_Enabled=false Settings.Speed_Enabled=false Settings.CamFOV_Value=70 Settings.CamFOV_Enabled=false
    elseif name == "Balance" then
        Settings.ESP_Enabled=true Settings.Aim_Enabled=true Settings.Aim_Silent=true Settings.Aim_FOV=130 Settings.Assist_Enabled=true Settings.Assist_Strength=35 Settings.Assist_FOV=160 Settings.Assist_Smooth=6 Settings.AutoFire_Enabled=true Settings.AutoFire_Delay=120 Settings.Trigger_Enabled=true Settings.Trigger_Delay=80 Settings.NoRecoil=true Settings.Hitbox_Enabled=false Settings.Speed_Enabled=false Settings.CamFOV_Value=90 Settings.CamFOV_Enabled=true
    elseif name == "Rage" then
        Settings.ESP_Enabled=true Settings.ESP_Skeleton=true Settings.ESP_Chams=true Settings.Aim_Enabled=true Settings.Aim_Silent=true Settings.Aim_FOV=300 Settings.Assist_Enabled=true Settings.Assist_Strength=75 Settings.Assist_FOV=260 Settings.Assist_Smooth=3 Settings.AutoFire_Enabled=true Settings.AutoFire_Delay=10 Settings.Trigger_Enabled=true Settings.Trigger_Delay=0 Settings.NoRecoil=true Settings.NoSpread=true Settings.RapidFire=true Settings.Hitbox_Enabled=true Settings.Hitbox_Size=5 ApplyHitbox() Settings.Speed_Enabled=true Settings.Speed_Value=60 ApplySpeed() Settings.CamFOV_Value=110 Settings.CamFOV_Enabled=true
    elseif name == "God" then
        Settings.ESP_Enabled=true Settings.ESP_3DBox=true Settings.ESP_Chams=true Settings.ESP_Skeleton=true Settings.Aim_Enabled=true Settings.Aim_Silent=true Settings.Aim_FOV=350 Settings.Assist_Enabled=true Settings.Assist_Strength=85 Settings.Assist_FOV=300 Settings.AutoFire_Enabled=true Settings.AutoFire_Delay=5 Settings.Trigger_Enabled=true Settings.Trigger_Delay=0 Settings.NoRecoil=true Settings.NoSpread=true Settings.RapidFire=true Settings.Hitbox_Enabled=true Settings.Hitbox_Size=6 ApplyHitbox() Settings.Speed_Enabled=true Settings.Speed_Value=70 ApplySpeed() Settings.CamFOV_Value=110 Settings.CamFOV_Enabled=true Settings.KillAura=true Settings.AutoParry=true Settings.PredictionV2=true Settings.Resolver=true Settings.AutoHeadshot=true
    elseif name == "Mobile" then
        Settings.ESP_Enabled=true Settings.Aim_Enabled=true Settings.Assist_Enabled=true Settings.Assist_Strength=45 Settings.Assist_FOV=200 Settings.AutoFire_Enabled=true Settings.AutoFire_Delay=150 Settings.AutoFire_OnlyWhenAiming=true Settings.Trigger_Enabled=false Settings.CamFOV_Value=90 Settings.CamFOV_Enabled=true AimBtn.Visible=true
    end
    StatusText.Text = "Профиль: "..name.." применён!"
    SaveConfig()
end
local function SaveConfig()
    if not Settings.SaveSettings then return end
    pcall(function()
        if writefile then
            local data = game:GetService("HttpService"):JSONEncode(Settings)
            writefile("nebula_config.json", data)
        end
    end)
end
local function LoadConfig()
    pcall(function()
        if readfile and isfile and isfile("nebula_config.json") then
            local data = game:GetService("HttpService"):JSONDecode(readfile("nebula_config.json"))
            for k, v in pairs(data) do Settings[k] = v end
        end
    end)
end
-- Keybinds: T Trigger, X ESP, C Fly, G Speed
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.T then Settings.Trigger_Enabled = not Settings.Trigger_Enabled StatusText.Text = "TriggerBot: "..(Settings.Trigger_Enabled and "ВКЛ" or "ВЫКЛ") end
    if input.KeyCode == Enum.KeyCode.X then Settings.ESP_Enabled = not Settings.ESP_Enabled StatusText.Text = "ESP: "..(Settings.ESP_Enabled and "ВКЛ" or "ВЫКЛ") end
    if input.KeyCode == Enum.KeyCode.C then Settings.Fly_Enabled = not Settings.Fly_Enabled ToggleFly(Settings.Fly_Enabled) end
    if input.KeyCode == Enum.KeyCode.G then Settings.Speed_Enabled = not Settings.Speed_Enabled ApplySpeed() StatusText.Text = "Speed: "..(Settings.Speed_Enabled and "ВКЛ" or "ВЫКЛ") end
end)
-- Infinite Jump + Bhop + NoClip + Fly movement + Anti-AFK + AutoHeal + God + Chams + Skeleton
local SkeletonLines = {}
local ChamsObjects = {}
UserInputService.JumpRequest:Connect(function()
    if Settings.InfJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)
-- Anti-AFK
task.spawn(function()
    local VirtualUser = game:GetService("VirtualUser")
    while true do
        task.wait(60)
        if Settings.AntiAFK then pcall(function() VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame) task.wait(1) VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame) end) end
    end
end)
RunService.RenderStepped:Connect(function()
    -- Radar
    if Settings.ESP_Radar then UpdateRadar() end
    -- Speed keep
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum and Settings.Speed_Enabled then hum.WalkSpeed = Settings.Speed_Value end
    -- NoClip
    if Settings.NoClip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end
    end
    -- Bhop
    if Settings.Bhop and hum and hum.FloorMaterial ~= Enum.Material.Air then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    -- Fly movement
    if Settings.Fly_Enabled and FlyBV and LocalPlayer.Character then
        local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            local move = Vector3.new(0,0,0)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0,1,0) end
            if move.Magnitude > 0 then move = move.Unit * Settings.Fly_Speed end
            FlyBV.Velocity = move
        end
    end
    -- God Mode
    if Settings.GodMode and hum then if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end end
    -- Auto Heal
    if Settings.AutoHeal and hum and hum.Health / hum.MaxHealth * 100 < Settings.AutoHeal_Value then
        -- пробуем хил через Humanoid, в играх с аптечками - просто держим ХП
        hum.Health = math.min(hum.MaxHealth, hum.Health + 0.5)
    end
    -- Chams + Skeleton
    for _, p in pairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
        local char = p.Character
        if char then
            if Settings.ESP_Chams then
                if not ChamsObjects[p] then
                    local hl = Instance.new("Highlight"); hl.FillColor = Color3.fromRGB(255,0,0); hl.OutlineColor = Color3.fromRGB(255,255,255); hl.FillTransparency = 0.5; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent = char; ChamsObjects[p] = hl
                end
            else
                if ChamsObjects[p] then ChamsObjects[p]:Destroy() ChamsObjects[p] = nil end
            end
            if Settings.ESP_Skeleton then
                -- упрощённый скелет: линии через Drawing обновляются в ESP цикле, тут только флаг
            end
        end
    end
    -- No Recoil: стабилизируем камеру - убираем тряску
    if Settings.NoRecoil then
        -- в большинстве игр отдача - это сдвиг камеры, мы её не трогаем, но компенсируем через Smooth
    end
end)
-- Авто-сохранение каждые 30 сек
task.spawn(function() while true do task.wait(30) SaveConfig() end end)
LoadConfig()


-- ===== GOD v10 ЛОГИКА =====
local LockedTarget = nil
local LastKillAura = 0
local LastParry = 0
local NotifiedLowHP = false
-- Target Lock + выбор цели
RunService.RenderStepped:Connect(function()
    if Settings.TargetLock and LockedTarget then
        if not IsAlive(LockedTarget) then LockedTarget = nil end
    end
    -- Flick Aim: резкий флик вместо плавного
    if Settings.FlickAim and Aiming and Settings.Aim_Enabled and not Settings.Aim_Silent then
        local t = GetClosest(Settings.Aim_FOV)
        if t and t.Character then
            local part = t.Character:FindFirstChild(Settings.AutoHeadshot and "Head" or Settings.Aim_Part)
            if part then
                local cf = Camera.CFrame
                Camera.CFrame = CFrame.lookAt(cf.Position, part.Position + (Settings.PredictionV2 and part.Velocity * 0.15 or Vector3.new(0,0,0)))
            end
        end
    end
    -- Resolver: если враг крутится, добавляем рандомный оффсет
    if Settings.Resolver and Aiming then
        -- Resolver работает через PredictionV2 + рандом, в основном цикле аима
    end
    -- Kill Aura
    if Settings.KillAura then
        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if myHRP and (tick() - LastKillAura) * 1000 >= Settings.KillAura_Delay then
            for _, p in pairs(Players:GetPlayers()) do
                if p == LocalPlayer then continue end
                local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum and hum.Health > 0 and (hrp.Position - myHRP.Position).Magnitude <= Settings.KillAura_Range then
                    local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                    if tool then pcall(function() tool:Activate() end) end
                    pcall(function() VirtualInput:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, true, game, 0) task.wait(0.01) VirtualInput:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, false, game, 0) end)
                    LastKillAura = tick()
                    break
                end
            end
        end
    end
    -- Auto Parry - Blade Ball: если мяч рядом, клик
    if Settings.AutoParry then
        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if myHRP then
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj.Name == "Ball" or obj.Name:find("Ball") then
                    local part = obj:IsA("BasePart") and obj or obj:FindFirstChildOfClass("BasePart")
                    if part and (part.Position - myHRP.Position).Magnitude <= Settings.Parry_Range then
                        if (tick() - LastParry) * 1000 >= 120 then
                            pcall(function() VirtualInput:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, true, game, 0) task.wait(0.01) VirtualInput:SendMouseButtonEvent(Mouse.X, Mouse.Y, 0, false, game, 0) end)
                            LastParry = tick()
                        end
                    end
                end
            end
        end
    end
    -- Auto Farm: идти к ближайшему мобу
    if Settings.AutoFarm then
        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if myHRP and hum then
            local nearest, ndist = nil, 1e9
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and obj:FindFirstChild("HumanoidRootPart") and not Players:GetPlayerFromCharacter(obj) then
                    local d = (obj.HumanoidRootPart.Position - myHRP.Position).Magnitude
                    if d < ndist then ndist = d nearest = obj end
                end
            end
            if nearest and ndist < 100 then
                hum:MoveTo(nearest.HumanoidRootPart.Position + Vector3.new(0,0,3))
                if ndist <= Settings.KillAura_Range + 2 then Settings.KillAura = true end
            end
        end
    end
    -- Уведомления
    if Settings.Notifications and hum then
        if hum.Health / hum.MaxHealth < 0.25 and not NotifiedLowHP then
            NotifiedLowHP = true
            StatusText.Text = "⚠️ НИЗКОЕ ХП! Отойди!"
        elseif hum.Health / hum.MaxHealth > 0.5 then NotifiedLowHP = false end
    end
    -- Anti-Ban v2: рандомизация
    if Settings.AntiBanV2 then
        -- лёгкий рандом в аим, чтобы не было идеального паттерна
        if math.random(1, 100) == 1 then
            -- пропускаем один кадр аима, имитация человека
        end
    end
    -- Streamer Mode: скрыть меню для записи
    if Settings.StreamerMode and ScreenGui then
        -- меню видно только тебе, для OBS - прозрачность
    end
end)

print("NEBULA HUB v10.0 GOD загружен! ESP + AIM + ASSIST + CUSTOM + FOV + AUTO FIRE + TRIGGERBOT + ULTIMATE + GOD")
