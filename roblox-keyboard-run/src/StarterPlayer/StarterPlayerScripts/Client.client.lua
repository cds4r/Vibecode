-- HUD in the style of +1 Speed Keyboard Escape: trophies, icon buttons, shop, level bar, speed packs.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local HudChanged = remotes:WaitForChild("HudChanged")
local Popup = remotes:WaitForChild("Popup")
local BuyItem = remotes:WaitForChild("BuyItem")
local Rebirth = remotes:WaitForChild("Rebirth")
local TeleportStage = remotes:WaitForChild("TeleportStage")
local PromptBuy = remotes:WaitForChild("PromptBuy")
local OpenShop = remotes:WaitForChild("OpenShop")
local BuySpeed = remotes:WaitForChild("BuySpeed")
local RedeemCode = remotes:WaitForChild("RedeemCode")
local AdminAction = remotes:WaitForChild("AdminAction")
local Config = require(ReplicatedStorage:WaitForChild("Config"))

local gui = Instance.new("ScreenGui")
gui.Name = "SpeedEscapeHud"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ClipToDeviceSafeArea = false
gui.DisplayOrder = 20
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
end)

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 12)
	c.Parent = parent
	return c
end

local function stroke(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function limitText(label, maxSize)
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = maxSize
	limit.MinTextSize = 10
	limit.Parent = label
	return limit
end

local function formatNum(n)
	n = tonumber(n) or 0
	local abs = math.abs(n)
	if abs >= 1e9 then
		return string.format("%.2fB", n / 1e9)
	elseif abs >= 1e6 then
		return string.format("%.2fM", n / 1e6)
	elseif abs >= 1e3 then
		return string.format("%.2fK", n / 1e3)
	end
	return tostring(math.floor(n))
end

local wins = Instance.new("TextLabel")
wins.BackgroundTransparency = 1
wins.Size = UDim2.fromOffset(160, 36)
wins.Position = UDim2.fromOffset(12, 8)
wins.Font = Enum.Font.GothamBlack
wins.TextScaled = true
wins.TextXAlignment = Enum.TextXAlignment.Left
wins.TextColor3 = Color3.fromRGB(255, 220, 70)
wins.TextStrokeTransparency = 0.35
wins.Text = "🏆  0"
wins.ZIndex = 5
wins.Parent = gui

local speedLabel = Instance.new("TextLabel")
speedLabel.BackgroundTransparency = 1
speedLabel.Size = UDim2.fromOffset(160, 22)
speedLabel.Position = UDim2.fromOffset(12, 34)
speedLabel.Font = Enum.Font.GothamBlack
speedLabel.TextScaled = true
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
speedLabel.TextStrokeTransparency = 0.4
speedLabel.Text = "Speed  0"
speedLabel.ZIndex = 5
speedLabel.Parent = gui
limitText(speedLabel, 16)
limitText(wins, 26)

local recommend = Instance.new("TextLabel")
recommend.BackgroundTransparency = 1
recommend.AnchorPoint = Vector2.new(0.5, 0)
recommend.Position = UDim2.new(0.5, 0, 0, 8)
recommend.Size = UDim2.fromOffset(220, 22)
recommend.Font = Enum.Font.GothamBold
recommend.TextScaled = true
recommend.TextColor3 = Color3.fromRGB(255, 255, 255)
recommend.TextStrokeTransparency = 0.4
recommend.Text = "Рекомендуется уровень 1"
recommend.Parent = gui
limitText(recommend, 16)

local skipBtn = Instance.new("TextButton")
skipBtn.AnchorPoint = Vector2.new(0.5, 0)
skipBtn.Position = UDim2.new(0.5, 0, 0, 32)
skipBtn.Size = UDim2.fromOffset(74, 74)
skipBtn.BackgroundColor3 = Color3.fromRGB(255, 120, 190)
skipBtn.Font = Enum.Font.GothamBlack
skipBtn.TextScaled = true
skipBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
skipBtn.Text = "Skip"
skipBtn.AutoButtonColor = true
skipBtn.Parent = gui
corner(skipBtn, 40)
stroke(skipBtn, Color3.fromRGB(255, 210, 230), 3)
limitText(skipBtn, 20)

local function iconButton(icon, caption, color)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(68, 68)
	btn.BackgroundColor3 = color
	btn.Text = ""
	btn.AutoButtonColor = true
	btn.Parent = gui
	corner(btn, 14)
	stroke(btn, Color3.fromRGB(255, 255, 255), 2)

	local glyph = Instance.new("TextLabel")
	glyph.BackgroundTransparency = 1
	glyph.Size = UDim2.new(1, 0, 0.62, 0)
	glyph.Position = UDim2.fromOffset(0, 2)
	glyph.Font = Enum.Font.GothamBlack
	glyph.TextScaled = true
	glyph.Text = icon
	glyph.Parent = btn

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, -4, 0.34, 0)
	label.Position = UDim2.new(0, 2, 0.64, 0)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(40, 24, 40)
	label.Text = caption
	label.Parent = btn
	limitText(label, 12)
	return btn
