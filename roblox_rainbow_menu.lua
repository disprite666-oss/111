-- Roblox LocalScript
-- Полноценное анимированное меню с вкладками, настройками и звуками

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

if not RunService:IsClient() then
	warn("[ShimmerMenu] Это LocalScript, запускать нужно на клиенте")
	return
end

local player = Players.LocalPlayer
if not player then
	warn("[ShimmerMenu] LocalPlayer не найден")
	return
end

local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("ShimmerMenu")
if oldGui then
	oldGui:Destroy()
end

local state = {
	musicEnabled = true,
	sfxEnabled = true,
	rainbowSpeed = 1,
	closing = false,
}

local function playSfx(sound)
	if state.sfxEnabled and sound then
		sound:Play()
	end
end

local gui = Instance.new("ScreenGui")
gui.Name = "ShimmerMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local dim = Instance.new("Frame")
dim.Size = UDim2.fromScale(1, 1)
dim.BackgroundColor3 = Color3.fromRGB(8, 10, 20)
dim.BackgroundTransparency = 0.2
dim.BorderSizePixel = 0
dim.Parent = gui

local glow = Instance.new("ImageLabel")
glow.AnchorPoint = Vector2.new(0.5, 0.5)
glow.Position = UDim2.fromScale(0.5, 0.5)
glow.Size = UDim2.fromOffset(900, 650)
glow.BackgroundTransparency = 1
glow.Image = "rbxassetid://5028857084"
glow.ImageTransparency = 0.4
glow.ScaleType = Enum.ScaleType.Slice
glow.SliceCenter = Rect.new(24, 24, 276, 276)
glow.ZIndex = 0
glow.Parent = gui

local card = Instance.new("Frame")
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.fromOffset(760, 430)
card.BackgroundColor3 = Color3.fromRGB(18, 22, 40)
card.BorderSizePixel = 0
card.Parent = gui

local cardCorner = Instance.new("UICorner")
cardCorner.CornerRadius = UDim.new(0, 20)
cardCorner.Parent = card

local cardStroke = Instance.new("UIStroke")
cardStroke.Thickness = 2
cardStroke.Transparency = 0.15
cardStroke.Parent = card

local cardGradient = Instance.new("UIGradient")
cardGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 120, 220)),
	ColorSequenceKeypoint.new(0.35, Color3.fromRGB(120, 210, 255)),
	ColorSequenceKeypoint.new(0.70, Color3.fromRGB(150, 255, 190)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 120, 220)),
})
cardGradient.Parent = cardStroke

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(24, 16)
title.Size = UDim2.fromOffset(460, 48)
title.Font = Enum.Font.GothamBlack
title.Text = "SHIMMER HUB"
title.TextColor3 = Color3.fromRGB(242, 245, 255)
title.TextSize = 36
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = card

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(26, 58)
subtitle.Size = UDim2.fromOffset(500, 30)
subtitle.Font = Enum.Font.Gotham
subtitle.Text = "Анимированное меню с вкладками, настройками и звуком"
subtitle.TextColor3 = Color3.fromRGB(165, 180, 220)
subtitle.TextSize = 17
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = card

local nav = Instance.new("Frame")
nav.Position = UDim2.fromOffset(20, 98)
nav.Size = UDim2.fromOffset(190, 312)
nav.BackgroundColor3 = Color3.fromRGB(24, 30, 52)
nav.BorderSizePixel = 0
nav.Parent = card

local navCorner = Instance.new("UICorner")
navCorner.CornerRadius = UDim.new(0, 14)
navCorner.Parent = nav

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(224, 98)
content.Size = UDim2.fromOffset(516, 312)
content.BackgroundColor3 = Color3.fromRGB(24, 30, 52)
content.BorderSizePixel = 0
content.Parent = card

local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 14)
contentCorner.Parent = content

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 10)
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.VerticalAlignment = Enum.VerticalAlignment.Top
listLayout.Parent = nav

