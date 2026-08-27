-- // ==============================================================================
-- // CORE BASKETBALL LEGENDS #1 [V4.4 ROUNDED CAPSULE & AUTO SHIFTLOCK EDITION]
-- // CAPSULE-ROUNDED TOGGLES + AUTO/RAPID SHIFTLOCK + SPEED INTERVAL PULSE
-- // 7 LIVE THEMES + 3D DEPTH BUTTONS + 320MS AUTO-GREEN + BYPASS ENGINE
-- // ==============================================================================
assert(Drawing, "Host environment does not support the Drawing API.")

-- // Services
local cloneref = cloneref or function(o) return o end
local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local Workspace = cloneref(game:GetService("Workspace"))
local Lighting = cloneref(game:GetService("Lighting"))
local HttpService = cloneref(game:GetService("HttpService"))
local Stats = cloneref(game:GetService("Stats"))
local VirtualInputManager = cloneref(game:GetService("VirtualInputManager"))

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	Camera = Workspace.CurrentCamera
end)

-- // Cleanup Previous Instances & Leftover Blurs
if shared._InternalCoreInstance then
	pcall(function()
		shared._InternalCoreInstance:Destroy()
	end)
end

pcall(function()
	for _, child in ipairs(Lighting:GetChildren()) do
		if child.Name == "CoreSplashBlur" then
			child:Destroy()
		end
	end
end)

local PERFECT_GREEN_BASE_MS = 320 -- 100% baseline = 320ms exact

-- // ==============================================================================
-- // COLOR THEME PALETTES DEFINITIONS
-- // ==============================================================================
local Themes = {
	["Neon Indigo (Default)"] = {
		Accent = Color3.fromRGB(99, 102, 241),
		AccentLight = Color3.fromRGB(199, 210, 254),
		AccentCyan = Color3.fromRGB(125, 211, 252),
		CardBorder = Color3.fromRGB(36, 36, 54),
		Border = Color3.fromRGB(55, 55, 82),
		Highlight = Color3.fromRGB(140, 145, 255)
	},
	["Cyber Cyan"] = {
		Accent = Color3.fromRGB(6, 182, 212),
		AccentLight = Color3.fromRGB(165, 243, 252),
		AccentCyan = Color3.fromRGB(103, 232, 249),
		CardBorder = Color3.fromRGB(22, 45, 58),
		Border = Color3.fromRGB(35, 78, 100),
		Highlight = Color3.fromRGB(34, 211, 238)
	},
	["Crimson Red"] = {
		Accent = Color3.fromRGB(239, 68, 68),
		AccentLight = Color3.fromRGB(254, 202, 202),
		AccentCyan = Color3.fromRGB(252, 165, 165),
		CardBorder = Color3.fromRGB(55, 25, 30),
		Border = Color3.fromRGB(90, 35, 45),
		Highlight = Color3.fromRGB(248, 113, 113)
	},
	["Toxic Emerald"] = {
		Accent = Color3.fromRGB(16, 185, 129),
		AccentLight = Color3.fromRGB(167, 243, 208),
		AccentCyan = Color3.fromRGB(110, 231, 183),
		CardBorder = Color3.fromRGB(20, 48, 38),
		Border = Color3.fromRGB(32, 85, 62),
		Highlight = Color3.fromRGB(52, 211, 153)
	},
	["Royal Purple"] = {
		Accent = Color3.fromRGB(168, 85, 247),
		AccentLight = Color3.fromRGB(233, 213, 255),
		AccentCyan = Color3.fromRGB(216, 180, 254),
		CardBorder = Color3.fromRGB(48, 28, 62),
		Border = Color3.fromRGB(80, 42, 105),
		Highlight = Color3.fromRGB(192, 132, 252)
	},
	["Sunset Amber"] = {
		Accent = Color3.fromRGB(245, 158, 11),
		AccentLight = Color3.fromRGB(254, 243, 199),
		AccentCyan = Color3.fromRGB(252, 211, 77),
		CardBorder = Color3.fromRGB(52, 40, 20),
		Border = Color3.fromRGB(90, 68, 25),
		Highlight = Color3.fromRGB(251, 191, 36)
	},
	["Monochrome Stealth"] = {
		Accent = Color3.fromRGB(220, 220, 230),
		AccentLight = Color3.fromRGB(255, 255, 255),
		AccentCyan = Color3.fromRGB(180, 180, 195),
		CardBorder = Color3.fromRGB(38, 38, 42),
		Border = Color3.fromRGB(68, 68, 76),
		Highlight = Color3.fromRGB(240, 240, 245)
	}
}

local Engine = {
	Active = true,
	Loaded = false,
	Drawings = {},
	Tweens = {},
	Notifications = {},
	Connections = {},
	UIElements = {},
	ActiveConfigName = "Default",
	ActiveThemeName = "Neon Indigo (Default)",
	FPS = 60,
	Ping = 0,
	Config = {
		AutoGreen = {
			Enabled = true,
			ShotPercent = 100,
		},
		Movement = {
			Enabled = false,
			ToggleKey = Enum.KeyCode.V,
			SpeedMultiplier = 2.0,
			Interval = 0.02, -- Delay between velocity applications (in seconds)
			BypassMethod = "CFrame",
		},
		ShiftLock = {
			Enabled = false,
			Mode = "Continuous", -- "Continuous", "Rapid Pulse", "Jitter Dribble"
			Interval = 0.05,     -- in seconds
			JitterAngle = 25,    -- degrees
		},
		UI = {
			MenuKey = Enum.KeyCode.RightShift,
			Accent = Themes["Neon Indigo (Default)"].Accent,
			AccentLight = Themes["Neon Indigo (Default)"].AccentLight,
			AccentCyan = Themes["Neon Indigo (Default)"].AccentCyan,
			Background = Color3.fromRGB(10, 10, 15),
			Sidebar = Color3.fromRGB(14, 14, 20),
			CardBg = Color3.fromRGB(18, 18, 26),
			CardBorder = Themes["Neon Indigo (Default)"].CardBorder,
			Border = Themes["Neon Indigo (Default)"].Border,
			Text = Color3.fromRGB(255, 255, 255),
			SubText = Color3.fromRGB(186, 198, 222),
			Success = Color3.fromRGB(52, 211, 153),
			Warning = Color3.fromRGB(251, 191, 36),
			Error = Color3.fromRGB(251, 113, 133),
			Shadow = Color3.fromRGB(6, 6, 9),
		}
	}
}
shared._InternalCoreInstance = Engine

-- // Helper: Drawing Instantiator
local function NewDraw(drawType, props)
	local draw = Drawing.new(drawType)
	for k, v in pairs(props or {}) do
		pcall(function() draw[k] = v end)
	end
	table.insert(Engine.Drawings, draw)
	return draw
end

local function IsInBounds(pos, min, size)
	return (pos.X >= min.X) and (pos.X <= (min.X + size.X)) and (pos.Y >= min.Y) and (pos.Y <= (min.Y + size.Y))
end

-- // ==============================================================================
-- // HIGH PERFORMANCE TWEEN & EASING ENGINE
-- // ==============================================================================
local TweenEngine = {}

local function Lerp(a, b, t) return a + (b - a) * t end
local function ColorLerp(c1, c2, t)
	return Color3.new(Lerp(c1.R, c2.R, t), Lerp(c1.G, c2.G, t), Lerp(c1.B, c2.B, t))
end

local Easing = {
	Linear = function(t) return t end,
	EaseOutQuad = function(t) return 1 - (1 - t) * (1 - t) end,
	EaseInQuad = function(t) return t * t end,
	EaseOutCubic = function(t) return 1 - (1 - t) ^ 3 end,
	EaseOutBack = function(t)
		local c1 = 1.70158
		local c3 = c1 + 1
		return 1 + c3 * ((t - 1) ^ 3) + c1 * ((t - 1) ^ 2)
	end,
	EaseInOutQuad = function(t)
		return t < 0.5 and 2 * t * t or 1 - ((-2 * t + 2) ^ 2) / 2
	end
}

function TweenEngine:Create(duration, easingFunc, callback, onComplete)
	local tw = {
		Duration = duration or 0.25,
		Easing = easingFunc or Easing.EaseOutQuad,
		Callback = callback,
		OnComplete = onComplete,
		StartTime = os.clock(),
	}
	table.insert(Engine.Tweens, tw)
	return tw
end

table.insert(Engine.Connections, RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	Engine.FPS = math.floor(1 / math.max(dt, 0.001))
	pcall(function()
		local networkStats = Stats:FindFirstChild("PerformanceStats")
		if networkStats and networkStats:FindFirstChild("Ping") then
			Engine.Ping = math.floor(networkStats.Ping:GetValue())
		end
	end)

	for i = #Engine.Tweens, 1, -1 do
		local tw = Engine.Tweens[i]
		local elapsed = now - tw.StartTime
		local progress = math.clamp(elapsed / tw.Duration, 0, 1)
		local easedProgress = tw.Easing(progress)

		if tw.Callback then pcall(tw.Callback, easedProgress, progress) end
		if progress >= 1 then
			if tw.OnComplete then pcall(tw.OnComplete) end
			table.remove(Engine.Tweens, i)
		end
	end
end))

-- // ==============================================================================
-- // TOAST NOTIFICATIONS (HD STACK)
-- // ==============================================================================
local NotificationManager = {}

function NotificationManager:Notify(title, message, duration, nType)
	duration = duration or 2.8
	local notifColor = Engine.Config.UI.Accent
	if nType == "Success" then notifColor = Engine.Config.UI.Success
	elseif nType == "Warning" then notifColor = Engine.Config.UI.Warning
	elseif nType == "Error" then notifColor = Engine.Config.UI.Error end

	local notifSize = Vector2.new(290, 70)
	local screenW = Camera.ViewportSize.X
	local offscreenX = screenW + 50

	local notif = {
		Title = title or "SYSTEM",
		Message = message or "",
		Duration = duration,
		StartTime = os.clock(),
		Color = notifColor,
		CurrentX = offscreenX,
		TargetY = 0,
		CurrentY = 0,
		Closing = false,
		Drawings = {}
	}

	notif.Drawings.Glow = NewDraw("Square", {
		Filled = false, Thickness = 2, Color = notifColor,
		Size = notifSize + Vector2.new(2, 2), Position = Vector2.new(offscreenX, 0), Visible = true, ZIndex = 80
	})
	notif.Drawings.Bg = NewDraw("Square", {
		Filled = true, Color = Engine.Config.UI.CardBg,
		Size = notifSize, Position = Vector2.new(offscreenX, 0), Visible = true, ZIndex = 81
	})
	notif.Drawings.SideBar = NewDraw("Square", {
		Filled = true, Color = notifColor,
		Size = Vector2.new(5, notifSize.Y), Position = Vector2.new(offscreenX, 0), Visible = true, ZIndex = 82
	})
	notif.Drawings.ProgressBar = NewDraw("Square", {
		Filled = true, Color = notifColor,
		Size = Vector2.new(notifSize.X - 5, 3), Position = Vector2.new(offscreenX + 5, notifSize.Y - 3), Visible = true, ZIndex = 83
	})
	notif.Drawings.Title = NewDraw("Text", {
		Text = string.upper(notif.Title), Size = 15, Outline = true, OutlineColor = Color3.new(0, 0, 0),
		Color = Engine.Config.UI.Text, Position = Vector2.new(offscreenX + 16, 12), Visible = true, ZIndex = 84
	})
	notif.Drawings.Message = NewDraw("Text", {
		Text = notif.Message, Size = 13, Outline = true, OutlineColor = Color3.new(0, 0, 0),
		Color = Engine.Config.UI.SubText, Position = Vector2.new(offscreenX + 16, 36), Visible = true, ZIndex = 84
	})

	local targetX = screenW - 310
	TweenEngine:Create(0.35, Easing.EaseOutBack, function(t)
		notif.CurrentX = Lerp(offscreenX, targetX, t)
	end)

	function notif:Destroy()
		for _, d in pairs(self.Drawings) do
			pcall(function() d.Visible = false; d:Remove() end)
		end
	end

	function notif:Close()
		if self.Closing then return end
		self.Closing = true
		local startX = self.CurrentX
		TweenEngine:Create(0.22, Easing.EaseOutQuad, function(t)
			self.CurrentX = Lerp(startX, screenW + 50, t)
		end, function()
			self:Destroy()
		end)
	end

	table.insert(Engine.Notifications, notif)
end

local function UpdateNotificationStack()
	local screenW = Camera.ViewportSize.X
	local screenH = Camera.ViewportSize.Y
	local startY = screenH - 95
	local now = os.clock()

	for i = #Engine.Notifications, 1, -1 do
		local notif = Engine.Notifications[i]
		local elapsed = now - notif.StartTime
		if elapsed > notif.Duration and not notif.Closing then notif:Close() end
		if notif.Closing and notif.CurrentX >= screenW + 40 then
			table.remove(Engine.Notifications, i)
		end
	end

	for index, notif in ipairs(Engine.Notifications) do
		local desiredY = startY - ((index - 1) * 80)
		if notif.CurrentY == 0 then notif.CurrentY = desiredY end
		notif.CurrentY = Lerp(notif.CurrentY, desiredY, 0.25)

		local pos = Vector2.new(notif.CurrentX, notif.CurrentY)
		local elapsed = now - notif.StartTime
		local lifeRatio = math.clamp(1 - (elapsed / notif.Duration), 0, 1)

		notif.Drawings.Glow.Position = pos - Vector2.new(1, 1)
		notif.Drawings.Bg.Position = pos
		notif.Drawings.SideBar.Position = pos
		notif.Drawings.ProgressBar.Position = pos + Vector2.new(5, 67)
		notif.Drawings.ProgressBar.Size = Vector2.new((290 - 5) * lifeRatio, 3)
		notif.Drawings.Title.Position = pos + Vector2.new(16, 12)
		notif.Drawings.Message.Position = pos + Vector2.new(16, 36)
	end
