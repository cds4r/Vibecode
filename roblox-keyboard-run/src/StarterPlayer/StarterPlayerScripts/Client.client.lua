-- Simulator HUD: wins, speed, level bar, rebirth, trails, teleport.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local HudChanged = remotes:WaitForChild("HudChanged")
local Popup = remotes:WaitForChild("Popup")
local BuyItem = remotes:WaitForChild("BuyItem")
local Rebirth = remotes:WaitForChild("Rebirth")
local TeleportStage = remotes:WaitForChild("TeleportStage")
local PromptBuy = remotes:WaitForChild("PromptBuy")
local OpenShop = remotes:WaitForChild("OpenShop")
local Config = require(ReplicatedStorage:WaitForChild("Config"))

local gui = Instance.new("ScreenGui")
gui.Name = "SpeedEscapeHud"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 12)
	c.Parent = parent
	return c
end

local function stroke(parent, color)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = 2
	s.Parent = parent
	return s
end

local wins = Instance.new("TextLabel")
wins.BackgroundColor3 = Color3.fromRGB(62, 32, 22)
wins.BackgroundTransparency = 0.08
wins.Size = UDim2.fromOffset(180, 46)
wins.Position = UDim2.fromOffset(16, 16)
wins.Font = Enum.Font.GothamBlack
wins.TextScaled = true
wins.TextColor3 = Color3.fromRGB(255, 220, 80)
wins.Text = "Wins  0"
wins.Parent = gui
corner(wins, 14)
stroke(wins, Color3.fromRGB(255, 196, 72))

local speed = Instance.new("TextLabel")
speed.BackgroundTransparency = 1
speed.AnchorPoint = Vector2.new(0.5, 0)
speed.Position = UDim2.new(0.5, 0, 0, 14)
speed.Size = UDim2.fromOffset(320, 52)
speed.Font = Enum.Font.GothamBlack
speed.TextScaled = true
speed.TextColor3 = Color3.fromRGB(255, 255, 255)
speed.TextStrokeTransparency = 0.4
speed.Text = "Speed  0"
speed.Parent = gui

local levelWrap = Instance.new("Frame")
levelWrap.AnchorPoint = Vector2.new(0.5, 1)
levelWrap.Position = UDim2.new(0.5, 0, 1, -18)
levelWrap.Size = UDim2.fromOffset(420, 28)
levelWrap.BackgroundColor3 = Color3.fromRGB(48, 24, 18)
levelWrap.Parent = gui
corner(levelWrap, 10)

local levelFill = Instance.new("Frame")
levelFill.BackgroundColor3 = Color3.fromRGB(90, 210, 255)
levelFill.Size = UDim2.fromScale(0.1, 1)
levelFill.Parent = levelWrap
corner(levelFill, 10)

local levelText = Instance.new("TextLabel")
levelText.BackgroundTransparency = 1
levelText.Size = UDim2.fromScale(1, 1)
levelText.Font = Enum.Font.GothamBlack
levelText.TextScaled = true
levelText.TextColor3 = Color3.fromRGB(255, 255, 255)
levelText.Text = "Level 1"
levelText.ZIndex = 2
levelText.Parent = levelWrap

local function sideButton(text, y, color)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(132, 42)
	btn.Position = UDim2.fromOffset(16, y)
	btn.BackgroundColor3 = color
	btn.Font = Enum.Font.GothamBlack
	btn.TextScaled = true
	btn.TextColor3 = Color3.fromRGB(42, 22, 16)
	btn.Text = text
	btn.Parent = gui
	corner(btn, 12)
	stroke(btn, Color3.fromRGB(255, 236, 200))
	return btn
end

local rebirthBtn = sideButton("Rebirth", 78, Color3.fromRGB(255, 140, 186))
local trailBtn = sideButton("Trails", 128, Color3.fromRGB(120, 220, 140))
local stepBtn = sideButton("+2 Speed", 178, Color3.fromRGB(255, 214, 80))
local tpBtn = sideButton("Teleport", 228, Color3.fromRGB(140, 190, 255))

rebirthBtn.MouseButton1Click:Connect(function()
	Rebirth:FireServer()
end)
trailBtn.MouseButton1Click:Connect(function()
	BuyItem:FireServer("green")
end)
stepBtn.MouseButton1Click:Connect(function()
	BuyItem:FireServer("step2")
end)
tpBtn.MouseButton1Click:Connect(function()
	TeleportStage:FireServer()
end)