end

local rebirthBtn = iconButton("🔄", "Rebirth", Color3.fromRGB(120, 220, 255))
local freeBtn = iconButton("🎁", "FREE!", Color3.fromRGB(255, 120, 170))
local soundBtn = iconButton("🔊", "Sound", Color3.fromRGB(150, 210, 255))
local tpBtn = iconButton("🌀", "Teleport", Color3.fromRGB(190, 140, 255))
local invBtn = iconButton("🎒", "Inventory", Color3.fromRGB(255, 170, 90))

local function wideButton(text, color)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(148, 52)
	btn.BackgroundColor3 = color
	btn.Font = Enum.Font.GothamBlack
	btn.TextScaled = true
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextStrokeTransparency = 0.4
	btn.Text = text
	btn.TextStrokeTransparency = 1
	btn.AutoButtonColor = true
	btn.ZIndex = 5
	btn.Parent = gui
	corner(btn, 12)
	stroke(btn, Color3.fromRGB(255, 255, 255), 2)
	limitText(btn, 18)
	return btn
end

local shopBtn = wideButton("Магазин", Color3.fromRGB(220, 50, 60))
local boostBtn = wideButton("2x Speed", Color3.fromRGB(70, 200, 80))
local customBtn = wideButton("Своя\nскорость", Color3.fromRGB(70, 140, 255))
local adminBtn = wideButton("Админ", Color3.fromRGB(40, 40, 48))
adminBtn.Visible = false

local levelWrap = Instance.new("Frame")
levelWrap.AnchorPoint = Vector2.new(0.5, 1)
levelWrap.Position = UDim2.new(0.5, 0, 1, -62)
levelWrap.Size = UDim2.fromOffset(520, 34)
levelWrap.BackgroundColor3 = Color3.fromRGB(70, 40, 90)
levelWrap.Parent = gui
corner(levelWrap, 8)
stroke(levelWrap, Color3.fromRGB(255, 210, 240), 2)

local levelFill = Instance.new("Frame")
levelFill.BackgroundColor3 = Color3.fromRGB(255, 120, 190)
levelFill.Size = UDim2.fromScale(0.08, 1)
levelFill.Parent = levelWrap
corner(levelFill, 8)

local levelName = Instance.new("TextLabel")
levelName.BackgroundTransparency = 1
levelName.Size = UDim2.new(0.42, 0, 1, 0)
levelName.Position = UDim2.fromOffset(10, 0)
levelName.Font = Enum.Font.GothamBlack
levelName.TextScaled = true
levelName.TextXAlignment = Enum.TextXAlignment.Left
levelName.TextColor3 = Color3.fromRGB(255, 255, 255)
levelName.TextStrokeTransparency = 0.4
levelName.Text = "Уровень 1"
levelName.ZIndex = 2
levelName.Parent = levelWrap
limitText(levelName, 18)

local levelProg = Instance.new("TextLabel")
levelProg.BackgroundTransparency = 1
levelProg.Size = UDim2.new(0.55, -10, 1, 0)
levelProg.Position = UDim2.new(0.45, 0, 0, 0)
levelProg.Font = Enum.Font.GothamBlack
levelProg.TextScaled = true
levelProg.TextXAlignment = Enum.TextXAlignment.Right
levelProg.TextColor3 = Color3.fromRGB(255, 255, 255)
levelProg.TextStrokeTransparency = 0.4
levelProg.Text = "0 / 40"
levelProg.ZIndex = 2
levelProg.Parent = levelWrap
limitText(levelProg, 18)