end

table.insert(Engine.Connections, RunService.RenderStepped:Connect(UpdateNotificationStack))

-- // ==============================================================================
-- // AMBIENT PARTICLE BACKGROUND MATRIX
-- // ==============================================================================
local BackgroundMatrix = {
	Particles = {},
	Lines = {},
	Count = 14,
	LineCount = 8
}

function BackgroundMatrix:Init()
	for i = 1, self.Count do
		local p = {
			Draw = NewDraw("Circle", {
				Filled = true,
				Radius = (i % 3 == 0) and 2.5 or 1.5,
				Color = (i % 2 == 0) and Engine.Config.UI.Accent or Engine.Config.UI.AccentCyan,
				Transparency = 0.45,
				Visible = false,
				ZIndex = 3
			}),
			RelX = math.random(190, 660),
			RelY = math.random(60, 510),
			VX = (math.random(-15, 15) / 10),
			VY = (math.random(-15, 15) / 10),
			Pulse = math.random() * math.pi
		}
		if p.VX == 0 then p.VX = 0.8 end
		if p.VY == 0 then p.VY = 0.8 end
		table.insert(self.Particles, p)
	end

	for i = 1, self.LineCount do
		local l = NewDraw("Line", {
			Thickness = 1,
			Color = Engine.Config.UI.CardBorder,
			Transparency = 0.25,
			Visible = false,
			ZIndex = 3
		})
		table.insert(self.Lines, l)
	end
end

function BackgroundMatrix:Update(winPos, winSize, isVisible)
	if not isVisible then
		for _, p in ipairs(self.Particles) do p.Draw.Visible = false end
		for _, l in ipairs(self.Lines) do l.Visible = false end
		return
	end

	local minX, maxX = 185, winSize.X - 10
	local minY, maxY = 56, winSize.Y - 10

	for _, p in ipairs(self.Particles) do
		p.RelX = p.RelX + p.VX * 0.4
		p.RelY = p.RelY + p.VY * 0.4
		p.Pulse = p.Pulse + 0.03

		if p.RelX < minX then p.RelX = maxX elseif p.RelX > maxX then p.RelX = minX end
		if p.RelY < minY then p.RelY = maxY elseif p.RelY > maxY then p.RelY = minY end

		p.Draw.Position = winPos + Vector2.new(p.RelX, p.RelY)
		p.Draw.Transparency = 0.35 + (math.sin(p.Pulse) * 0.25)
		p.Draw.Visible = true
	end

	local lineIdx = 1
	for i = 1, #self.Particles do
		for j = i + 1, #self.Particles do
			if lineIdx <= self.LineCount then
				local p1 = self.Particles[i]
				local p2 = self.Particles[j]
				local dist = math.sqrt((p1.RelX - p2.RelX)^2 + (p1.RelY - p2.RelY)^2)
				if dist < 110 then
					local l = self.Lines[lineIdx]
					l.From = winPos + Vector2.new(p1.RelX, p1.RelY)
					l.To = winPos + Vector2.new(p2.RelX, p2.RelY)
					l.Transparency = math.clamp((1 - (dist / 110)) * 0.35, 0.05, 0.35)
					l.Visible = true
					lineIdx = lineIdx + 1
				end
			end
		end
	end

	for k = lineIdx, self.LineCount do
		self.Lines[k].Visible = false
	end
end

function BackgroundMatrix:ApplyTheme(theme)
	for i, p in ipairs(self.Particles) do
		p.Draw.Color = (i % 2 == 0) and theme.Accent or theme.AccentCyan
	end
	for _, l in ipairs(self.Lines) do
		l.Color = theme.CardBorder
	end
end

-- // ==============================================================================
-- // UI MAIN ENGINE (WITH ROUNDED PROFILE & ANIMATED TABS)
-- // ==============================================================================
local UI = {
	Visible = false,
	IsAnimating = false,
	Window = nil,
	Tabs = {},
	CurrentTab = nil,
	Dragging = false,
	DragOffset = Vector2.new(0, 0),
	ActiveSlider = nil,
	SavedPosition = Vector2.new(120, 100),
	TabGliderY = 70,
	TabSlideOffset = 0,
}

local function IsMouseOverUI()
	if not UI.Visible or not UI.Window then return false end
	local m = UserInputService:GetMouseLocation()
	return IsInBounds(m, UI.Window.Position - Vector2.new(10, 10), UI.Window.Size + Vector2.new(20, 20))
end

function UI:ApplyTheme(themeName)
	local t = Themes[themeName]
	if not t then return end

	Engine.ActiveThemeName = themeName
	Engine.Config.UI.Accent = t.Accent
	Engine.Config.UI.AccentLight = t.AccentLight
	Engine.Config.UI.AccentCyan = t.AccentCyan
	Engine.Config.UI.CardBorder = t.CardBorder
	Engine.Config.UI.Border = t.Border

	if self.Window then
		local c = self.Window.Components
		c.GlowOuter.Color = t.Accent
		c.Border.Color = t.Border
		c.SidebarDivider.Color = t.Border
		c.HeaderDivider.Color = t.Border
		c.LogoBadge.Color = t.Accent
		c.BuildSubtitle.Color = t.AccentCyan

		for _, cap in ipairs(c.CornerCaps or {}) do cap.Color = t.Border end
		for _, glowCap in ipairs(c.GlowCornerCaps or {}) do glowCap.Color = t.Accent end

		self.TabGliderPill.Color = t.Accent
		self.TabGliderCapT.Color = t.Accent
		self.TabGliderCapB.Color = t.Accent
	end

	BackgroundMatrix:ApplyTheme(t)

	for _, tab in ipairs(self.Tabs) do
		if tab == self.CurrentTab then
			tab.Drawings.Icon.Color = t.Accent
		else
			tab.Drawings.Icon.Color = t.AccentCyan
		end
		for _, card in ipairs(tab.Cards) do
			card.Drawings.Border.Color = t.CardBorder
			card.Drawings.Title.Color = t.AccentCyan
			for _, cap in ipairs(card.Drawings.CornerCaps or {}) do cap.Color = t.CardBorder end
		end
		for _, elem in ipairs(tab.Elements) do
			if elem.ApplyTheme then elem:ApplyTheme(t) end
		end
		for _, dd in ipairs(tab.Dropdowns) do
			if dd.ApplyTheme then dd:ApplyTheme(t) end
		end
	end

	NotificationManager:Notify("Theme Applied", themeName, 2.0, "Success")
end

function UI:Reposition(newPos)
	self.Window.Position = newPos
	local c = self.Window.Components
	local sideW = 180

	c.GlowOuter.Position = newPos - Vector2.new(2, 2)
	c.Border.Position = newPos
	c.Background.Position = newPos
	c.Sidebar.Position = newPos
	c.SidebarDivider.From = newPos + Vector2.new(sideW, 0)
	c.SidebarDivider.To = newPos + Vector2.new(sideW, self.Window.Size.Y)
	c.HeaderBg.Position = newPos + Vector2.new(sideW, 0)
	c.HeaderDivider.From = newPos + Vector2.new(sideW, 54)
	c.HeaderDivider.To = newPos + Vector2.new(self.Window.Size.X, 54)
	c.LogoBadge.Position = newPos + Vector2.new(18, 16)
	c.LogoText.Position = newPos + Vector2.new(32, 16)
	c.BuildSubtitle.Position = newPos + Vector2.new(18, 40)
	c.Telemetry.Position = newPos + Vector2.new(self.Window.Size.X - 190, 20)

	local r = 8
	local sz = self.Window.Size
	if c.CornerCaps then
		c.CornerCaps[1].Position = newPos + Vector2.new(r, r)
		c.CornerCaps[2].Position = newPos + Vector2.new(sz.X - r, r)
		c.CornerCaps[3].Position = newPos + Vector2.new(r, sz.Y - r)
		c.CornerCaps[4].Position = newPos + Vector2.new(sz.X - r, sz.Y - r)

		c.GlowCornerCaps[1].Position = (newPos - Vector2.new(2, 2)) + Vector2.new(r, r)
		c.GlowCornerCaps[2].Position = (newPos - Vector2.new(2, 2)) + Vector2.new(sz.X + 4 - r, r)
		c.GlowCornerCaps[3].Position = (newPos - Vector2.new(2, 2)) + Vector2.new(r, sz.Y + 4 - r)
		c.GlowCornerCaps[4].Position = (newPos - Vector2.new(2, 2)) + Vector2.new(sz.X + 4 - r, sz.Y + 4 - r)
	end

	if self.CurrentTab then
		self.TabGlider.Position = Vector2.new(newPos.X + 12, newPos.Y + self.TabGliderY)
		self.TabGliderPill.Position = Vector2.new(newPos.X + 12, newPos.Y + self.TabGliderY)
		self.TabGliderCapT.Position = Vector2.new(newPos.X + 14, newPos.Y + self.TabGliderY + 2)
		self.TabGliderCapB.Position = Vector2.new(newPos.X + 14, newPos.Y + self.TabGliderY + 36)
	end

	for _, tab in ipairs(self.Tabs) do
		local tabY = 70 + (tab.Index - 1) * 44
		local hoverX = tab.HoverShift or 0
		tab.Drawings.HoverPill.Position = newPos + Vector2.new(12 + hoverX, tabY)
		tab.Drawings.Icon.Position = newPos + Vector2.new(24 + hoverX, tabY + 10)
		tab.Drawings.Text.Position = newPos + Vector2.new(46 + hoverX, tabY + 9)

		local slideX = (tab == self.CurrentTab) and self.TabSlideOffset or 0
		local contentPos = newPos + Vector2.new(slideX, 0)

		for _, card in ipairs(tab.Cards) do card:UpdatePos(contentPos) end
		for _, elem in ipairs(tab.Elements) do
			if elem.UpdatePos then elem:UpdatePos(contentPos) end
		end
		for _, dd in ipairs(tab.Dropdowns) do dd:UpdatePos(contentPos) end
	end
end

function UI:Init(title, size)
	local basePos = self.SavedPosition
	local win = {
		Position = basePos,
		Size = size or Vector2.new(680, 540),
		Components = {}
	}

	win.Components.GlowOuter = NewDraw("Square", {
		Filled = false, Thickness = 3, Color = Engine.Config.UI.Accent,
		Position = basePos - Vector2.new(2, 2), Size = win.Size + Vector2.new(4, 4),
		Visible = false, ZIndex = 1
	})
	win.Components.Border = NewDraw("Square", {
		Filled = false, Thickness = 1, Color = Engine.Config.UI.Border,
		Position = basePos, Size = win.Size, Visible = false, ZIndex = 2
	})
	win.Components.Background = NewDraw("Square", {
		Filled = true, Color = Engine.Config.UI.Background,
		Position = basePos, Size = win.Size, Visible = false, ZIndex = 2
	})

	win.Components.CornerCaps = {}
	win.Components.GlowCornerCaps = {}
	local r = 8
	for i = 1, 4 do
		local cap = NewDraw("Circle", {
			Filled = false, Thickness = 1, Radius = r, Color = Engine.Config.UI.Border,
			Position = basePos, Visible = false, ZIndex = 3
		})
		table.insert(win.Components.CornerCaps, cap)

		local glowCap = NewDraw("Circle", {
			Filled = false, Thickness = 2, Radius = r + 1, Color = Engine.Config.UI.Accent,
			Position = basePos, Visible = false, ZIndex = 1
		})
		table.insert(win.Components.GlowCornerCaps, glowCap)
	end

	local sideW = 180
	win.Components.Sidebar = NewDraw("Square", {
		Filled = true, Color = Engine.Config.UI.Sidebar,
		Position = basePos, Size = Vector2.new(sideW, win.Size.Y), Visible = false, ZIndex = 4
	})
	win.Components.SidebarDivider = NewDraw("Line", {
		Thickness = 1, Color = Engine.Config.UI.Border,
		From = basePos + Vector2.new(sideW, 0), To = basePos + Vector2.new(sideW, win.Size.Y),
		Visible = false, ZIndex = 5
	})

	local headerH = 54
	win.Components.HeaderBg = NewDraw("Square", {
		Filled = true, Color = Engine.Config.UI.Sidebar,
		Position = basePos + Vector2.new(sideW, 0), Size = Vector2.new(win.Size.X - sideW, headerH),
		Visible = false, ZIndex = 4
	})
	win.Components.HeaderDivider = NewDraw("Line", {
		Thickness = 1, Color = Engine.Config.UI.Border,
		From = basePos + Vector2.new(sideW, headerH), To = basePos + Vector2.new(win.Size.X, headerH),
		Visible = false, ZIndex = 5
	})

	win.Components.LogoBadge = NewDraw("Square", {
		Filled = true, Color = Engine.Config.UI.Accent,
		Position = basePos + Vector2.new(18, 16), Size = Vector2.new(6, 22),
		Visible = false, ZIndex = 6
	})
	win.Components.LogoText = NewDraw("Text", {
		Text = "CORE V4.4", Size = 18, Outline = true, OutlineColor = Color3.new(0, 0, 0),
		Color = Engine.Config.UI.Text, Position = basePos + Vector2.new(32, 16), Visible = false, ZIndex = 6
	})
	win.Components.BuildSubtitle = NewDraw("Text", {
		Text = "BASKETBALL LEGENDS • PRO EDITION", Size = 11, Outline = true, OutlineColor = Color3.new(0, 0, 0),
		Color = Engine.Config.UI.AccentCyan, Position = basePos + Vector2.new(18, 40), Visible = false, ZIndex = 6
	})

	win.Components.Telemetry = NewDraw("Text", {
		Text = "FPS: -- | PING: --ms", Size = 13, Outline = true, OutlineColor = Color3.new(0, 0, 0),
		Color = Engine.Config.UI.SubText, Position = basePos + Vector2.new(win.Size.X - 190, 20),
		Visible = false, ZIndex = 6
	})

	self.TabGlider = NewDraw("Square", {
		Filled = true, Color = Engine.Config.UI.CardBg,
		Position = basePos + Vector2.new(12, 70), Size = Vector2.new(sideW - 24, 38),
		Visible = false, ZIndex = 5
	})
	self.TabGliderPill = NewDraw("Square", {
		Filled = true, Color = Engine.Config.UI.Accent,
		Position = basePos + Vector2.new(12, 70), Size = Vector2.new(4, 38),
		Visible = false, ZIndex = 6
	})
	self.TabGliderCapT = NewDraw("Circle", {
		Filled = true, Radius = 2, Color = Engine.Config.UI.Accent,
		Position = basePos + Vector2.new(14, 72), Visible = false, ZIndex = 7
	})
	self.TabGliderCapB = NewDraw("Circle", {
		Filled = true, Radius = 2, Color = Engine.Config.UI.Accent,
		Position = basePos + Vector2.new(14, 106), Visible = false, ZIndex = 7
	})

	self.Window = win
	BackgroundMatrix:Init()
	return self