local topPad = Instance.new("UIPadding")
topPad.PaddingTop = UDim.new(0, 16)
topPad.Parent = nav

-- Sounds
local sounds = {}
local function makeSound(name, assetId, volume, looped)
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = assetId
	s.Volume = volume
	s.Looped = looped or false
	s.Parent = gui
	sounds[name] = s
	return s
end

local hoverSound = makeSound("Hover", "rbxassetid://9118823108", 0.25, false)
local clickSound = makeSound("Click", "rbxassetid://9118621928", 0.35, false)
local switchSound = makeSound("Switch", "rbxassetid://156750593", 0.2, false)
local startSound = makeSound("Start", "rbxassetid://6026984224", 0.5, false)
local musicSound = makeSound("Music", "rbxassetid://1843529278", 0.18, true)
musicSound:Play()

local pages = {}
local currentPage

local function createNavButton(text)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(160, 46)
	b.BackgroundColor3 = Color3.fromRGB(40, 50, 80)
	b.TextColor3 = Color3.fromRGB(230, 236, 255)
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 18
	b.Text = text
	b.AutoButtonColor = false
	b.Parent = nav

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 12)
	c.Parent = b

	b.MouseEnter:Connect(function()
		playSfx(hoverSound)
		TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(58, 72, 112) }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(40, 50, 80) }):Play()
	end)

	return b
end

local function createPage(name)
	local page = Instance.new("Frame")
	page.Name = name
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundTransparency = 1
	page.Visible = false
	page.Parent = content
	pages[name] = page

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 16)
	pad.PaddingLeft = UDim.new(0, 16)
	pad.PaddingRight = UDim.new(0, 16)
	pad.Parent = page

	local v = Instance.new("UIListLayout")
	v.Padding = UDim.new(0, 10)
	v.Parent = page

	return page
end

local function addLabel(parent, text, size)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, size or 28)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Font = Enum.Font.Gotham
	label.TextSize = 18
	label.TextColor3 = Color3.fromRGB(220, 228, 255)
	label.TextWrapped = true
	label.Text = text
	label.Parent = parent
	return label
end

local function addActionButton(parent, text, callback)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(220, 46)
	b.BackgroundColor3 = Color3.fromRGB(60, 82, 138)
	b.TextColor3 = Color3.fromRGB(245, 248, 255)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 18
	b.Text = text
	b.AutoButtonColor = false
	b.Parent = parent

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 12)
	c.Parent = b

	b.MouseEnter:Connect(function()
		playSfx(hoverSound)
		TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(78, 104, 168) }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(60, 82, 138) }):Play()
	end)
	b.MouseButton1Click:Connect(function()
		playSfx(clickSound)
		callback(b)
	end)

	return b
end

local function showPage(name)
	if currentPage == name then
		return
	end
	for pageName, pageFrame in pairs(pages) do
		pageFrame.Visible = pageName == name
	end
	currentPage = name
	playSfx(switchSound)
end

-- Home page
local home = createPage("Home")
addLabel(home, "Добро пожаловать! Здесь можно запустить игру и протестировать UI.", 42)
addLabel(home, "Функции:\n• Переливающиеся эффекты\n• Вкладки меню\n• Звуки UI и фоновой музыки", 86)

local startButton = addActionButton(home, "НАЧАТЬ ИГРУ", function()
	if state.closing then
		return
	end
	state.closing = true
	playSfx(startSound)

	TweenService:Create(card, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
		Size = UDim2.fromOffset(810, 470),
		BackgroundTransparency = 1,
	}):Play()
	TweenService:Create(dim, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(glow, TweenInfo.new(0.35), { ImageTransparency = 1 }):Play()

	task.delay(0.55, function()
		gui:Destroy()
		print("Игра запущена!")
	end)
end)

startButton.Size = UDim2.fromOffset(250, 52)

