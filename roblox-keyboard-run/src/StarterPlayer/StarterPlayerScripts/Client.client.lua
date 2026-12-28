-- HUD and a beam from the player to the lit key.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local TargetChanged = remotes:WaitForChild("TargetChanged")
local HudChanged = remotes:WaitForChild("HudChanged")
local RoundEnded = remotes:WaitForChild("RoundEnded")

local gui = Instance.new("ScreenGui")
gui.Name = "KeyboardRunHud"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local function makeLabel(props)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = props.BackgroundTransparency or 1
	label.BackgroundColor3 = props.BackgroundColor3 or Color3.fromRGB(12, 14, 22)
	label.TextColor3 = props.TextColor3 or Color3.fromRGB(240, 244, 255)
	label.Font = props.Font or Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = props.Text or ""
	label.Size = props.Size
	label.Position = props.Position
	label.AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
	label.Parent = props.Parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = label
	return label
end

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 18)
panel.Size = UDim2.new(0, 420, 0, 118)
panel.BackgroundColor3 = Color3.fromRGB(10, 12, 20)
panel.BackgroundTransparency = 0.18
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 16)

local title = makeLabel({
	Parent = panel,
	Text = "БЕГИ К КЛАВИШЕ",
	Size = UDim2.new(1, -24, 0, 22),
	Position = UDim2.new(0, 12, 0, 8),
	TextColor3 = Color3.fromRGB(150, 168, 210),
})

local targetLabel = makeLabel({
	Parent = panel,
	Text = "—",
	Size = UDim2.new(0, 92, 0, 72),
	Position = UDim2.new(0, 14, 0, 34),
	BackgroundTransparency = 0.05,
	BackgroundColor3 = Color3.fromRGB(255, 196, 64),
	TextColor3 = Color3.fromRGB(28, 22, 8),
})

local stats = makeLabel({
	Parent = panel,
	Text = "Счёт 0    Комбо x1    60с",
	Size = UDim2.new(1, -130, 0, 36),
	Position = UDim2.new(0, 118, 0, 40),
	TextColor3 = Color3.fromRGB(236, 240, 255),
})

local hint = makeLabel({
	Parent = panel,
	Text = "WASD — бег, пробел — прыжок",
	Size = UDim2.new(1, -130, 0, 22),
	Position = UDim2.new(0, 118, 0, 78),
	TextColor3 = Color3.fromRGB(150, 168, 210),
})

local overlay = Instance.new("TextButton")
overlay.Name = "RoundOver"
overlay.Visible = false
overlay.AutoButtonColor = true
overlay.AnchorPoint = Vector2.new(0.5, 0.5)
overlay.Position = UDim2.fromScale(0.5, 0.55)
overlay.Size = UDim2.new(0, 360, 0, 150)
overlay.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
overlay.TextColor3 = Color3.fromRGB(255, 255, 255)
overlay.Font = Enum.Font.GothamBold
overlay.TextScaled = true
overlay.Text = ""
overlay.Parent = gui
Instance.new("UICorner", overlay).CornerRadius = UDim.new(0, 18)

local beam
local attachment0
local attachment1
local targetPosition

local function ensureBeam()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	if not attachment0 or attachment0.Parent ~= root then
		if beam then
			beam:Destroy()
		end
		attachment0 = Instance.new("Attachment")
		attachment0.Name = "BeamFrom"
		attachment0.Parent = root

		attachment1 = Instance.new("Attachment")
		attachment1.Name = "BeamTo"
		attachment1.Parent = Workspace.Terrain

		beam = Instance.new("Beam")
		beam.Attachment0 = attachment0
		beam.Attachment1 = attachment1
		beam.Color = ColorSequence.new(Color3.fromRGB(255, 210, 90))
		beam.Width0 = 0.18
		beam.Width1 = 0.35
		beam.FaceCamera = true
		beam.LightEmission = 0.8
		beam.Transparency = NumberSequence.new(0.15)
		beam.Parent = root
	end
	if targetPosition and attachment1 then
		attachment1.WorldPosition = targetPosition + Vector3.new(0, 2.2, 0)
	end
end

TargetChanged.OnClientEvent:Connect(function(label, position)
	targetLabel.Text = label
	targetPosition = position
	overlay.Visible = false
	ensureBeam()
end)

HudChanged.OnClientEvent:Connect(function(state)
	targetLabel.Text = state.target ~= "" and state.target or "—"
	stats.Text = string.format("Счёт %d    Комбо x%d    %dс", state.score, state.combo, state.timeLeft)
	title.Text = "БЕГИ К КЛАВИШЕ"
end)

RoundEnded.OnClientEvent:Connect(function(score, best)
	overlay.Visible = true
	overlay.Text = string.format("Раунд окончен\nСчёт %d\nРекорд %d\nНажми, чтобы бежать снова", score, best)
	if beam then
		beam.Enabled = false
	end
end)

overlay.MouseButton1Click:Connect(function()
	overlay.Visible = false
	if beam then
		beam.Enabled = true
	end
	RoundEnded:FireServer()
end)

RunService.RenderStepped:Connect(function()
	ensureBeam()
end)