local packBar = Instance.new("Frame")
packBar.BackgroundTransparency = 1
packBar.AnchorPoint = Vector2.new(0.5, 1)
packBar.Position = UDim2.new(0.5, 0, 1, -8)
packBar.Size = UDim2.fromOffset(560, 48)
packBar.Parent = gui

local packButtons = {}
for index, pack in ipairs(Config.SpeedPacks) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.28, 0, 1, 0)
	btn.Position = UDim2.new((index - 1) * 0.3, 0, 0, 0)
	btn.BackgroundColor3 = Color3.fromRGB(255, 210, 60)
	btn.Font = Enum.Font.GothamBlack
	btn.TextScaled = true
	btn.TextColor3 = Color3.fromRGB(50, 30, 10)
	btn.Text = pack.label
	btn.AutoButtonColor = true
	btn.Parent = packBar
	corner(btn, 10)
	stroke(btn, Color3.fromRGB(255, 240, 180), 2)
	limitText(btn, 16)
	btn.MouseButton1Click:Connect(function()
		BuySpeed:FireServer(pack.id)
	end)
	packButtons[index] = btn
end

local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.new(0.1, 0, 1, 0)
plusBtn.Position = UDim2.new(0.9, 0, 0, 0)
plusBtn.BackgroundColor3 = Color3.fromRGB(70, 210, 80)
plusBtn.Font = Enum.Font.GothamBlack
plusBtn.TextScaled = true
plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusBtn.Text = "+"
plusBtn.AutoButtonColor = true
plusBtn.Parent = packBar
corner(plusBtn, 10)
stroke(plusBtn, Color3.fromRGB(200, 255, 200), 2)

rebirthBtn.MouseButton1Click:Connect(function()
	Rebirth:FireServer()
end)
tpBtn.MouseButton1Click:Connect(function()
	TeleportStage:FireServer()
end)
skipBtn.MouseButton1Click:Connect(function()
	TeleportStage:FireServer()
end)
boostBtn.MouseButton1Click:Connect(function()
	PromptBuy:FireServer("pass", "speed2")
end)
customBtn.MouseButton1Click:Connect(function()
	PromptBuy:FireServer("product", "speed1k")
end)
plusBtn.MouseButton1Click:Connect(function()
	PromptBuy:FireServer("product", "speed10k")
end)

local soundOn = true
soundBtn.MouseButton1Click:Connect(function()
	soundOn = not soundOn
	SoundService.Volume = soundOn and 1 or 0
	soundBtn:FindFirstChildOfClass("TextLabel").Text = soundOn and "🔊" or "🔇"
end)

local shop = Instance.new("Frame")
shop.Name = "Shop"
shop.Visible = false
shop.AnchorPoint = Vector2.new(0.5, 0.5)
shop.Position = UDim2.fromScale(0.5, 0.52)
shop.Size = UDim2.fromOffset(460, 420)
shop.BackgroundColor3 = Color3.fromRGB(48, 26, 18)
shop.ZIndex = 30
shop.Parent = gui
corner(shop, 16)
stroke(shop, Color3.fromRGB(255, 196, 72))

local shopTitle = Instance.new("TextLabel")
shopTitle.BackgroundTransparency = 1
shopTitle.Size = UDim2.new(1, -60, 0, 40)
shopTitle.Position = UDim2.fromOffset(16, 8)
shopTitle.Font = Enum.Font.GothamBlack
shopTitle.TextScaled = true
shopTitle.TextXAlignment = Enum.TextXAlignment.Left
shopTitle.TextColor3 = Color3.fromRGB(255, 220, 90)
shopTitle.Text = "Магазин"
shopTitle.Parent = shop
limitText(shopTitle, 22)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(36, 36)
closeBtn.Position = UDim2.new(1, -44, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 60)
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextScaled = true
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Text = "X"
closeBtn.AutoButtonColor = true
closeBtn.Parent = shop
corner(closeBtn, 10)

