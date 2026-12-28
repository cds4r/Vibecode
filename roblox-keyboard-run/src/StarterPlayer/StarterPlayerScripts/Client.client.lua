-- HUD for Speed, Wins, shop, and rebirth.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local HudChanged = remotes:WaitForChild("HudChanged")
local Popup = remotes:WaitForChild("Popup")
local BuyItem = remotes:WaitForChild("BuyItem")
local Rebirth = remotes:WaitForChild("Rebirth")

local gui = Instance.new("ScreenGui")
gui.Name = "SpeedEscapeHud"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local function label(parent, props)
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = props.bg and 0.12 or 1
	text.BackgroundColor3 = props.bg or Color3.new()
	text.TextColor3 = props.color or Color3.fromRGB(255, 255, 255)
	text.Font = Enum.Font.GothamBold
	text.TextScaled = true
	text.Text = props.text or ""
	text.Size = props.size
	text.Position = props.pos
	text.Parent = parent
	if props.bg then
		Instance.new("UICorner", text).CornerRadius = UDim.new(0, 12)
	end
	return text
end

local speedLabel = label(gui, {
	text = "Speed 0",
	size = UDim2.new(0, 280, 0, 54),
	pos = UDim2.new(0.5, -140, 0, 16),
	bg = Color3.fromRGB(28, 16, 40),
	color = Color3.fromRGB(255, 226, 120),
})

local info = label(gui, {
	text = "Level 1   Wins 0   Stage 0   x1",
	size = UDim2.new(0, 360, 0, 28),
	pos = UDim2.new(0.5, -180, 0, 76),
	color = Color3.fromRGB(255, 236, 246),
})

local hint = label(gui, {
	text = "Каждый шаг по клавише даёт +Speed. В конце этапа наступи на жёлтую кнопку WIN.",
	size = UDim2.new(0, 520, 0, 24),
	pos = UDim2.new(0.5, -260, 1, -40),
	color = Color3.fromRGB(255, 230, 240),
})

local function button(text, pos, color)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 150, 0, 40)
	btn.Position = pos
	btn.BackgroundColor3 = color
	btn.TextColor3 = Color3.fromRGB(32, 18, 28)
	btn.Font = Enum.Font.GothamBold
	btn.TextScaled = true
	btn.Text = text
	btn.Parent = gui
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
	return btn
end

local rebirthBtn = button("Rebirth", UDim2.new(0, 16, 0, 120), Color3.fromRGB(255, 140, 190))
local shop2 = button("Шаг x2  ·  5", UDim2.new(0, 16, 0, 170), Color3.fromRGB(255, 214, 90))
local shop3 = button("Шаг x3  ·  15", UDim2.new(0, 16, 0, 218), Color3.fromRGB(255, 196, 84))
local trailBtn = button("След  ·  3", UDim2.new(0, 16, 0, 266), Color3.fromRGB(140, 220, 255))

rebirthBtn.MouseButton1Click:Connect(function()
	Rebirth:FireServer()
end)
shop2.MouseButton1Click:Connect(function()
	BuyItem:FireServer("step2")
end)
shop3.MouseButton1Click:Connect(function()
	BuyItem:FireServer("step3")
end)
trailBtn.MouseButton1Click:Connect(function()
	BuyItem:FireServer("trail")
end)

local trail
local function setTrail(enabled)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if trail then
		trail:Destroy()
		trail = nil
	end
	if not enabled or not root then
		return
	end
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 0.4, 0)
	a0.Parent = root
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -0.4, 0)
	a1.Parent = root
	trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 120, 190))
	trail.Lifetime = 0.35
	trail.Parent = root
end

HudChanged.OnClientEvent:Connect(function(state)
	speedLabel.Text = "Speed " .. tostring(state.speed)
	info.Text = string.format(
		"Level %d   Wins %d   Stage %d   x%.1f   шаг +%d",
		state.level,
		state.wins,
		state.stage,
		state.mult,
		state.step
	)
	rebirthBtn.Text = state.canRebirth and "Rebirth готов" or "Rebirth с Lv 10"
	setTrail(state.trail)
end)

Popup.OnClientEvent:Connect(function(text)
	local pop = label(gui, {
		text = text,
		size = UDim2.new(0, 160, 0, 36),
		pos = UDim2.new(0.5, -80, 0.42, 0),
		color = Color3.fromRGB(255, 230, 120),
	})
	TweenService:Create(pop, TweenInfo.new(0.55), {
		Position = UDim2.new(0.5, -80, 0.34, 0),
		TextTransparency = 1,
	}):Play()
	task.delay(0.6, function()
		pop:Destroy()
	end)
end)

player.CharacterAdded:Connect(function()
	trail = nil
end)