end

function UI:CreateTab(name, iconTag)
	local tab = {
		Name = name,
		IconTag = iconTag or "✦",
		Index = #self.Tabs + 1,
		Elements = {},
		Dropdowns = {},
		Cards = {},
		YOffset = 70,
		HoverShift = 0,
		IsHovered = false,
		Drawings = {}
	}

	local tabY = 70 + (tab.Index - 1) * 44
	local base = self.SavedPosition

	tab.Drawings.HoverPill = NewDraw("Square", {
		Filled = true, Color = Color3.fromRGB(24, 24, 36),
		Transparency = 0, Position = base + Vector2.new(12, tabY), Size = Vector2.new(156, 38),
		Visible = false, ZIndex = 4
	})
	tab.Drawings.Icon = NewDraw("Text", {
		Text = tab.IconTag, Size = 14, Outline = true, OutlineColor = Color3.new(0, 0, 0),
		Color = Engine.Config.UI.AccentCyan, Position = base + Vector2.new(24, tabY + 10), Visible = false, ZIndex = 7
	})
	tab.Drawings.Text = NewDraw("Text", {
		Text = name, Size = 15, Outline = true, OutlineColor = Color3.new(0, 0, 0),
		Color = Engine.Config.UI.SubText, Position = base + Vector2.new(46, tabY + 9), Visible = false, ZIndex = 7
	})

	function tab:Show()
		if UI.CurrentTab == tab then return end
		local oldTab = UI.CurrentTab
		if oldTab then oldTab:Hide() end

		UI.CurrentTab = tab
		local baseWin = UI.Window.Position
		local targetY = 70 + (tab.Index - 1) * 44
		local startY = UI.TabGliderY

		TweenEngine:Create(0.26, Easing.EaseOutBack, function(t)
			UI.TabGliderY = Lerp(startY, targetY, t)
			local curY = baseWin.Y + UI.TabGliderY
			UI.TabGlider.Position = Vector2.new(baseWin.X + 12, curY)
			UI.TabGliderPill.Position = Vector2.new(baseWin.X + 12, curY)
			UI.TabGliderCapT.Position = Vector2.new(baseWin.X + 14, curY + 2)
			UI.TabGliderCapB.Position = Vector2.new(baseWin.X + 14, curY + 36)
		end)

		tab.Drawings.Text.Color = Engine.Config.UI.Text
		tab.Drawings.Icon.Color = Engine.Config.UI.Accent

		if UI.Visible then
			for _, elem in ipairs(tab.Elements) do elem:SetVisible(true) end
			for _, dd in ipairs(tab.Dropdowns) do dd:SetVisible(true) end
			for _, card in ipairs(tab.Cards) do card:SetVisible(true) end

			local startOffset = 30
			TweenEngine:Create(0.28, Easing.EaseOutCubic, function(t)
				UI.TabSlideOffset = Lerp(startOffset, 0, t)
				local contentPos = UI.Window.Position + Vector2.new(UI.TabSlideOffset, 0)
				for _, card in ipairs(tab.Cards) do card:UpdatePos(contentPos) end
				for _, elem in ipairs(tab.Elements) do if elem.UpdatePos then elem:UpdatePos(contentPos) end end
				for _, dd in ipairs(tab.Dropdowns) do dd:UpdatePos(contentPos) end
			end, function()
				UI.TabSlideOffset = 0
				UI:Reposition(UI.Window.Position)
			end)
		end
	end

	function tab:Hide()
		tab.Drawings.Text.Color = Engine.Config.UI.SubText
		tab.Drawings.Icon.Color = Engine.Config.UI.AccentCyan
		for _, elem in ipairs(tab.Elements) do elem:SetVisible(false) end
		for _, dd in ipairs(tab.Dropdowns) do dd.Open = false; dd.AnimProgress = 0; dd:SetVisible(false) end
		for _, card in ipairs(tab.Cards) do card:SetVisible(false) end
	end

	function tab:StepHover(m)
		if not UI.Visible or UI.IsAnimating then return end
		local baseWin = UI.Window.Position
		local tpos = baseWin + Vector2.new(12, 70 + (tab.Index - 1) * 44)
		local hovered = IsInBounds(m, tpos, Vector2.new(156, 40))

		if hovered ~= self.IsHovered then
			self.IsHovered = hovered
			local targetShift = (hovered and UI.CurrentTab ~= tab) and 5 or 0
			local targetAlpha = hovered and 0.4 or 0
			local startShift = self.HoverShift
			local startAlpha = tab.Drawings.HoverPill.Transparency

			TweenEngine:Create(0.18, Easing.EaseOutQuad, function(t)
				self.HoverShift = Lerp(startShift, targetShift, t)
				tab.Drawings.HoverPill.Transparency = Lerp(startAlpha, targetAlpha, t)
				tab.Drawings.HoverPill.Position = baseWin + Vector2.new(12 + self.HoverShift, 70 + (tab.Index - 1) * 44)
				tab.Drawings.Icon.Position = baseWin + Vector2.new(24 + self.HoverShift, 70 + (tab.Index - 1) * 44 + 10)
				tab.Drawings.Text.Position = baseWin + Vector2.new(46 + self.HoverShift, 70 + (tab.Index - 1) * 44 + 9)
			end)
		end
	end

	function tab:AddCard(title, height)
		local baseWin = UI.SavedPosition
		local y = tab.YOffset
		tab.YOffset = tab.YOffset + (height or 130) + 16

		local cardX = 200
		local cardW = UI.Window.Size.X - cardX - 20
		local cardH = height or 130

		local card = {Drawings = {}}
		card.Drawings.Shadow = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.Shadow,
			Size = Vector2.new(cardW, cardH), Position = baseWin + Vector2.new(cardX, y + 4),
			Visible = false, ZIndex = 3
		})
		card.Drawings.Bg = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.CardBg,
			Size = Vector2.new(cardW, cardH), Position = baseWin + Vector2.new(cardX, y),
			Visible = false, ZIndex = 4
		})
		card.Drawings.Border = NewDraw("Square", {
			Filled = false, Thickness = 1, Color = Engine.Config.UI.CardBorder,
			Size = Vector2.new(cardW, cardH), Position = card.Drawings.Bg.Position,
			Visible = false, ZIndex = 5
		})

		card.Drawings.CornerCaps = {}
		local cr = 6
		for i = 1, 4 do
			local ccap = NewDraw("Circle", {
				Filled = false, Thickness = 1, Radius = cr, Color = Engine.Config.UI.CardBorder,
				Position = card.Drawings.Bg.Position, Visible = false, ZIndex = 5
			})
			table.insert(card.Drawings.CornerCaps, ccap)
		end

		card.Drawings.Title = NewDraw("Text", {
			Text = string.upper(title), Size = 12, Outline = true, OutlineColor = Color3.new(0, 0, 0),
			Color = Engine.Config.UI.AccentCyan, Position = card.Drawings.Bg.Position + Vector2.new(14, -20),
			Visible = false, ZIndex = 6
		})

		function card:SetVisible(v)
			for _, d in pairs(self.Drawings) do
				if type(d) == "table" then
					for _, sub in ipairs(d) do sub.Visible = v and UI.Visible end
				else
					d.Visible = v and UI.Visible
				end
			end
		end

		function card:UpdatePos(b)
			card.Drawings.Shadow.Position = b + Vector2.new(cardX, y + 4)
			card.Drawings.Bg.Position = b + Vector2.new(cardX, y)
			card.Drawings.Border.Position = card.Drawings.Bg.Position
			card.Drawings.Title.Position = card.Drawings.Bg.Position + Vector2.new(14, -20)

			if card.Drawings.CornerCaps then
				local cp = card.Drawings.Bg.Position
				card.Drawings.CornerCaps[1].Position = cp + Vector2.new(cr, cr)
				card.Drawings.CornerCaps[2].Position = cp + Vector2.new(cardW - cr, cr)
				card.Drawings.CornerCaps[3].Position = cp + Vector2.new(cr, cardH - cr)
				card.Drawings.CornerCaps[4].Position = cp + Vector2.new(cardW - cr, cardH - cr)
			end
		end

		table.insert(tab.Cards, card)
		return card
	end

	function tab:AddTip(text, isWarning)
		local elem = {Drawings = {}}
		local baseWin = UI.SavedPosition
		local y = tab.YOffset
		tab.YOffset = tab.YOffset + 38

		local cardX = 200
		local cardW = UI.Window.Size.X - cardX - 20
		local cardH = 30
		local accentCol = isWarning and Engine.Config.UI.Error or Engine.Config.UI.AccentCyan
		local bgCol = isWarning and Color3.fromRGB(36, 16, 22) or Color3.fromRGB(16, 26, 34)
		local borderCol = isWarning and Color3.fromRGB(90, 26, 38) or Color3.fromRGB(24, 52, 68)

		elem.Drawings.Shadow = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.Shadow, Size = Vector2.new(cardW, cardH),
			Position = baseWin + Vector2.new(cardX, y + 2), Visible = false, ZIndex = 5
		})
		elem.Drawings.Bg = NewDraw("Square", {
			Filled = true, Color = bgCol, Size = Vector2.new(cardW, cardH),
			Position = baseWin + Vector2.new(cardX, y), Visible = false, ZIndex = 6
		})
		elem.Drawings.Border = NewDraw("Square", {
			Filled = false, Thickness = 1, Color = borderCol,
			Size = Vector2.new(cardW, cardH), Position = elem.Drawings.Bg.Position, Visible = false, ZIndex = 7
		})
		elem.Drawings.AccentBar = NewDraw("Square", {
			Filled = true, Color = accentCol, Size = Vector2.new(4, cardH),
			Position = elem.Drawings.Bg.Position, Visible = false, ZIndex = 8
		})
		elem.Drawings.Text = NewDraw("Text", {
			Text = (isWarning and "⚠  " or "ℹ  ") .. text, Size = 13, Outline = true, OutlineColor = Color3.new(0, 0, 0),
			Color = isWarning and Engine.Config.UI.Error or Engine.Config.UI.AccentLight,
			Position = elem.Drawings.Bg.Position + Vector2.new(12, 7), Visible = false, ZIndex = 8
		})

		function elem:SetVisible(v)
			for _, d in pairs(self.Drawings) do d.Visible = v and UI.Visible end
		end
		function elem:UpdatePos(b)
			elem.Drawings.Shadow.Position = b + Vector2.new(cardX, y + 2)
			elem.Drawings.Bg.Position = b + Vector2.new(cardX, y)
			elem.Drawings.Border.Position = elem.Drawings.Bg.Position
			elem.Drawings.AccentBar.Position = elem.Drawings.Bg.Position
			elem.Drawings.Text.Position = elem.Drawings.Bg.Position + Vector2.new(12, 7)
		end

		elem.Bounds = function() return Vector2.new(0, 0), Vector2.new(0, 0) end
		table.insert(tab.Elements, elem)
		return elem
	end

	-- // =======================================================
	-- // CAPSULE-ROUNDED 3D TOGGLES (CIRCULAR PILL CAPS)
	-- // =======================================================
	function tab:AddToggle(label, default, callback)
		local elem = {
			Value = default,
			KnobAlpha = default and 1 or 0,
			IsHovered = false,
			Drawings = {}
		}
		local baseWin = UI.SavedPosition
		local y = tab.YOffset
		tab.YOffset = tab.YOffset + 40

		local ctrlX = 200
		local pillW, pillH = 44, 22
		local pillR = pillH / 2
		local pillX = UI.Window.Size.X - 20 - pillW
		local midW = pillW - pillH

		elem.Drawings.Text = NewDraw("Text", {
			Text = label, Size = 15, Outline = true, OutlineColor = Color3.new(0, 0, 0),
			Color = Engine.Config.UI.Text, Position = baseWin + Vector2.new(ctrlX, y + 2), Visible = false, ZIndex = 6
		})

		-- Capsule 3D Recessed Shadow
		elem.Drawings.ShadowL = NewDraw("Circle", {
			Filled = true, Radius = pillR, Color = Engine.Config.UI.Shadow,
			Position = baseWin + Vector2.new(pillX + pillR, y + pillR + 2), Visible = false, ZIndex = 4
		})
		elem.Drawings.ShadowR = NewDraw("Circle", {
			Filled = true, Radius = pillR, Color = Engine.Config.UI.Shadow,
			Position = baseWin + Vector2.new(pillX + pillW - pillR, y + pillR + 2), Visible = false, ZIndex = 4
		})
		elem.Drawings.ShadowMid = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.Shadow,
			Size = Vector2.new(midW, pillH), Position = baseWin + Vector2.new(pillX + pillR, y + 2), Visible = false, ZIndex = 4
		})

		-- Capsule Fill Body (Left Cap, Mid Box, Right Cap)
		local initCol = default and Engine.Config.UI.Accent or Engine.Config.UI.CardBorder
		elem.Drawings.PillCapL = NewDraw("Circle", {
			Filled = true, Radius = pillR, Color = initCol,
			Position = baseWin + Vector2.new(pillX + pillR, y + pillR), Visible = false, ZIndex = 5
		})
		elem.Drawings.PillCapR = NewDraw("Circle", {
			Filled = true, Radius = pillR, Color = initCol,
			Position = baseWin + Vector2.new(pillX + pillW - pillR, y + pillR), Visible = false, ZIndex = 5
		})
		elem.Drawings.PillMid = NewDraw("Square", {
			Filled = true, Color = initCol,
			Size = Vector2.new(midW, pillH), Position = baseWin + Vector2.new(pillX + pillR, y), Visible = false, ZIndex = 5
		})

		-- Rounded Capsule Border Lines
		elem.Drawings.BorderL = NewDraw("Circle", {
			Filled = false, Thickness = 1, Radius = pillR, Color = Engine.Config.UI.Border,
			Position = elem.Drawings.PillCapL.Position, Visible = false, ZIndex = 6
		})
		elem.Drawings.BorderR = NewDraw("Circle", {
			Filled = false, Thickness = 1, Radius = pillR, Color = Engine.Config.UI.Border,
			Position = elem.Drawings.PillCapR.Position, Visible = false, ZIndex = 6
		})
		elem.Drawings.BorderTop = NewDraw("Line", {
			Thickness = 1, Color = Engine.Config.UI.Border,
			From = baseWin + Vector2.new(pillX + pillR, y), To = baseWin + Vector2.new(pillX + pillW - pillR, y),
			Visible = false, ZIndex = 6
		})
		elem.Drawings.BorderBot = NewDraw("Line", {
			Thickness = 1, Color = Engine.Config.UI.Border,
			From = baseWin + Vector2.new(pillX + pillR, y + pillH), To = baseWin + Vector2.new(pillX + pillW - pillR, y + pillH),
			Visible = false, ZIndex = 6
		})

		-- Tactile 3D Knob & Pulse
		elem.Drawings.Pulse = NewDraw("Circle", {
			Filled = false, Thickness = 2, Radius = 8, Color = Engine.Config.UI.AccentCyan,
			Position = baseWin + Vector2.new(pillX + pillW / 2, y + pillH / 2), Visible = false, ZIndex = 9
		})
		elem.Drawings.KnobShadow = NewDraw("Circle", {
			Filled = true, Radius = 8, Color = Engine.Config.UI.Shadow,
			Position = baseWin + Vector2.new(pillX + (default and 33 or 11), y + 12), Visible = false, ZIndex = 7
		})
		elem.Drawings.Knob = NewDraw("Circle", {
			Filled = true, Radius = 8, Color = Color3.fromRGB(255, 255, 255),
			Position = baseWin + Vector2.new(pillX + (default and 33 or 11), y + 11), Visible = false, ZIndex = 8
		})

		function elem:SetVisible(v)
			for _, d in pairs(self.Drawings) do d.Visible = v and UI.Visible end
			self.Drawings.Pulse.Visible = false
		end

		function elem:UpdatePos(b)
			elem.Drawings.Text.Position = b + Vector2.new(ctrlX, y + 2)
			local px, py = b.X + pillX, b.Y + y

			elem.Drawings.ShadowL.Position = Vector2.new(px + pillR, py + pillR + 2)
			elem.Drawings.ShadowR.Position = Vector2.new(px + pillW - pillR, py + pillR + 2)
			elem.Drawings.ShadowMid.Position = Vector2.new(px + pillR, py + 2)

			elem.Drawings.PillCapL.Position = Vector2.new(px + pillR, py + pillR)
			elem.Drawings.PillCapR.Position = Vector2.new(px + pillW - pillR, py + pillR)
			elem.Drawings.PillMid.Position = Vector2.new(px + pillR, py)

			elem.Drawings.BorderL.Position = elem.Drawings.PillCapL.Position
			elem.Drawings.BorderR.Position = elem.Drawings.PillCapR.Position
			elem.Drawings.BorderTop.From = Vector2.new(px + pillR, py)
			elem.Drawings.BorderTop.To = Vector2.new(px + pillW - pillR, py)
			elem.Drawings.BorderBot.From = Vector2.new(px + pillR, py + pillH)
			elem.Drawings.BorderBot.To = Vector2.new(px + pillW - pillR, py + pillH)

			local kx = Lerp(11, 33, self.KnobAlpha)
			elem.Drawings.KnobShadow.Position = Vector2.new(px + kx, py + 12)
			elem.Drawings.Knob.Position = Vector2.new(px + kx, py + 11)
		end

		function elem:ApplyTheme(theme)
			local col = self.Value and theme.Accent or theme.CardBorder
			elem.Drawings.PillCapL.Color = col
			elem.Drawings.PillCapR.Color = col
			elem.Drawings.PillMid.Color = col
			elem.Drawings.BorderL.Color = theme.Border
			elem.Drawings.BorderR.Color = theme.Border
			elem.Drawings.BorderTop.Color = theme.Border
			elem.Drawings.BorderBot.Color = theme.Border
			elem.Drawings.Pulse.Color = theme.AccentCyan
		end

		function elem:StepHover(m)
			if not UI.Visible or UI.IsAnimating then return end
			local p = Vector2.new(UI.Window.Position.X + pillX, UI.Window.Position.Y + y)
			local s = Vector2.new(pillW, pillH)
			local hovered = IsInBounds(m, p, s)
			if hovered ~= self.IsHovered then
				self.IsHovered = hovered
				local borderCol = hovered and Engine.Config.UI.AccentCyan or Engine.Config.UI.Border
				elem.Drawings.BorderL.Color = borderCol
				elem.Drawings.BorderR.Color = borderCol
				elem.Drawings.BorderTop.Color = borderCol
				elem.Drawings.BorderBot.Color = borderCol
			end
		end

		function elem:AnimateToggle(targetState)
			self.Value = targetState
			local startAlpha = self.KnobAlpha
			local endAlpha = targetState and 1 or 0
			local startColor = elem.Drawings.PillMid.Color
			local targetColor = targetState and Engine.Config.UI.Accent or Engine.Config.UI.CardBorder

			local px, py = UI.Window.Position.X + pillX, UI.Window.Position.Y + y
			elem.Drawings.Pulse.Position = Vector2.new(px + pillW / 2, py + pillH / 2)
			elem.Drawings.Pulse.Radius = 8
			elem.Drawings.Pulse.Visible = UI.Visible

			TweenEngine:Create(0.3, Easing.EaseOutQuad, function(t)
				elem.Drawings.Pulse.Radius = Lerp(8, 28, t)
				if t >= 0.95 then elem.Drawings.Pulse.Visible = false end
			end)

			TweenEngine:Create(0.24, Easing.EaseOutBack, function(t)
				self.KnobAlpha = Lerp(startAlpha, endAlpha, t)
				local kx = Lerp(11, 33, self.KnobAlpha)
				local curCol = ColorLerp(startColor, targetColor, t)

				elem.Drawings.KnobShadow.Position = Vector2.new(px + kx, py + 12)
				elem.Drawings.Knob.Position = Vector2.new(px + kx, py + 11)
				elem.Drawings.PillCapL.Color = curCol
				elem.Drawings.PillCapR.Color = curCol
				elem.Drawings.PillMid.Color = curCol
			end)
		end

		function elem:SetState(val, triggerCallback)
			if self.Value == val then return end
			self:AnimateToggle(val)
			if triggerCallback then callback(self.Value) end
		end

		function elem:Click()
			self:SetState(not self.Value, true)
			NotificationManager:Notify(label, self.Value and "Active" or "Disabled", 2, self.Value and "Success" or "Warning")
		end

		elem.Sync = function() end
		elem.Bounds = function()
			return Vector2.new(UI.Window.Position.X + pillX - 4, UI.Window.Position.Y + y - 4), Vector2.new(pillW + 8, pillH + 8)
		end

		table.insert(tab.Elements, elem)
		table.insert(Engine.UIElements, elem)
		return elem
	end

	-- // ==========================================
	-- // 3D BUTTONS
	-- // ==========================================
	function tab:AddButton(label, callback, isDestructive)
		local elem = {
			Drawings = {},
			IsHovered = false,
			IsPressed = false,
			BaseCol = isDestructive and Color3.fromRGB(48, 18, 24) or Engine.Config.UI.CardBorder,
			HoverCol = isDestructive and Color3.fromRGB(68, 22, 30) or Color3.fromRGB(48, 48, 70),
			BorderCol = isDestructive and Color3.fromRGB(140, 32, 46) or Engine.Config.UI.Border,
			DepthOffset = 3
		}
		local baseWin = UI.SavedPosition
		local y = tab.YOffset
		tab.YOffset = tab.YOffset + 42

		local ctrlX = 200
		local btnW = UI.Window.Size.X - ctrlX - 20
		local btnH = 30
		local textCol = isDestructive and Engine.Config.UI.Error or Engine.Config.UI.Text

		elem.Drawings.BasePlate = NewDraw("Square", {
			Filled = true, Color = isDestructive and Color3.fromRGB(24, 8, 12) or Engine.Config.UI.Shadow,
			Size = Vector2.new(btnW, btnH), Position = baseWin + Vector2.new(ctrlX, y + elem.DepthOffset),
			Visible = false, ZIndex = 5
		})
		elem.Drawings.Bg = NewDraw("Square", {
			Filled = true, Color = elem.BaseCol,
			Size = Vector2.new(btnW, btnH), Position = baseWin + Vector2.new(ctrlX, y),
			Visible = false, ZIndex = 6
		})
		elem.Drawings.Border = NewDraw("Square", {
			Filled = false, Thickness = 1, Color = elem.BorderCol,
			Size = elem.Drawings.Bg.Size, Position = elem.Drawings.Bg.Position,
			Visible = false, ZIndex = 7
		})
		elem.Drawings.TopHighlight = NewDraw("Line", {
			Thickness = 1, Color = isDestructive and Color3.fromRGB(180, 50, 65) or Engine.Config.UI.AccentCyan,
			Transparency = 0.4, From = elem.Drawings.Bg.Position + Vector2.new(1, 1),
			To = elem.Drawings.Bg.Position + Vector2.new(btnW - 1, 1),
			Visible = false, ZIndex = 8
		})
		elem.Drawings.Text = NewDraw("Text", {
			Text = label, Size = 14, Center = true, Outline = true, OutlineColor = Color3.new(0, 0, 0),
			Color = textCol, Position = elem.Drawings.Bg.Position + Vector2.new(btnW / 2, 7),
			Visible = false, ZIndex = 9
		})

		function elem:SetVisible(v)
			for _, d in pairs(self.Drawings) do d.Visible = v and UI.Visible end
		end

		function elem:UpdatePos(b)
			local curY = y + (self.IsPressed and elem.DepthOffset or (self.IsHovered and 1.5 or 0))
			elem.Drawings.BasePlate.Position = b + Vector2.new(ctrlX, y + elem.DepthOffset)
			elem.Drawings.Bg.Position = b + Vector2.new(ctrlX, curY)
			elem.Drawings.Border.Position = elem.Drawings.Bg.Position
			elem.Drawings.TopHighlight.From = elem.Drawings.Bg.Position + Vector2.new(1, 1)
			elem.Drawings.TopHighlight.To = elem.Drawings.Bg.Position + Vector2.new(btnW - 1, 1)
			elem.Drawings.Text.Position = elem.Drawings.Bg.Position + Vector2.new(btnW / 2, 7)
		end

		function elem:ApplyTheme(theme)
			if not isDestructive then
				self.BaseCol = theme.CardBorder
				self.BorderCol = theme.Border
				elem.Drawings.Border.Color = theme.Border
				elem.Drawings.TopHighlight.Color = theme.AccentCyan
				if not self.IsHovered and not self.IsPressed then
					elem.Drawings.Bg.Color = theme.CardBorder
				end
			end
		end

		function elem:StepHover(m)
			if not UI.Visible or UI.IsAnimating then return end
			local p = elem.Drawings.BasePlate.Position
			local s = elem.Drawings.BasePlate.Size
			local hovered = IsInBounds(m, p - Vector2.new(0, elem.DepthOffset), s + Vector2.new(0, elem.DepthOffset))

			if hovered ~= self.IsHovered and not self.IsPressed then
				self.IsHovered = hovered
				local targetYOffset = hovered and 1.5 or 0
				local targetBgCol = hovered and self.HoverCol or self.BaseCol
				local startBgCol = elem.Drawings.Bg.Color
				local startPos = elem.Drawings.Bg.Position

				TweenEngine:Create(0.16, Easing.EaseOutQuad, function(t)
					local curShift = Lerp(startPos.Y - (UI.Window.Position.Y + y), targetYOffset, t)
					local finalY = UI.Window.Position.Y + y + curShift

					elem.Drawings.Bg.Position = Vector2.new(UI.Window.Position.X + ctrlX, finalY)
					elem.Drawings.Border.Position = elem.Drawings.Bg.Position
					elem.Drawings.TopHighlight.From = elem.Drawings.Bg.Position + Vector2.new(1, 1)
					elem.Drawings.TopHighlight.To = elem.Drawings.Bg.Position + Vector2.new(btnW - 1, 1)
					elem.Drawings.Text.Position = elem.Drawings.Bg.Position + Vector2.new(btnW / 2, 7)
					elem.Drawings.Bg.Color = ColorLerp(startBgCol, targetBgCol, t)
					elem.Drawings.TopHighlight.Transparency = Lerp(0.35, 0.85, t)
				end)
			end
		end

		function elem:Click()
			self.IsPressed = true
			local pressY = UI.Window.Position.Y + y + elem.DepthOffset
			elem.Drawings.Bg.Position = Vector2.new(UI.Window.Position.X + ctrlX, pressY)
			elem.Drawings.Border.Position = elem.Drawings.Bg.Position
			elem.Drawings.TopHighlight.From = elem.Drawings.Bg.Position + Vector2.new(1, 1)
			elem.Drawings.TopHighlight.To = elem.Drawings.Bg.Position + Vector2.new(btnW - 1, 1)
			elem.Drawings.Text.Position = elem.Drawings.Bg.Position + Vector2.new(btnW / 2, 7)
			elem.Drawings.Bg.Color = isDestructive and Engine.Config.UI.Error or Engine.Config.UI.Accent

			TweenEngine:Create(0.24, Easing.EaseOutBack, function(t)
				local backY = Lerp(pressY, UI.Window.Position.Y + y + (elem.IsHovered and 1.5 or 0), t)
				elem.Drawings.Bg.Position = Vector2.new(UI.Window.Position.X + ctrlX, backY)
				elem.Drawings.Border.Position = elem.Drawings.Bg.Position
				elem.Drawings.TopHighlight.From = elem.Drawings.Bg.Position + Vector2.new(1, 1)
				elem.Drawings.TopHighlight.To = elem.Drawings.Bg.Position + Vector2.new(btnW - 1, 1)
				elem.Drawings.Text.Position = elem.Drawings.Bg.Position + Vector2.new(btnW / 2, 7)
				elem.Drawings.Bg.Color = ColorLerp(isDestructive and Engine.Config.UI.Error or Engine.Config.UI.Accent, elem.IsHovered and elem.HoverCol or elem.BaseCol, t)
			end, function()
				self.IsPressed = false
			end)

			callback()
		end

		elem.Bounds = function() return elem.Drawings.BasePlate.Position - Vector2.new(0, elem.DepthOffset), elem.Drawings.BasePlate.Size + Vector2.new(0, elem.DepthOffset) end
		table.insert(tab.Elements, elem)
		return elem
	end

	-- // ==========================================
	-- // 3D SLIDERS
	-- // ==========================================
	function tab:AddSlider(label, min, max, default, suffix, callback)
		local elem = {Value = default, Min = min, Max = max, Drawings = {}, Dragging = false, IsHovered = false}
		local baseWin = UI.SavedPosition
		local y = tab.YOffset
		tab.YOffset = tab.YOffset + 42

		local ctrlX = 200
		local sliderW = 170
		local sliderX = UI.Window.Size.X - 20 - sliderW

		elem.Drawings.Text = NewDraw("Text", {
			Text = label, Size = 15, Outline = true, OutlineColor = Color3.new(0, 0, 0),
			Color = Engine.Config.UI.Text, Position = baseWin + Vector2.new(ctrlX, y), Visible = false, ZIndex = 6
		})
		elem.Drawings.ValueBadge = NewDraw("Text", {
			Text = tostring(default) .. (suffix or ""), Size = 14, Outline = true, OutlineColor = Color3.new(0, 0, 0),
			Color = Engine.Config.UI.AccentCyan, Position = baseWin + Vector2.new(sliderX - 55, y), Visible = false, ZIndex = 6
		})
		elem.Drawings.BarShadow = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.Shadow,
			Size = Vector2.new(sliderW, 8), Position = baseWin + Vector2.new(sliderX, y + 7), Visible = false, ZIndex = 5
		})
		elem.Drawings.BarBg = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.CardBorder,
			Size = Vector2.new(sliderW, 8), Position = baseWin + Vector2.new(sliderX, y + 6), Visible = false, ZIndex = 6
		})

		local fillRatio = math.clamp((default - min) / (max - min), 0, 1)
		elem.Drawings.BarFill = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.Accent,
			Size = Vector2.new(sliderW * fillRatio, 8), Position = elem.Drawings.BarBg.Position, Visible = false, ZIndex = 7
		})
		elem.Drawings.KnobShadow = NewDraw("Circle", {
			Filled = true, Radius = 8, Color = Engine.Config.UI.Shadow,
			Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * fillRatio, 5), Visible = false, ZIndex = 7
		})
		elem.Drawings.Knob = NewDraw("Circle", {
			Filled = true, Radius = 8, Color = Color3.fromRGB(255, 255, 255),
			Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * fillRatio, 4), Visible = false, ZIndex = 8
		})

		function elem:SetVisible(v)
			for _, d in pairs(self.Drawings) do d.Visible = v and UI.Visible end
		end

		function elem:UpdatePos(b)
			elem.Drawings.Text.Position = b + Vector2.new(ctrlX, y)
			elem.Drawings.ValueBadge.Position = b + Vector2.new(sliderX - 55, y)
			elem.Drawings.BarShadow.Position = b + Vector2.new(sliderX, y + 7)
			elem.Drawings.BarBg.Position = b + Vector2.new(sliderX, y + 6)
			local cur = math.clamp((self.Value - min) / (max - min), 0, 1)
			elem.Drawings.BarFill.Position = elem.Drawings.BarBg.Position
			elem.Drawings.BarFill.Size = Vector2.new(sliderW * cur, 8)
			elem.Drawings.KnobShadow.Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * cur, 5)
			elem.Drawings.Knob.Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * cur, 4)
		end

		function elem:ApplyTheme(theme)
			elem.Drawings.ValueBadge.Color = theme.AccentCyan
			elem.Drawings.BarBg.Color = theme.CardBorder
			elem.Drawings.BarFill.Color = theme.Accent
		end

		function elem:SetValue(newVal)
			self.Value = math.clamp(newVal, min, max)
			local norm = math.clamp((self.Value - min) / (max - min), 0, 1)
			elem.Drawings.BarFill.Size = Vector2.new(sliderW * norm, 8)
			elem.Drawings.KnobShadow.Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * norm, 5)
			elem.Drawings.Knob.Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * norm, 4)
			elem.Drawings.ValueBadge.Text = tostring(self.Value) .. (suffix or "")
		end

		function elem:UpdateFill(mx)
			local bg = elem.Drawings.BarBg
			local norm = math.clamp((mx - bg.Position.X) / sliderW, 0, 1)
			self.Value = math.floor(min + (max - min) * norm + 0.5)
			self:SetValue(self.Value)
			callback(self.Value)
		end

		function elem:StepHover(m)
			if not UI.Visible or UI.IsAnimating then return end
			local p = elem.Drawings.BarBg.Position
			local s = elem.Drawings.BarBg.Size
			local hovered = IsInBounds(m, p - Vector2.new(8, 10), s + Vector2.new(16, 20))
			if hovered ~= self.IsHovered then
				self.IsHovered = hovered
				elem.Drawings.Knob.Color = hovered and Engine.Config.UI.AccentCyan or Color3.fromRGB(255, 255, 255)
			end
		end

		elem.Bounds = function()
			return elem.Drawings.BarBg.Position - Vector2.new(8, 10), elem.Drawings.BarBg.Size + Vector2.new(16, 20)
		end
		table.insert(tab.Elements, elem)
		table.insert(Engine.UIElements, elem)
		return elem
	end

	function tab:AddSliderFloat(label, min, max, default, decimals, suffix, callback)
		local elem = {Value = default, Min = min, Max = max, Drawings = {}, Dragging = false, IsHovered = false}
		local baseWin = UI.SavedPosition
		local y = tab.YOffset
		tab.YOffset = tab.YOffset + 42

		local ctrlX = 200
		local sliderW = 170
		local sliderX = UI.Window.Size.X - 20 - sliderW
		local fmt = "%." .. tostring(decimals) .. "f"

		elem.Drawings.Text = NewDraw("Text", {
			Text = label, Size = 15, Outline = true, OutlineColor = Color3.new(0, 0, 0),
			Color = Engine.Config.UI.Text, Position = baseWin + Vector2.new(ctrlX, y), Visible = false, ZIndex = 6
		})
		elem.Drawings.ValueBadge = NewDraw("Text", {
			Text = string.format(fmt, default) .. (suffix or ""), Size = 14, Outline = true, OutlineColor = Color3.new(0, 0, 0),
			Color = Engine.Config.UI.AccentCyan, Position = baseWin + Vector2.new(sliderX - 55, y), Visible = false, ZIndex = 6
		})
		elem.Drawings.BarShadow = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.Shadow,
			Size = Vector2.new(sliderW, 8), Position = baseWin + Vector2.new(sliderX, y + 7), Visible = false, ZIndex = 5
		})
		elem.Drawings.BarBg = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.CardBorder,
			Size = Vector2.new(sliderW, 8), Position = baseWin + Vector2.new(sliderX, y + 6), Visible = false, ZIndex = 6
		})

		local fillRatio = math.clamp((default - min) / (max - min), 0, 1)
		elem.Drawings.BarFill = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.Accent,
			Size = Vector2.new(sliderW * fillRatio, 8), Position = elem.Drawings.BarBg.Position, Visible = false, ZIndex = 7
		})
		elem.Drawings.KnobShadow = NewDraw("Circle", {
			Filled = true, Radius = 8, Color = Engine.Config.UI.Shadow,
			Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * fillRatio, 5), Visible = false, ZIndex = 7
		})
		elem.Drawings.Knob = NewDraw("Circle", {
			Filled = true, Radius = 8, Color = Color3.fromRGB(255, 255, 255),
			Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * fillRatio, 4), Visible = false, ZIndex = 8
		})

		function elem:SetVisible(v)
			for _, d in pairs(self.Drawings) do d.Visible = v and UI.Visible end
		end

		function elem:UpdatePos(b)
			elem.Drawings.Text.Position = b + Vector2.new(ctrlX, y)
			elem.Drawings.ValueBadge.Position = b + Vector2.new(sliderX - 55, y)
			elem.Drawings.BarShadow.Position = b + Vector2.new(sliderX, y + 7)
			elem.Drawings.BarBg.Position = b + Vector2.new(sliderX, y + 6)
			local cur = math.clamp((self.Value - min) / (max - min), 0, 1)
			elem.Drawings.BarFill.Position = elem.Drawings.BarBg.Position
			elem.Drawings.BarFill.Size = Vector2.new(sliderW * cur, 8)
			elem.Drawings.KnobShadow.Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * cur, 5)
			elem.Drawings.Knob.Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * cur, 4)
		end

		function elem:ApplyTheme(theme)
			elem.Drawings.ValueBadge.Color = theme.AccentCyan
			elem.Drawings.BarBg.Color = theme.CardBorder
			elem.Drawings.BarFill.Color = theme.Accent
		end

		function elem:SetValue(newVal)
			self.Value = tonumber(string.format(fmt, math.clamp(newVal, min, max)))
			local norm = math.clamp((self.Value - min) / (max - min), 0, 1)
			elem.Drawings.BarFill.Size = Vector2.new(sliderW * norm, 8)
			elem.Drawings.KnobShadow.Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * norm, 5)
			elem.Drawings.Knob.Position = elem.Drawings.BarBg.Position + Vector2.new(sliderW * norm, 4)
			elem.Drawings.ValueBadge.Text = string.format(fmt, self.Value) .. (suffix or "")
		end

		function elem:UpdateFill(mx)
			local bg = elem.Drawings.BarBg
			local norm = math.clamp((mx - bg.Position.X) / sliderW, 0, 1)
			self.Value = min + (max - min) * norm
			self:SetValue(self.Value)
			callback(self.Value)
		end

		function elem:StepHover(m)
			if not UI.Visible or UI.IsAnimating then return end
			local p = elem.Drawings.BarBg.Position
			local s = elem.Drawings.BarBg.Size
			local hovered = IsInBounds(m, p - Vector2.new(8, 10), s + Vector2.new(16, 20))
			if hovered ~= self.IsHovered then
				self.IsHovered = hovered
				elem.Drawings.Knob.Color = hovered and Engine.Config.UI.AccentCyan or Color3.fromRGB(255, 255, 255)
			end
		end

		elem.Bounds = function()
			return elem.Drawings.BarBg.Position - Vector2.new(8, 10), elem.Drawings.BarBg.Size + Vector2.new(16, 20)
		end
		table.insert(tab.Elements, elem)
		table.insert(Engine.UIElements, elem)
		return elem
	end

	-- // ==========================================
	-- // ACCORDION 3D DROPDOWNS
	-- // ==========================================
	function tab:AddDropdown(label, list, default, callback)
		local dd = {
			Open = false,
			Value = default,
			List = list,
			Options = {},
			AnimProgress = 0,
			IsHovered = false,
			Drawings = {}
		}
		local baseWin = UI.SavedPosition
		local y = tab.YOffset
		tab.YOffset = tab.YOffset + 40

		local ctrlX = 200
		local ddWidth = 170
		local ddX = UI.Window.Size.X - 20 - ddWidth

		dd.Drawings.Text = NewDraw("Text", {
			Text = label, Size = 15, Outline = true, OutlineColor = Color3.new(0, 0, 0),
			Color = Engine.Config.UI.Text, Position = baseWin + Vector2.new(ctrlX, y + 2), Visible = false, ZIndex = 6
		})
		dd.Drawings.BasePlate = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.Shadow,
			Size = Vector2.new(ddWidth, 28), Position = baseWin + Vector2.new(ddX, y), Visible = false, ZIndex = 5
		})
		dd.Drawings.Bg = NewDraw("Square", {
			Filled = true, Color = Engine.Config.UI.CardBorder,
			Size = Vector2.new(ddWidth, 28), Position = baseWin + Vector2.new(ddX, y - 2), Visible = false, ZIndex = 6
		})
		dd.Drawings.Border = NewDraw("Square", {
			Filled = false, Thickness = 1, Color = Engine.Config.UI.Border,
			Size = dd.Drawings.Bg.Size, Position = dd.Drawings.Bg.Position, Visible = false, ZIndex = 7
		})
		dd.Drawings.TopHighlight = NewDraw("Line", {
			Thickness = 1, Color = Engine.Config.UI.AccentCyan, Transparency = 0.3,
			From = dd.Drawings.Bg.Position + Vector2.new(1, 1), To = dd.Drawings.Bg.Position + Vector2.new(ddWidth - 1, 1),
			Visible = false, ZIndex = 8
		})
		dd.Drawings.Value = NewDraw("Text", {
			Text = tostring(default), Size = 14, Outline = true, OutlineColor = Color3.new(0, 0, 0),
			Color = Engine.Config.UI.Text, Position = dd.Drawings.Bg.Position + Vector2.new(10, 6), Visible = false, ZIndex = 8
		})
		dd.Drawings.Arrow = NewDraw("Text", {
			Text = "▼", Size = 11, Outline = true, OutlineColor = Color3.new(0, 0, 0),
			Color = Engine.Config.UI.AccentCyan, Position = dd.Drawings.Bg.Position + Vector2.new(ddWidth - 20, 8), Visible = false, ZIndex = 8
		})

		function dd:RebuildOptions(newList)
			for _, opt in ipairs(self.Options) do
				pcall(function()
					opt.Bg:Remove(); opt.Border:Remove(); opt.Text:Remove()
				end)
			end
			table.clear(self.Options)
			self.List = newList

			for idx, name in ipairs(newList) do
				local opt = {
					Index = idx,
					Bg = NewDraw("Square", {
						Filled = true, Color = Engine.Config.UI.Sidebar,
						Size = Vector2.new(ddWidth, 26), Position = dd.Drawings.Bg.Position + Vector2.new(0, 28 + (idx - 1) * 26),
						Visible = false, ZIndex = 40
					}),
					Border = NewDraw("Square", {
						Filled = false, Thickness = 1, Color = Engine.Config.UI.Border,
						Size = Vector2.new(ddWidth, 26), Position = dd.Drawings.Bg.Position + Vector2.new(0, 28 + (idx - 1) * 26),
						Visible = false, ZIndex = 41
					}),
					Text = NewDraw("Text", {
						Text = tostring(name), Size = 14, Outline = true, OutlineColor = Color3.new(0, 0, 0),
						Color = (name == self.Value) and Engine.Config.UI.AccentCyan or Engine.Config.UI.Text,
						Position = dd.Drawings.Bg.Position + Vector2.new(10, 28 + (idx - 1) * 26 + 5), Visible = false, ZIndex = 42
					}),
					Value = name,
					IsHovered = false
				}
				opt.Bounds = function() return opt.Bg.Position, opt.Bg.Size end
				table.insert(self.Options, opt)
			end
		end

		dd:RebuildOptions(list)

		function dd:ApplyTheme(theme)
			dd.Drawings.Bg.Color = theme.CardBorder
			dd.Drawings.Border.Color = theme.Border
			dd.Drawings.TopHighlight.Color = theme.AccentCyan
			dd.Drawings.Arrow.Color = theme.AccentCyan
			for _, opt in ipairs(self.Options) do
				opt.Border.Color = theme.Border
				if opt.Value == self.Value then
					opt.Text.Color = theme.AccentCyan
				end
			end
		end

		function dd:SetVisible(v)
			dd.Drawings.Text.Visible = v and UI.Visible
			dd.Drawings.BasePlate.Visible = v and UI.Visible
			dd.Drawings.Bg.Visible = v and UI.Visible
			dd.Drawings.Border.Visible = v and UI.Visible
			dd.Drawings.TopHighlight.Visible = v and UI.Visible
			dd.Drawings.Value.Visible = v and UI.Visible
			dd.Drawings.Arrow.Visible = v and UI.Visible

			local showOptions = v and UI.Visible and (self.AnimProgress > 0.05)
			for _, opt in ipairs(self.Options) do
				opt.Text.Visible = showOptions
				opt.Bg.Visible = showOptions
				opt.Border.Visible = showOptions
			end
		end

		function dd:UpdatePos(b)
			dd.Drawings.Text.Position = b + Vector2.new(ctrlX, y + 2)
			dd.Drawings.BasePlate.Position = b + Vector2.new(ddX, y)
			local shiftY = (self.IsHovered and not self.Open) and 1.5 or 0
			dd.Drawings.Bg.Position = b + Vector2.new(ddX, y - 2 + shiftY)
			dd.Drawings.Border.Position = dd.Drawings.Bg.Position
			dd.Drawings.TopHighlight.From = dd.Drawings.Bg.Position + Vector2.new(1, 1)
			dd.Drawings.TopHighlight.To = dd.Drawings.Bg.Position + Vector2.new(ddWidth - 1, 1)
			dd.Drawings.Value.Position = dd.Drawings.Bg.Position + Vector2.new(10, 6)
			dd.Drawings.Arrow.Position = dd.Drawings.Bg.Position + Vector2.new(ddWidth - 20, 8)

			for idx, opt in ipairs(dd.Options) do
				local oy = 28 + ((idx - 1) * 26 * self.AnimProgress)
				opt.Bg.Position = dd.Drawings.Bg.Position + Vector2.new(0, oy)
				opt.Border.Position = opt.Bg.Position
				opt.Text.Position = dd.Drawings.Bg.Position + Vector2.new(10, oy + 5)
			end
		end

		function dd:Toggle()
			self.Open = not self.Open
			self.Drawings.Arrow.Text = self.Open and "▲" or "▼"

			local startP = self.AnimProgress
			local targetP = self.Open and 1 or 0
			local easing = self.Open and Easing.EaseOutBack or Easing.EaseInQuad

			TweenEngine:Create(0.22, easing, function(t)
				self.AnimProgress = Lerp(startP, targetP, t)
				local showOptions = UI.Visible and (self.AnimProgress > 0.05)
				for idx, opt in ipairs(self.Options) do
					local oy = 28 + ((idx - 1) * 26 * self.AnimProgress)
					opt.Bg.Position = self.Drawings.Bg.Position + Vector2.new(0, oy)
					opt.Border.Position = opt.Bg.Position
					opt.Text.Position = self.Drawings.Bg.Position + Vector2.new(10, oy + 5)

					opt.Bg.Visible = showOptions
					opt.Border.Visible = showOptions
					opt.Text.Visible = showOptions
					opt.Bg.Transparency = math.clamp(self.AnimProgress, 0, 1)
				end
			end, function()
				if not self.Open then
					for _, opt in ipairs(self.Options) do
						opt.Bg.Visible = false
						opt.Border.Visible = false
						opt.Text.Visible = false
					end
				end
			end)
		end

		function dd:StepHover(m)
			if not UI.Visible or UI.IsAnimating then return end
			local p = dd.Drawings.Bg.Position
			local s = dd.Drawings.Bg.Size
			local hovered = IsInBounds(m, p, s)

			if hovered ~= self.IsHovered and not self.Open then
				self.IsHovered = hovered
				local targetShift = hovered and 1.5 or 0
				local startY = dd.Drawings.Bg.Position.Y

				TweenEngine:Create(0.15, Easing.EaseOutQuad, function(t)
					local newY = Lerp(startY, UI.Window.Position.Y + y - 2 + targetShift, t)
					dd.Drawings.Bg.Position = Vector2.new(UI.Window.Position.X + ddX, newY)
					dd.Drawings.Border.Position = dd.Drawings.Bg.Position
					dd.Drawings.TopHighlight.From = dd.Drawings.Bg.Position + Vector2.new(1, 1)
					dd.Drawings.TopHighlight.To = dd.Drawings.Bg.Position + Vector2.new(ddWidth - 1, 1)
					dd.Drawings.Value.Position = dd.Drawings.Bg.Position + Vector2.new(10, 6)
					dd.Drawings.Arrow.Position = dd.Drawings.Bg.Position + Vector2.new(ddWidth - 20, 8)
					dd.Drawings.TopHighlight.Transparency = Lerp(0.3, 0.8, t)
				end)
			end

			if self.Open and self.AnimProgress > 0.8 then
				for _, opt in ipairs(self.Options) do
					local op, os = opt.Bounds()
					local optHover = IsInBounds(m, op, os)
					if optHover ~= opt.IsHovered then
						opt.IsHovered = optHover
						opt.Bg.Color = optHover and Color3.fromRGB(24, 24, 38) or Engine.Config.UI.Sidebar
						opt.Text.Color = (opt.Value == self.Value or optHover) and Engine.Config.UI.AccentCyan or Engine.Config.UI.Text
					end
				end
			end
		end

		function dd:SetValue(val)
			self.Value = val
			self.Drawings.Value.Text = tostring(val)
			for _, opt in ipairs(self.Options) do
				opt.Text.Color = (opt.Value == val) and Engine.Config.UI.AccentCyan or Engine.Config.UI.Text
			end
		end

		function dd:Select(val)
			self:SetValue(val)
			callback(val)
			self:Toggle()
		end

		dd.MainBounds = function() return dd.Drawings.Bg.Position, dd.Drawings.Bg.Size end
		table.insert(tab.Dropdowns, dd)
		table.insert(Engine.UIElements, dd)
		return dd
	end

	table.insert(self.Tabs, tab)
	if #self.Tabs == 1 then
		UI.CurrentTab = tab
		tab.Drawings.Text.Color = Engine.Config.UI.Text
		tab.Drawings.Icon.Color = Engine.Config.UI.Accent
	end
	return tab