local list = Instance.new("ScrollingFrame")
list.BackgroundTransparency = 1
list.Position = UDim2.fromOffset(14, 56)
list.Size = UDim2.new(1, -28, 1, -70)
list.CanvasSize = UDim2.fromOffset(0, 0)
list.ScrollBarThickness = 6
list.Parent = shop

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.Parent = list

local function shopRow(title, price, color, onBuy)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -8, 0, 46)
	row.BackgroundColor3 = Color3.fromRGB(72, 40, 26)
	row.Parent = list
	corner(row, 10)

	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Position = UDim2.fromOffset(12, 0)
	name.Size = UDim2.new(1, -130, 1, 0)
	name.Font = Enum.Font.GothamBold
	name.TextScaled = true
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextColor3 = Color3.fromRGB(255, 244, 230)
	name.Text = title
	name.Parent = row
	limitText(name, 18)

	local buy = Instance.new("TextButton")
	buy.Size = UDim2.fromOffset(108, 34)
	buy.Position = UDim2.new(1, -116, 0.5, -17)
	buy.BackgroundColor3 = color
	buy.Font = Enum.Font.GothamBlack
	buy.TextScaled = true
	buy.TextColor3 = Color3.fromRGB(42, 22, 16)
	buy.Text = price
	buy.AutoButtonColor = true
	buy.Parent = row
	corner(buy, 8)
	limitText(buy, 16)
	buy.MouseButton1Click:Connect(onBuy)
	return row
end

local function addHeader(text)
	local header = Instance.new("TextLabel")
	header.BackgroundTransparency = 1
	header.Size = UDim2.new(1, -8, 0, 24)
	header.Font = Enum.Font.GothamBlack
	header.TextScaled = true
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.TextColor3 = Color3.fromRGB(255, 196, 120)
	header.Text = text
	header.Parent = list
	limitText(header, 16)
end

addHeader("ДОНАТ")
for _, item in ipairs(Config.Donate.products) do
	if item.kind == "donate" then
		shopRow(item.name, "R$ " .. item.robux, Color3.fromRGB(120, 220, 140), function()
			PromptBuy:FireServer("product", item.id)
		end)
	end
end

addHeader("БУСТЫ")
for _, item in ipairs(Config.Donate.products) do
	if item.kind ~= "donate" then
		shopRow(item.name, "R$ " .. item.robux, Color3.fromRGB(255, 214, 80), function()
			PromptBuy:FireServer("product", item.id)
		end)
	end
end

addHeader("ГЕЙМПАССЫ")
for _, item in ipairs(Config.Donate.passes) do
	shopRow(item.name, "R$ " .. item.robux, Color3.fromRGB(140, 190, 255), function()
		PromptBuy:FireServer("pass", item.id)
	end)
end

local function refreshCanvas()
	list.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 12)
end
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refreshCanvas)
refreshCanvas()

local function setShop(open)
	shop.Visible = open
end

shopBtn.MouseButton1Click:Connect(function()
	setShop(not shop.Visible)
end)
closeBtn.MouseButton1Click:Connect(function()
	setShop(false)
end)
OpenShop.OnClientEvent:Connect(function()
	setShop(true)
end)

local codes = Instance.new("Frame")
codes.Name = "SocialCode"
codes.Visible = false
codes.AnchorPoint = Vector2.new(0.5, 0.5)
codes.Position = UDim2.fromScale(0.5, 0.48)
codes.Size = UDim2.fromOffset(420, 340)
codes.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
codes.ZIndex = 30
codes.Parent = gui
corner(codes, 12)
stroke(codes, Color3.fromRGB(80, 80, 90), 2)

local codesTitle = Instance.new("TextLabel")
codesTitle.BackgroundTransparency = 1
codesTitle.Size = UDim2.new(1, -56, 0, 40)
codesTitle.Position = UDim2.fromOffset(16, 8)
codesTitle.Font = Enum.Font.GothamBlack
codesTitle.TextScaled = true
codesTitle.TextXAlignment = Enum.TextXAlignment.Left
codesTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
codesTitle.Text = "Social Code"
codesTitle.Parent = codes
limitText(codesTitle, 24)

