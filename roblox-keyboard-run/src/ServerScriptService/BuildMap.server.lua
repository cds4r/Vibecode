-- Builds the keyboard lobby, treadmill, and escape stages.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local function paintLighting()
	Lighting.ClockTime = 14.5
	Lighting.Brightness = 2.2
	Lighting.Ambient = Color3.fromRGB(90, 70, 110)
	Lighting.OutdoorAmbient = Color3.fromRGB(120, 90, 140)
	Lighting.GlobalShadows = true

	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = 0.28
	atmosphere.Color = Color3.fromRGB(255, 214, 232)
	atmosphere.Decay = Color3.fromRGB(120, 80, 140)
	atmosphere.Haze = 1.1
	atmosphere.Parent = Lighting

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
	bloom.Intensity = 0.4
	bloom.Size = 16
	bloom.Threshold = 0.9
	bloom.Parent = Lighting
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

local function addLabel(parent, text, textColor)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "LabelGui"
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 26
	gui.LightInfluence = 0
	gui.Parent = parent

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = textColor or Color3.fromRGB(40, 24, 48)
	label.TextScaled = true
	label.Parent = gui
end

local function addBillboard(parent, text, color)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Sign"
	gui.Size = UDim2.fromOffset(220, 54)
	gui.StudsOffset = Vector3.new(0, 6, 0)
	gui.AlwaysOnTop = true
	gui.Parent = parent

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 0.15
	label.BackgroundColor3 = Color3.fromRGB(28, 18, 36)
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = color or Color3.fromRGB(255, 236, 160)
	label.TextScaled = true
	label.Parent = gui
	Instance.new("UICorner", label).CornerRadius = UDim.new(0, 10)
end

local keyIndex = 0