end

-- // ==============================================================================
-- // ANIMATED MENU OPEN & CLOSE
-- // ==============================================================================
function UI:SetVisible(state)
	if self.IsAnimating then return end
	if not Engine.Loaded and state == true then return end

	if state == true then
		self.Visible = true
		self.IsAnimating = true

		local targetPos = self.SavedPosition
		local startPos = targetPos - Vector2.new(0, 35)
		self:Reposition(startPos)

		for _, c in pairs(self.Window.Components) do
			if type(c) == "table" then
				for _, sub in ipairs(c) do sub.Visible = true end
			else
				c.Visible = true
			end
		end
		self.TabGlider.Visible = true
		self.TabGliderPill.Visible = true
		self.TabGliderCapT.Visible = true
		self.TabGliderCapB.Visible = true

		for _, tab in ipairs(self.Tabs) do
			tab.Drawings.HoverPill.Visible = true
			tab.Drawings.Text.Visible = true
			tab.Drawings.Icon.Visible = true
		end

		if self.CurrentTab then
			for _, card in ipairs(self.CurrentTab.Cards) do card:SetVisible(true) end
			for _, elem in ipairs(self.CurrentTab.Elements) do elem:SetVisible(true) end
			for _, dd in ipairs(self.CurrentTab.Dropdowns) do dd:SetVisible(true) end
		end

		TweenEngine:Create(0.28, Easing.EaseOutBack, function(t)
			local curPos = Vector2.new(targetPos.X, Lerp(startPos.Y, targetPos.Y, t))
			self:Reposition(curPos)
		end, function()
			self.IsAnimating = false
			self:Reposition(targetPos)
		end)
	else
		self.IsAnimating = true
		local startPos = self.Window.Position
		local targetPos = startPos - Vector2.new(0, 30)

		TweenEngine:Create(0.2, Easing.EaseInQuad, function(t)
			local curPos = Vector2.new(startPos.X, Lerp(startPos.Y, targetPos.Y, t))
			self:Reposition(curPos)
		end, function()
			self.Visible = false
			for _, c in pairs(self.Window.Components) do
				if type(c) == "table" then
					for _, sub in ipairs(c) do sub.Visible = false end
				else
					c.Visible = false
				end
			end
			self.TabGlider.Visible = false
			self.TabGliderPill.Visible = false
			self.TabGliderCapT.Visible = false
			self.TabGliderCapB.Visible = false

			for _, tab in ipairs(self.Tabs) do
				tab.Drawings.HoverPill.Visible = false
				tab.Drawings.Text.Visible = false
				tab.Drawings.Icon.Visible = false
			end

			if self.CurrentTab then
				for _, card in ipairs(self.CurrentTab.Cards) do card:SetVisible(false) end
				for _, elem in ipairs(self.CurrentTab.Elements) do elem:SetVisible(false) end
				for _, dd in ipairs(self.CurrentTab.Dropdowns) do dd:SetVisible(false) end
			end

			self:Reposition(self.SavedPosition)
			self.IsAnimating = false
		end)
	end