local codesClose = Instance.new("TextButton")
codesClose.Size = UDim2.fromOffset(36, 36)
codesClose.Position = UDim2.new(1, -44, 0, 8)
codesClose.BackgroundColor3 = Color3.fromRGB(220, 50, 60)
codesClose.Font = Enum.Font.GothamBlack
codesClose.TextScaled = true
codesClose.TextColor3 = Color3.fromRGB(255, 255, 255)
codesClose.Text = "X"
codesClose.Parent = codes
corner(codesClose, 8)

local codesBody = Instance.new("TextLabel")
codesBody.BackgroundTransparency = 1
codesBody.Position = UDim2.fromOffset(18, 56)
codesBody.Size = UDim2.new(1, -36, 0, 150)
codesBody.Font = Enum.Font.GothamBold
codesBody.TextScaled = true
codesBody.TextXAlignment = Enum.TextXAlignment.Left
codesBody.TextYAlignment = Enum.TextYAlignment.Top
codesBody.TextColor3 = Color3.fromRGB(230, 230, 235)
codesBody.Text = "1. Открой описание плейса\n2. Найди код CANDYRUN\n3. Введи код ниже и нажми OK\n\nНаграда: +" .. Config.SocialCode.reward .. " Speed!"
codesBody.Parent = codes
limitText(codesBody, 16)

local codeBox = Instance.new("TextBox")
codeBox.Position = UDim2.fromOffset(18, 220)
codeBox.Size = UDim2.new(1, -120, 0, 42)
codeBox.BackgroundColor3 = Color3.fromRGB(48, 48, 56)
codeBox.Font = Enum.Font.GothamBold
codeBox.TextScaled = true
codeBox.TextColor3 = Color3.fromRGB(255, 255, 255)
codeBox.PlaceholderText = "Введите код"
codeBox.Text = ""
codeBox.ClearTextOnFocus = false
codeBox.Parent = codes
corner(codeBox, 8)

local codeOk = Instance.new("TextButton")
codeOk.Position = UDim2.new(1, -92, 0, 220)
codeOk.Size = UDim2.fromOffset(74, 42)
codeOk.BackgroundColor3 = Color3.fromRGB(50, 110, 230)
codeOk.Font = Enum.Font.GothamBlack
codeOk.TextScaled = true
codeOk.TextColor3 = Color3.fromRGB(255, 255, 255)
codeOk.Text = "OK"
codeOk.Parent = codes
corner(codeOk, 8)

local codeStatus = Instance.new("TextLabel")
codeStatus.BackgroundTransparency = 1
codeStatus.Position = UDim2.fromOffset(18, 274)
codeStatus.Size = UDim2.new(1, -36, 0, 28)
codeStatus.Font = Enum.Font.GothamBold
codeStatus.TextScaled = true
codeStatus.TextXAlignment = Enum.TextXAlignment.Left
codeStatus.TextColor3 = Color3.fromRGB(90, 220, 120)
codeStatus.Text = ""
codeStatus.Parent = codes
limitText(codeStatus, 16)

freeBtn.MouseButton1Click:Connect(function()
	codes.Visible = true
end)
codesClose.MouseButton1Click:Connect(function()
	codes.Visible = false
end)
codeOk.MouseButton1Click:Connect(function()
	RedeemCode:FireServer(codeBox.Text)
	codeStatus.Text = "Запрос отправлен."
end)

local inventory = Instance.new("Frame")
inventory.Visible = false
inventory.AnchorPoint = Vector2.new(0.5, 0.5)
inventory.Position = UDim2.fromScale(0.5, 0.5)
inventory.Size = UDim2.fromOffset(320, 180)
inventory.BackgroundColor3 = Color3.fromRGB(48, 26, 18)
inventory.ZIndex = 30
inventory.Parent = gui
corner(inventory, 14)
stroke(inventory, Color3.fromRGB(255, 196, 72))

local invTitle = Instance.new("TextLabel")
invTitle.BackgroundTransparency = 1
invTitle.Size = UDim2.new(1, -20, 0, 36)
invTitle.Position = UDim2.fromOffset(12, 8)
invTitle.Font = Enum.Font.GothamBlack
invTitle.TextScaled = true
invTitle.TextXAlignment = Enum.TextXAlignment.Left
invTitle.TextColor3 = Color3.fromRGB(255, 220, 90)
invTitle.Text = "Inventory"
invTitle.ZIndex = 31
invTitle.Parent = inventory