-- Settings page
local settings = createPage("Settings")
addLabel(settings, "Настройки", 34)

local musicToggle = addActionButton(settings, "Музыка: ВКЛ", function(btn)
	state.musicEnabled = not state.musicEnabled
	btn.Text = state.musicEnabled and "Музыка: ВКЛ" or "Музыка: ВЫКЛ"
	if state.musicEnabled then
		musicSound:Play()
	else
		musicSound:Stop()
	end
end)

local sfxToggle = addActionButton(settings, "SFX: ВКЛ", function(btn)
	state.sfxEnabled = not state.sfxEnabled
	btn.Text = state.sfxEnabled and "SFX: ВКЛ" or "SFX: ВЫКЛ"
end)

local speedValue = addLabel(settings, "Скорость переливания: 1.0x", 30)

local speedDown = addActionButton(settings, "Скорость -", function()
	state.rainbowSpeed = math.max(0.3, state.rainbowSpeed - 0.2)
	speedValue.Text = string.format("Скорость переливания: %.1fx", state.rainbowSpeed)
end)

local speedUp = addActionButton(settings, "Скорость +", function()
	state.rainbowSpeed = math.min(3.0, state.rainbowSpeed + 0.2)
	speedValue.Text = string.format("Скорость переливания: %.1fx", state.rainbowSpeed)
end)

musicToggle.Size = UDim2.fromOffset(200, 44)
sfxToggle.Size = UDim2.fromOffset(200, 44)
speedDown.Size = UDim2.fromOffset(160, 42)
speedUp.Size = UDim2.fromOffset(160, 42)

-- Credits page
local credits = createPage("Credits")
addLabel(credits, "Credits", 34)
addLabel(credits, "UI/Анимации: Codex demo\nSFX/Music: Roblox library asset IDs\nКнопки и вкладки: кастомная сборка", 110)
addLabel(credits, "Можно заменить asset id звуков на свои в блоке -- Sounds", 40)

-- Navigation
local homeTab = createNavButton("🏠 Главная")
homeTab.MouseButton1Click:Connect(function()
	showPage("Home")
end)

local settingsTab = createNavButton("⚙ Настройки")
settingsTab.MouseButton1Click:Connect(function()
	showPage("Settings")
end)

local creditsTab = createNavButton("⭐ Credits")
creditsTab.MouseButton1Click:Connect(function()
	showPage("Credits")
end)

showPage("Home")

-- Intro anim
card.Size = UDim2.fromOffset(700, 390)
card.BackgroundTransparency = 1
title.TextTransparency = 1
subtitle.TextTransparency = 1

TweenService:Create(card, TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
	Size = UDim2.fromOffset(760, 430),
	BackgroundTransparency = 0,
}):Play()
TweenService:Create(title, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.12), {
	TextTransparency = 0,
}):Play()
TweenService:Create(subtitle, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.22), {
	TextTransparency = 0,
}):Play()

local hue = 0
local beatConn
beatConn = RunService.Heartbeat:Connect(function(dt)
	if not gui.Parent then
		if beatConn then
			beatConn:Disconnect()
		end
		return
	end

	local speed = state.rainbowSpeed
	hue = (hue + dt * 0.08 * speed) % 1
	cardGradient.Rotation = (cardGradient.Rotation + dt * 22 * speed) % 360

	local a = Color3.fromHSV(hue, 0.42, 1)
	local b = Color3.fromHSV((hue + 0.28) % 1, 0.44, 1)
	local c = Color3.fromHSV((hue + 0.56) % 1, 0.38, 1)

	cardGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, a),
		ColorSequenceKeypoint.new(0.5, b),
		ColorSequenceKeypoint.new(1, c),
	})
end)

-- cleanup on destroy
gui.Destroying:Connect(function()
	if beatConn then
		beatConn:Disconnect()
	end
	for _, s in pairs(sounds) do
		s:Destroy()
	end
end)