end

-- Render and Hover Dispatcher Loop
table.insert(Engine.Connections, RunService.RenderStepped:Connect(function()
	if UI.Window then
		BackgroundMatrix:Update(UI.Window.Position, UI.Window.Size, UI.Visible)
		if UI.Visible and UI.Window.Components.Telemetry then
			UI.Window.Components.Telemetry.Text = string.format("FPS: %d | PING: %dms", Engine.FPS, Engine.Ping)
		end
	end

	if UI.Visible and not UI.IsAnimating then
		local m = UserInputService:GetMouseLocation()
		for _, tab in ipairs(UI.Tabs) do
			if tab.StepHover then tab:StepHover(m) end
		end

		if UI.CurrentTab then
			for _, elem in ipairs(UI.CurrentTab.Elements) do
				if elem.StepHover then elem:StepHover(m) end
			end
			for _, dd in ipairs(UI.CurrentTab.Dropdowns) do
				if dd.StepHover then dd:StepHover(m) end
			end
		end
	end
end))

-- // ==============================================================================
-- // MULTI-CONFIG PROFILE MANAGER
-- // ==============================================================================
local CONFIG_DIR = "CoreBasketballLegends/Configs"
local ACTIVE_TRACKER = "CoreBasketballLegends/active.txt"

local function EnsureFolders()
	pcall(function()
		if not isfolder("CoreBasketballLegends") then makefolder("CoreBasketballLegends") end
		if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end
	end)