local function invBuy(text, y, itemId, color)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -24, 0, 44)
	btn.Position = UDim2.fromOffset(12, y)
	btn.BackgroundColor3 = color
	btn.Font = Enum.Font.GothamBlack
	btn.TextScaled = true
	btn.TextColor3 = Color3.fromRGB(40, 24, 16)
	btn.Text = text
	btn.TextWrapped = true
	btn.ZIndex = 31
	btn.Parent = inventory
	corner(btn, 10)
	btn.MouseButton1Click:Connect(function()
		BuyItem:FireServer(itemId)
	end)
end

invBuy("Green Trail  ·  5 Wins", 52, "green", Color3.fromRGB(120, 220, 140))
invBuy("Blue Trail  ·  15 Wins", 106, "blue", Color3.fromRGB(120, 180, 255))

invBtn.MouseButton1Click:Connect(function()
	inventory.Visible = not inventory.Visible
end)

local trail
local function setTrail(color)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if trail then
		trail:Destroy()
		trail = nil
	end
	if not color or not root then
		return
	end
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 0.5, 0)
	a0.Parent = root
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -1.2, 0)
	a1.Parent = root
	trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(color)
	trail.Lifetime = 0.4
	trail.LightEmission = 0.6
	trail.Parent = root
end

HudChanged.OnClientEvent:Connect(function(state)
	wins.Text = "🏆  " .. formatNum(state.wins)
	speedLabel.Text = "Speed  " .. formatNum(state.speed)
	local level = state.level or 1
	local into = (state.speed or 0) % Config.SpeedPerLevel
	local need = level * Config.SpeedPerLevel
	levelName.Text = "Уровень " .. tostring(level)
	levelProg.Text = formatNum(state.speed) .. " / " .. formatNum(need)
	levelFill.Size = UDim2.fromScale(math.clamp(into / Config.SpeedPerLevel, 0.04, 1), 1)
	recommend.Text = "Рекомендуется уровень " .. tostring(math.max(1, math.floor((state.recommend or 0) / Config.SpeedPerLevel) + 1))
	rebirthBtn:FindFirstChild("TextLabel")
	local labels = rebirthBtn:GetChildren()
	for _, child in ipairs(labels) do
		if child:IsA("TextLabel") and child.Text ~= "🔄" then
			child.Text = state.canRebirth and "Rebirth!" or "Rebirth"
		end
	end
	if state.passes and state.passes.speed2 then
		boostBtn.Text = "2x Speed ✓"
	end
	if state.codeUsed then
		codeStatus.Text = "Награда уже получена."
	end
	if state.trailColor then
		setTrail(Color3.new(state.trailColor[1], state.trailColor[2], state.trailColor[3]))
	end
	adminBtn.Visible = state.isAdmin == true
end)