local shopBtn = Instance.new("TextButton")
shopBtn.Size = UDim2.fromOffset(132, 46)
shopBtn.Position = UDim2.new(1, -148, 0, 16)
shopBtn.BackgroundColor3 = Color3.fromRGB(255, 196, 72)
shopBtn.Font = Enum.Font.GothamBlack
shopBtn.TextScaled = true
shopBtn.TextColor3 = Color3.fromRGB(42, 22, 16)
shopBtn.Text = "SHOP"
shopBtn.Parent = gui
corner(shopBtn, 12)
stroke(shopBtn, Color3.fromRGB(255, 236, 200))

local shop = Instance.new("Frame")
shop.Name = "Shop"
shop.Visible = false
shop.AnchorPoint = Vector2.new(0.5, 0.5)
shop.Position = UDim2.fromScale(0.5, 0.52)
shop.Size = UDim2.fromOffset(460, 420)
shop.BackgroundColor3 = Color3.fromRGB(48, 26, 18)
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
shopTitle.Text = "DONATE  &  SHOP"
shopTitle.Parent = shop

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(36, 36)
closeBtn.Position = UDim2.new(1, -44, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 120, 140)
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextScaled = true
closeBtn.Text = "X"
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

	local buy = Instance.new("TextButton")
	buy.Size = UDim2.fromOffset(108, 34)
	buy.Position = UDim2.new(1, -116, 0.5, -17)
	buy.BackgroundColor3 = color
	buy.Font = Enum.Font.GothamBlack
	buy.TextScaled = true
	buy.TextColor3 = Color3.fromRGB(42, 22, 16)
	buy.Text = price
	buy.Parent = row
	corner(buy, 8)
	buy.MouseButton1Click:Connect(onBuy)
	return row
end

local rows = 0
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
	rows += 1
end

addHeader("ДОНАТ")
for _, item in ipairs(Config.Donate.products) do
	if item.kind == "donate" then
		shopRow(item.name, "R$ " .. item.robux, Color3.fromRGB(120, 220, 140), function()
			PromptBuy:FireServer("product", item.id)
		end)
		rows += 1
	end
end

addHeader("БУСТЫ")
for _, item in ipairs(Config.Donate.products) do
	if item.kind ~= "donate" then
		shopRow(item.name, "R$ " .. item.robux, Color3.fromRGB(255, 214, 80), function()
			PromptBuy:FireServer("product", item.id)
		end)
		rows += 1
	end
end

addHeader("ГЕЙМПАССЫ")
for _, item in ipairs(Config.Donate.passes) do
	shopRow(item.name, "R$ " .. item.robux, Color3.fromRGB(140, 190, 255), function()
		PromptBuy:FireServer("pass", item.id)
	end)
	rows += 1
end

list.CanvasSize = UDim2.fromOffset(0, rows * 54)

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
	wins.Text = "Wins  " .. tostring(state.wins)
	speed.Text = "Speed  " .. tostring(state.speed)
	levelText.Text = string.format("Level %d    x%.1f    шаг +%d", state.level, state.mult, state.step)
	local into = state.speed % 40
	levelFill.Size = UDim2.fromScale(math.clamp(into / 40, 0.04, 1), 1)
	rebirthBtn.Text = state.canRebirth and "Rebirth!" or "Rebirth Lv15"
	if state.passes and state.passes.speed2 then
		shopBtn.Text = "SHOP  x2"
	end
	if state.trailColor then
		setTrail(Color3.new(state.trailColor[1], state.trailColor[2], state.trailColor[3]))
	end
end)

Popup.OnClientEvent:Connect(function(text)
	local pop = Instance.new("TextLabel")
	pop.BackgroundTransparency = 1
	pop.AnchorPoint = Vector2.new(0.5, 0.5)
	pop.Position = UDim2.new(0.5, 0, 0.46, 0)
	pop.Size = UDim2.fromOffset(220, 48)
	pop.Font = Enum.Font.GothamBlack
	pop.TextScaled = true
	pop.TextColor3 = Color3.fromRGB(255, 236, 120)
	pop.TextStrokeTransparency = 0.3
	pop.Text = text
	pop.Parent = gui
	TweenService:Create(pop, TweenInfo.new(0.55), {
		Position = UDim2.new(0.5, 0, 0.38, 0),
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