end

local function GetConfigList()
	EnsureFolders()
	local list = {"Default"}
	pcall(function()
		if listfiles then
			for _, filePath in ipairs(listfiles(CONFIG_DIR)) do
				local name = filePath:match("([^/\\]+)%.json$")
				if name and name ~= "Default" then table.insert(list, name) end
			end
		end
	end)
	return list
end

local function SaveConfigProfile(profileName)
	EnsureFolders()
	profileName = profileName or Engine.ActiveConfigName or "Default"
	local path = CONFIG_DIR .. "/" .. profileName .. ".json"

	local data = {
		Theme = Engine.ActiveThemeName,
		AutoGreen = {
			Enabled = Engine.Config.AutoGreen.Enabled,
			ShotPercent = Engine.Config.AutoGreen.ShotPercent,
		},
		Movement = {
			Enabled = Engine.Config.Movement.Enabled,
			SpeedMultiplier = Engine.Config.Movement.SpeedMultiplier,
			Interval = Engine.Config.Movement.Interval,
			BypassMethod = Engine.Config.Movement.BypassMethod,
			ToggleKeyName = Engine.Config.Movement.ToggleKey.Name,
		},
		ShiftLock = {
			Enabled = Engine.Config.ShiftLock.Enabled,
			Mode = Engine.Config.ShiftLock.Mode,
			Interval = Engine.Config.ShiftLock.Interval,
			JitterAngle = Engine.Config.ShiftLock.JitterAngle,
		}
	}

	pcall(function()
		writefile(path, HttpService:JSONEncode(data))
		writefile(ACTIVE_TRACKER, profileName)
		Engine.ActiveConfigName = profileName
		NotificationManager:Notify("Profile Stored", "'" .. profileName .. "' saved successfully.", 2.5, "Success")
	end)