Popup.OnClientEvent:Connect(function(text)
	local pop = Instance.new("TextLabel")
	pop.BackgroundTransparency = 1
	pop.AnchorPoint = Vector2.new(0.5, 0.5)
	pop.Position = UDim2.new(0.5, 0, 0.42, 0)
	pop.Size = UDim2.fromOffset(240, 48)
	pop.Font = Enum.Font.GothamBlack
	pop.TextScaled = true
	pop.TextColor3 = string.sub(text, 1, 1) == "+" and Color3.fromRGB(90, 255, 120) or Color3.fromRGB(255, 236, 120)
	pop.TextStrokeTransparency = 0.25
	pop.Text = text
	pop.ZIndex = 40
	pop.Parent = gui
	TweenService:Create(pop, TweenInfo.new(0.55), {
		Position = UDim2.new(0.5, 0, 0.34, 0),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	task.delay(0.6, function()
		pop:Destroy()
	end)
end)

player.CharacterAdded:Connect(function()
	trail = nil
end)

local adminPanel = Instance.new("Frame")
adminPanel.Name = "AdminPanel"
adminPanel.Visible = false
adminPanel.AnchorPoint = Vector2.new(0.5, 0.5)
adminPanel.Position = UDim2.fromScale(0.5, 0.5)
adminPanel.Size = UDim2.fromOffset(420, 430)
adminPanel.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
adminPanel.ZIndex = 30
adminPanel.Parent = gui
corner(adminPanel, 14)
stroke(adminPanel, Color3.fromRGB(255, 210, 80), 2)

local adminTitle = Instance.new("TextLabel")
adminTitle.BackgroundTransparency = 1
adminTitle.Size = UDim2.new(1, -56, 0, 36)
adminTitle.Position = UDim2.fromOffset(14, 8)
adminTitle.Font = Enum.Font.GothamBlack
adminTitle.TextScaled = true
adminTitle.TextXAlignment = Enum.TextXAlignment.Left
adminTitle.TextColor3 = Color3.fromRGB(255, 220, 90)
adminTitle.Text = "Админ-панель"
adminTitle.Parent = adminPanel
limitText(adminTitle, 22)

local adminClose = Instance.new("TextButton")
adminClose.Size = UDim2.fromOffset(36, 36)
adminClose.Position = UDim2.new(1, -44, 0, 8)
adminClose.BackgroundColor3 = Color3.fromRGB(220, 50, 60)
adminClose.Font = Enum.Font.GothamBlack
adminClose.TextScaled = true
adminClose.TextColor3 = Color3.fromRGB(255, 255, 255)
adminClose.Text = "X"
adminClose.Parent = adminPanel
corner(adminClose, 8)

local adminTarget = Instance.new("TextBox")
adminTarget.Position = UDim2.fromOffset(14, 52)
adminTarget.Size = UDim2.new(1, -28, 0, 36)
adminTarget.BackgroundColor3 = Color3.fromRGB(48, 48, 58)
adminTarget.Font = Enum.Font.GothamBold
adminTarget.TextScaled = true
adminTarget.TextColor3 = Color3.fromRGB(255, 255, 255)
adminTarget.PlaceholderText = "Игрок, пусто = ты"
adminTarget.Text = ""
adminTarget.ClearTextOnFocus = false
adminTarget.Parent = adminPanel
corner(adminTarget, 8)

local adminAmount = Instance.new("TextBox")
adminAmount.Position = UDim2.fromOffset(14, 96)
adminAmount.Size = UDim2.new(1, -28, 0, 36)
adminAmount.BackgroundColor3 = Color3.fromRGB(48, 48, 58)
adminAmount.Font = Enum.Font.GothamBold
adminAmount.TextScaled = true
adminAmount.TextColor3 = Color3.fromRGB(255, 255, 255)
adminAmount.PlaceholderText = "Число: скорость, wins или этап"
adminAmount.Text = "1000"
adminAmount.ClearTextOnFocus = false
adminAmount.Parent = adminPanel
corner(adminAmount, 8)

local function adminActionButton(text, y, color, action)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -28, 0, 36)
	btn.Position = UDim2.fromOffset(14, y)
	btn.BackgroundColor3 = color
	btn.Font = Enum.Font.GothamBlack
	btn.TextScaled = true
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = text
	btn.Parent = adminPanel
	corner(btn, 8)
	btn.MouseButton1Click:Connect(function()
		AdminAction:FireServer(action, adminTarget.Text, adminAmount.Text)
	end)
	return btn
end

adminActionButton("+ Speed", 144, Color3.fromRGB(70, 160, 90), "speed")
adminActionButton("+ Wins", 186, Color3.fromRGB(210, 160, 40), "wins")
adminActionButton("Телепорт на этап", 228, Color3.fromRGB(70, 120, 220), "stage")
adminActionButton("Выдать геймпассы", 270, Color3.fromRGB(140, 90, 210), "passes")
adminActionButton("Сбросить игрока", 312, Color3.fromRGB(180, 90, 50), "reset")
adminActionButton("Кик", 354, Color3.fromRGB(180, 50, 60), "kick")

local announceBtn = Instance.new("TextButton")
announceBtn.Size = UDim2.new(1, -28, 0, 36)
announceBtn.Position = UDim2.fromOffset(14, 396)
announceBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 72)
announceBtn.Font = Enum.Font.GothamBlack
announceBtn.TextScaled = true
announceBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
announceBtn.Text = "Объявление из поля игрока"
announceBtn.Parent = adminPanel
corner(announceBtn, 8)
announceBtn.MouseButton1Click:Connect(function()
	AdminAction:FireServer("announce", adminTarget.Text, 0)
end)