local function makeKey(parent, position, label, stage)
	keyIndex += 1
	local color = Config.Palette[(keyIndex % #Config.Palette) + 1]
	local key = makePart({
		Name = "Key",
		Parent = parent,
		Color = color,
		Size = Vector3.new(Config.KeySize, Config.KeyHeight, Config.KeySize),
		CFrame = CFrame.new(position),
	})
	key:SetAttribute("SpeedKey", true)
	key:SetAttribute("Stage", stage)
	key:SetAttribute("Label", label)
	addLabel(key, label)
	return key
end

local function labelAt(i)
	return Config.KeyLabels[(i % #Config.KeyLabels) + 1]
end

local function build()
	if Workspace:FindFirstChild("KeyboardWorld") then
		return
	end

	paintLighting()
	Workspace.FallenPartsDestroyHeight = -60

	local world = Instance.new("Folder")
	world.Name = "KeyboardWorld"
	world.Parent = Workspace

	local keys = Instance.new("Folder")
	keys.Name = "Keys"
	keys.Parent = world

	local pads = Instance.new("Folder")
	pads.Name = "Pads"
	pads.Parent = world

	local checks = Instance.new("Folder")
	checks.Name = "Checkpoints"
	checks.Parent = world

	local unit = Config.unit()

	-- Lobby keyboard: a wide farm pad where every step adds Speed.
	local lobbyRows, lobbyCols = 8, 12
	local lobbyOrigin = Vector3.new(-(lobbyCols - 1) * unit / 2, Config.KeyHeight / 2, -(lobbyRows - 1) * unit / 2)
	for row = 0, lobbyRows - 1 do
		for col = 0, lobbyCols - 1 do
			local pos = lobbyOrigin + Vector3.new(col * unit, 0, row * unit)
			makeKey(keys, pos, labelAt(row * lobbyCols + col), 0)
		end
	end

	local lobbyFloor = makePart({
		Name = "LobbyBase",
		Parent = world,
		Color = Color3.fromRGB(92, 48, 78),
		Material = Enum.Material.SmoothPlastic,
		Size = Vector3.new(lobbyCols * unit + 8, 2, lobbyRows * unit + 8),
		CFrame = CFrame.new(0, -1.1, 0),
	})

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Color = Color3.fromRGB(255, 220, 120)
	spawn.CFrame = CFrame.new(0, Config.KeyHeight + 0.6, 0)
	spawn.Parent = world

	local lobbyCheck = makePart({
		Name = "Checkpoint0",
		Parent = checks,
		Color = Color3.fromRGB(255, 220, 120),
		CanCollide = false,
		Size = Vector3.new(4, 1, 4),
		CFrame = CFrame.new(0, Config.KeyHeight + 3, 0),
	})
	lobbyCheck.Transparency = 1
	lobbyCheck:SetAttribute("Stage", 0)

	-- Free treadmill: stand still and keep farming Speed.
	local treadmill = makePart({
		Name = "Treadmill",
		Parent = world,
		Color = Color3.fromRGB(40, 40, 48),
		Material = Enum.Material.DiamondPlate,
		Size = Vector3.new(8, 1, 14),
		CFrame = CFrame.new(-(lobbyCols * unit) / 2 - 10, 0.6, 0),
	})
	treadmill:SetAttribute("Treadmill", true)
	addBillboard(treadmill, "Беговая дорожка  +Speed", Color3.fromRGB(160, 230, 255))

	local belt = makePart({
		Name = "Belt",
		Parent = treadmill,
		Color = Color3.fromRGB(70, 74, 88),
		CanCollide = false,
		Size = Vector3.new(6.4, 0.2, 12),
		CFrame = treadmill.CFrame * CFrame.new(0, 0.6, 0),
	})

	-- Stages run forward along +Z.
	local cursorZ = (lobbyRows * unit) / 2 + 10
	for stageIndex, stage in ipairs(Config.Stages) do
		local startZ = cursorZ
		local pathWidth = stage.width
		local originX = -(pathWidth - 1) * unit / 2

		local check = makePart({
			Name = "Checkpoint" .. stageIndex,
			Parent = checks,
			CanCollide = false,
			Transparency = 1,
			Color = Color3.new(1, 1, 1),
			Size = Vector3.new(4, 1, 4),
			CFrame = CFrame.new(0, Config.KeyHeight + 3, startZ),
		})
		check:SetAttribute("Stage", stageIndex)

		local sign = makePart({
			Name = "StageSign" .. stageIndex,
			Parent = world,
			Color = Color3.fromRGB(48, 28, 62),
			Size = Vector3.new(10, 1, 2),
			CFrame = CFrame.new(0, Config.KeyHeight + 0.2, startZ - 3),
		})
		addBillboard(sign, string.format("%s   нужно Speed %d   +%d Wins", stage.name, stage.recommend, stage.wins))

		for row = 0, stage.rows - 1 do
			local gap = stage.gapEvery > 0 and row > 1 and row < stage.rows - 1 and (row % stage.gapEvery == 0)
			if not gap then
				for col = 0, pathWidth - 1 do
					local x = originX + col * unit
					local z = startZ + row * unit
					local y = Config.KeyHeight / 2
					if stage.moving and row % 4 == 2 then
						y += 1.4
					end
					makeKey(keys, Vector3.new(x, y, z), labelAt(stageIndex * 30 + row * pathWidth + col), stageIndex)
				end
			end
		end

		local endZ = startZ + stage.rows * unit + 4
		local safe = makePart({
			Name = "Safe" .. stageIndex,
			Parent = pads,
			Color = Color3.fromRGB(120, 220, 170),
			Size = Vector3.new(pathWidth * unit + 4, 1.4, 10),
			CFrame = CFrame.new(0, 0.7, endZ),
		})
		safe:SetAttribute("Safe", true)
		safe:SetAttribute("Stage", stageIndex)

		local win = makePart({
			Name = "WinPad" .. stageIndex,
			Parent = pads,
			Color = Color3.fromRGB(255, 214, 48),
			Material = Enum.Material.Neon,
			Size = Vector3.new(8, 1.2, 8),
			CFrame = CFrame.new(0, 1.6, endZ),
		})
		win:SetAttribute("WinPad", true)
		win:SetAttribute("Stage", stageIndex)
		win:SetAttribute("Wins", stage.wins)
		addLabel(win, "+" .. stage.wins, Color3.fromRGB(70, 42, 8))
		addBillboard(win, "WIN  +" .. stage.wins, Color3.fromRGB(255, 220, 80))

		cursorZ = endZ + 10
	end

	local void = makePart({
		Name = "Void",
		Parent = world,
		Color = Color3.fromRGB(48, 24, 58),
		CanCollide = false,
		Size = Vector3.new(500, 1, 800),
		CFrame = CFrame.new(0, -24, cursorZ / 2),
	})
	void.Transparency = 0.2

	lobbyFloor.Reflectance = 0.02
	belt.Transparency = 0.05
end

build()