end

local function SyncUIElements()
	for _, elem in ipairs(Engine.UIElements) do
		if elem.Sync then pcall(elem.Sync) end
	end
end

local function LoadConfigProfile(profileName)
	EnsureFolders()
	profileName = profileName or "Default"
	local path = CONFIG_DIR .. "/" .. profileName .. ".json"

	pcall(function()
		if isfile(path) then
			local raw = readfile(path)
			local decoded = HttpService:JSONDecode(raw)
			if decoded then
				if decoded.Theme and Themes[decoded.Theme] then
					UI:ApplyTheme(decoded.Theme)
				end
				if decoded.AutoGreen then
					Engine.Config.AutoGreen.Enabled = decoded.AutoGreen.Enabled
					Engine.Config.AutoGreen.ShotPercent = decoded.AutoGreen.ShotPercent or 100
				end
				if decoded.Movement then
					Engine.Config.Movement.Enabled = decoded.Movement.Enabled
					Engine.Config.Movement.SpeedMultiplier = decoded.Movement.SpeedMultiplier or 2.0
					Engine.Config.Movement.Interval = decoded.Movement.Interval or 0.02
					Engine.Config.Movement.BypassMethod = decoded.Movement.BypassMethod or "CFrame"
					if decoded.Movement.ToggleKeyName then
						pcall(function()
							Engine.Config.Movement.ToggleKey = Enum.KeyCode[decoded.Movement.ToggleKeyName]
						end)
					end
				end
				if decoded.ShiftLock then
					Engine.Config.ShiftLock.Enabled = decoded.ShiftLock.Enabled or false
					Engine.Config.ShiftLock.Mode = decoded.ShiftLock.Mode or "Continuous"
					Engine.Config.ShiftLock.Interval = decoded.ShiftLock.Interval or 0.05
					Engine.Config.ShiftLock.JitterAngle = decoded.ShiftLock.JitterAngle or 25
				end

				Engine.ActiveConfigName = profileName
				writefile(ACTIVE_TRACKER, profileName)
				SyncUIElements()
				NotificationManager:Notify("Profile Loaded", "'" .. profileName .. "' applied.", 2.5, "Success")
			end
		else
			SaveConfigProfile(profileName)
		end
	end)
end

local function DeleteConfigProfile(profileName)
	EnsureFolders()
	if not profileName or profileName == "Default" then
		NotificationManager:Notify("Protected Profile", "Default config cannot be erased.", 2.5, "Warning")
		return false
	end

	local path = CONFIG_DIR .. "/" .. profileName .. ".json"
	local deleted = false
	pcall(function()
		if isfile(path) then
			if delfile then delfile(path) deleted = true
			elseif deletefile then deletefile(path) deleted = true end
		end
	end)

	if deleted then
		Engine.ActiveConfigName = "Default"
		writefile(ACTIVE_TRACKER, "Default")
		LoadConfigProfile("Default")
		NotificationManager:Notify("Profile Removed", "Deleted: " .. profileName, 2.5, "Success")
		return true
	end
	return false
end

-- // ==============================================================================
-- // CLEAN ENGINE UNLOAD DESTRUCTOR
-- // ==============================================================================
function Engine:Destroy()
	self.Active = false
	self.Loaded = false
	for _, c in ipairs(self.Connections) do pcall(function() c:Disconnect() end) end
	for _, d in ipairs(self.Drawings) do pcall(function() d.Visible = false; d:Remove() end) end
	for _, n in ipairs(self.Notifications) do n:Destroy() end

	pcall(function()
		for _, child in ipairs(Lighting:GetChildren()) do
			if child.Name == "CoreSplashBlur" then
				child:Destroy()
			end
		end
	end)

	table.clear(self.Drawings)
	table.clear(self.Notifications)
	table.clear(self.Tweens)
	shared._InternalCoreInstance = nil
	print("[Core Basketball Legends] Script successfully unloaded and cleaned.")
end

-- // ==============================================================================
-- // UI INPUT & DRAGGING PIPELINE
-- // ==============================================================================
local function RegisterInput()
	table.insert(Engine.Connections, UserInputService.InputBegan:Connect(function(input, gp)
		if input.KeyCode == Engine.Config.UI.MenuKey then
			UI:SetVisible(not UI.Visible)
			return
		end

		if not gp and input.KeyCode == Engine.Config.Movement.ToggleKey then
			local newState = not Engine.Config.Movement.Enabled
			Engine.Config.Movement.Enabled = newState
			SyncUIElements()
			NotificationManager:Notify("Speed Bypass", newState and "Velocity Boost Engaged" or "Bypass Inactive", 2, newState and "Success" or "Warning")
			return
		end

		if not UI.Visible or UI.IsAnimating then return end

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local m = UserInputService:GetMouseLocation()
			local baseWin = UI.Window.Position

			for _, tab in ipairs(UI.Tabs) do
				local tpos = baseWin + Vector2.new(12, 70 + (tab.Index - 1) * 44)
				if IsInBounds(m, tpos, Vector2.new(156, 40)) then
					tab:Show()
					return
				end
			end

			if IsInBounds(m, baseWin, Vector2.new(UI.Window.Size.X, 54)) then
				UI.Dragging = true
				UI.DragOffset = baseWin - m
				return
			end

			if UI.CurrentTab then
				for _, dd in ipairs(UI.CurrentTab.Dropdowns) do
					if dd.Open then
						for _, opt in ipairs(dd.Options) do
							local p, s = opt.Bounds()
							if IsInBounds(m, p, s) then
								dd:Select(opt.Value)
								return
							end
						end
					end
					local p, s = dd.MainBounds()
					if IsInBounds(m, p, s) then
						dd:Toggle()
						return
					end
				end

				for _, dd in ipairs(UI.CurrentTab.Dropdowns) do
					if dd.Open then dd:Toggle() end
				end

				for _, elem in ipairs(UI.CurrentTab.Elements) do
					if elem.Click and elem.Bounds then
						local p, s = elem.Bounds()
						if s ~= Vector2.new(0, 0) and IsInBounds(m, p, s) then
							elem:Click()
							return
						end
					end
					if elem.UpdateFill and elem.Bounds then
						local p, s = elem.Bounds()
						if IsInBounds(m, p, s) then
							elem.Dragging = true
							UI.ActiveSlider = elem
							elem:UpdateFill(m.X)
							return
						end
					end
				end
			end
		end
	end))

	table.insert(Engine.Connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			UI.Dragging = false
			if UI.ActiveSlider then
				UI.ActiveSlider.Dragging = false
				UI.ActiveSlider = nil
			end
		end
	end))

	table.insert(Engine.Connections, UserInputService.InputChanged:Connect(function(input)
		if not UI.Visible or UI.IsAnimating then return end

		if input.UserInputType == Enum.UserInputType.MouseMovement then
			local m = UserInputService:GetMouseLocation()
			if UI.Dragging then
				local newPos = m + UI.DragOffset
				UI.SavedPosition = newPos
				UI:Reposition(newPos)
			elseif UI.ActiveSlider and UI.ActiveSlider.Dragging then
				UI.ActiveSlider:UpdateFill(m.X)
			end
		end
	end))
end

-- // ==============================================================================
-- // SUB-MILLISECOND 320MS AUTO-GREEN ENGINE
-- // ==============================================================================
local AutoGreen = {
	IsHolding = false,
	ShotActive = false,
	TargetReleaseTime = 0,
	LastRelease = 0,
}

local function ExecuteShotRelease()
	if (os.clock() - AutoGreen.LastRelease) < 0.2 then return end
	AutoGreen.LastRelease = os.clock()
	AutoGreen.ShotActive = false
	AutoGreen.IsHolding = false

	VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
	VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)

	local m = UserInputService:GetMouseLocation()
	VirtualInputManager:SendMouseButtonEvent(m.X, m.Y, 0, false, game, 1)

	if mouse1up then mouse1up() end
	if mouserelease then mouserelease(0) end
end

table.insert(Engine.Connections, UserInputService.InputBegan:Connect(function(input, gp)
	if gp or not Engine.Config.AutoGreen.Enabled then return end
	if IsMouseOverUI() then return end

	if input.KeyCode == Enum.KeyCode.E or input.UserInputType == Enum.UserInputType.MouseButton1 then
		AutoGreen.IsHolding = true
		AutoGreen.ShotActive = true

		local holdSeconds = (PERFECT_GREEN_BASE_MS / 1000) * (Engine.Config.AutoGreen.ShotPercent / 100)
		AutoGreen.TargetReleaseTime = os.clock() + holdSeconds
	end
end))

table.insert(Engine.Connections, UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.E or input.UserInputType == Enum.UserInputType.MouseButton1 then
		AutoGreen.IsHolding = false
	end
end))

table.insert(Engine.Connections, RunService.RenderStepped:Connect(function()
	if AutoGreen.ShotActive and os.clock() >= AutoGreen.TargetReleaseTime then
		ExecuteShotRelease()
	end
end))

-- // ==============================================================================
-- // RAPID AUTO SHIFT-LOCK & JITTER-DRIBBLE ENGINE
-- // ==============================================================================
local ShiftLockState = {
	LastTick = 0,
	JitterToggle = false,
}

local function ShiftLockLoop()
	if not Engine.Config.ShiftLock.Enabled then return end

	pcall(function()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if char and root and hum and (hum.Health > 0) then
			local now = os.clock()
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
	end)
end

table.insert(Engine.Connections, RunService.RenderStepped:Connect(ShiftLockLoop))

-- // ==============================================================================
-- // UNDETECTED MOVEMENT BYPASS (WITH STEPPING INTERVAL)
-- // ==============================================================================
local MovementState = {
	LastTick = 0
}

local function MovementLoop(dt)
	if not Engine.Config.Movement.Enabled then return end

	local now = os.clock()
	if (now - MovementState.LastTick) < Engine.Config.Movement.Interval then return end
	MovementState.LastTick = now

	pcall(function()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if char and root and hum and (hum.Health > 0) then
			local moveDir = hum.MoveDirection
			local horizontalDir = Vector3.new(moveDir.X, 0, moveDir.Z)

			if horizontalDir.Magnitude > 0.05 then
				local normalSpeed = 16
				local extraMultiplier = math.max(0, Engine.Config.Movement.SpeedMultiplier - 1.0)
				local extraSpeed = normalSpeed * extraMultiplier
				local unitDir = horizontalDir.Unit
				local deltaTime = dt or (1 / 60)

				if Engine.Config.Movement.BypassMethod == "CFrame" then
					local moveVec = unitDir * (extraSpeed * deltaTime)

					local rayParams = RaycastParams.new()
					rayParams.FilterDescendantsInstances = {char}
					rayParams.FilterType = Enum.RaycastFilterType.Exclude

					local hit = Workspace:Raycast(root.Position, moveVec * 1.5, rayParams)
					if not hit then
						root.CFrame = root.CFrame + moveVec
					end
				elseif Engine.Config.Movement.BypassMethod == "Velocity" then
					local curVel = root.AssemblyLinearVelocity
					local targetVel = unitDir * (normalSpeed + extraSpeed)
					root.AssemblyLinearVelocity = Vector3.new(targetVel.X, curVel.Y, targetVel.Z)
				end
			end
		end
	end)