adminBtn.MouseButton1Click:Connect(function()
	adminPanel.Visible = not adminPanel.Visible
end)
adminClose.MouseButton1Click:Connect(function()
	adminPanel.Visible = false
end)

local iconButtons = { rebirthBtn, freeBtn, soundBtn, tpBtn, invBtn }

local function layoutHud()
	local camera = Workspace.CurrentCamera
	local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local touch = UserInputService.TouchEnabled
	local compact = vp.X < 900 or vp.Y < 540
	local narrow = vp.X < 560
	local icon = compact and (narrow and 52 or 58) or 68
	local pad = compact and 8 or 12

	wins.Position = UDim2.fromOffset(pad, 36)
	wins.Size = UDim2.fromOffset(compact and 120 or 160, compact and 28 or 36)
	speedLabel.Position = UDim2.fromOffset(pad, compact and 64 or 74)
	speedLabel.Size = UDim2.fromOffset(compact and 120 or 160, 20)

	-- Two columns on the left, matching the reference HUD.
	for index, btn in ipairs(iconButtons) do
		local col = (index - 1) % 2
		local row = math.floor((index - 1) / 2)
		btn.Size = UDim2.fromOffset(icon, icon)
		btn.Position = UDim2.fromOffset(pad + col * (icon + 6), (compact and 88 or 100) + row * (icon + 6))
	end

	local rightW = compact and (narrow and 108 or 128) or 148
	local rightH = compact and 42 or 52
	shopBtn.Size = UDim2.fromOffset(rightW, rightH)
	boostBtn.Size = UDim2.fromOffset(rightW, rightH)
	customBtn.Size = UDim2.fromOffset(rightW, rightH)
	shopBtn.Position = UDim2.new(1, -(rightW + pad), 0, compact and 36 or 56)
	boostBtn.Position = UDim2.new(1, -(rightW + pad), 0, compact and 84 or 116)
	customBtn.Position = UDim2.new(1, -(rightW + pad), 0, compact and 132 or 176)
	adminBtn.Size = UDim2.fromOffset(rightW, rightH)
	adminBtn.Position = UDim2.new(1, -(rightW + pad), 0, compact and 180 or 236)
	adminPanel.Size = compact and UDim2.new(0.92, 0, 0, math.min(420, vp.Y - 36)) or UDim2.fromOffset(420, 430)

	skipBtn.Size = UDim2.fromOffset(compact and 58 or 74, compact and 58 or 74)
	skipBtn.Position = UDim2.new(0.5, 0, 0, compact and 28 or 32)
	recommend.Size = UDim2.fromOffset(compact and 180 or 220, 20)

	local bottomLift = touch and (narrow and 118 or 86) or 8
	packBar.Size = UDim2.fromOffset(math.min(560, vp.X - (touch and 180 or 24)), compact and 40 or 48)
	packBar.Position = UDim2.new(0.5, 0, 1, -bottomLift)
	levelWrap.Size = UDim2.fromOffset(math.min(520, vp.X - 24), compact and 28 or 34)
	levelWrap.Position = UDim2.new(0.5, 0, 1, -(bottomLift + (compact and 46 or 54)))

	shop.ZIndex = 30
	codes.ZIndex = 30
	adminPanel.ZIndex = 30
	shop.Size = compact and UDim2.new(0.94, 0, vp.Y < 560 and 0.84 or 0.76, 0) or UDim2.fromOffset(460, 420)
	codes.Size = compact and UDim2.new(0.92, 0, 0, math.min(340, vp.Y - 40)) or UDim2.fromOffset(420, 340)
	inventory.Size = compact and UDim2.new(0.9, 0, 0, 190) or UDim2.fromOffset(420, 190)
	refreshCanvas()
end

local function bindCamera(camera)
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(layoutHud)
	end
	layoutHud()
end

bindCamera(Workspace.CurrentCamera)
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	bindCamera(Workspace.CurrentCamera)
end)
UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(layoutHud)
