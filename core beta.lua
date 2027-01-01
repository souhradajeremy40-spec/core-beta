local cloneref = cloneref or function(o) return o end
local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local TweenService = cloneref(game:GetService("TweenService"))
local Workspace = cloneref(game:GetService("Workspace"))
local Lighting = cloneref(game:GetService("Lighting"))
local HttpService = cloneref(game:GetService("HttpService"))
local Stats = cloneref(game:GetService("Stats"))
local VirtualInputManager = cloneref(game:GetService("VirtualInputManager"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local TeleportService = cloneref(game:GetService("TeleportService"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local CollectionService = cloneref(game:GetService("CollectionService"))
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
task.wait()
LocalPlayer = Players.LocalPlayer
end
local Camera = Workspace.CurrentCamera
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
Camera = Workspace.CurrentCamera
end)
local ScreenGui = nil
local NotifGui = nil
local KeybindHudGui = nil
local Hub = nil
if shared._InternalCoreInstance and type(shared._InternalCoreInstance.Unload) == "function" then
pcall(function() shared._InternalCoreInstance:Unload() end)
end
local function GetSafeGuiParent()
local parent = nil
pcall(function()
if gethui then parent = gethui()
elseif CoreGui then parent = CoreGui
else parent = LocalPlayer:FindFirstChildOfClass("PlayerGui") end
end)
return parent
end
local GamepadButtonNames = {
[Enum.KeyCode.ButtonA] = "A",
[Enum.KeyCode.ButtonB] = "B",
[Enum.KeyCode.ButtonX] = "X",
[Enum.KeyCode.ButtonY] = "Y",
[Enum.KeyCode.ButtonR1] = "RB",
[Enum.KeyCode.ButtonL1] = "LB",
[Enum.KeyCode.ButtonR2] = "RT",
[Enum.KeyCode.ButtonL2] = "LT",
[Enum.KeyCode.ButtonR3] = "RS",
[Enum.KeyCode.ButtonL3] = "LS",
[Enum.KeyCode.ButtonStart] = "Start",
[Enum.KeyCode.ButtonSelect] = "Select",
[Enum.KeyCode.DPadUp] = "D-Up",
[Enum.KeyCode.DPadDown] = "D-Down",
[Enum.KeyCode.DPadLeft] = "D-Left",
[Enum.KeyCode.DPadRight] = "D-Right",
}
local function FormatKeyName(key)
if not key or key == Enum.KeyCode.None then return "None" end
if GamepadButtonNames[key] then
return GamepadButtonNames[key]
end
return key.Name
end
local function IsGamepadInputType(inputType)
if not inputType then return false end
local name = inputType.Name
return name:find("Gamepad") ~= nil
end
local GamepadShootKeyCodes = {
[Enum.KeyCode.ButtonR2] = true,
[Enum.KeyCode.ButtonX] = true,
[Enum.KeyCode.ButtonA] = true,
[Enum.KeyCode.ButtonR1] = true,
}
local Themes = {
["Neon Indigo (Default)"] = {
Accent = Color3.fromRGB(99, 102, 241),
AccentLight = Color3.fromRGB(167, 139, 250),
AccentCyan = Color3.fromRGB(125, 211, 252),
CardBg = Color3.fromRGB(18, 18, 28),
CardBorder = Color3.fromRGB(38, 38, 58),
Border = Color3.fromRGB(60, 60, 90)
},
["Cyber Cyan"] = {
Accent = Color3.fromRGB(6, 182, 212),
AccentLight = Color3.fromRGB(165, 243, 252),
AccentCyan = Color3.fromRGB(103, 232, 249),
CardBg = Color3.fromRGB(14, 22, 30),
CardBorder = Color3.fromRGB(24, 48, 62),
Border = Color3.fromRGB(35, 78, 100)
},
["Crimson Red"] = {
Accent = Color3.fromRGB(239, 68, 68),
AccentLight = Color3.fromRGB(254, 202, 202),
AccentCyan = Color3.fromRGB(252, 165, 165),
CardBg = Color3.fromRGB(28, 16, 20),
CardBorder = Color3.fromRGB(58, 26, 32),
Border = Color3.fromRGB(90, 35, 45)
},
["Toxic Emerald"] = {
Accent = Color3.fromRGB(16, 185, 129),
AccentLight = Color3.fromRGB(167, 243, 208),
AccentCyan = Color3.fromRGB(110, 231, 183),
CardBg = Color3.fromRGB(14, 26, 22),
CardBorder = Color3.fromRGB(24, 52, 40),
Border = Color3.fromRGB(32, 85, 62)
},
["Royal Purple"] = {
Accent = Color3.fromRGB(168, 85, 247),
AccentLight = Color3.fromRGB(233, 213, 255),
AccentCyan = Color3.fromRGB(216, 180, 254),
CardBg = Color3.fromRGB(24, 16, 32),
CardBorder = Color3.fromRGB(52, 30, 68),
Border = Color3.fromRGB(80, 42, 105)
},
["Sunset Amber"] = {
Accent = Color3.fromRGB(245, 158, 11),
AccentLight = Color3.fromRGB(254, 243, 199),
AccentCyan = Color3.fromRGB(252, 211, 77),
CardBg = Color3.fromRGB(28, 22, 14),
CardBorder = Color3.fromRGB(56, 42, 22),
Border = Color3.fromRGB(90, 68, 25)
},
["Monochrome Stealth"] = {
Accent = Color3.fromRGB(220, 220, 230),
AccentLight = Color3.fromRGB(255, 255, 255),
AccentCyan = Color3.fromRGB(180, 180, 195),
CardBg = Color3.fromRGB(20, 20, 24),
CardBorder = Color3.fromRGB(42, 42, 48),
Border = Color3.fromRGB(68, 68, 76)
}
}
local Engine = {
Active = true,
Loaded = false,
Connections = {},
ActiveConfigName = "Default",
ActiveThemeName = "Neon Indigo (Default)",
FPS = 60,
Ping = 0,
PingSeconds = 0.05,
BallCache = {},
HoopCache = {},
OriginalBallData = {},
OriginalArmData = {},
PhantomGuardHitboxes = {},
HasBall = false,
OriginalLighting = {
GlobalShadows = Lighting.GlobalShadows,
FogEnd = Lighting.FogEnd,
Brightness = Lighting.Brightness,
},
Config = {
AutoGreen = {
Enabled = true,
DirectMeterFill = true,
UseKnitRemote = true,
AutoReleaseInput = true,
CycleShotQuality = false,
TweenTime = 0.001,
ShotPower = 1.0,
ShotDelayMs = 265,
},
AutoGuard = {
Enabled = false,
Key = Enum.KeyCode.G,
Mode = "Toggle",
Active = false,
GuardDistance = 3.0,
PredictionTime = 0.14,
MaxRange = 42,
AutoFContest = true,
AutoJumpBlock = true,
SmartHoopCutoff = true,
DefensiveStanceLock = true,
AntiAnkleBreak = true,
BypassMode = "Legit",
SpeedBoost = 1.45,
LegitSpeed = 18.0,
},
GuardHitbox = {
Enabled = false,
Size = 8,
TargetPart = "HumanoidRootPart",
Transparency = 0.6,
},
ReboundSteal = {
Enabled = false,
Key = Enum.KeyCode.T,
OffsetDistance = 2.0,
},
Post = {
Enabled = true,
AutoShove = true,
AutoFace = true,
AutoDash = true,
AutoRange = 6.0,
DashSpeed = 22.0,
PulseShove = true,
PulseInterval = 0.6,
Key = Enum.KeyCode.Q,
Mode = "Toggle",
Active = false,
},
Bots = {
GauntletEnabled = false,
AutoShoot = true,
OnlyThrees = false,
ShotDistance = 24.0,
PickupDelay = 0.15,
},
StealReach = {
Enabled = false,
Key = Enum.KeyCode.R,
Multiplier = 3.2,
ActiveTouchAssist = true,
},
BallMods = {
HitboxEnabled = false,
BallScale = 3.5,
VisualScaling = true,
HitboxTransparency = 0.0,
},
AutoDTC = {
Enabled = true,
Mode = "Direct-To-Chest",
SpeedMultiplier = 1.45,
Interval = 0.08,
},
Movement = {
Enabled = false,
ToggleKey = Enum.KeyCode.V,
SpeedMultiplier = 1.6,
Interval = 0.02,
BypassMethod = "CFrame",
},
ShiftLock = {
Enabled = false,
OnlyOnBall = true,
Mode = "Continuous",
Interval = 0.05,
JitterAngle = 25,
},
Optimizer = {
RemoveGoalEffects = true,
RemoveParticles = false,
RemovePostEffects = false,
UltraFPSBoost = false,
RemoveTextures = false,
},
UI = {
MenuKey = Enum.KeyCode.RightShift,
GamepadMenuKey = Enum.KeyCode.DPadLeft,
KeybindHUD = true,
Accent = Themes["Neon Indigo (Default)"].Accent,
AccentLight = Themes["Neon Indigo (Default)"].AccentLight,
AccentCyan = Themes["Neon Indigo (Default)"].AccentCyan,
CardBg = Themes["Neon Indigo (Default)"].CardBg,
CardBorder = Themes["Neon Indigo (Default)"].CardBorder,
Border = Themes["Neon Indigo (Default)"].Border
}
}
}
shared._InternalCoreInstance = Engine
local UI_Controls = {}
local KeybindRegistry = {}
local ThemeRegistry = {
Accents = {},
AccentLights = {},
AccentCyans = {},
CardBgs = {},
CardBorders = {},
Borders = {}
}
local function RegisterThemedElement(element, propType, propertyName)
propertyName = propertyName or (element:IsA("UIStroke") and "Color" or element:IsA("TextLabel") and "TextColor3" or "BackgroundColor3")
table.insert(ThemeRegistry[propType], { Element = element, Property = propertyName })
end
local CoreThemeMap = {
["Neon Indigo (Default)"] = "Neon Indigo",
["Cyber Cyan"] = "Cyber Cyan",
["Crimson Red"] = "Crimson Red",
["Toxic Emerald"] = "Toxic Emerald",
["Royal Purple"] = "Royal Purple",
["Sunset Amber"] = "Sunset Amber",
["Monochrome Stealth"] = "Monochrome Stealth",
}
local function ApplyTheme(themeName)
local t = Themes[themeName]
if not t then return end
Engine.ActiveThemeName = themeName
Engine.Config.UI.Accent = t.Accent
Engine.Config.UI.AccentLight = t.AccentLight
Engine.Config.UI.AccentCyan = t.AccentCyan
Engine.Config.UI.CardBg = t.CardBg
Engine.Config.UI.CardBorder = t.CardBorder
Engine.Config.UI.Border = t.Border
for _, item in ipairs(ThemeRegistry.Accents) do pcall(function() item.Element[item.Property] = t.Accent end) end
for _, item in ipairs(ThemeRegistry.AccentLights) do pcall(function() item.Element[item.Property] = t.AccentLight end) end
for _, item in ipairs(ThemeRegistry.AccentCyans) do pcall(function() item.Element[item.Property] = t.AccentCyan end) end
for _, item in ipairs(ThemeRegistry.CardBgs) do pcall(function() item.Element[item.Property] = t.CardBg end) end
for _, item in ipairs(ThemeRegistry.CardBorders) do pcall(function() item.Element[item.Property] = t.CardBorder end) end
for _, item in ipairs(ThemeRegistry.Borders) do pcall(function() item.Element[item.Property] = t.Border end) end
if Hub then
local coreThemeName = CoreThemeMap[themeName]
if coreThemeName then
pcall(function() Hub:SetTheme(coreThemeName) end)
end
end
end
local function IsRealBasketball(obj)
if not (obj:IsA("BasePart") or obj:IsA("MeshPart")) then return false end
local name = obj.Name:lower()
local parent = obj.Parent and obj.Parent.Name:lower() or ""
if name:find("net") or name:find("rim") or name:find("hoop") or name:find("backboard") or name:find("trigger") or name:find("sensor") then
return false
end
if parent:find("net") or parent:find("hoop") or parent:find("rim") or parent:find("goal") then
return false
end
if name == "basketball" or name == "ball" or name == "bball" or name:find("basketball") or name:find("gameball") or name:find("matchball") or name:find("rankedball") then
return true
end
if CollectionService:HasTag(obj, "Ball") or CollectionService:HasTag(obj, "Basketball") or obj:GetAttribute("Basketball") or obj:GetAttribute("IsBall") then
return true
end
if obj:IsA("MeshPart") and (obj.MeshId:find("basketball") or (obj.TextureID and obj.TextureID:find("basketball"))) then
return true
end
return false
end
local function RevertBallSizes()
for ball, orig in pairs(Engine.OriginalBallData) do
if ball and ball.Parent then
pcall(function()
local baseSize = ball:GetAttribute("CoreOriginalSize") or orig.Size
ball.Size = baseSize
ball.Transparency = orig.Transparency
ball.CanCollide = orig.CanCollide
local mesh = ball:FindFirstChildOfClass("SpecialMesh")
local baseMeshScale = ball:GetAttribute("CoreOriginalMeshScale") or orig.MeshScale
if mesh and baseMeshScale then mesh.Scale = baseMeshScale end
end)
end
end
table.clear(Engine.OriginalBallData)
end
local function RefreshBallCache()
table.clear(Engine.BallCache)
for _, obj in ipairs(Workspace:GetDescendants()) do
if IsRealBasketball(obj) then
table.insert(Engine.BallCache, obj)
end
end
end
local function RefreshHoopCache()
table.clear(Engine.HoopCache)
for _, obj in ipairs(Workspace:GetDescendants()) do
if obj:IsA("BasePart") then
local name = obj.Name:lower()
if name:find("rim") or name:find("hoop") or name:find("net") or name:find("goal") or name:find("ring") then
local parentName = obj.Parent and obj.Parent.Name:lower() or ""
if not parentName:find("ball") and not name:find("ball") then
table.insert(Engine.HoopCache, obj)
end
end
end
end
end
RefreshBallCache()
RefreshHoopCache()
table.insert(Engine.Connections, Workspace.DescendantAdded:Connect(function(child)
if IsRealBasketball(child) then
if not table.find(Engine.BallCache, child) then
table.insert(Engine.BallCache, child)
end
end
end))
table.insert(Engine.Connections, Workspace.DescendantRemoving:Connect(function(child)
for i = #Engine.BallCache, 1, -1 do
if Engine.BallCache[i] == child then
table.remove(Engine.BallCache, i)
end
end
if Engine.OriginalBallData[child] then
Engine.OriginalBallData[child] = nil
end
end))
task.spawn(function()
while Engine.Active do
task.wait(0.75)
if Engine.Config.BallMods.HitboxEnabled or Engine.Config.StealReach.Enabled then
for _, obj in ipairs(Workspace:GetChildren()) do
if IsRealBasketball(obj) and not table.find(Engine.BallCache, obj) then
table.insert(Engine.BallCache, obj)
end
end
end
end
end)
table.insert(Engine.Connections, RunService.Stepped:Connect(function()
if Engine.Config.BallMods.HitboxEnabled then
for _, ball in ipairs(Engine.BallCache) do
if ball and ball.Parent then
ball.CanCollide = false
ball.Massless = true
end
end
end
end))
local function GetAttackingHoop(oppPosition)
local closestHoop, minDist = nil, math.huge
for _, hoop in ipairs(Engine.HoopCache) do
if hoop and hoop.Parent then
local dist = (hoop.Position - oppPosition).Magnitude
if dist < minDist and dist > 3 then
minDist = dist
closestHoop = hoop
end
end
end
return closestHoop
end
local CachedShootRemotes = {}
local function FindShootRemotes()
if #CachedShootRemotes > 0 then return CachedShootRemotes end
local knit = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Knit")
local services = knit and knit:FindFirstChild("Services")
if services then
local control = services:FindFirstChild("ControlService")
local re = control and control:FindFirstChild("RE")
local releaseRemote = re and re:FindFirstChild("Shoot")
if releaseRemote then
table.insert(CachedShootRemotes, releaseRemote)
return CachedShootRemotes
end
for _, s in ipairs(services:GetChildren()) do
local sre = s:FindFirstChild("RE")
if sre then
for _, remote in ipairs(sre:GetChildren()) do
if remote.Name:lower() == "shoot" then
table.insert(CachedShootRemotes, remote)
end
end
end
end
if #CachedShootRemotes > 0 then return CachedShootRemotes end
end
for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
if obj.Name:lower() == "shoot" then
if not table.find(CachedShootRemotes, obj) then
table.insert(CachedShootRemotes, obj)
end
end
end
end
return CachedShootRemotes
end
local function PlayerHasBall(player)
player = player or LocalPlayer
local char = player.Character
if not char then return false end
if char:GetAttribute("HasBall") == true or char:GetAttribute("HoldingBall") == true or char:GetAttribute("Dribbling") == true then
return true
end
local bTool = char:FindFirstChild("Basketball") or char:FindFirstChildOfClass("Tool")
if bTool and bTool.Name:lower():find("ball") then return true end
for _, part in ipairs(char:GetChildren()) do
if part:IsA("BasePart") and part.Name:lower():find("ball") then
return true
end
for _, child in ipairs(part:GetChildren()) do
if (child:IsA("Weld") or child:IsA("Motor6D") or child:IsA("WeldConstraint")) and child.Part1 and child.Part1.Name:lower():find("ball") then
return true
end
end
end
return false
end
local function GetPlayerFromModel(model)
for _, plr in ipairs(Players:GetPlayers()) do
if plr.Character == model then return plr end
end
return nil
end
local function IsOnDifferentTeam(model)
local otherPlayer = GetPlayerFromModel(model)
if not otherPlayer then return true end
if otherPlayer == LocalPlayer then return false end
local myTeam = LocalPlayer.Team
local otherTeam = otherPlayer.Team
if not myTeam or not otherTeam then return true end
if myTeam ~= otherTeam then return true end
local teamName = string.lower(myTeam.Name)
if teamName == "lobby" or teamName == "spectator" or teamName == "spec" or teamName == "free" or teamName:find("gym") or teamName:find("practice") then
return true
end
return false
end
local function FindOpponentWithBall()
local myChar = LocalPlayer.Character
local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
if not myRoot then return nil, nil end
local bestOpponent = nil
local bestOpponentRoot = nil
local closestBallDistance = math.huge
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
if IsOnDifferentTeam(plr.Character) then
local oppChar = plr.Character
local oppRoot = oppChar.HumanoidRootPart
local oppHum = oppChar:FindFirstChildOfClass("Humanoid")
if oppHum and oppHum.Health > 0 and PlayerHasBall(plr) then
local dist = (oppRoot.Position - myRoot.Position).Magnitude
if dist < closestBallDistance then
closestBallDistance = dist
bestOpponent = oppChar
bestOpponentRoot = oppRoot
end
end
end
end
end
if bestOpponent and bestOpponentRoot then
return bestOpponent, bestOpponentRoot
end
for _, ball in ipairs(Engine.BallCache) do
if ball and ball.Parent then
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
if IsOnDifferentTeam(plr.Character) then
local oppChar = plr.Character
local oppRoot = oppChar.HumanoidRootPart
local oppHum = oppChar:FindFirstChildOfClass("Humanoid")
if oppHum and oppHum.Health > 0 then
local ballDistToOpp = (ball.Position - oppRoot.Position).Magnitude
if ballDistToOpp <= 6.0 then
local distToMe = (oppRoot.Position - myRoot.Position).Magnitude
if distToMe < closestBallDistance then
closestBallDistance = distToMe
bestOpponent = oppChar
bestOpponentRoot = oppRoot
end
end
end
end
end
end
end
end
if bestOpponent and bestOpponentRoot then
return bestOpponent, bestOpponentRoot
end
local nearestOpp, minOppDist = nil, Engine.Config.AutoGuard.MaxRange
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
if IsOnDifferentTeam(plr.Character) then
local oppChar = plr.Character
local oppRoot = oppChar.HumanoidRootPart
local oppHum = oppChar:FindFirstChildOfClass("Humanoid")
if oppHum and oppHum.Health > 0 then
local d = (oppRoot.Position - myRoot.Position).Magnitude
if d < minOppDist then
minOppDist = d
nearestOpp = oppChar
end
end
end
end
end
if nearestOpp then
return nearestOpp, nearestOpp.HumanoidRootPart
end
return nil, nil
end
local function DetectBallHand(char)
char = char or LocalPlayer.Character
if not char then return "right" end
local tool = char:FindFirstChild("Basketball") or char:FindFirstChildOfClass("Tool")
if tool then
local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
local root = char:FindFirstChild("HumanoidRootPart")
if handle and root then
local rel = root.CFrame:ToObjectSpace(handle.CFrame)
return rel.X > 0 and "right" or "left"
end
end
return "right"
end
local function ProtectDefenderHumanoid(hum)
if not hum then return end
if Engine.Config.AutoGuard.AntiAnkleBreak then
pcall(function()
hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
hum.PlatformStanding = false
end)
end
end
local ArmPartNames = {
"RightHand", "LeftHand",
"RightLowerArm", "LeftLowerArm",
"RightUpperArm", "LeftUpperArm",
"Right Arm", "Left Arm",
"Right Leg", "Left Leg"
}
local function RestoreArms(character)
character = character or LocalPlayer.Character
if not character then return end
for part, orig in pairs(Engine.OriginalArmData) do
if part and part.Parent then
pcall(function()
part.Size = orig.Size
part.Transparency = orig.Transparency
part.CanCollide = orig.CanCollide
part.Massless = orig.Massless
end)
end
end
table.clear(Engine.OriginalArmData)
end
local function ApplyArmReach(character)
if not Engine.Config.StealReach.Enabled then return end
character = character or LocalPlayer.Character
if not character then return end
local mult = Engine.Config.StealReach.Multiplier
for _, name in ipairs(ArmPartNames) do
local part = character:FindFirstChild(name)
if part and part:IsA("BasePart") then
if not Engine.OriginalArmData[part] then
Engine.OriginalArmData[part] = {
Size = part.Size,
Transparency = part.Transparency,
CanCollide = part.CanCollide,
Massless = part.Massless
}
end
pcall(function()
local orig = Engine.OriginalArmData[part]
part.Size = orig.Size * mult
part.Transparency = 1
part.CanCollide = false
part.CanTouch = true
part.Massless = true
end)
end
end
end
local function SetupCharacterReach(char)
task.wait(0.5)
if Engine.Config.StealReach.Enabled then
ApplyArmReach(char)
end
char.DescendantAdded:Connect(function(desc)
if Engine.Config.StealReach.Enabled and table.find(ArmPartNames, desc.Name) then
task.wait(0.1)
ApplyArmReach(char)
end
end)
end
if LocalPlayer.Character then SetupCharacterReach(LocalPlayer.Character) end
table.insert(Engine.Connections, LocalPlayer.CharacterAdded:Connect(SetupCharacterReach))
local AutoGreenState = {
ShotActive = false,
TargetReleaseTime = 0,
PendingPower = 1.0,
LastRelease = 0,
ShotQualityCycleToggle = false,
SuppressActive = false,
SuppressBallLeft = false,
SuppressStart = 0,
SuppressDeadline = 0,
RtWasDown = false,
GameFired = false,
ShootingFrame = nil,
ShootSignalConn = nil,
MobileButton = nil,
MobileConns = {},
NextHookRetry = 0,
}
local function CleanupStaleAutoGreenInstances()
if type(getgc) ~= "function" then return end
pcall(function()
for _, g in ipairs(getgc(true)) do
if type(g) == "table" then
local okCfg, cfg = pcall(rawget, g, "Config")
if okCfg and type(cfg) == "table" then
local okAg, ag = pcall(rawget, cfg, "AutoGreen")
if okAg and type(ag) == "table" and rawget(ag, "ShotPower") ~= nil and g ~= Engine then
pcall(function() ag.Enabled = false end)
end
end
if g ~= AutoGreenState then
local ok1, tq = pcall(rawget, g, "ShotQualityCycleToggle")
local ok2, sdl = pcall(rawget, g, "SuppressDeadline")
local ok3, pp = pcall(rawget, g, "PendingPower")
local ok4, nhr = pcall(rawget, g, "NextHookRetry")
if ok1 and ok2 and ok3 and ok4 and tq ~= nil and sdl ~= nil and pp ~= nil and nhr ~= nil then
pcall(function()
local c = rawget(g, "ShootSignalConn")
if c then c:Disconnect() end
local mc = rawget(g, "MobileConns")
if type(mc) == "table" then
for _, x in ipairs(mc) do pcall(function() x:Disconnect() end) end
end
end)
rawset(g, "ShootSignalConn", nil)
rawset(g, "ShootingFrame", nil)
rawset(g, "MobileButton", nil)
rawset(g, "MobileConns", {})
rawset(g, "ShotActive", false)
rawset(g, "SuppressActive", false)
rawset(g, "SuppressBallLeft", false)
rawset(g, "SuppressStart", 0)
rawset(g, "SuppressDeadline", 0)
rawset(g, "GameFired", false)
rawset(g, "LastRelease", 0)
rawset(g, "PendingPower", 1.0)
rawset(g, "ShotQualityCycleToggle", false)
end
end
end
end
end)
end
CleanupStaleAutoGreenInstances()
local function AG_GetShootingGui()
local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if not pGui then return nil, nil end
local shooting = nil
pcall(function()
if pGui:FindFirstChild("Visual") then
shooting = pGui.Visual:FindFirstChild("Shooting")
end
end)
if not shooting then
shooting = pGui:FindFirstChild("Shooting", true)
end
if not shooting then return nil, nil end
return shooting, shooting:FindFirstChild("Bar")
end
local function IsBallInHand()
local char = LocalPlayer.Character
if not char then return false end
if char:FindFirstChild("Basketball") then return true end
local tool = char:FindFirstChildOfClass("Tool")
if tool and tool.Name:lower():find("ball") then return true end
if char:GetAttribute("HasBall") == true or char:GetAttribute("HoldingBall") == true then
return true
end
return false
end
local function BeginPostShotSuppression()
AutoGreenState.SuppressActive = true
AutoGreenState.SuppressBallLeft = false
AutoGreenState.SuppressStart = os.clock()
AutoGreenState.SuppressDeadline = os.clock() + 3.0
AutoGreenState.ShotActive = false
end
local function EndPostShotSuppression()
AutoGreenState.SuppressActive = false
AutoGreenState.SuppressBallLeft = false
AutoGreenState.SuppressStart = 0
AutoGreenState.SuppressDeadline = 0
end
local function ApplyReleaseMeterPower(power)
power = power or Engine.Config.AutoGreen.ShotPower or 1.0
if power < 1 then
power = math.min(1, power + 0.001)
end
local _, bar = AG_GetShootingGui()
if not bar then return end
pcall(function()
local target = UDim2.fromScale(1, power)
local tw = TweenService:Create(bar, TweenInfo.new(0.001), { Size = target })
tw:Play()
bar.Size = target
end)
end
local function SendShootKeyRelease()
pcall(function()
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.ButtonR2, false, game)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.ButtonX, false, game)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.ButtonA, false, game)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.ButtonR1, false, game)
end)
end
local function IsShootReleaseInput(input)
if input.KeyCode == Enum.KeyCode.E then return true end
if input.UserInputType == Enum.UserInputType.MouseButton1 then return true end
if GamepadShootKeyCodes[input.KeyCode] then return true end
return false
end
local function HandlePhysicalShootRelease()
if not AutoGreenState.ShotActive then return end
if AutoGreenState.SuppressActive or AutoGreenState.GameFired then return end
local power = AutoGreenState.PendingPower or Engine.Config.AutoGreen.ShotPower
AutoGreenState.ShotActive = false
task.delay(0.045, function() ApplyReleaseMeterPower(power) end)
BeginPostShotSuppression()
end
local function ExecuteShotRelease()
local now = os.clock()
if (now - AutoGreenState.LastRelease) < 0.12 then return end
AutoGreenState.LastRelease = now
if AutoGreenState.GameFired or AutoGreenState.SuppressActive or not IsBallInHand() then
AutoGreenState.ShotActive = false
BeginPostShotSuppression()
return
end
local finalPower = AutoGreenState.PendingPower or Engine.Config.AutoGreen.ShotPower
AutoGreenState.ShotActive = false
if Engine.Config.AutoGreen.AutoReleaseInput then
task.delay(0.045, function() ApplyReleaseMeterPower(finalPower) end)
SendShootKeyRelease()
BeginPostShotSuppression()
return
end
if Engine.Config.AutoGreen.UseKnitRemote then
for _, rem in ipairs(FindShootRemotes()) do
pcall(function()
if rem:IsA("RemoteEvent") then
rem:FireServer(finalPower)
elseif rem:IsA("RemoteFunction") then
rem:InvokeServer(finalPower)
end
end)
end
end
BeginPostShotSuppression()
end
local function StartShotTiming()
if not Engine.Config.AutoGreen.Enabled then return end
if AutoGreenState.SuppressActive then return end
if AutoGreenState.ShotActive then return end
if not IsBallInHand() then return end
local power
if Engine.Config.AutoGreen.CycleShotQuality then
power = AutoGreenState.ShotQualityCycleToggle and 0.95 or 1.0
AutoGreenState.ShotQualityCycleToggle = not AutoGreenState.ShotQualityCycleToggle
else
power = Engine.Config.AutoGreen.ShotPower
end
AutoGreenState.PendingPower = power
AutoGreenState.GameFired = false
AutoGreenState.ShotActive = true
AutoGreenState.TargetReleaseTime = os.clock() + (Engine.Config.AutoGreen.ShotDelayMs / 1000)
end
local function HookMobileShootButton()
pcall(function()
local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if pGui and pGui:FindFirstChild("Main") and pGui.Main:FindFirstChild("Mobile") then
local btn = pGui.Main.Mobile.Holder:FindFirstChild("Shoot")
if btn and btn ~= AutoGreenState.MobileButton then
if AutoGreenState.MobileConns then
for _, c in ipairs(AutoGreenState.MobileConns) do pcall(function() c:Disconnect() end) end
end
AutoGreenState.MobileConns = {}
AutoGreenState.MobileButton = btn
for _, event in ipairs({"MouseButton1Click", "MouseButton1Down", "Activated"}) do
local conn = btn[event]:Connect(function()
StartShotTiming()
end)
table.insert(AutoGreenState.MobileConns, conn)
end
end
end
end)
end
local function HookShootingSignal()
local shooting = AG_GetShootingGui()
if not shooting then return end
if AutoGreenState.ShootingFrame == shooting and AutoGreenState.ShootSignalConn then
return
end
if AutoGreenState.ShootSignalConn then
pcall(function() AutoGreenState.ShootSignalConn:Disconnect() end)
AutoGreenState.ShootSignalConn = nil
end
AutoGreenState.ShootingFrame = shooting
AutoGreenState.ShootSignalConn = shooting:GetPropertyChangedSignal("Visible"):Connect(function()
if shooting.Visible == true then
if AutoGreenState.SuppressActive then
return
end
StartShotTiming()
else
if AutoGreenState.ShotActive then
AutoGreenState.GameFired = true
BeginPostShotSuppression()
end
end
end)
end
table.insert(Engine.Connections, UserInputService.InputBegan:Connect(function(input, gp)
if not Engine.Config.AutoGreen.Enabled then return end
local isControllerShoot = (GamepadShootKeyCodes[input.KeyCode] == true)
local isKbmShoot = (input.KeyCode == Enum.KeyCode.E) or (input.UserInputType == Enum.UserInputType.MouseButton1)
if isControllerShoot or (isKbmShoot and not gp) then
StartShotTiming()
end
end))
table.insert(Engine.Connections, UserInputService.InputEnded:Connect(function(input, gp)
if not Engine.Config.AutoGreen.Enabled then return end
if IsShootReleaseInput(input) then
HandlePhysicalShootRelease()
end
end))
table.insert(Engine.Connections, UserInputService.InputChanged:Connect(function(input, gp)
if not Engine.Config.AutoGreen.Enabled then return end
if input.KeyCode == Enum.KeyCode.ButtonR2 then
local z = input.Position.Z
if z > 0.25 then
if not AutoGreenState.RtWasDown then
AutoGreenState.RtWasDown = true
StartShotTiming()
end
elseif z < 0.15 then
AutoGreenState.RtWasDown = false
HandlePhysicalShootRelease()
end
end
end))
table.insert(Engine.Connections, LocalPlayer.ChildAdded:Connect(function(c)
if c:IsA("PlayerGui") then
task.wait(0.5)
HookMobileShootButton()
HookShootingSignal()
end
end))
HookMobileShootButton()
HookShootingSignal()
table.insert(Engine.Connections, RunService.RenderStepped:Connect(function()
local now = os.clock()
if now >= AutoGreenState.NextHookRetry then
AutoGreenState.NextHookRetry = now + 0.25
HookShootingSignal()
HookMobileShootButton()
end
if AutoGreenState.ShotActive and not IsBallInHand() then
AutoGreenState.GameFired = true
BeginPostShotSuppression()
end
if AutoGreenState.SuppressActive then
local hasBall = IsBallInHand()
if not hasBall then
AutoGreenState.SuppressBallLeft = true
elseif AutoGreenState.SuppressBallLeft or (now - AutoGreenState.SuppressStart) >= 1.4 then
EndPostShotSuppression()
end
if AutoGreenState.SuppressActive and now >= AutoGreenState.SuppressDeadline then
EndPostShotSuppression()
end
end
if AutoGreenState.ShotActive and now >= AutoGreenState.TargetReleaseTime then
if AutoGreenState.SuppressActive or AutoGreenState.GameFired or not IsBallInHand() then
AutoGreenState.ShotActive = false
if not AutoGreenState.SuppressActive then
BeginPostShotSuppression()
end
else
ExecuteShotRelease()
end
end
end))
local PostState = {
ServerActive = false,
ServerHand = nil,
LastTick = 0,
NextPulse = 0,
PulseUntil = 0,
}
local function GetPostingRemote()
local packages = ReplicatedStorage:FindFirstChild("Packages")
local knit = packages and packages:FindFirstChild("Knit")
local services = knit and knit:FindFirstChild("Services")
local control = services and services:FindFirstChild("ControlService")
local re = control and control:FindFirstChild("RE")
return re and re:FindFirstChild("Posting") or nil
end
local function GetPostHand()
local hand = DetectBallHand(LocalPlayer.Character)
return hand == "left" and "Left" or "Right"
end
local function FindShoveTarget()
local char = LocalPlayer.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
if not root then return nil end
local best, bestDist = nil, Engine.Config.Post.AutoRange
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
local oRoot = plr.Character:FindFirstChild("HumanoidRootPart")
local oHum = plr.Character:FindFirstChildOfClass("Humanoid")
if oRoot and oHum and oHum.Health > 0 and IsOnDifferentTeam(plr.Character) then
local d = (oRoot.Position - root.Position).Magnitude
if d <= bestDist then
best = plr.Character
bestDist = d
end
end
end
end
return best
end
local function FlushPosting(force)
local remote = GetPostingRemote()
if not remote then return end
local char = LocalPlayer.Character
local hasBall = char and IsBallInHand()
local desired = Engine.Config.Post.Enabled and hasBall and (Engine.Config.Post.Active or (Engine.Config.Post.AutoShove and FindShoveTarget() ~= nil))
local hand = GetPostHand()
if desired then
if force or not PostState.ServerActive or PostState.ServerHand ~= hand then
PostState.ServerActive = true
PostState.ServerHand = hand
pcall(function() remote:FireServer(true, hand) end)
end
elseif PostState.ServerActive then
local oldHand = PostState.ServerHand or hand
PostState.ServerActive = false
PostState.ServerHand = nil
pcall(function() remote:FireServer(false, oldHand) end)
end
end
table.insert(Engine.Connections, RunService.RenderStepped:Connect(function()
local now = os.clock()
local dt = math.clamp(now - PostState.LastTick, 0, 0.08)
PostState.LastTick = now
FlushPosting(false)
if PostState.ServerActive and (Engine.Config.Post.AutoFace or Engine.Config.Post.AutoDash) then
local char = LocalPlayer.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
local target = FindShoveTarget()
local tRoot = target and target:FindFirstChild("HumanoidRootPart")
if root and tRoot then
local pos = root.Position
local flat = Vector3.new(tRoot.Position.X - pos.X, 0, tRoot.Position.Z - pos.Z)
local dist = flat.Magnitude
local moveRange = Engine.Config.Post.Active and Engine.Config.Post.AutoRange or math.min(Engine.Config.Post.AutoRange, 5.0)
if dist <= moveRange and dist > 0.05 then
local dir = flat.Unit
local newPos = pos
if Engine.Config.Post.AutoDash and dt > 0 then
local contactDist = 2.1
local retreatDist = 5.0
if Engine.Config.Post.PulseShove and dist <= 5.5 and now >= PostState.NextPulse then
PostState.NextPulse = now + math.clamp(Engine.Config.Post.PulseInterval, 0.25, 2.0)
PostState.PulseUntil = now + 0.16
end
local desiredDist = contactDist
if now < PostState.PulseUntil then desiredDist = retreatDist end
local diff = dist - desiredDist
if math.abs(diff) > 0.12 then
local speed = math.clamp(Engine.Config.Post.DashSpeed, 4, 60)
local step = math.min(math.abs(diff), speed * dt)
newPos = pos + dir * (diff > 0 and step or -step)
end
end
if Engine.Config.Post.AutoFace then
local faceTarget = CFrame.lookAt(newPos, newPos + dir)
local angle = (GetPostHand() == "Left") and 90 or -90
root.CFrame = faceTarget * CFrame.Angles(0, math.rad(angle), 0)
elseif newPos ~= pos then
root.CFrame = CFrame.new(newPos) * (root.CFrame - root.Position)
end
end
else
PostState.NextPulse = 0
PostState.PulseUntil = 0
end
end
end))
table.insert(Engine.Connections, LocalPlayer.CharacterRemoving:Connect(function()
if PostState.ServerActive then
local remote = GetPostingRemote()
if remote then pcall(function() remote:FireServer(false, PostState.ServerHand or "Right") end) end
end
PostState.ServerActive = false
PostState.ServerHand = nil
PostState.NextPulse = 0
PostState.PulseUntil = 0
end))
local BotState = {
NextAttempt = 0,
PendingShotAt = 0,
LastCourt = nil,
}
local GauntletGeom = { Court = nil, Goal = nil, Floor = nil, ThreeDist = 21.5 }
local function FindGauntletBot()
for _, m in ipairs(Workspace:GetChildren()) do
if m:IsA("Model") and string.match(m.Name, "^CPU_%d+$") then
local hum = m:FindFirstChildOfClass("Humanoid")
local root = m:FindFirstChild("HumanoidRootPart")
if hum and root and hum.Health > 0 then
return m, root
end
end
end
return nil
end
local function GetGauntletGeometry()
local gameFolder = Workspace:FindFirstChild("Game")
local courts = gameFolder and gameFolder:FindFirstChild("Courts")
local court = courts and courts:FindFirstChild("GauntletCourt")
if not court then return nil end
if GauntletGeom.Court ~= court or not GauntletGeom.Goal or not GauntletGeom.Goal.Parent or not GauntletGeom.Floor or not GauntletGeom.Floor.Parent then
local goalPart = nil
local basket = court:FindFirstChild("Basket")
if basket then
for _, d in ipairs(basket:GetDescendants()) do
if d:IsA("BasePart") and d.Name == "Goal" then goalPart = d break end
end
end
local floorPart = nil
local floor = court:FindFirstChild("Floor")
if floor then
local bestArea = 0
for _, d in ipairs(floor:GetDescendants()) do
if d:IsA("BasePart") then
local area = d.Size.X * d.Size.Z
if area > bestArea then
bestArea = area
floorPart = d
end
end
end
end
if not (goalPart and floorPart) then return nil end
local maxTwoRadius = 0
local twoPt = court:FindFirstChild("2PT")
if twoPt then
for _, d in ipairs(twoPt:GetDescendants()) do
if d:IsA("BasePart") then
local dx = d.Position.X - goalPart.Position.X
local dz = d.Position.Z - goalPart.Position.Z
local r = math.sqrt(dx * dx + dz * dz)
if r > maxTwoRadius then maxTwoRadius = r end
end
end
end
GauntletGeom.Court = court
GauntletGeom.Goal = goalPart
GauntletGeom.Floor = floorPart
GauntletGeom.ThreeDist = maxTwoRadius > 5 and (maxTwoRadius + 3.0) or 21.5
end
return GauntletGeom.Goal, GauntletGeom.Floor, GauntletGeom.ThreeDist
end
local function ChooseGauntletShotSpot(goalPos, floorPart, botRoot, desiredDist, minRadius)
local minX = floorPart.Position.X - floorPart.Size.X * 0.5 + 6
local maxX = floorPart.Position.X + floorPart.Size.X * 0.5 - 6
local minZ = floorPart.Position.Z - floorPart.Size.Z * 0.5 + 6
local maxZ = floorPart.Position.Z + floorPart.Size.Z * 0.5 - 6
local rootY = floorPart.Position.Y + floorPart.Size.Y * 0.5 + 2.5
local bestSpot, bestScore = nil, -math.huge
local botPos = botRoot and botRoot.Position or Vector3.zero
local radii = {desiredDist, desiredDist + 3, desiredDist - 3}
if minRadius and minRadius > 0 then radii = {desiredDist} end
for _, radius in ipairs(radii) do
if radius >= 10 and radius >= (minRadius or 0) then
for angleDeg = 0, 345, 15 do
local a = math.rad(angleDeg)
local x = goalPos.X + math.cos(a) * radius
local z = goalPos.Z + math.sin(a) * radius
if x >= minX and x <= maxX and z >= minZ and z <= maxZ then
local spot = Vector3.new(x, rootY, z)
local botDist = (spot - botPos).Magnitude
local score = botDist - math.abs(radius - desiredDist) * 0.35
if score > bestScore then
bestScore = score
bestSpot = spot
end
end
end
end
end
return bestSpot
end
local function PickBotShotPower()
local ag = Engine.Config.AutoGreen
if ag.CycleShotQuality then
local power = AutoGreenState.ShotQualityCycleToggle and 0.95 or 1.0
AutoGreenState.ShotQualityCycleToggle = not AutoGreenState.ShotQualityCycleToggle
return power
end
return ag.ShotPower or 1.0
end
local function StartGauntletShot()
if AutoGreenState.ShotActive or AutoGreenState.SuppressActive then return false end
local power = PickBotShotPower()
AutoGreenState.PendingPower = power
AutoGreenState.GameFired = false
AutoGreenState.ShotActive = true
AutoGreenState.TargetReleaseTime = os.clock() + math.max(0.05, (Engine.Config.AutoGreen.ShotDelayMs or 265) / 1000)
pcall(function()
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
end)
return true
end
table.insert(Engine.Connections, RunService.RenderStepped:Connect(function()
local cfg = Engine.Config.Bots
if not cfg.GauntletEnabled then
BotState.PendingShotAt = 0
BotState.LastCourt = nil
return
end
local courtAttr = LocalPlayer:GetAttribute("Court")
if courtAttr == nil then
BotState.PendingShotAt = 0
BotState.LastCourt = nil
return
end
local botChar, botRoot = FindGauntletBot()
if not botChar then
BotState.PendingShotAt = 0
return
end
local now = os.clock()
local char = LocalPlayer.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
if not root then return end
if BotState.LastCourt ~= courtAttr then
BotState.LastCourt = courtAttr
BotState.NextAttempt = now + 0.3
BotState.PendingShotAt = 0
end
local hasBall = IsBallInHand()
if hasBall then
if cfg.AutoShoot and now >= BotState.NextAttempt and not AutoGreenState.ShotActive and not AutoGreenState.SuppressActive then
local goal, floor, threeDist = GetGauntletGeometry()
if goal and floor then
if BotState.PendingShotAt == 0 then
local desiredDist = cfg.OnlyThrees and threeDist or math.clamp(cfg.ShotDistance, 14, 32)
local spot = ChooseGauntletShotSpot(goal.Position, floor, botRoot, desiredDist, cfg.OnlyThrees and threeDist or 0)
if spot then
root.CFrame = CFrame.lookAt(spot, Vector3.new(goal.Position.X, spot.Y, goal.Position.Z))
BotState.PendingShotAt = now + 0.04
end
elseif now >= BotState.PendingShotAt then
BotState.PendingShotAt = 0
if IsBallInHand() then
if StartGauntletShot() then
BotState.NextAttempt = now + math.max(0.25, cfg.PickupDelay) + 0.85
end
end
end
end
end
else
BotState.PendingShotAt = 0
end
end))
local function Notify(title, message, duration, nType)
duration = duration or 3
local accentCol = Engine.Config.UI.Accent
if nType == "Success" then accentCol = Color3.fromRGB(52, 211, 153)
elseif nType == "Warning" then accentCol = Color3.fromRGB(251, 191, 36)
elseif nType == "Error" then accentCol = Color3.fromRGB(251, 113, 133) end
if Hub then
Hub:Notify({
Title = string.upper(tostring(title)),
Text = tostring(message),
Duration = duration,
Accent = accentCol,
})
end
end
local PhantomContainer = Instance.new("Folder")
PhantomContainer.Name = "CorePhantomHitboxes"
PhantomContainer.Parent = Workspace.Terrain
local function RemovePhantomHitbox(player)
if Engine.PhantomGuardHitboxes[player] then
pcall(function() Engine.PhantomGuardHitboxes[player]:Destroy() end)
Engine.PhantomGuardHitboxes[player] = nil
end
end
local function ClearAllPhantomHitboxes()
for p, _ in pairs(Engine.PhantomGuardHitboxes) do RemovePhantomHitbox(p) end
table.clear(Engine.PhantomGuardHitboxes)
end
local function GetOrCreatePhantomHitbox(player)
if Engine.PhantomGuardHitboxes[player] and Engine.PhantomGuardHitboxes[player].Parent then
return Engine.PhantomGuardHitboxes[player]
end
local phantom = Instance.new("Part")
phantom.Name = "GuardHitbox_" .. player.Name
phantom.Shape = Enum.PartType.Ball
phantom.Material = Enum.Material.ForceField
phantom.Color = Engine.Config.UI.Accent
phantom.Transparency = Engine.Config.GuardHitbox.Transparency
phantom.CanCollide = false
phantom.CanTouch = true
phantom.CanQuery = false
phantom.CastShadow = false
phantom.Massless = true
phantom.Anchored = true
phantom.Parent = PhantomContainer
Engine.PhantomGuardHitboxes[player] = phantom
return phantom
end
local function RegisterPlayerLifecycle(player)
player.CharacterRemoving:Connect(function()
RemovePhantomHitbox(player)
end)
end
for _, p in ipairs(Players:GetPlayers()) do RegisterPlayerLifecycle(p) end
table.insert(Engine.Connections, Players.PlayerAdded:Connect(RegisterPlayerLifecycle))
table.insert(Engine.Connections, Players.PlayerRemoving:Connect(function(p)
RemovePhantomHitbox(p)
end))
KeybindHudGui = Instance.new("ScreenGui")
KeybindHudGui.Name = "CoreKeybindHUD"
KeybindHudGui.ResetOnSpawn = false
KeybindHudGui.DisplayOrder = 999998
KeybindHudGui.Parent = GetSafeGuiParent()
local KeybindHudFrame = Instance.new("Frame")
KeybindHudFrame.Name = "HUD"
KeybindHudFrame.Size = UDim2.new(0, 230, 0, 36)
KeybindHudFrame.Position = UDim2.new(0, 20, 0.45, 0)
KeybindHudFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 22)
KeybindHudFrame.BackgroundTransparency = 0.15
KeybindHudFrame.BorderSizePixel = 0
KeybindHudFrame.Active = true
KeybindHudFrame.ClipsDescendants = true
KeybindHudFrame.Parent = KeybindHudGui
local HudCorner = Instance.new("UICorner")
HudCorner.CornerRadius = UDim.new(0, 12)
HudCorner.Parent = KeybindHudFrame
local HudStroke = Instance.new("UIStroke")
HudStroke.Thickness = 1.2
HudStroke.Color = Engine.Config.UI.Accent
HudStroke.Parent = KeybindHudFrame
RegisterThemedElement(HudStroke, "Accents", "Color")
local HudHeader = Instance.new("Frame")
HudHeader.Size = UDim2.new(1, 0, 0, 28)
HudHeader.BackgroundTransparency = 1
HudHeader.Parent = KeybindHudFrame
local HudTitle = Instance.new("TextLabel")
HudTitle.Text = "ACTIVE KEYBINDS"
HudTitle.Font = Enum.Font.GothamBold
HudTitle.TextSize = 11
HudTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
HudTitle.Position = UDim2.new(0, 12, 0, 6)
HudTitle.Size = UDim2.new(1, -24, 0, 16)
HudTitle.TextXAlignment = Enum.TextXAlignment.Left
HudTitle.BackgroundTransparency = 1
HudTitle.Parent = HudHeader
local HudDivider = Instance.new("Frame")
HudDivider.Size = UDim2.new(1, -24, 0, 1)
HudDivider.Position = UDim2.new(0, 12, 0, 27)
HudDivider.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
HudDivider.BorderSizePixel = 0
HudDivider.Parent = HudHeader
local HudList = Instance.new("Frame")
HudList.Position = UDim2.new(0, 12, 0, 34)
HudList.Size = UDim2.new(1, -24, 0, 0)
HudList.AutomaticSize = Enum.AutomaticSize.Y
HudList.BackgroundTransparency = 1
HudList.Parent = KeybindHudFrame
local HudLayout = Instance.new("UIListLayout")
HudLayout.SortOrder = Enum.SortOrder.LayoutOrder
HudLayout.Padding = UDim.new(0, 4)
HudLayout.Parent = HudList
local LastKeybindHudSignature = nil
local function RefreshKeybindHUD(force)
local signatureParts = { tostring(Engine.Config.UI.KeybindHUD) }
for _, item in ipairs(KeybindRegistry) do
local key = item.GetKey and item.GetKey() or Enum.KeyCode.None
local active = item.GetActive and item.GetActive() or false
table.insert(signatureParts, tostring(item.Name) .. "=" .. tostring(key and key.Name or "None") .. ":" .. tostring(active))
end
local signature = table.concat(signatureParts, "|")
if not force and signature == LastKeybindHudSignature then
return
end
LastKeybindHudSignature = signature
for _, child in ipairs(HudList:GetChildren()) do
if child:IsA("Frame") then child:Destroy() end
end
local count = 0
for _, item in ipairs(KeybindRegistry) do
if item.GetKey and item.GetKey() ~= Enum.KeyCode.None then
count = count + 1
local row = Instance.new("Frame")
row.Size = UDim2.new(1, 0, 0, 20)
row.BackgroundTransparency = 1
row.Parent = HudList
local formattedKey = FormatKeyName(item.GetKey())
local active = item.GetActive and item.GetActive() or false
local tag = Instance.new("TextLabel")
tag.Text = "[" .. formattedKey .. "] " .. item.Name
tag.Font = Enum.Font.GothamMedium
tag.TextSize = 11
tag.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 175)
tag.TextXAlignment = Enum.TextXAlignment.Left
tag.TextYAlignment = Enum.TextYAlignment.Center
tag.Size = UDim2.new(1, -65, 1, 0)
tag.Position = UDim2.new(0, 0, 0, 0)
tag.BackgroundTransparency = 1
tag.TextTruncate = Enum.TextTruncate.AtEnd
tag.TextWrapped = false
tag.ClipsDescendants = true
tag.Parent = row
local stateLbl = Instance.new("TextLabel")
stateLbl.Text = active and "[ACTIVE]" or "[OFF]"
stateLbl.Font = Enum.Font.GothamBold
stateLbl.TextSize = 10
stateLbl.TextColor3 = active and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(110, 110, 130)
stateLbl.TextXAlignment = Enum.TextXAlignment.Right
stateLbl.TextYAlignment = Enum.TextYAlignment.Center
stateLbl.Size = UDim2.new(0, 60, 1, 0)
stateLbl.Position = UDim2.new(1, -60, 0, 0)
stateLbl.BackgroundTransparency = 1
stateLbl.TextWrapped = false
stateLbl.Parent = row
end
end
local targetH = 44 + (count * 24)
KeybindHudFrame.Visible = Engine.Config.UI.KeybindHUD and (count > 0)
TweenService:Create(KeybindHudFrame, TweenInfo.new(0.2), {Size = UDim2.new(0, 230, 0, targetH)}):Play()
end
local hudDragging, hudDragStart, hudStartPos
KeybindHudFrame.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
hudDragging = true
hudDragStart = input.Position
hudStartPos = KeybindHudFrame.Position
input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then hudDragging = false end
end)
end
end)
KeybindHudFrame.InputChanged:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
if hudDragging then
local delta = input.Position - hudDragStart
KeybindHudFrame.Position = UDim2.new(hudStartPos.X.Scale, hudStartPos.X.Offset + delta.X, hudStartPos.Y.Scale, hudStartPos.Y.Offset + delta.Y)
end
end
end)
local LastGuardOpponentPos = nil
local LastJumpBlockTime = 0
local GuardStanceOwned = false
local LastGuardStanceToggle = 0
local GuardMoveVelocity = Vector3.zero
local function GetGuardRemote()
local packages = ReplicatedStorage:FindFirstChild("Packages")
local knit = packages and packages:FindFirstChild("Knit")
local services = knit and knit:FindFirstChild("Services")
local control = services and services:FindFirstChild("ControlService")
local re = control and control:FindFirstChild("RE")
return re and re:FindFirstChild("Guard") or nil
end
local function ApplyGuardStance(desired)
pcall(function()
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
end)
task.delay(0.05, function()
pcall(function()
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
end)
end)
task.delay(0.30, function()
local char = LocalPlayer.Character
if char and (char:GetAttribute("Guarding") == true) ~= desired then
local remote = GetGuardRemote()
if remote then
pcall(function() remote:FireServer(desired) end)
end
end
end)
end
local function ReleaseOwnedGuardStance(char, now)
if not GuardStanceOwned then return end
local guarding = char and char:GetAttribute("Guarding") == true
if guarding and (now - LastGuardStanceToggle) >= 0.3 then
LastGuardStanceToggle = now
ApplyGuardStance(false)
end
GuardStanceOwned = false
end
local MovementState = { LastTick = 0 }
local DTCState = { LastTick = 0, StepToggle = false }
local MoveRayParams = RaycastParams.new()
MoveRayParams.FilterType = Enum.RaycastFilterType.Exclude
local function UpdateMovementRayFilter(char)
if char then MoveRayParams.FilterDescendantsInstances = {char} end
end
UpdateMovementRayFilter(LocalPlayer.Character)
table.insert(Engine.Connections, LocalPlayer.CharacterAdded:Connect(UpdateMovementRayFilter))
table.insert(Engine.Connections, RunService.Heartbeat:Connect(function(dt)
if not Engine.Active then return end
local now = os.clock()
Engine.HasBall = PlayerHasBall(LocalPlayer)
local char = LocalPlayer.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if Engine.Config.BallMods.HitboxEnabled then
local scale = Engine.Config.BallMods.BallScale
local transparency = Engine.Config.BallMods.HitboxTransparency
for _, ball in ipairs(Engine.BallCache) do
if ball and ball.Parent then
local origSize = ball:GetAttribute("CoreOriginalSize")
local mesh = ball:FindFirstChildOfClass("SpecialMesh")
local origMeshScale = ball:GetAttribute("CoreOriginalMeshScale")
if not origSize then
local currentSize = ball.Size
if currentSize.X > 4 or currentSize.Y > 4 or currentSize.Z > 4 then
origSize = Vector3.new(1.3, 1.3, 1.3)
else
origSize = currentSize
end
ball:SetAttribute("CoreOriginalSize", origSize)
if mesh then
origMeshScale = mesh.Scale
if origMeshScale.X > 4 or origMeshScale.Y > 4 or origMeshScale.Z > 4 then
origMeshScale = Vector3.new(1, 1, 1)
end
ball:SetAttribute("CoreOriginalMeshScale", origMeshScale)
end
end
if not Engine.OriginalBallData[ball] then
Engine.OriginalBallData[ball] = {
Size = origSize,
Transparency = ball.Transparency,
CanCollide = ball.CanCollide,
MeshScale = origMeshScale or Vector3.new(1, 1, 1)
}
end
pcall(function()
local targetSize = origSize * scale
if (ball.Size - targetSize).Magnitude > 0.05 then
ball.Size = targetSize
end
ball.CanTouch = true
ball.CanCollide = false
ball.Transparency = transparency
if mesh and origMeshScale then
mesh.Scale = Engine.Config.BallMods.VisualScaling and (origMeshScale * scale) or origMeshScale
end
if firetouchinterest and root and not Engine.HasBall then
local dist = (ball.Position - root.Position).Magnitude
if dist <= (origSize.X * scale * 0.6) + 4 then
firetouchinterest(root, ball, 0)
firetouchinterest(root, ball, 1)
end
end
end)
end
end
end
if Engine.Config.StealReach.Enabled and char and not Engine.HasBall then
local reachMult = Engine.Config.StealReach.Multiplier
local maxReachDist = reachMult * 3.5
for _, ball in ipairs(Engine.BallCache) do
if ball and ball.Parent then
local bPos = ball.Position
local rPos = root and root.Position or Vector3.zero
local distToBall = (bPos - rPos).Magnitude
if distToBall <= maxReachDist then
for _, name in ipairs(ArmPartNames) do
local armPart = char:FindFirstChild(name)
if armPart and armPart:IsA("BasePart") then
pcall(function()
if firetouchinterest then
firetouchinterest(armPart, ball, 0)
firetouchinterest(armPart, ball, 1)
end
end)
end
end
end
end
end
end
if Engine.Config.GuardHitbox.Enabled then
local sizeVal = Engine.Config.GuardHitbox.Size
local transVal = Engine.Config.GuardHitbox.Transparency
local targetMode = Engine.Config.GuardHitbox.TargetPart
for _, player in ipairs(Players:GetPlayers()) do
if player ~= LocalPlayer and player.Character then
local pChar = player.Character
local pHum = pChar:FindFirstChildOfClass("Humanoid")
local targetPart = (targetMode == "HumanoidRootPart" and pChar:FindFirstChild("HumanoidRootPart"))
or (targetMode == "Torso" and (pChar:FindFirstChild("Torso") or pChar:FindFirstChild("UpperTorso")))
or (pChar:FindFirstChild("RightHand") or pChar:FindFirstChild("HumanoidRootPart"))
if targetPart and pHum and pHum.Health > 0 then
local phantom = GetOrCreatePhantomHitbox(player)
phantom.Size = Vector3.new(sizeVal, sizeVal, sizeVal)
phantom.CFrame = targetPart.CFrame
phantom.Transparency = transVal
phantom.Color = Engine.Config.UI.Accent
if firetouchinterest and #Engine.BallCache > 0 then
for _, ball in ipairs(Engine.BallCache) do
if ball and ball.Parent then
local dist = (ball.Position - targetPart.Position).Magnitude
if dist <= (sizeVal * 0.5) + 2 then
pcall(function()
firetouchinterest(targetPart, ball, 0)
firetouchinterest(targetPart, ball, 1)
end)
end
end
end
end
else
RemovePhantomHitbox(player)
end
end
end
else
if next(Engine.PhantomGuardHitboxes) ~= nil then ClearAllPhantomHitboxes() end
end
if not (char and root and hum and hum.Health > 0) then return end
if Engine.Config.AutoGuard.Enabled and Engine.Config.AutoGuard.Active and not Engine.HasBall then
ProtectDefenderHumanoid(hum)
local oppChar, oppRoot = FindOpponentWithBall()
if oppChar and oppRoot and oppRoot.Parent then
local oppHum = oppChar:FindFirstChildOfClass("Humanoid")
local currentOppPos = oppRoot.Position
local distToOpp = (root.Position - currentOppPos).Magnitude
if distToOpp <= Engine.Config.AutoGuard.MaxRange then
local rawVel = oppRoot.AssemblyLinearVelocity or Vector3.zero
local oppVel = Vector3.new(rawVel.X, 0, rawVel.Z)
if LastGuardOpponentPos then
local deltaPos = (currentOppPos - LastGuardOpponentPos)
local calcVel = Vector3.new(deltaPos.X, 0, deltaPos.Z) / math.max(dt, 0.001)
oppVel = oppVel:Lerp(calcVel, 0.4)
end
LastGuardOpponentPos = currentOppPos
local predOppPos = currentOppPos + (oppVel * Engine.Config.AutoGuard.PredictionTime)
local targetHoop = Engine.Config.AutoGuard.SmartHoopCutoff and GetAttackingHoop(currentOppPos)
local guardOffsetDir
if targetHoop then
local hoopFlat = Vector3.new(targetHoop.Position.X, currentOppPos.Y, targetHoop.Position.Z)
local toHoop = (hoopFlat - predOppPos)
if toHoop.Magnitude > 0.5 then
guardOffsetDir = toHoop.Unit
else
local oppLook = oppRoot.CFrame.LookVector
guardOffsetDir = Vector3.new(oppLook.X, 0, oppLook.Z).Unit
end
else
local oppLook = oppRoot.CFrame.LookVector
guardOffsetDir = Vector3.new(oppLook.X, 0, oppLook.Z).Unit
end
local mode = Engine.Config.AutoGuard.BypassMode
local targetGuardPos = predOppPos + (guardOffsetDir * Engine.Config.AutoGuard.GuardDistance)
if mode == "Legit" then
local sideAng = math.sin(now * 1.7 + (LocalPlayer.UserId % 7)) * 0.22
local offsetFlat = Vector3.new(targetGuardPos.X - predOppPos.X, 0, targetGuardPos.Z - predOppPos.Z)
if offsetFlat.Magnitude > 0.1 then
local rotatedOffset = CFrame.Angles(0, sideAng, 0):VectorToWorldSpace(offsetFlat)
targetGuardPos = Vector3.new(predOppPos.X + rotatedOffset.X, root.Position.Y, predOppPos.Z + rotatedOffset.Z)
end
end
targetGuardPos = Vector3.new(targetGuardPos.X, root.Position.Y, targetGuardPos.Z)
local moveVector = (targetGuardPos - root.Position)
local horizontalDist = Vector2.new(moveVector.X, moveVector.Z).Magnitude
local lookTarget = Vector3.new(currentOppPos.X, root.Position.Y, currentOppPos.Z)
hum.AutoRotate = false
local lookCF = CFrame.lookAt(root.Position, lookTarget)
local faceRate = (mode == "Legit") and 8.5 or 25
root.CFrame = root.CFrame:Lerp(lookCF, 1 - math.exp(-faceRate * dt))
if mode == "Lockdown" then
GuardMoveVelocity = Vector3.zero
if horizontalDist > 0.1 then
local speedMultiplier = Engine.Config.AutoGuard.SpeedBoost
if horizontalDist > 2.0 then speedMultiplier = speedMultiplier * 1.5 end
local lerpRate = 1 - math.exp(-18 * speedMultiplier * dt)
local nextPos = root.Position:Lerp(targetGuardPos, lerpRate)
root.CFrame = CFrame.lookAt(nextPos, lookTarget)
root.AssemblyLinearVelocity = Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
end
elseif mode == "Legit" then
local customSpeed = Engine.Config.AutoGuard.LegitSpeed or 18.0
local curVel = root.AssemblyLinearVelocity
if horizontalDist > 0.45 then
local moveDir = Vector3.new(moveVector.X, 0, moveVector.Z).Unit
hum:Move(moveDir, false)
local targetVel = Vector3.new(moveDir.X * customSpeed, 0, moveDir.Z * customSpeed)
GuardMoveVelocity = GuardMoveVelocity:Lerp(targetVel, 1 - math.exp(-7.5 * dt))
else
hum:Move(Vector3.zero, false)
GuardMoveVelocity = GuardMoveVelocity * math.exp(-12 * dt)
end
root.AssemblyLinearVelocity = Vector3.new(GuardMoveVelocity.X, curVel.Y, GuardMoveVelocity.Z)
elseif mode == "Magnetic" then
GuardMoveVelocity = Vector3.zero
root.CFrame = CFrame.lookAt(targetGuardPos, lookTarget)
root.AssemblyLinearVelocity = Vector3.zero
end
if Engine.Config.AutoGuard.AutoFContest then
local isGuarding = char:GetAttribute("Guarding") == true
if not isGuarding then
if GuardStanceOwned and (now - LastGuardStanceToggle) > 0.8 then
GuardStanceOwned = false
end
if (now - LastGuardStanceToggle) >= 0.45 then
LastGuardStanceToggle = now
GuardStanceOwned = true
ApplyGuardStance(true)
end
end
elseif GuardStanceOwned then
ReleaseOwnedGuardStance(char, now)
end
if Engine.Config.AutoGuard.AutoJumpBlock and (now - LastJumpBlockTime > 0.85) then
local isOppJumping = (rawVel.Y > 3.0) or (oppHum and oppHum.FloorMaterial == Enum.Material.Air)
if isOppJumping and distToOpp <= 12 then
LastJumpBlockTime = now
task.spawn(function()
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.ButtonA, false, game)
task.wait(0.12)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.ButtonA, false, game)
end)
end
end
else
GuardMoveVelocity = Vector3.zero
ReleaseOwnedGuardStance(char, now)
end
else
GuardMoveVelocity = Vector3.zero
ReleaseOwnedGuardStance(char, now)
LastGuardOpponentPos = nil
if not Engine.Config.ShiftLock.Enabled then
hum.AutoRotate = true
end
end
else
GuardMoveVelocity = Vector3.zero
ReleaseOwnedGuardStance(char, now)
LastGuardOpponentPos = nil
end
if Engine.Config.ReboundSteal.Enabled then
local closestBall, closestDist = nil, math.huge
for _, ball in ipairs(Engine.BallCache) do
if ball and ball.Parent then
local dist = (ball.Position - root.Position).Magnitude
if dist < closestDist then
closestDist = dist
closestBall = ball
end
end
end
if closestBall then
local targetPos = closestBall.Position + (closestBall.CFrame.LookVector * Engine.Config.ReboundSteal.OffsetDistance)
root.CFrame = CFrame.new(targetPos)
end
end
if Engine.Config.AutoDTC.Enabled and Engine.HasBall and (now - DTCState.LastTick >= Engine.Config.AutoDTC.Interval) then
DTCState.LastTick = now
local moveDir = hum.MoveDirection
if moveDir.Magnitude > 0.05 then
DTCState.StepToggle = not DTCState.StepToggle
local mult = Engine.Config.AutoDTC.SpeedMultiplier
if Engine.Config.AutoDTC.Mode == "Direct-To-Chest" then
local rightVec = Camera.CFrame.RightVector
local sideDir = DTCState.StepToggle and rightVec or -rightVec
local combinedDir = (moveDir + (sideDir * 0.35)).Unit
root.AssemblyLinearVelocity = Vector3.new(combinedDir.X * (16 * mult), root.AssemblyLinearVelocity.Y, combinedDir.Z * (16 * mult))
elseif Engine.Config.AutoDTC.Mode == "Dribble Cancel" then
root.CFrame = root.CFrame + (moveDir * (mult * 0.22))
elseif Engine.Config.AutoDTC.Mode == "Glide Step" then
local flatVel = moveDir * (20 * mult)
root.AssemblyLinearVelocity = Vector3.new(flatVel.X, root.AssemblyLinearVelocity.Y, flatVel.Z)
end
end
end
if Engine.Config.Movement.Enabled and (now - MovementState.LastTick >= Engine.Config.Movement.Interval) then
MovementState.LastTick = now
local moveDir = hum.MoveDirection
local horizDir = Vector3.new(moveDir.X, 0, moveDir.Z)
if horizDir.Magnitude > 0.05 then
local normalSpeed = 16
local extraSpeed = normalSpeed * math.max(0, Engine.Config.Movement.SpeedMultiplier - 1.0)
local unitDir = horizDir.Unit
if Engine.Config.Movement.BypassMethod == "CFrame" then
local moveVec = unitDir * (extraSpeed * dt)
local hit = Workspace:Raycast(root.Position, moveVec * 1.5, MoveRayParams)
if not hit then root.CFrame = root.CFrame + moveVec end
elseif Engine.Config.Movement.BypassMethod == "Velocity" then
local curVel = root.AssemblyLinearVelocity
local targetVel = unitDir * (normalSpeed + extraSpeed)
root.AssemblyLinearVelocity = Vector3.new(targetVel.X, curVel.Y, targetVel.Z)
end
end
end
end))
local ShiftLockState = { LastTick = 0, JitterToggle = false }
table.insert(Engine.Connections, RunService.RenderStepped:Connect(function()
if not Engine.Active then return end
local now = os.clock()
local char = LocalPlayer.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if Engine.Config.ShiftLock.Enabled and char and root and hum and hum.Health > 0 then
if Engine.Config.ShiftLock.OnlyOnBall and not Engine.HasBall then
if not (Engine.Config.AutoGuard.Enabled and Engine.Config.AutoGuard.Active and Engine.Config.AutoGuard.DefensiveStanceLock) then
hum.AutoRotate = true
end
else
local camLook = Camera.CFrame.LookVector
local flatLook = Vector3.new(camLook.X, 0, camLook.Z).Unit
if Engine.Config.ShiftLock.Mode == "Continuous" then
hum.AutoRotate = false
root.CFrame = CFrame.new(root.Position, root.Position + flatLook)
elseif Engine.Config.ShiftLock.Mode == "Rapid Pulse" then
if (now - ShiftLockState.LastTick) >= Engine.Config.ShiftLock.Interval then
ShiftLockState.LastTick = now
ShiftLockState.JitterToggle = not ShiftLockState.JitterToggle
hum.AutoRotate = not ShiftLockState.JitterToggle
if ShiftLockState.JitterToggle then
root.CFrame = CFrame.new(root.Position, root.Position + flatLook)
end
end
elseif Engine.Config.ShiftLock.Mode == "Jitter Dribble" then
if (now - ShiftLockState.LastTick) >= Engine.Config.ShiftLock.Interval then
ShiftLockState.LastTick = now
ShiftLockState.JitterToggle = not ShiftLockState.JitterToggle
local angleOffset = math.rad(ShiftLockState.JitterToggle and Engine.Config.ShiftLock.JitterAngle or -Engine.Config.ShiftLock.JitterAngle)
local jitterLook = (CFrame.Angles(0, angleOffset, 0) * CFrame.new(Vector3.zero, flatLook)).LookVector
hum.AutoRotate = false
root.CFrame = CFrame.new(root.Position, root.Position + jitterLook)
end
end
end
end
end))
local function CleanGoalCelebrationEffects(obj)
if not Engine.Config.Optimizer.RemoveGoalEffects then return end
local name = obj.Name:lower()
if name:find("perfect") or name:find("green") or name:find("swish") or name:find("splash") or name:find("goal") or name:find("score") or name:find("firework") or name:find("celebrat") or name:find("confetti") or name:find("explosion") or name:find("neteffect") or name:find("streak") then
pcall(function()
if obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail") or obj:IsA("PointLight") then
obj.Enabled = false
elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
obj.Enabled = false
elseif obj:IsA("Sound") then
obj.Volume = 0
obj:Stop()
elseif obj:IsA("BasePart") then
obj.Transparency = 1
end
end)
end
end
table.insert(Engine.Connections, Workspace.DescendantAdded:Connect(function(child)
if not Engine.Active then return end
if Engine.Config.Optimizer.RemoveGoalEffects then CleanGoalCelebrationEffects(child) end
if Engine.Config.Optimizer.RemoveParticles then
if child:IsA("ParticleEmitter") or child:IsA("Trail") or child:IsA("Beam") or child:IsA("Smoke") or child:IsA("Fire") or child:IsA("Sparkles") then
task.defer(function() pcall(function() child.Enabled = false end) end)
end
end
if Engine.Config.Optimizer.RemoveTextures then
if child:IsA("Decal") or child:IsA("Texture") then
task.defer(function() pcall(function() child.Transparency = 1 end) end)
elseif child:IsA("BasePart") and not (LocalPlayer.Character and child:IsDescendantOf(LocalPlayer.Character)) and not IsRealBasketball(child) then
task.defer(function()
pcall(function()
child.Material = Enum.Material.SmoothPlastic
child.CastShadow = false
end)
end)
end
end
end))
local function ApplyRemoveEffects(enabled)
for _, obj in ipairs(Workspace:GetDescendants()) do
if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
pcall(function() obj.Enabled = not enabled end)
end
end
end
local function ApplyRemovePostEffects(enabled)
for _, eff in ipairs(Lighting:GetChildren()) do
if eff.Name ~= "CoreSplashBlur" and (eff:IsA("BloomEffect") or eff:IsA("SunRaysEffect") or eff:IsA("DepthOfFieldEffect") or eff:IsA("ColorCorrectionEffect") or eff:IsA("BlurEffect")) then
pcall(function() eff.Enabled = not enabled end)
end
end
end
local function ApplyUltraFPSBoost(enabled)
pcall(function()
if enabled then
Lighting.GlobalShadows = false
Lighting.FogEnd = 9e9
Lighting.Brightness = 1
Workspace.Terrain.WaterWaveSize = 0
Workspace.Terrain.WaterWaveSpeed = 0
else
Lighting.GlobalShadows = Engine.OriginalLighting.GlobalShadows
Lighting.FogEnd = Engine.OriginalLighting.FogEnd
Lighting.Brightness = Engine.OriginalLighting.Brightness
Workspace.Terrain.WaterWaveSize = 0.15
Workspace.Terrain.WaterWaveSpeed = 10
end
end)
end
local ConfigFolder = "CoreBasketball_Configs"
local AutoloadFile = ConfigFolder .. "/autoload.json"
local function EnsureConfigFolder()
pcall(function()
if isfolder and not isfolder(ConfigFolder) then
makefolder(ConfigFolder)
end
end)
end
local function GetConfigList()
local list = {}
pcall(function()
EnsureConfigFolder()
if listfiles then
for _, path in ipairs(listfiles(ConfigFolder)) do
local name = path:match("([^/\\]+)%.json$")
if name and name ~= "autoload" then table.insert(list, name) end
end
end
end)
if #list == 0 then table.insert(list, "Default") end
return list
end
local function GenerateConfigData()
return {
AutoGreen = {
Enabled = Engine.Config.AutoGreen.Enabled,
DirectMeterFill = Engine.Config.AutoGreen.DirectMeterFill,
UseKnitRemote = Engine.Config.AutoGreen.UseKnitRemote,
AutoReleaseInput = Engine.Config.AutoGreen.AutoReleaseInput,
CycleShotQuality = Engine.Config.AutoGreen.CycleShotQuality,
TweenTime = Engine.Config.AutoGreen.TweenTime,
ShotPower = Engine.Config.AutoGreen.ShotPower,
ShotDelayMs = Engine.Config.AutoGreen.ShotDelayMs,
},
AutoGuard = {
Enabled = Engine.Config.AutoGuard.Enabled,
Key = Engine.Config.AutoGuard.Key and Engine.Config.AutoGuard.Key.Name or "G",
Mode = Engine.Config.AutoGuard.Mode,
GuardDistance = Engine.Config.AutoGuard.GuardDistance,
PredictionTime = Engine.Config.AutoGuard.PredictionTime,
MaxRange = Engine.Config.AutoGuard.MaxRange,
AutoFContest = Engine.Config.AutoGuard.AutoFContest,
AutoJumpBlock = Engine.Config.AutoGuard.AutoJumpBlock,
SmartHoopCutoff = Engine.Config.AutoGuard.SmartHoopCutoff,
DefensiveStanceLock = Engine.Config.AutoGuard.DefensiveStanceLock,
AntiAnkleBreak = Engine.Config.AutoGuard.AntiAnkleBreak,
BypassMode = Engine.Config.AutoGuard.BypassMode,
SpeedBoost = Engine.Config.AutoGuard.SpeedBoost,
LegitSpeed = Engine.Config.AutoGuard.LegitSpeed,
},
GuardHitbox = {
Enabled = Engine.Config.GuardHitbox.Enabled,
Size = Engine.Config.GuardHitbox.Size,
TargetPart = Engine.Config.GuardHitbox.TargetPart,
Transparency = Engine.Config.GuardHitbox.Transparency,
},
ReboundSteal = {
Enabled = Engine.Config.ReboundSteal.Enabled,
Key = Engine.Config.ReboundSteal.Key and Engine.Config.ReboundSteal.Key.Name or "T",
OffsetDistance = Engine.Config.ReboundSteal.OffsetDistance,
},
Post = {
Enabled = Engine.Config.Post.Enabled,
AutoShove = Engine.Config.Post.AutoShove,
AutoFace = Engine.Config.Post.AutoFace,
AutoDash = Engine.Config.Post.AutoDash,
AutoRange = Engine.Config.Post.AutoRange,
DashSpeed = Engine.Config.Post.DashSpeed,
PulseShove = Engine.Config.Post.PulseShove,
PulseInterval = Engine.Config.Post.PulseInterval,
Key = Engine.Config.Post.Key and Engine.Config.Post.Key.Name or "Q",
Mode = "Toggle",
},
Bots = {
GauntletEnabled = Engine.Config.Bots.GauntletEnabled,
AutoShoot = Engine.Config.Bots.AutoShoot,
OnlyThrees = Engine.Config.Bots.OnlyThrees,
ShotDistance = Engine.Config.Bots.ShotDistance,
PickupDelay = Engine.Config.Bots.PickupDelay,
},
StealReach = {
Enabled = Engine.Config.StealReach.Enabled,
Key = Engine.Config.StealReach.Key and Engine.Config.StealReach.Key.Name or "R",
Multiplier = Engine.Config.StealReach.Multiplier,
},
BallMods = {
HitboxEnabled = Engine.Config.BallMods.HitboxEnabled,
BallScale = Engine.Config.BallMods.BallScale,
VisualScaling = Engine.Config.BallMods.VisualScaling,
HitboxTransparency = Engine.Config.BallMods.HitboxTransparency,
},
AutoDTC = {
Enabled = Engine.Config.AutoDTC.Enabled,
Mode = Engine.Config.AutoDTC.Mode,
SpeedMultiplier = Engine.Config.AutoDTC.SpeedMultiplier,
Interval = Engine.Config.AutoDTC.Interval,
},
Movement = {
Enabled = Engine.Config.Movement.Enabled,
ToggleKey = Engine.Config.Movement.ToggleKey and Engine.Config.Movement.ToggleKey.Name or "V",
SpeedMultiplier = Engine.Config.Movement.SpeedMultiplier,
Interval = Engine.Config.Movement.Interval,
BypassMethod = Engine.Config.Movement.BypassMethod,
},
ShiftLock = {
Enabled = Engine.Config.ShiftLock.Enabled,
OnlyOnBall = Engine.Config.ShiftLock.OnlyOnBall,
Mode = Engine.Config.ShiftLock.Mode,
Interval = Engine.Config.ShiftLock.Interval,
JitterAngle = Engine.Config.ShiftLock.JitterAngle,
},
Optimizer = {
RemoveGoalEffects = Engine.Config.Optimizer.RemoveGoalEffects,
RemoveParticles = Engine.Config.Optimizer.RemoveParticles,
RemovePostEffects = Engine.Config.Optimizer.RemovePostEffects,
UltraFPSBoost = Engine.Config.Optimizer.UltraFPSBoost,
RemoveTextures = Engine.Config.Optimizer.RemoveTextures,
},
ActiveThemeName = Engine.ActiveThemeName,
UI = {
MenuKey = Engine.Config.UI.MenuKey and Engine.Config.UI.MenuKey.Name or "RightShift",
GamepadMenuKey = Engine.Config.UI.GamepadMenuKey and Engine.Config.UI.GamepadMenuKey.Name or "DPadLeft",
KeybindHUD = Engine.Config.UI.KeybindHUD,
}
}
end
local function SaveConfigFile(name)
if not name or name:gsub("%s+", "") == "" then
Notify("Config", "Please enter a valid configuration profile name.", 2, "Error")
return false
end
local cleanName = name:gsub("[^%w_%-%s]", "")
EnsureConfigFolder()
local data = GenerateConfigData()
local success, encoded = pcall(function() return HttpService:JSONEncode(data) end)
if success and writefile then
writefile(ConfigFolder .. "/" .. cleanName .. ".json", encoded)
Notify("Config Saved", cleanName .. ".json saved successfully.", 2, "Success")
return true
else
Notify("Config Error", "Failed to write config file.", 2, "Error")
return false
end
end
local function ApplyConfigData(data)
if not data or type(data) ~= "table" then return false end
if data.AutoGreen then
if data.AutoGreen.Enabled ~= nil then
Engine.Config.AutoGreen.Enabled = data.AutoGreen.Enabled
if UI_Controls.AutoGreen_Toggle then UI_Controls.AutoGreen_Toggle:Set(data.AutoGreen.Enabled, true) end
end
if data.AutoGreen.DirectMeterFill ~= nil then
Engine.Config.AutoGreen.DirectMeterFill = data.AutoGreen.DirectMeterFill
if UI_Controls.AutoGreen_DirectToggle then UI_Controls.AutoGreen_DirectToggle:Set(data.AutoGreen.DirectMeterFill, true) end
end
if data.AutoGreen.UseKnitRemote ~= nil then
Engine.Config.AutoGreen.UseKnitRemote = data.AutoGreen.UseKnitRemote
if UI_Controls.AutoGreen_KnitToggle then UI_Controls.AutoGreen_KnitToggle:Set(data.AutoGreen.UseKnitRemote, true) end
end
if data.AutoGreen.CycleShotQuality ~= nil then
Engine.Config.AutoGreen.CycleShotQuality = data.AutoGreen.CycleShotQuality
if UI_Controls.AutoGreen_CycleToggle then UI_Controls.AutoGreen_CycleToggle:Set(data.AutoGreen.CycleShotQuality, true) end
end
if data.AutoGreen.ShotPower ~= nil then
Engine.Config.AutoGreen.ShotPower = data.AutoGreen.ShotPower
if UI_Controls.AutoGreen_PowerSlider then UI_Controls.AutoGreen_PowerSlider:Set(data.AutoGreen.ShotPower, true) end
end
if data.AutoGreen.ShotDelayMs ~= nil then
Engine.Config.AutoGreen.ShotDelayMs = data.AutoGreen.ShotDelayMs
if UI_Controls.AutoGreen_DelaySlider then UI_Controls.AutoGreen_DelaySlider:Set(data.AutoGreen.ShotDelayMs, true) end
end
end
if data.AutoGuard then
if data.AutoGuard.Enabled ~= nil then
Engine.Config.AutoGuard.Enabled = data.AutoGuard.Enabled
if UI_Controls.Guard_Toggle then UI_Controls.Guard_Toggle:Set(data.AutoGuard.Enabled, true) end
end
if data.AutoGuard.Mode ~= nil then
Engine.Config.AutoGuard.Mode = data.AutoGuard.Mode
if UI_Controls.Guard_ModeDropdown then UI_Controls.Guard_ModeDropdown:Set(data.AutoGuard.Mode, true) end
end
if data.AutoGuard.Key and Enum.KeyCode[data.AutoGuard.Key] then
local key = Enum.KeyCode[data.AutoGuard.Key]
Engine.Config.AutoGuard.Key = key
if UI_Controls.Guard_KeyPicker then UI_Controls.Guard_KeyPicker:Set(key, true) end
end
if data.AutoGuard.GuardDistance ~= nil then
Engine.Config.AutoGuard.GuardDistance = data.AutoGuard.GuardDistance
if UI_Controls.Guard_DistSlider then UI_Controls.Guard_DistSlider:Set(data.AutoGuard.GuardDistance, true) end
end
if data.AutoGuard.PredictionTime ~= nil then
Engine.Config.AutoGuard.PredictionTime = data.AutoGuard.PredictionTime
if UI_Controls.Guard_PredSlider then UI_Controls.Guard_PredSlider:Set(data.AutoGuard.PredictionTime, true) end
end
if data.AutoGuard.BypassMode ~= nil then
Engine.Config.AutoGuard.BypassMode = data.AutoGuard.BypassMode
if UI_Controls.Guard_BypassDropdown then UI_Controls.Guard_BypassDropdown:Set(data.AutoGuard.BypassMode, true) end
end
if data.AutoGuard.SpeedBoost ~= nil then
Engine.Config.AutoGuard.SpeedBoost = data.AutoGuard.SpeedBoost
if UI_Controls.Guard_BoostSlider then UI_Controls.Guard_BoostSlider:Set(data.AutoGuard.SpeedBoost, true) end
end
if data.AutoGuard.LegitSpeed ~= nil then
Engine.Config.AutoGuard.LegitSpeed = data.AutoGuard.LegitSpeed
if UI_Controls.Guard_LegitSpeedSlider then UI_Controls.Guard_LegitSpeedSlider:Set(data.AutoGuard.LegitSpeed, true) end
end
if data.AutoGuard.SmartHoopCutoff ~= nil then
Engine.Config.AutoGuard.SmartHoopCutoff = data.AutoGuard.SmartHoopCutoff
if UI_Controls.Guard_CutoffToggle then UI_Controls.Guard_CutoffToggle:Set(data.AutoGuard.SmartHoopCutoff, true) end
end
if data.AutoGuard.AutoJumpBlock ~= nil then
Engine.Config.AutoGuard.AutoJumpBlock = data.AutoGuard.AutoJumpBlock
if UI_Controls.Guard_JumpToggle then UI_Controls.Guard_JumpToggle:Set(data.AutoGuard.AutoJumpBlock, true) end
end
if data.AutoGuard.AntiAnkleBreak ~= nil then
Engine.Config.AutoGuard.AntiAnkleBreak = data.AutoGuard.AntiAnkleBreak
if UI_Controls.Guard_AnkleToggle then UI_Controls.Guard_AnkleToggle:Set(data.AutoGuard.AntiAnkleBreak, true) end
end
end
if data.GuardHitbox then
if data.GuardHitbox.Enabled ~= nil then
Engine.Config.GuardHitbox.Enabled = data.GuardHitbox.Enabled
if UI_Controls.GuardAura_Toggle then UI_Controls.GuardAura_Toggle:Set(data.GuardHitbox.Enabled, true) end
if not data.GuardHitbox.Enabled then ClearAllPhantomHitboxes() end
end
if data.GuardHitbox.Size ~= nil then
Engine.Config.GuardHitbox.Size = data.GuardHitbox.Size
if UI_Controls.GuardAura_SizeSlider then UI_Controls.GuardAura_SizeSlider:Set(data.GuardHitbox.Size, true) end
end
if data.GuardHitbox.Transparency ~= nil then
Engine.Config.GuardHitbox.Transparency = data.GuardHitbox.Transparency
if UI_Controls.GuardAura_TransSlider then UI_Controls.GuardAura_TransSlider:Set(data.GuardHitbox.Transparency, true) end
end
end
if data.ReboundSteal then
if data.ReboundSteal.Enabled ~= nil then
Engine.Config.ReboundSteal.Enabled = data.ReboundSteal.Enabled
if UI_Controls.Rebound_Toggle then UI_Controls.Rebound_Toggle:Set(data.ReboundSteal.Enabled, true) end
end
if data.ReboundSteal.Key and Enum.KeyCode[data.ReboundSteal.Key] then
local key = Enum.KeyCode[data.ReboundSteal.Key]
Engine.Config.ReboundSteal.Key = key
if UI_Controls.Rebound_KeyPicker then UI_Controls.Rebound_KeyPicker:Set(key, true) end
end
if data.ReboundSteal.OffsetDistance ~= nil then
Engine.Config.ReboundSteal.OffsetDistance = data.ReboundSteal.OffsetDistance
if UI_Controls.Rebound_OffsetSlider then UI_Controls.Rebound_OffsetSlider:Set(data.ReboundSteal.OffsetDistance, true) end
end
end
if data.Post then
if data.Post.Enabled ~= nil then
Engine.Config.Post.Enabled = data.Post.Enabled
if UI_Controls.Post_Toggle then UI_Controls.Post_Toggle:Set(data.Post.Enabled, true) end
end
if data.Post.AutoShove ~= nil then
Engine.Config.Post.AutoShove = data.Post.AutoShove
if UI_Controls.Post_AutoToggle then UI_Controls.Post_AutoToggle:Set(data.Post.AutoShove, true) end
end
if data.Post.AutoFace ~= nil then
Engine.Config.Post.AutoFace = data.Post.AutoFace
if UI_Controls.Post_FaceToggle then UI_Controls.Post_FaceToggle:Set(data.Post.AutoFace, true) end
end
if data.Post.AutoDash ~= nil then
Engine.Config.Post.AutoDash = data.Post.AutoDash
if UI_Controls.Post_DashToggle then UI_Controls.Post_DashToggle:Set(data.Post.AutoDash, true) end
end
if data.Post.AutoRange ~= nil then
Engine.Config.Post.AutoRange = data.Post.AutoRange
if UI_Controls.Post_RangeSlider then UI_Controls.Post_RangeSlider:Set(data.Post.AutoRange, true) end
end
if data.Post.DashSpeed ~= nil then
Engine.Config.Post.DashSpeed = data.Post.DashSpeed
if UI_Controls.Post_DashSlider then UI_Controls.Post_DashSlider:Set(data.Post.DashSpeed, true) end
end
if data.Post.PulseShove ~= nil then
Engine.Config.Post.PulseShove = data.Post.PulseShove
if UI_Controls.Post_PulseToggle then UI_Controls.Post_PulseToggle:Set(data.Post.PulseShove, true) end
end
if data.Post.PulseInterval ~= nil then
Engine.Config.Post.PulseInterval = data.Post.PulseInterval
if UI_Controls.Post_PulseSlider then UI_Controls.Post_PulseSlider:Set(data.Post.PulseInterval, true) end
end
Engine.Config.Post.Mode = "Toggle"
if data.Post.Key and Enum.KeyCode[data.Post.Key] then
local key = Enum.KeyCode[data.Post.Key]
Engine.Config.Post.Key = key
if UI_Controls.Post_KeyPicker then UI_Controls.Post_KeyPicker:Set(key, true) end
end
end
if data.Bots then
if data.Bots.GauntletEnabled ~= nil then
Engine.Config.Bots.GauntletEnabled = data.Bots.GauntletEnabled
if UI_Controls.Bots_GauntletToggle then UI_Controls.Bots_GauntletToggle:Set(data.Bots.GauntletEnabled, true) end
end
if data.Bots.AutoShoot ~= nil then
Engine.Config.Bots.AutoShoot = data.Bots.AutoShoot
if UI_Controls.Bots_AutoShootToggle then UI_Controls.Bots_AutoShootToggle:Set(data.Bots.AutoShoot, true) end
end
if data.Bots.OnlyThrees ~= nil then
Engine.Config.Bots.OnlyThrees = data.Bots.OnlyThrees
if UI_Controls.Bots_ThreeToggle then UI_Controls.Bots_ThreeToggle:Set(data.Bots.OnlyThrees, true) end
end
if data.Bots.ShotDistance ~= nil then
Engine.Config.Bots.ShotDistance = data.Bots.ShotDistance
if UI_Controls.Bots_DistSlider then UI_Controls.Bots_DistSlider:Set(data.Bots.ShotDistance, true) end
end
if data.Bots.PickupDelay ~= nil then
Engine.Config.Bots.PickupDelay = data.Bots.PickupDelay
if UI_Controls.Bots_DelaySlider then UI_Controls.Bots_DelaySlider:Set(data.Bots.PickupDelay, true) end
end
end
if data.StealReach then
if data.StealReach.Enabled ~= nil then
Engine.Config.StealReach.Enabled = data.StealReach.Enabled
if UI_Controls.Reach_Toggle then UI_Controls.Reach_Toggle:Set(data.StealReach.Enabled, true) end
if data.StealReach.Enabled then ApplyArmReach(LocalPlayer.Character) else RestoreArms(LocalPlayer.Character) end
end
if data.StealReach.Key and Enum.KeyCode[data.StealReach.Key] then
local key = Enum.KeyCode[data.StealReach.Key]
Engine.Config.StealReach.Key = key
if UI_Controls.Reach_KeyPicker then UI_Controls.Reach_KeyPicker:Set(key, true) end
end
if data.StealReach.Multiplier ~= nil then
Engine.Config.StealReach.Multiplier = data.StealReach.Multiplier
if UI_Controls.Reach_MultSlider then UI_Controls.Reach_MultSlider:Set(data.StealReach.Multiplier, true) end
end
end
if data.BallMods then
if data.BallMods.HitboxEnabled ~= nil then
Engine.Config.BallMods.HitboxEnabled = data.BallMods.HitboxEnabled
if UI_Controls.Ball_HitboxToggle then UI_Controls.Ball_HitboxToggle:Set(data.BallMods.HitboxEnabled, true) end
if not data.BallMods.HitboxEnabled then RevertBallSizes() end
end
if data.BallMods.BallScale ~= nil then
Engine.Config.BallMods.BallScale = data.BallMods.BallScale
if UI_Controls.Ball_ScaleSlider then UI_Controls.Ball_ScaleSlider:Set(data.BallMods.BallScale, true) end
end
if data.BallMods.VisualScaling ~= nil then
Engine.Config.BallMods.VisualScaling = data.BallMods.VisualScaling
if UI_Controls.Ball_VisualToggle then UI_Controls.Ball_VisualToggle:Set(data.BallMods.VisualScaling, true) end
end
if data.BallMods.HitboxTransparency ~= nil then
Engine.Config.BallMods.HitboxTransparency = data.BallMods.HitboxTransparency
if UI_Controls.Ball_TransparencySlider then UI_Controls.Ball_TransparencySlider:Set(data.BallMods.HitboxTransparency, true) end
end
end
if data.AutoDTC then
if data.AutoDTC.Enabled ~= nil then
Engine.Config.AutoDTC.Enabled = data.AutoDTC.Enabled
if UI_Controls.DTC_Toggle then UI_Controls.DTC_Toggle:Set(data.AutoDTC.Enabled, true) end
end
if data.AutoDTC.Mode ~= nil then
Engine.Config.AutoDTC.Mode = data.AutoDTC.Mode
if UI_Controls.DTC_ModeDropdown then UI_Controls.DTC_ModeDropdown:Set(data.AutoDTC.Mode, true) end
end
if data.AutoDTC.SpeedMultiplier ~= nil then
Engine.Config.AutoDTC.SpeedMultiplier = data.AutoDTC.SpeedMultiplier
if UI_Controls.DTC_SpeedSlider then UI_Controls.DTC_SpeedSlider:Set(data.AutoDTC.SpeedMultiplier, true) end
end
if data.AutoDTC.Interval ~= nil then
Engine.Config.AutoDTC.Interval = data.AutoDTC.Interval
if UI_Controls.DTC_IntervalSlider then UI_Controls.DTC_IntervalSlider:Set(data.AutoDTC.Interval, true) end
end
end
if data.Movement then
if data.Movement.Enabled ~= nil then
Engine.Config.Movement.Enabled = data.Movement.Enabled
if UI_Controls.Move_Toggle then UI_Controls.Move_Toggle:Set(data.Movement.Enabled, true) end
end
if data.Movement.ToggleKey and Enum.KeyCode[data.Movement.ToggleKey] then
local key = Enum.KeyCode[data.Movement.ToggleKey]
Engine.Config.Movement.ToggleKey = key
if UI_Controls.Move_KeyPicker then UI_Controls.Move_KeyPicker:Set(key, true) end
end
if data.Movement.SpeedMultiplier ~= nil then
Engine.Config.Movement.SpeedMultiplier = data.Movement.SpeedMultiplier
if UI_Controls.Move_SpeedSlider then UI_Controls.Move_SpeedSlider:Set(data.Movement.SpeedMultiplier, true) end
end
if data.Movement.BypassMethod ~= nil then
Engine.Config.Movement.BypassMethod = data.Movement.BypassMethod
if UI_Controls.Move_MethodDropdown then UI_Controls.Move_MethodDropdown:Set(data.Movement.BypassMethod, true) end
end
end
if data.ShiftLock then
if data.ShiftLock.Enabled ~= nil then
Engine.Config.ShiftLock.Enabled = data.ShiftLock.Enabled
if UI_Controls.Lock_Toggle then UI_Controls.Lock_Toggle:Set(data.ShiftLock.Enabled, true) end
end
if data.ShiftLock.OnlyOnBall ~= nil then
Engine.Config.ShiftLock.OnlyOnBall = data.ShiftLock.OnlyOnBall
if UI_Controls.Lock_OnlyBallToggle then UI_Controls.Lock_OnlyBallToggle:Set(data.ShiftLock.OnlyOnBall, true) end
end
if data.ShiftLock.Mode ~= nil then
Engine.Config.ShiftLock.Mode = data.ShiftLock.Mode
if UI_Controls.Lock_ModeDropdown then UI_Controls.Lock_ModeDropdown:Set(data.ShiftLock.Mode, true) end
end
if data.ShiftLock.Interval ~= nil then
Engine.Config.ShiftLock.Interval = data.ShiftLock.Interval
if UI_Controls.Lock_SpeedSlider then UI_Controls.Lock_SpeedSlider:Set(data.ShiftLock.Interval, true) end
end
if data.ShiftLock.JitterAngle ~= nil then
Engine.Config.ShiftLock.JitterAngle = data.ShiftLock.JitterAngle
if UI_Controls.Lock_AngleSlider then UI_Controls.Lock_AngleSlider:Set(data.ShiftLock.JitterAngle, true) end
end
end
if data.Optimizer then
if data.Optimizer.RemoveGoalEffects ~= nil then
Engine.Config.Optimizer.RemoveGoalEffects = data.Optimizer.RemoveGoalEffects
if UI_Controls.Opt_GoalFXToggle then UI_Controls.Opt_GoalFXToggle:Set(data.Optimizer.RemoveGoalEffects, true) end
end
if data.Optimizer.RemoveParticles ~= nil then
Engine.Config.Optimizer.RemoveParticles = data.Optimizer.RemoveParticles
if UI_Controls.Opt_ParticlesToggle then UI_Controls.Opt_ParticlesToggle:Set(data.Optimizer.RemoveParticles, true) end
ApplyRemoveEffects(data.Optimizer.RemoveParticles)
end
if data.Optimizer.RemovePostEffects ~= nil then
Engine.Config.Optimizer.RemovePostEffects = data.Optimizer.RemovePostEffects
if UI_Controls.Opt_PostToggle then UI_Controls.Opt_PostToggle:Set(data.Optimizer.RemovePostEffects, true) end
ApplyRemovePostEffects(data.Optimizer.RemovePostEffects)
end
if data.Optimizer.UltraFPSBoost ~= nil then
Engine.Config.Optimizer.UltraFPSBoost = data.Optimizer.UltraFPSBoost
if UI_Controls.Opt_FPSBoostToggle then UI_Controls.Opt_FPSBoostToggle:Set(data.Optimizer.UltraFPSBoost, true) end
ApplyUltraFPSBoost(data.Optimizer.UltraFPSBoost)
end
end
if data.ActiveThemeName and Themes[data.ActiveThemeName] then
ApplyTheme(data.ActiveThemeName)
if UI_Controls.Theme_Dropdown then UI_Controls.Theme_Dropdown:Set(data.ActiveThemeName, true) end
end
if data.UI then
if data.UI.MenuKey and Enum.KeyCode[data.UI.MenuKey] then
Engine.Config.UI.MenuKey = Enum.KeyCode[data.UI.MenuKey]
if UI_Controls.UI_MenuKeyPicker then UI_Controls.UI_MenuKeyPicker:Set(Enum.KeyCode[data.UI.MenuKey], true) end
end
if data.UI.GamepadMenuKey and Enum.KeyCode[data.UI.GamepadMenuKey] then
Engine.Config.UI.GamepadMenuKey = Enum.KeyCode[data.UI.GamepadMenuKey]
if UI_Controls.UI_GamepadKeyPicker then UI_Controls.UI_GamepadKeyPicker:Set(Enum.KeyCode[data.UI.GamepadMenuKey], true) end
end
if data.UI.KeybindHUD ~= nil then
Engine.Config.UI.KeybindHUD = data.UI.KeybindHUD
if UI_Controls.UI_HudToggle then UI_Controls.UI_HudToggle:Set(data.UI.KeybindHUD, true) end
end
end
RefreshKeybindHUD()
return true
end
local function LoadConfigFile(name)
if not name or name == "None" then return false end
EnsureConfigFolder()
local filePath = ConfigFolder .. "/" .. name .. ".json"
if not (isfile and isfile(filePath)) then
Notify("Config Error", "File " .. name .. ".json does not exist.", 2, "Error")
return false
end
local content = readfile(filePath)
local success, data = pcall(function() return HttpService:JSONDecode(content) end)
if not (success and type(data) == "table") then
Notify("Config Error", "Corrupted config JSON.", 2, "Error")
return false
end
if ApplyConfigData(data) then
Notify("Config Loaded", "Loaded profile: " .. name, 2, "Success")
return true
end
return false
end
local function GetAutoloadConfig()
EnsureConfigFolder()
if isfile and isfile(AutoloadFile) then
local content = readfile(AutoloadFile)
local success, data = pcall(function() return HttpService:JSONDecode(content) end)
if success and type(data) == "table" and data.Profile then
return data.Profile, data.Config
end
end
return nil, nil
end
local function SetAutoloadConfig(name)
EnsureConfigFolder()
if not name or name == "" or name == "None" then
pcall(function()
if isfile and isfile(AutoloadFile) and delfile then
delfile(AutoloadFile)
end
end)
return false
end
local payload = {
Autoload = true,
Profile = name,
Config = GenerateConfigData()
}
local success, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
if success and writefile then
writefile(AutoloadFile, encoded)
return true
end
return false
end
local function DeleteConfigFile(name)
if not name or name == "None" or name == "Default" then
Notify("Config", "Cannot delete default profile.", 2, "Warning")
return false
end
local filePath = ConfigFolder .. "/" .. name .. ".json"
if isfile and isfile(filePath) and delfile then
delfile(filePath)
local autoName = GetAutoloadConfig()
if autoName == name then
SetAutoloadConfig(nil)
end
Notify("Config Deleted", "Removed " .. name .. ".json", 2, "Warning")
return true
end
return false
end
local function UnloadEngine()
Engine.Active = false
Engine.Loaded = false
pcall(function()
if AutoGreenState.ShootSignalConn then
AutoGreenState.ShootSignalConn:Disconnect()
AutoGreenState.ShootSignalConn = nil
end
if type(AutoGreenState.MobileConns) == "table" then
for _, c in ipairs(AutoGreenState.MobileConns) do pcall(function() c:Disconnect() end) end
end
end)
AutoGreenState.ShootingFrame = nil
AutoGreenState.MobileButton = nil
AutoGreenState.MobileConns = {}
AutoGreenState.ShotActive = false
AutoGreenState.SuppressActive = false
AutoGreenState.SuppressBallLeft = false
AutoGreenState.SuppressDeadline = 0
AutoGreenState.GameFired = false
pcall(function()
if PostState.ServerActive then
local remote = GetPostingRemote()
if remote then remote:FireServer(false, PostState.ServerHand or "Right") end
end
end)
PostState.ServerActive = false
PostState.ServerHand = nil
PostState.NextPulse = 0
PostState.PulseUntil = 0
pcall(function()
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.ButtonR1, false, game)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.ButtonA, false, game)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.ButtonX, false, game)
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.ButtonR2, false, game)
end)
if LocalPlayer.Character then
local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
if hum then
pcall(function()
hum.AutoRotate = true
hum.PlatformStanding = false
hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
end)
end
end
RevertBallSizes()
RestoreArms(LocalPlayer.Character)
ClearAllPhantomHitboxes()
if PhantomContainer and PhantomContainer.Parent then
pcall(function() PhantomContainer:Destroy() end)
end
ApplyRemoveEffects(false)
ApplyRemovePostEffects(false)
ApplyUltraFPSBoost(false)
for _, conn in ipairs(Engine.Connections) do
pcall(function() conn:Disconnect() end)
end
table.clear(Engine.Connections)
if Hub then
pcall(function()
if not Hub.Destroyed then Hub:Destroy() end
end)
end
if KeybindHudGui and KeybindHudGui.Parent then pcall(function() KeybindHudGui:Destroy() end) end
local parent = GetSafeGuiParent()
if parent then
local lingeringNotifs = parent:FindFirstChild("CoreUINotifications")
if lingeringNotifs then pcall(function() lingeringNotifs:Destroy() end) end
local lingeringMain = parent:FindFirstChild("CoreBasketballLegends_MainUI")
if lingeringMain then pcall(function() lingeringMain:Destroy() end) end
local lingeringNotif = parent:FindFirstChild("CoreNotifContainer")
if lingeringNotif then pcall(function() lingeringNotif:Destroy() end) end
local lingeringHud = parent:FindFirstChild("CoreKeybindHUD")
if lingeringHud then pcall(function() lingeringHud:Destroy() end) end
end
shared._InternalCoreInstance = nil
end
Engine.Unload = UnloadEngine
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/souhradajeremy40-spec/core-ui/main/CoreUI.lua"))()
Library:DestroyAll()
Hub = Library:CreateWindow({
Title = "CORE BASKETBALL",
Subtitle = "V1 - Alpha (Lockdown Defense Overhaul)",
Size = UDim2.fromOffset(820, 540),
ToggleKey = Enum.KeyCode.None,
Theme = CoreThemeMap[Engine.ActiveThemeName] or "Neon Indigo",
BackgroundStyle = "Velvet Nebula",
BackgroundEffects = true,
LogoWatermark = true,
LoadingScreen = {
Title = "CORE V1 ALPHA",
Subtitle = "BASKETBALL LEGENDS - Ranked & Controller Fixed",
Duration = 1.05,
Stages = {
"[1/3] Hooking Knit Remote & Ranked Court Scanner...",
"[2/3] Calibrating Multi-Player Guard & Gamepad...",
"[3/3] Gateway Synchronized - Ready to Play!",
},
},
})
local function AddToggle(tab, parentCard, label, default, callback)
return tab:AddToggle(parentCard, label, default, callback)
end
local function AddKeybind(tab, parentCard, label, defaultKey, modeParam, callback)
local handle = tab:AddKeyPicker(parentCard, label, defaultKey, modeParam, function(key, active)
callback(key, active)
RefreshKeybindHUD()
end)
table.insert(KeybindRegistry, {
Name = label,
GetKey = function()
return handle:Get()
end,
GetActive = function()
return handle.Binding and handle.Binding.Active or false
end,
})
RefreshKeybindHUD()
return handle
end
local TAB_GREEN = Hub:CreateTab("Auto Green", "G")
local TAB_BALL = Hub:CreateTab("Ball Mods", "B")
local TAB_GUARD = Hub:CreateTab("Defense", "D")
local TAB_RAGE = Hub:CreateTab("Rage Steal", "S")
local TAB_POST = Hub:CreateTab("Post", "P")
local TAB_BOTS = Hub:CreateTab("Bots", "A")
local TAB_REACH = Hub:CreateTab("Steal Reach", "R")
local TAB_MOVE = Hub:CreateTab("Movement", "M")
local TAB_LOCK = Hub:CreateTab("Shift-Lock & DTC", "L")
local TAB_PERF = Hub:CreateTab("FPS Booster", "F")
local TAB_CFG = Hub:CreateTab("Configs", "C")
local TAB_SET = Hub:CreateTab("Settings", "O")
local greenCard = TAB_GREEN:AddCard("Auto-Green (Keyboard & Gamepad RT / X / A)")
UI_Controls.AutoGreen_Toggle = AddToggle(TAB_GREEN, greenCard, "Auto Green Master Switch", Engine.Config.AutoGreen.Enabled, function(v)
Engine.Config.AutoGreen.Enabled = v
end)
UI_Controls.AutoGreen_DirectToggle = AddToggle(TAB_GREEN, greenCard, "Instant GUI Meter Fill (Guaranteed Perfect)", Engine.Config.AutoGreen.DirectMeterFill, function(v)
Engine.Config.AutoGreen.DirectMeterFill = v
end)
UI_Controls.AutoGreen_KnitToggle = AddToggle(TAB_GREEN, greenCard, "Knit Remote Shoot (Constant Greens)", Engine.Config.AutoGreen.UseKnitRemote, function(v)
Engine.Config.AutoGreen.UseKnitRemote = v
end)
UI_Controls.AutoGreen_CycleToggle = AddToggle(TAB_GREEN, greenCard, "Auto-Cycle Knit (Perfect 100% & Great 95%)", Engine.Config.AutoGreen.CycleShotQuality, function(v)
Engine.Config.AutoGreen.CycleShotQuality = v
end)
UI_Controls.AutoGreen_PowerSlider = TAB_GREEN:AddSlider(greenCard, "Base Shot Power (Knit Bar)", 0.50, 1.00, Engine.Config.AutoGreen.ShotPower, 2, "%", function(v)
Engine.Config.AutoGreen.ShotPower = v
end)
UI_Controls.AutoGreen_DelaySlider = TAB_GREEN:AddSlider(greenCard, "Release Timing Delay (311ms @ 60FPS)", 50, 450, Engine.Config.AutoGreen.ShotDelayMs, 0, "ms", function(v)
Engine.Config.AutoGreen.ShotDelayMs = v
end)
TAB_GREEN:AddTip(greenCard, "When 'Auto-Cycle' is on, shots alternate between 100% Perfect and 95% Great for a natural green distribution.", false)
local ballCard = TAB_BALL:AddCard("Ranked & Casual Ball Hitbox Scaling")
UI_Controls.Ball_HitboxToggle = AddToggle(TAB_BALL, ballCard, "Expand Ball Hitbox Size (No Collision / No Flings)", Engine.Config.BallMods.HitboxEnabled, function(v)
Engine.Config.BallMods.HitboxEnabled = v
if not v then RevertBallSizes() end
end)
UI_Controls.Ball_ScaleSlider = TAB_BALL:AddSlider(ballCard, "Ball Hitbox Scale", 1.0, 12.0, Engine.Config.BallMods.BallScale, 1, "x", function(v)
Engine.Config.BallMods.BallScale = v
end)
UI_Controls.Ball_VisualToggle = AddToggle(TAB_BALL, ballCard, "Visual Mesh Scaling", Engine.Config.BallMods.VisualScaling, function(v)
Engine.Config.BallMods.VisualScaling = v
end)
UI_Controls.Ball_TransparencySlider = TAB_BALL:AddSlider(ballCard, "Hitbox Transparency", 0.0, 1.0, Engine.Config.BallMods.HitboxTransparency, 2, "", function(v)
Engine.Config.BallMods.HitboxTransparency = v
if Engine.Config.BallMods.HitboxEnabled then
for _, ball in ipairs(Engine.BallCache) do
if ball and ball.Parent then ball.Transparency = v end
end
end
end)
TAB_BALL:AddTip(ballCard, "Anti-Collision locked: Automatically scales instantly the moment you shoot or drop the ball.", false)
local guardCard = TAB_GUARD:AddCard("Lockdown Defense Matrix")
UI_Controls.Guard_Toggle = AddToggle(TAB_GUARD, guardCard, "Enable Auto Guard Master Switch", Engine.Config.AutoGuard.Enabled, function(v)
Engine.Config.AutoGuard.Enabled = v
if not v then
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
end
end)
UI_Controls.Guard_KeyPicker = AddKeybind(TAB_GUARD, guardCard, "Defense Activation Key", Engine.Config.AutoGuard.Key, function() return Engine.Config.AutoGuard.Mode end, function(key, active)
Engine.Config.AutoGuard.Key = key
Engine.Config.AutoGuard.Active = active
if not active then
VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
end
end)
UI_Controls.Guard_ModeDropdown = TAB_GUARD:AddDropdown(guardCard, "Key Activation Mode", {"Toggle", "Hold"}, Engine.Config.AutoGuard.Mode, function(mode)
Engine.Config.AutoGuard.Mode = mode
end)
UI_Controls.Guard_BypassDropdown = TAB_GUARD:AddDropdown(guardCard, "Defensive Tracking Engine", {"Legit", "Lockdown", "Magnetic"}, Engine.Config.AutoGuard.BypassMode, function(mode)
Engine.Config.AutoGuard.BypassMode = mode
end)
UI_Controls.Guard_LegitSpeedSlider = TAB_GUARD:AddSlider(guardCard, "Legit Movement Speed", 12.0, 32.0, Engine.Config.AutoGuard.LegitSpeed, 1, " studs/s", function(v)
Engine.Config.AutoGuard.LegitSpeed = v
end)
UI_Controls.Guard_BoostSlider = TAB_GUARD:AddSlider(guardCard, "Lockdown Drive Acceleration", 1.0, 2.5, Engine.Config.AutoGuard.SpeedBoost, 2, "x", function(v)
Engine.Config.AutoGuard.SpeedBoost = v
end)
UI_Controls.Guard_DistSlider = TAB_GUARD:AddSlider(guardCard, "Defensive Standoff Distance", 1.5, 6.0, Engine.Config.AutoGuard.GuardDistance, 1, " studs", function(v)
Engine.Config.AutoGuard.GuardDistance = v
end)
UI_Controls.Guard_PredSlider = TAB_GUARD:AddSlider(guardCard, "Lane Velocity Prediction", 0.05, 0.35, Engine.Config.AutoGuard.PredictionTime, 2, "s", function(v)
Engine.Config.AutoGuard.PredictionTime = v
end)
UI_Controls.Guard_CutoffToggle = AddToggle(TAB_GUARD, guardCard, "Smart Rim Cutoff Protection", Engine.Config.AutoGuard.SmartHoopCutoff, function(v)
Engine.Config.AutoGuard.SmartHoopCutoff = v
end)
UI_Controls.Guard_JumpToggle = AddToggle(TAB_GUARD, guardCard, "Auto Jump-Block on Shot/Dunk", Engine.Config.AutoGuard.AutoJumpBlock, function(v)
Engine.Config.AutoGuard.AutoJumpBlock = v
end)
UI_Controls.Guard_AnkleToggle = AddToggle(TAB_GUARD, guardCard, "Anti-Ankle Breaker Protection", Engine.Config.AutoGuard.AntiAnkleBreak, function(v)
Engine.Config.AutoGuard.AntiAnkleBreak = v
end)
TAB_GUARD:AddTip(guardCard, "In 'Legit' mode, the slider adjusts tracking velocity while keeping orientation locked to the ball-handler.", false)
local guardAuraCard = TAB_GUARD:AddCard("Defensive Contest Aura")
UI_Controls.GuardAura_Toggle = AddToggle(TAB_GUARD, guardAuraCard, "Enable Phantom Guard Hitbox", Engine.Config.GuardHitbox.Enabled, function(v)
Engine.Config.GuardHitbox.Enabled = v
if not v then ClearAllPhantomHitboxes() end
end)
UI_Controls.GuardAura_SizeSlider = TAB_GUARD:AddSlider(guardAuraCard, "Defense Aura Diameter", 2, 30, Engine.Config.GuardHitbox.Size, 0, " studs", function(v)
Engine.Config.GuardHitbox.Size = v
end)
UI_Controls.GuardAura_TransSlider = TAB_GUARD:AddSlider(guardAuraCard, "Aura Field Transparency", 0.0, 1.0, Engine.Config.GuardHitbox.Transparency, 2, "", function(v)
Engine.Config.GuardHitbox.Transparency = v
end)
local rageCard = TAB_RAGE:AddCard("Rage Ball Rebound & Steal Snap")
UI_Controls.Rebound_Toggle = AddToggle(TAB_RAGE, rageCard, "Enable [RAGE] Ball Teleport", Engine.Config.ReboundSteal.Enabled, function(v)
Engine.Config.ReboundSteal.Enabled = v
end)
UI_Controls.Rebound_KeyPicker = AddKeybind(TAB_RAGE, rageCard, "Teleport Toggle Key", Engine.Config.ReboundSteal.Key, "Toggle", function(key, active)
Engine.Config.ReboundSteal.Key = key
Engine.Config.ReboundSteal.Enabled = active
if UI_Controls.Rebound_Toggle then UI_Controls.Rebound_Toggle:Set(active, true) end
end)
UI_Controls.Rebound_OffsetSlider = TAB_RAGE:AddSlider(rageCard, "Teleport LookVector Offset", 0.0, 6.0, Engine.Config.ReboundSteal.OffsetDistance, 1, " studs", function(v)
Engine.Config.ReboundSteal.OffsetDistance = v
end)
local postCard = TAB_POST:AddCard("Post / Shove (Level 40 Unlock Bypass)")
UI_Controls.Post_Toggle = AddToggle(TAB_POST, postCard, "Enable Post / Shove (Unlocks Post Now)", Engine.Config.Post.Enabled, function(v)
Engine.Config.Post.Enabled = v
end)
UI_Controls.Post_KeyPicker = AddKeybind(TAB_POST, postCard, "Manual Post / Shove Key", Engine.Config.Post.Key, "Toggle", function(key, active)
Engine.Config.Post.Key = key
Engine.Config.Post.Active = active
end)
UI_Controls.Post_AutoToggle = AddToggle(TAB_POST, postCard, "Auto-Shove (Always Post While Ball In Hand)", Engine.Config.Post.AutoShove, function(v)
Engine.Config.Post.AutoShove = v
end)
UI_Controls.Post_FaceToggle = AddToggle(TAB_POST, postCard, "Auto-Face Opponent (Shove Assist)", Engine.Config.Post.AutoFace, function(v)
Engine.Config.Post.AutoFace = v
end)
UI_Controls.Post_RangeSlider = TAB_POST:AddSlider(postCard, "Auto-Shove Range", 3, 15, Engine.Config.Post.AutoRange, 0, " studs", function(v)
Engine.Config.Post.AutoRange = v
end)
UI_Controls.Post_DashToggle = AddToggle(TAB_POST, postCard, "Shove Dash (Auto-Close Distance)", Engine.Config.Post.AutoDash, function(v)
Engine.Config.Post.AutoDash = v
end)
UI_Controls.Post_DashSlider = TAB_POST:AddSlider(postCard, "Shove Dash Speed", 4, 40, Engine.Config.Post.DashSpeed, 0, " studs/s", function(v)
Engine.Config.Post.DashSpeed = v
end)
UI_Controls.Post_PulseToggle = AddToggle(TAB_POST, postCard, "Repeated Shove (Re-Contact Pulse)", Engine.Config.Post.PulseShove, function(v)
Engine.Config.Post.PulseShove = v
end)
UI_Controls.Post_PulseSlider = TAB_POST:AddSlider(postCard, "Shove Re-Contact Interval", 0.25, 2.0, Engine.Config.Post.PulseInterval, 2, "s", function(v)
Engine.Config.Post.PulseInterval = v
end)
TAB_POST:AddTip(postCard, "Bypasses the Level 40 Post lock, stays posting with the ball, locks onto nearby opponents, auto-dashes into shove range and re-contacts to shove repeatedly.", false)
local botsCard = TAB_BOTS:AddCard("Gauntlet Bot (Blatant Grind)")
UI_Controls.Bots_GauntletToggle = AddToggle(TAB_BOTS, botsCard, "Enable Gauntlet Bot", Engine.Config.Bots.GauntletEnabled, function(v)
Engine.Config.Bots.GauntletEnabled = v
end)
UI_Controls.Bots_AutoShootToggle = AddToggle(TAB_BOTS, botsCard, "Auto Shoot When Ball In Hand", Engine.Config.Bots.AutoShoot, function(v)
Engine.Config.Bots.AutoShoot = v
end)
UI_Controls.Bots_ThreeToggle = AddToggle(TAB_BOTS, botsCard, "Only 3 Points (Shoot From 3PT Line)", Engine.Config.Bots.OnlyThrees, function(v)
Engine.Config.Bots.OnlyThrees = v
end)
UI_Controls.Bots_DistSlider = TAB_BOTS:AddSlider(botsCard, "Shooting Spot Distance From Hoop", 14, 32, Engine.Config.Bots.ShotDistance, 0, " studs", function(v)
Engine.Config.Bots.ShotDistance = v
end)
UI_Controls.Bots_DelaySlider = TAB_BOTS:AddSlider(botsCard, "Shot Delay After Getting Ball", 0.0, 1.0, Engine.Config.Bots.PickupDelay, 2, "s", function(v)
Engine.Config.Bots.PickupDelay = v
end)
TAB_BOTS:AddTip(botsCard, "Auto-detects Gauntlet (CPU bot). When you have the ball it teleports to the open spot farthest from the bot and auto-shoots. Turn on 'Only 3 Points' to always shoot from just behind the 3PT line.", false)
local reachCard = TAB_REACH:AddCard("Active Touch Stream Steal Reach")
UI_Controls.Reach_Toggle = AddToggle(TAB_REACH, reachCard, "Enable High-Efficiency Steal Reach", Engine.Config.StealReach.Enabled, function(v)
Engine.Config.StealReach.Enabled = v
if v then ApplyArmReach(LocalPlayer.Character) else RestoreArms(LocalPlayer.Character) end
end)
UI_Controls.Reach_KeyPicker = AddKeybind(TAB_REACH, reachCard, "Steal Reach Keybind", Engine.Config.StealReach.Key, "Toggle", function(key, active)
Engine.Config.StealReach.Key = key
Engine.Config.StealReach.Enabled = active
if UI_Controls.Reach_Toggle then UI_Controls.Reach_Toggle:Set(active, true) end
if active then ApplyArmReach(LocalPlayer.Character) else RestoreArms(LocalPlayer.Character) end
end)
UI_Controls.Reach_MultSlider = TAB_REACH:AddSlider(reachCard, "Steal Reach Radius Multiplier", 1.0, 10.0, Engine.Config.StealReach.Multiplier, 1, "x", function(v)
Engine.Config.StealReach.Multiplier = v
if Engine.Config.StealReach.Enabled then ApplyArmReach(LocalPlayer.Character) end
end)
TAB_REACH:AddTip(reachCard, "Proximity Touch Injection streams limb contacts directly to the ball.", false)
local moveCard = TAB_MOVE:AddCard("Anti-Cheat Bypass Controls")
UI_Controls.Move_Toggle = AddToggle(TAB_MOVE, moveCard, "Speed Bypass", Engine.Config.Movement.Enabled, function(v)
Engine.Config.Movement.Enabled = v
end)
UI_Controls.Move_KeyPicker = AddKeybind(TAB_MOVE, moveCard, "Speed Toggle Key", Engine.Config.Movement.ToggleKey, "Toggle", function(key, active)
Engine.Config.Movement.ToggleKey = key
Engine.Config.Movement.Enabled = active
if UI_Controls.Move_Toggle then UI_Controls.Move_Toggle:Set(active, true) end
end)
UI_Controls.Move_SpeedSlider = TAB_MOVE:AddSlider(moveCard, "Speed Multiplier", 1.1, 3.5, Engine.Config.Movement.SpeedMultiplier, 2, "x", function(v)
Engine.Config.Movement.SpeedMultiplier = v
end)
UI_Controls.Move_MethodDropdown = TAB_MOVE:AddDropdown(moveCard, "Bypass Method", {"CFrame", "Velocity"}, Engine.Config.Movement.BypassMethod, function(v)
Engine.Config.Movement.BypassMethod = v
end)
local lockCard = TAB_LOCK:AddCard("Offense Shift-Lock Matrix")
UI_Controls.Lock_Toggle = AddToggle(TAB_LOCK, lockCard, "Enable Shift-Lock Assist", Engine.Config.ShiftLock.Enabled, function(v)
Engine.Config.ShiftLock.Enabled = v
end)
UI_Controls.Lock_OnlyBallToggle = AddToggle(TAB_LOCK, lockCard, "Only Active On Offense (With Ball)", Engine.Config.ShiftLock.OnlyOnBall, function(v)
Engine.Config.ShiftLock.OnlyOnBall = v
end)
UI_Controls.Lock_ModeDropdown = TAB_LOCK:AddDropdown(lockCard, "Shift-Lock Mode", {"Continuous", "Rapid Pulse", "Jitter Dribble"}, Engine.Config.ShiftLock.Mode, function(v)
Engine.Config.ShiftLock.Mode = v
end)
UI_Controls.Lock_SpeedSlider = TAB_LOCK:AddSlider(lockCard, "Jitter / Pulse Interval (Speed)", 0.01, 0.25, Engine.Config.ShiftLock.Interval, 2, "s", function(v)
Engine.Config.ShiftLock.Interval = v
end)
UI_Controls.Lock_AngleSlider = TAB_LOCK:AddSlider(lockCard, "Jitter Angle / Direction", 5, 90, Engine.Config.ShiftLock.JitterAngle, 0, " deg", function(v)
Engine.Config.ShiftLock.JitterAngle = v
end)
local dtcCard = TAB_LOCK:AddCard("Auto DTC (Direct-To-Chest) & Dribble Tech")
UI_Controls.DTC_Toggle = AddToggle(TAB_LOCK, dtcCard, "Enable Auto DTC Engine", Engine.Config.AutoDTC.Enabled, function(v)
Engine.Config.AutoDTC.Enabled = v
end)
UI_Controls.DTC_ModeDropdown = TAB_LOCK:AddDropdown(dtcCard, "DTC Drive Execution Tech", {"Direct-To-Chest", "Dribble Cancel", "Glide Step"}, Engine.Config.AutoDTC.Mode, function(v)
Engine.Config.AutoDTC.Mode = v
end)
UI_Controls.DTC_SpeedSlider = TAB_LOCK:AddSlider(dtcCard, "DTC Crossover Burst Multiplier", 1.0, 2.5, Engine.Config.AutoDTC.SpeedMultiplier, 2, "x", function(v)
Engine.Config.AutoDTC.SpeedMultiplier = v
end)
UI_Controls.DTC_IntervalSlider = TAB_LOCK:AddSlider(dtcCard, "DTC Tick Rate Interval", 0.01, 0.25, Engine.Config.AutoDTC.Interval, 2, "s", function(v)
Engine.Config.AutoDTC.Interval = v
end)
local fxCard = TAB_PERF:AddCard("Game Effects & Lag Stripper")
UI_Controls.Opt_GoalFXToggle = AddToggle(TAB_PERF, fxCard, "Strip Goal FX & Celebrations", Engine.Config.Optimizer.RemoveGoalEffects, function(v)
Engine.Config.Optimizer.RemoveGoalEffects = v
end)
UI_Controls.Opt_ParticlesToggle = AddToggle(TAB_PERF, fxCard, "Disable Particles & Trails", Engine.Config.Optimizer.RemoveParticles, function(v)
Engine.Config.Optimizer.RemoveParticles = v
ApplyRemoveEffects(v)
end)
UI_Controls.Opt_PostToggle = AddToggle(TAB_PERF, fxCard, "Disable Post-Effects", Engine.Config.Optimizer.RemovePostEffects, function(v)
Engine.Config.Optimizer.RemovePostEffects = v
ApplyRemovePostEffects(v)
end)
UI_Controls.Opt_FPSBoostToggle = AddToggle(TAB_PERF, fxCard, "Ultra FPS Boost", Engine.Config.Optimizer.UltraFPSBoost, function(v)
Engine.Config.Optimizer.UltraFPSBoost = v
ApplyUltraFPSBoost(v)
end)
local cfgCard = TAB_CFG:AddCard("Universal Config Manager (autoload.json)")
local currentEnteredConfigName = ""
local selectedConfig = "Default"
local profileNameInput
profileNameInput = TAB_CFG:AddInput(cfgCard, "Profile Name", "Type config name...", function(txt)
currentEnteredConfigName = txt
end)
local configListDropdown
configListDropdown = TAB_CFG:AddDropdown(cfgCard, "Select Saved Profile", GetConfigList(), "Default", function(chosen)
selectedConfig = chosen
end)
TAB_CFG:AddButton(cfgCard, "Save Config Profile", function()
local enteredName = currentEnteredConfigName
if profileNameInput then
local boxText = profileNameInput:Get()
if type(boxText) == "string" and boxText ~= "" then
enteredName = boxText
end
end
local nameToSave = (enteredName ~= "" and enteredName) or selectedConfig
if SaveConfigFile(nameToSave) then
configListDropdown:Refresh(GetConfigList())
configListDropdown:Set(nameToSave, true)
selectedConfig = nameToSave
end
end)
TAB_CFG:AddButton(cfgCard, "Load Selected Profile", function()
LoadConfigFile(selectedConfig)
end)
TAB_CFG:AddButton(cfgCard, "Save & Set as Autoload (autoload.json)", function()
if SetAutoloadConfig(selectedConfig) then
Notify("Autoload Configured", "autoload.json created for: " .. selectedConfig, 2, "Success")
end
end)
TAB_CFG:AddButton(cfgCard, "Clear Autoload Profile", function()
SetAutoloadConfig(nil)
Notify("Autoload Cleared", "autoload.json removed.", 2, "Warning")
end)
TAB_CFG:AddButton(cfgCard, "Refresh Profiles", function()
configListDropdown:Refresh(GetConfigList())
Notify("Configs", "Refreshed configuration files.", 2, "Success")
end)
TAB_CFG:AddButton(cfgCard, "Delete Selected Config", function()
if DeleteConfigFile(selectedConfig) then
local list = GetConfigList()
configListDropdown:Refresh(list)
selectedConfig = list[1] or "Default"
configListDropdown:Set(selectedConfig, true)
end
end, true)
local setCard = TAB_SET:AddCard("Theme & Appearance")
UI_Controls.Theme_Dropdown = TAB_SET:AddDropdown(setCard, "Active Color Palette", {
"Neon Indigo (Default)", "Cyber Cyan", "Crimson Red", "Toxic Emerald", "Royal Purple", "Sunset Amber", "Monochrome Stealth"
}, Engine.ActiveThemeName, function(themeName)
ApplyTheme(themeName)
Notify("Theme Applied", themeName, 2, "Success")
end)
UI_Controls.UI_HudToggle = AddToggle(TAB_SET, setCard, "Show Floating Keybind HUD", Engine.Config.UI.KeybindHUD, function(v)
Engine.Config.UI.KeybindHUD = v
RefreshKeybindHUD(true)
end)
local bindsCard = TAB_SET:AddCard("Menu Keybind Settings (Keyboard & Controller)")
UI_Controls.UI_MenuKeyPicker = AddKeybind(TAB_SET, bindsCard, "Keyboard Menu Toggle Key", Engine.Config.UI.MenuKey, "Toggle", function(key)
Engine.Config.UI.MenuKey = key
end)
UI_Controls.UI_GamepadKeyPicker = AddKeybind(TAB_SET, bindsCard, "Controller Menu Toggle Key", Engine.Config.UI.GamepadMenuKey, "Toggle", function(key)
Engine.Config.UI.GamepadMenuKey = key
end)
TAB_SET:AddTip(bindsCard, "Universal Gamepad & Keyboard Support: RightShift / Insert on KBM, or DPad-Left / ButtonB on Controller.", false)
local adminCard = TAB_SET:AddCard("System Administration")
TAB_SET:AddButton(adminCard, "Unload & Terminate Script", function()
Notify("TERMINATING", "Restoring game state and cleaning hooks...", 1.2, "Warning")
task.delay(0.2, function()
UnloadEngine()
end)
end, true)
table.insert(Engine.Connections, UserInputService.InputBegan:Connect(function(input, gp)
if UserInputService:GetFocusedTextBox() ~= nil then return end
if Hub and Hub.ListeningBinding then return end
local isKbmMenu = (input.KeyCode == Engine.Config.UI.MenuKey) or (input.KeyCode == Enum.KeyCode.Insert) or (input.KeyCode == Enum.KeyCode.RightShift)
local isGamepadMenu = (Engine.Config.UI.GamepadMenuKey and input.KeyCode == Engine.Config.UI.GamepadMenuKey)
if isKbmMenu or isGamepadMenu then
if Hub then Hub:Toggle() end
end
end))
task.spawn(function()
while Engine.Active do
task.wait(0.2)
pcall(RefreshKeybindHUD)
end
end)
TAB_GREEN:Select()
task.spawn(function()
if Hub and Hub.LoadingOverlay then
while Hub.LoadingOverlay and Hub.LoadingOverlay.Parent do
task.wait(0.05)
end
end
Engine.Loaded = true
RefreshKeybindHUD(true)
local autoProfile, autoConfig = GetAutoloadConfig()
if autoProfile then
task.defer(function()
local applied = false
if autoConfig then
applied = ApplyConfigData(autoConfig)
else
applied = LoadConfigFile(autoProfile)
end
if applied then
selectedConfig = autoProfile
if configListDropdown then configListDropdown:Set(autoProfile, true) end
Notify("AUTOLOAD (JSON)", "Loaded profile: " .. autoProfile, 3, "Success")
end
end)
end
Notify("CORE BASKETBALL", "V1 ALPHA Loaded! (Press RightShift or D-Pad Left)", 3.5, "Success")
end)

-- powered by scriptnow.net