end

table.insert(Engine.Connections, RunService.Heartbeat:Connect(MovementLoop))

-- // ==============================================================================
-- // 2-SECOND ANIMATED SPLASH INTRO SCREEN
-- // ==============================================================================
local function ShowSplashScreen(onFinish)
	local screenW = Camera.ViewportSize.X
	local screenH = Camera.ViewportSize.Y

	local splashW, splashH = 460, 210
	local splashPos = Vector2.new((screenW / 2) - (splashW / 2), (screenH / 2) - (splashH / 2))

	local splashDrawings = {}
	local function NewSplashDraw(drawType, props)
		local d = Drawing.new(drawType)
		for k, v in pairs(props or {}) do pcall(function() d[k] = v end) end
		table.insert(splashDrawings, d)
		return d
	end

	local blur = Instance.new("BlurEffect")
	blur.Name = "CoreSplashBlur"
	blur.Size = 0
	blur.Parent = Lighting

	local screenDim = NewSplashDraw("Square", {
		Filled = true, Color = Color3.fromRGB(0, 0, 0),
		Position = Vector2.new(0, 0), Size = Vector2.new(screenW, screenH),
		Transparency = 0.75, Visible = true, ZIndex = 88
	})

	local glow = NewSplashDraw("Square", {
		Filled = false, Thickness = 3, Color = Engine.Config.UI.Accent,
		Position = splashPos - Vector2.new(2, 2), Size = Vector2.new(splashW + 4, splashH + 4),
		Visible = true, ZIndex = 100
	})
	local bg = NewSplashDraw("Square", {
		Filled = true, Color = Engine.Config.UI.Background,
		Position = splashPos, Size = Vector2.new(splashW, splashH),
		Visible = true, ZIndex = 101
	})
	local border = NewSplashDraw("Square", {
		Filled = false, Thickness = 1, Color = Engine.Config.UI.Border,
		Position = splashPos, Size = Vector2.new(splashW, splashH),
		Visible = true, ZIndex = 102
	})
	local title = NewSplashDraw("Text", {
		Text = "✦  C O R E  ✦", Size = 28, Outline = true, OutlineColor = Color3.new(0, 0, 0),
		Color = Engine.Config.UI.Text, Position = splashPos + Vector2.new(splashW / 2, 28),
		Center = true, Visible = true, ZIndex = 103
	})
	local subtitle = NewSplashDraw("Text", {
		Text = "BASKETBALL LEGENDS  •  320MS CALIBRATED", Size = 13, Outline = true, OutlineColor = Color3.new(0, 0, 0),
		Color = Engine.Config.UI.AccentCyan, Position = splashPos + Vector2.new(splashW / 2, 68),
		Center = true, Visible = true, ZIndex = 103
	})

	local trackW, trackH = 360, 6
	local trackX = splashPos.X + (splashW / 2) - (trackW / 2)
	local trackY = splashPos.Y + 120

	local trackBg = NewSplashDraw("Square", {
		Filled = true, Color = Engine.Config.UI.CardBorder,
		Position = Vector2.new(trackX, trackY), Size = Vector2.new(trackW, trackH),
		Visible = true, ZIndex = 103
	})
	local trackFill = NewSplashDraw("Square", {
		Filled = true, Color = Engine.Config.UI.Accent,
		Position = Vector2.new(trackX, trackY), Size = Vector2.new(0, trackH),
		Visible = true, ZIndex = 104
	})
	local statusText = NewSplashDraw("Text", {
		Text = "INITIALIZING CORE SYSTEMS...", Size = 13, Outline = true, OutlineColor = Color3.new(0, 0, 0),
		Color = Engine.Config.UI.SubText, Position = splashPos + Vector2.new(splashW / 2, 148),
		Center = true, Visible = true, ZIndex = 103
	})

	TweenEngine:Create(0.4, Easing.EaseOutQuad, function(t)
		blur.Size = Lerp(0, 24, t)
	end)

	TweenEngine:Create(2.0, Easing.EaseOutQuad, function(t)
		trackFill.Size = Vector2.new(trackW * t, trackH)
		if t < 0.35 then
			statusText.Text = "CALIBRATING 320MS SHOT ENGINE..."
		elseif t < 0.75 then
			statusText.Text = "ARMING COLLISION-SAFE SPEED BYPASS..."
		elseif t < 0.95 then
			statusText.Text = "LOADING PRESETS & SECURITY PROFILES..."
		else
			statusText.Text = "READY  •  PRESS RIGHT-SHIFT"
			statusText.Color = Engine.Config.UI.Success
		end
	end, function()
		task.wait(0.15)

		TweenEngine:Create(0.35, Easing.EaseOutQuad, function(t)
			blur.Size = Lerp(24, 0, t)
			screenDim.Transparency = Lerp(0.75, 0, t)
			local shrinkY = Lerp(splashH, 0, t)
			bg.Size = Vector2.new(splashW, shrinkY)
			border.Size = Vector2.new(splashW, shrinkY)
			glow.Size = Vector2.new(splashW + 4, shrinkY + 4)
			for _, d in ipairs(splashDrawings) do
				if d ~= bg and d ~= border and d ~= glow and d ~= screenDim then d.Visible = false end
			end
		end, function()
			pcall(function() blur:Destroy() end)
			for _, d in ipairs(splashDrawings) do
				pcall(function() d.Visible = false; d:Remove() end)
			end
			table.clear(splashDrawings)
			onFinish()
		end)
	end)
end

-- // ==============================================================================
-- // CONSTRUCT V4.4 UI INTERFACE
-- // ==============================================================================
UI:Init("CORE BASKETBALL", Vector2.new(680, 540))

local GREEN = UI:CreateTab("Auto Green", "⚡")
local MOVE = UI:CreateTab("Movement", "🏃")
local LOCK = UI:CreateTab("Shift-Lock", "🎯")
local CFG = UI:CreateTab("Profiles", "💾")
local SET = UI:CreateTab("Settings", "⚙")

-- ==================== TAB 1: AUTO GREEN ====================
GREEN:AddCard("Shot Calibration Matrix", 100)
local autoGreenToggle = GREEN:AddToggle("Auto-Release Engine", Engine.Config.AutoGreen.Enabled, function(v)
	Engine.Config.AutoGreen.Enabled = v
end)
autoGreenToggle.Sync = function()
	autoGreenToggle:SetState(Engine.Config.AutoGreen.Enabled, false)
end

local shotSlider = GREEN:AddSlider("Timing Accuracy", 10, 100, Engine.Config.AutoGreen.ShotPercent, "%", function(v)
	Engine.Config.AutoGreen.ShotPercent = v
end)
shotSlider.Sync = function()
	shotSlider:SetValue(Engine.Config.AutoGreen.ShotPercent)
end

GREEN:AddTip("hold down E dont let go", false)

-- ==================== TAB 2: MOVEMENT ====================
MOVE:AddCard("Anti-Cheat Bypass Controls", 215)
local speedToggle = MOVE:AddToggle("Undetected Speed Bypass", Engine.Config.Movement.Enabled, function(v)
	Engine.Config.Movement.Enabled = v
end)
speedToggle.Sync = function()
	speedToggle:SetState(Engine.Config.Movement.Enabled, false)
end

local keyDropdown = MOVE:AddDropdown("Quick Toggle Key", {"V", "B", "C", "X", "Z", "Q", "F", "R", "T", "G", "CAPS", "TAB"}, Engine.Config.Movement.ToggleKey.Name, function(v)
	pcall(function()
		local map = { CAPS = Enum.KeyCode.CapsLock, TAB = Enum.KeyCode.Tab }
		Engine.Config.Movement.ToggleKey = map[v] or Enum.KeyCode[v]
		NotificationManager:Notify("Keybind Mapped", "Active key: [" .. v .. "]", 2, "Success")
	end)
end)
keyDropdown.Sync = function()
	keyDropdown:SetValue(Engine.Config.Movement.ToggleKey.Name)
end

local speedSlider = MOVE:AddSliderFloat("Speed Velocity Multiplier", 1.1, 4.0, Engine.Config.Movement.SpeedMultiplier, 2, "x", function(v)
	Engine.Config.Movement.SpeedMultiplier = v
end)
speedSlider.Sync = function()
	speedSlider:SetValue(Engine.Config.Movement.SpeedMultiplier)
end

local intervalSlider = MOVE:AddSliderFloat("Speed Step Interval", 0.00, 0.20, Engine.Config.Movement.Interval, 2, "s", function(v)
	Engine.Config.Movement.Interval = v
end)
intervalSlider.Sync = function()
	intervalSlider:SetValue(Engine.Config.Movement.Interval)
end

local bypassDropdown = MOVE:AddDropdown("Vector Pipeline", {"CFrame", "Velocity"}, Engine.Config.Movement.BypassMethod, function(v)
	Engine.Config.Movement.BypassMethod = v
end)
bypassDropdown.Sync = function()
	bypassDropdown:SetValue(Engine.Config.Movement.BypassMethod)
end

MOVE:AddTip("carefull when using speed dont do to much unless rage cheating", true)

-- ==================== TAB 3: AUTO SHIFT-LOCK ====================
LOCK:AddCard("Auto Shift-Lock & Jitter-Dribble", 175)
local lockToggle = LOCK:AddToggle("Enable Auto Shift-Lock", Engine.Config.ShiftLock.Enabled, function(v)
	Engine.Config.ShiftLock.Enabled = v
end)
lockToggle.Sync = function()
	lockToggle:SetState(Engine.Config.ShiftLock.Enabled, false)
end

local modeDropdown = LOCK:AddDropdown("Lock Mode", {"Continuous", "Rapid Pulse", "Jitter Dribble"}, Engine.Config.ShiftLock.Mode, function(v)
	Engine.Config.ShiftLock.Mode = v
end)
modeDropdown.Sync = function()
	modeDropdown:SetValue(Engine.Config.ShiftLock.Mode)
end

local lockIntervalSlider = LOCK:AddSliderFloat("Pulse / Jitter Delay", 0.01, 0.25, Engine.Config.ShiftLock.Interval, 2, "s", function(v)
	Engine.Config.ShiftLock.Interval = v
end)
lockIntervalSlider.Sync = function()
	lockIntervalSlider:SetValue(Engine.Config.ShiftLock.Interval)
end

local jitterAngleSlider = LOCK:AddSlider("Jitter Deviation Angle", 5, 60, Engine.Config.ShiftLock.JitterAngle, "°", function(v)
	Engine.Config.ShiftLock.JitterAngle = v
end)
jitterAngleSlider.Sync = function()
	jitterAngleSlider:SetValue(Engine.Config.ShiftLock.JitterAngle)
end

LOCK:AddTip("rapid pulse & jitter evade defender ankle breaks", false)

-- ==================== TAB 4: PROFILES ====================
CFG:AddCard("Config Profile System", 215)
local cfgDropdown
cfgDropdown = CFG:AddDropdown("Selected Profile", GetConfigList(), Engine.ActiveConfigName, function(v)
	Engine.ActiveConfigName = v
end)

CFG:AddButton("Load Profile", function()
	LoadConfigProfile(Engine.ActiveConfigName)
end)

CFG:AddButton("Save Profile", function()
	SaveConfigProfile(Engine.ActiveConfigName)
	cfgDropdown:RebuildOptions(GetConfigList())
end)

CFG:AddButton("Delete Profile", function()
	if DeleteConfigProfile(Engine.ActiveConfigName) then
		cfgDropdown:RebuildOptions(GetConfigList())
		cfgDropdown:Select("Default")
	end
end)

CFG:AddButton("Create 'Legit' Preset (92% Shot | 1.4x Speed)", function()
	Engine.Config.AutoGreen.ShotPercent = 92
	Engine.Config.Movement.SpeedMultiplier = 1.4
	Engine.Config.Movement.Interval = 0.04
	SaveConfigProfile("Legit")
	cfgDropdown:RebuildOptions(GetConfigList())
	SyncUIElements()
end)

-- ==================== TAB 5: SETTINGS ====================
SET:AddCard("Theme Customization", 100)
local themeList = {
	"Neon Indigo (Default)",
	"Cyber Cyan",
	"Crimson Red",
	"Toxic Emerald",
	"Royal Purple",
	"Sunset Amber",
	"Monochrome Stealth"
}

local themeDropdown = SET:AddDropdown("Theme Palette", themeList, Engine.ActiveThemeName, function(v)
	UI:ApplyTheme(v)
end)
themeDropdown.Sync = function()
	themeDropdown:SetValue(Engine.ActiveThemeName)
end

SET:AddCard("System Administration", 120)
SET:AddToggle("UI Visible (Press " .. tostring(Engine.Config.UI.MenuKey.Name) .. ")", UI.Visible, function(v)
	UI:SetVisible(v)
end)

SET:AddButton("Unload & Terminate Script", function()
	NotificationManager:Notify("CORE TERMINATION", "Cleaning up all threads and drawings...", 1.5, "Warning")
	task.delay(0.5, function()
		Engine:Destroy()
	end)
end, true)

-- Initialize Systems
RegisterInput()
LoadConfigProfile("Default")

ShowSplashScreen(function()
	Engine.Loaded = true
	UI:SetVisible(true)
	NotificationManager:Notify("CORE BASKETBALL", "V4.4 Capsule & ShiftLock Loaded", 3, "Success")
	print("[Core Basketball Legends #1] V4.4 Loaded Successfully.")
end)
