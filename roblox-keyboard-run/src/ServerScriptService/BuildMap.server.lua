-- Builds the giant keyboard the player runs on.
-- Runs once when the place starts. Safe to reopen: an existing board is left alone.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local KEY_COLOR = Color3.fromRGB(38, 42, 54)
local KEY_TOP = Color3.fromRGB(52, 58, 74)
local MOD_COLOR = Color3.fromRGB(28, 32, 44)
local CHASSIS_COLOR = Color3.fromRGB(16, 18, 26)
local ACCENT = Color3.fromRGB(88, 214, 255)

local function paintLighting()
	Lighting.ClockTime = 0
	Lighting.Brightness = 1.4
	Lighting.Ambient = Color3.fromRGB(28, 32, 48)
	Lighting.OutdoorAmbient = Color3.fromRGB(18, 22, 36)
	Lighting.ColorShift_Top = Color3.fromRGB(40, 70, 110)
	Lighting.EnvironmentDiffuseScale = 0.4
	Lighting.EnvironmentSpecularScale = 0.6
	Lighting.GlobalShadows = true

	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = 0.32
	atmosphere.Offset = 0.1
	atmosphere.Color = Color3.fromRGB(18, 24, 42)
	atmosphere.Decay = Color3.fromRGB(8, 10, 18)
	atmosphere.Glare = 0.15
	atmosphere.Haze = 1.4
	atmosphere.Parent = Lighting

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
	bloom.Intensity = 0.55
	bloom.Size = 18
	bloom.Threshold = 0.85
	bloom.Parent = Lighting

	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
	cc.Saturation = 0.12
	cc.Contrast = 0.08
	cc.TintColor = Color3.fromRGB(235, 242, 255)
	cc.Parent = Lighting
end

local function makePart(props)
	local part = Instance.new("Part")
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Material = props.Material or Enum.Material.SmoothPlastic
	part.Color = props.Color
	part.Size = props.Size
	part.CFrame = props.CFrame
	part.Name = props.Name
	part.CanCollide = props.CanCollide ~= false
	part.CastShadow = props.CastShadow ~= false
	part.Parent = props.Parent
	return part
end

local function addLabel(keyPart, text)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "LabelGui"
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 28
	gui.LightInfluence = 0
	gui.Parent = keyPart

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = Color3.fromRGB(230, 236, 255)
	label.TextScaled = true
	label.Parent = gui

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.18, 0)
	pad.PaddingBottom = UDim.new(0.18, 0)
	pad.PaddingLeft = UDim.new(0.08, 0)
	pad.PaddingRight = UDim.new(0.08, 0)
	pad.Parent = label
end

local function isModifier(id)
	return id == "Esc"
		or id == "Tab"
		or id == "Caps"
		or id == "Enter"
		or id == "Backspace"
		or id == "Space"
		or string.find(id, "Shift")
		or string.find(id, "Ctrl")
		or string.find(id, "Alt")
		or string.find(id, "Win")
		or id == "Menu"
		or string.sub(id, 1, 1) == "F"
end

local function build()
	if Workspace:FindFirstChild("Keyboard") then
		return
	end

	paintLighting()
	Workspace.FallenPartsDestroyHeight = -80

	local board = Instance.new("Folder")
	board.Name = "Keyboard"
	board.Parent = Workspace

	local keysFolder = Instance.new("Folder")
	keysFolder.Name = "Keys"
	keysFolder.Parent = board

	local unit = Config.unit()
	local boardW, boardD = Config.boardSize()
	local originX = -boardW / 2
	local originZ = -boardD / 2

	local chassis = makePart({
		Name = "Chassis",
		Parent = board,
		Color = CHASSIS_COLOR,
		Material = Enum.Material.Metal,
		Size = Vector3.new(boardW + Config.ChassisPadding * 2, Config.ChassisHeight, boardD + Config.ChassisPadding * 2),
		CFrame = CFrame.new(0, -Config.ChassisHeight / 2 - 0.05, 0),
	})

	local glow = makePart({
		Name = "Underglow",
		Parent = board,
		Color = ACCENT,
		Material = Enum.Material.Neon,
		CanCollide = false,
		CastShadow = false,
		Size = Vector3.new(boardW + Config.ChassisPadding * 2 + 0.4, 0.18, boardD + Config.ChassisPadding * 2 + 0.4),
		CFrame = CFrame.new(0, -Config.ChassisHeight - 0.02, 0),
	})

	local light = Instance.new("PointLight")
	light.Color = ACCENT
	light.Brightness = 1.6
	light.Range = 42
	light.Parent = glow

	for rowIndex, row in ipairs(Config.Rows) do
		local rowUnits = Config.rowWidth(row)
		local rowWidth = rowUnits * unit - Config.Gap
		local x = -rowWidth / 2
		local z = originZ + (rowIndex - 1) * unit + Config.KeySize / 2

		for _, spec in ipairs(row) do
			if spec.gap then
				x += spec.gap * unit
			else
				local width = spec.width * unit - Config.Gap
				local key = makePart({
					Name = "Key_" .. spec.id,
					Parent = keysFolder,
					Color = isModifier(spec.id) and MOD_COLOR or KEY_COLOR,
					Material = Enum.Material.SmoothPlastic,
					Size = Vector3.new(width, Config.KeyHeight, Config.KeySize),
					CFrame = CFrame.new(x + width / 2, Config.KeyHeight / 2, z),
				})
				key:SetAttribute("KeyId", spec.id)
				key:SetAttribute("Label", spec.label)
				key:SetAttribute("RestY", key.Position.Y)
				key:SetAttribute("Targetable", table.find(Config.TargetPool, spec.label) ~= nil)

				local cap = makePart({
					Name = "Cap",
					Parent = key,
					Color = isModifier(spec.id) and Color3.fromRGB(40, 46, 62) or KEY_TOP,
					Material = Enum.Material.SmoothPlastic,
					CanCollide = false,
					Size = Vector3.new(math.max(0.4, width - 0.28), 0.12, Config.KeySize - 0.28),
					CFrame = key.CFrame * CFrame.new(0, Config.KeyHeight / 2 + 0.02, 0),
				})
				-- Unanchored so the cap rides with the key when the key is pressed down.
				cap.Anchored = false
				cap.Massless = true
				cap.CanQuery = false

				local weld = Instance.new("WeldConstraint")
				weld.Part0 = key
				weld.Part1 = cap
				weld.Parent = cap

				addLabel(cap, spec.label)
				x += spec.width * unit
			end
		end
	end

	local space = keysFolder:FindFirstChild("Key_Space")
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Size = Vector3.new(6, 1, 4)
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.CFrame = (space and space.CFrame or CFrame.new()) * CFrame.new(0, Config.KeyHeight / 2 + 3.2, 0)
	spawn.Parent = board

	local void = makePart({
		Name = "VoidFloor",
		Parent = board,
		Color = Color3.fromRGB(6, 8, 14),
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		Size = Vector3.new(400, 1, 400),
		CFrame = CFrame.new(0, -28, 0),
	})
	void.Transparency = 0.15

	-- Keep the unused locals honest: chassis is the walkable rim around the keys.
	chassis.Reflectance = 0.04
end

build()
