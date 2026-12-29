-- Candy and chocolate keyboard world: hub, river, stages, yellow win pads.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local function paintLighting()
	Lighting.ClockTime = 13.2
	Lighting.Brightness = 2.6
	Lighting.Ambient = Color3.fromRGB(140, 100, 90)
	Lighting.OutdoorAmbient = Color3.fromRGB(170, 130, 120)
	Lighting.GlobalShadows = true

	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Density = 0.22
	atmosphere.Color = Color3.fromRGB(255, 214, 226)
	atmosphere.Decay = Color3.fromRGB(180, 110, 90)
	atmosphere.Haze = 0.8
	atmosphere.Parent = Lighting

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
	bloom.Intensity = 0.35
	bloom.Size = 18
	bloom.Threshold = 1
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
	part.CanQuery = props.CanQuery ~= false
	part.CastShadow = props.CastShadow ~= false
	part.Shape = props.Shape or Enum.PartType.Block
	part.Parent = props.Parent
	return part
end

local function addLabel(parent, text, textColor)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "LabelGui"
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 28
	gui.LightInfluence = 0
	gui.Parent = parent

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.Text = text
	label.TextColor3 = textColor
	label.TextScaled = true
	label.Parent = gui
end

local function addBillboard(parent, text, color)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Sign"
	gui.Size = UDim2.fromOffset(220, 44)
	gui.StudsOffset = Vector3.new(0, 4.2, 0)
	gui.AlwaysOnTop = false
	gui.MaxDistance = 55
	gui.LightInfluence = 0
	gui.Parent = parent

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 0.08
	label.BackgroundColor3 = Color3.fromRGB(62, 32, 22)
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.Text = text
	label.TextColor3 = color or Color3.fromRGB(255, 236, 190)
	label.TextScaled = true
	label.Parent = gui
	Instance.new("UICorner", label).CornerRadius = UDim.new(0, 12)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 196, 92)
	stroke.Thickness = 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = label
end

local function makeKey(parent, position, label, stage, themeName)
	local theme = Config.Themes[themeName] or Config.Themes.choco
	local key = makePart({
		Name = "Key",
		Parent = parent,
		Color = theme.base,
		Size = Vector3.new(Config.KeySize + 0.28, Config.KeyHeight, Config.KeySize + 0.28),
		CFrame = CFrame.new(position),
	})
	key:SetAttribute("SpeedKey", true)
	key:SetAttribute("Stage", stage)
	key:SetAttribute("RestY", position.Y)

	local cap = makePart({
		Name = "Cap",
		Parent = key,
		Color = theme.top,
		CanCollide = false,
		CanQuery = false,
		Size = Vector3.new(Config.KeySize - 0.35, 0.28, Config.KeySize - 0.35),
		CFrame = key.CFrame * CFrame.new(0, Config.KeyHeight / 2 + 0.08, 0),
	})
	cap.Anchored = false
	cap.Massless = true
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = key
	weld.Part1 = cap
	weld.Parent = cap
	addLabel(cap, label, theme.text)
	return key
end

local function candyCane(parent, position)
	local pole = makePart({
		Name = "CandyCane",
		Parent = parent,
		Color = Color3.fromRGB(255, 248, 248),
		Size = Vector3.new(0.7, 10, 0.7),
		CFrame = CFrame.new(position),
	})
	for i = 0, 4 do
		makePart({
			Name = "Stripe",
			Parent = pole,
			Color = Color3.fromRGB(220, 48, 64),
			CanCollide = false,
			Size = Vector3.new(0.78, 0.7, 0.78),
			CFrame = pole.CFrame * CFrame.new(0, -4 + i * 1.8, 0),
		})
	end
	local hook = makePart({
		Name = "Hook",
		Parent = pole,
		Color = Color3.fromRGB(220, 48, 64),
		CanCollide = false,
		Size = Vector3.new(2.2, 0.7, 0.7),
		CFrame = pole.CFrame * CFrame.new(0.8, 4.6, 0),
	})
	hook.Transparency = 0
end

local function lollipop(parent, position, color)
	makePart({
		Name = "Stick",
		Parent = parent,
		Color = Color3.fromRGB(255, 244, 230),
		Size = Vector3.new(0.35, 8, 0.35),
		CFrame = CFrame.new(position),
	})
	makePart({
		Name = "Candy",
		Parent = parent,
		Color = color,
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(3.2, 3.2, 3.2),
		CFrame = CFrame.new(position + Vector3.new(0, 5.2, 0)),
	})
end

local function treadmill(parent, position, title)
	local pad = makePart({
		Name = "Treadmill",
		Parent = parent,
		Color = Color3.fromRGB(78, 42, 24),
		Material = Enum.Material.SmoothPlastic,
		Size = Vector3.new(7, 1.1, 12),
		CFrame = CFrame.new(position),
	})
	pad:SetAttribute("Treadmill", true)
	pad:SetAttribute("Mult", 1)
	makePart({
		Name = "Belt",
		Parent = pad,
		Color = Color3.fromRGB(48, 26, 16),
		CanCollide = false,
		CanQuery = false,
		Size = Vector3.new(5.6, 0.18, 10.2),
		CFrame = pad.CFrame * CFrame.new(0, 0.62, 0),
	})
	addBillboard(pad, title, Color3.fromRGB(255, 220, 140))
	return pad
end

local function build()
	if Workspace:FindFirstChild("KeyboardWorld") then
		return
	end

	paintLighting()
	Workspace.FallenPartsDestroyHeight = -40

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

	local decor = Instance.new("Folder")
	decor.Name = "Decor"
	decor.Parent = world

	local unit = Config.unit()

	-- Chocolate river under the whole course.
	local river = makePart({
		Name = "ChocolateRiver",
		Parent = world,
		Color = Color3.fromRGB(72, 38, 22),
		Material = Enum.Material.Glass,
		CanCollide = false,
		Size = Vector3.new(90, 1.2, 520),
		CFrame = CFrame.new(0, -2.4, 180),
	})
	river.Transparency = 0.08
	river.Reflectance = 0.18

	-- Hub keyboard: chocolate left, candy right.
	local lobbyRows, lobbyCols = 7, 10
	local lobbyOrigin = Vector3.new(-(lobbyCols - 1) * unit / 2, Config.KeyHeight / 2, -(lobbyRows - 1) * unit / 2)
	for row = 0, lobbyRows - 1 do
		for col = 0, lobbyCols - 1 do
			local theme = col < lobbyCols / 2 and "choco" or "candy"
			makeKey(keys, lobbyOrigin + Vector3.new(col * unit, 0, row * unit), Config.labelAt(row, col), 0, theme)
		end
	end

	makePart({
		Name = "HubFloor",
		Parent = world,
		Color = Color3.fromRGB(255, 168, 196),
		Size = Vector3.new(lobbyCols * unit + 18, 1.4, lobbyRows * unit + 16),
		CFrame = CFrame.new(0, -0.9, -2),
	})

	-- Pink sprinkle walls around the hub.
	for _, spec in ipairs({
		{ Vector3.new(0, 8, -lobbyRows * unit / 2 - 10), Vector3.new(70, 16, 2) },
		{ Vector3.new(-36, 8, -2), Vector3.new(2, 16, 48) },
		{ Vector3.new(36, 8, -2), Vector3.new(2, 16, 48) },
	}) do
		makePart({
			Name = "CandyWall",
			Parent = decor,
			Color = Color3.fromRGB(255, 150, 188),
			Size = spec[2],
			CFrame = CFrame.new(spec[1]),
		})
	end

	local sprinkleColors = {
		Color3.fromRGB(255, 90, 110),
		Color3.fromRGB(90, 200, 120),
		Color3.fromRGB(80, 150, 255),
		Color3.fromRGB(255, 210, 70),
		Color3.fromRGB(180, 100, 255),
	}
	for i = 1, 28 do
		makePart({
			Name = "Sprinkle",
			Parent = decor,
			Color = sprinkleColors[(i % #sprinkleColors) + 1],
			CanCollide = false,
			Size = Vector3.new(0.7, 0.28, 1.4),
			CFrame = CFrame.new(-28 + (i * 7) % 56, 4 + (i % 5) * 2.2, -lobbyRows * unit / 2 - 8.8)
				* CFrame.Angles(0, 0, math.rad((i * 37) % 180)),
		})
	end

	candyCane(decor, Vector3.new(-22, 4, -16))
	candyCane(decor, Vector3.new(22, 4, -16))
	lollipop(decor, Vector3.new(-26, 3, 8), Color3.fromRGB(255, 120, 170))
	lollipop(decor, Vector3.new(26, 3, 8), Color3.fromRGB(120, 210, 255))

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Transparency = 1
	spawn.CanCollide = false
	-- Even key counts leave a gap on x = 0, so spawn sits on the nearest key.
	spawn.CFrame = CFrame.new(Config.unit() / 2, Config.KeyHeight + 3, -4)
	spawn.Parent = world

	local lobbyCheck = makePart({
		Name = "Checkpoint0",
		Parent = checks,
		CanCollide = false,
		CanQuery = false,
		Transparency = 1,
		Color = Color3.new(1, 1, 1),
		Size = Vector3.new(4, 1, 4),
		CFrame = CFrame.new(Config.unit() / 2, Config.KeyHeight + 3, -4),
	})
	lobbyCheck:SetAttribute("Stage", 0)

	treadmill(world, Vector3.new(-24, 0.4, 2), "Chocolate Treadmill  x1")
	treadmill(world, Vector3.new(24, 0.4, 2), "Candy Treadmill  x1")

	local diamond = treadmill(world, Vector3.new(-24, 0.4, 16), "Diamond Treadmill  x9")
	diamond.Color = Color3.fromRGB(120, 210, 255)
	diamond:SetAttribute("Mult", 9)
	diamond:SetAttribute("Pass", "diamond")

	local admin = treadmill(world, Vector3.new(24, 0.4, 16), "Admin Treadmill  x100")
	admin.Color = Color3.fromRGB(255, 214, 72)
	admin:SetAttribute("Mult", 100)
	admin:SetAttribute("Pass", "admin")

	local donate = makePart({
		Name = "DonateStand",
		Parent = world,
		Color = Color3.fromRGB(255, 196, 72),
		Material = Enum.Material.Neon,
		Size = Vector3.new(8, 1.2, 8),
		CFrame = CFrame.new(0, 0.7, -16),
	})
	donate:SetAttribute("DonateStand", true)
	addBillboard(donate, "DONATE  ·  SHOP", Color3.fromRGB(255, 240, 160))
	makePart({
		Name = "DonateSign",
		Parent = decor,
		Color = Color3.fromRGB(62, 32, 22),
		Size = Vector3.new(10, 6, 0.5),
		CFrame = CFrame.new(0, 5, -20),
	})

	local board = makePart({
		Name = "WinsBoard",
		Parent = decor,
		Color = Color3.fromRGB(62, 32, 22),
		Size = Vector3.new(12, 8, 0.6),
		CFrame = CFrame.new(-16, 6, -lobbyRows * unit / 2 - 8.4),
	})
	addBillboard(board, "TOP WINS", Color3.fromRGB(255, 220, 90))

	local cursorZ = (lobbyRows * unit) / 2 + 12
	for stageIndex, stage in ipairs(Config.Stages) do
		local startZ = cursorZ
		local pathWidth = stage.width
		local originX = -(pathWidth - 1) * unit / 2

		local check = makePart({
			Name = "Checkpoint" .. stageIndex,
			Parent = checks,
			CanCollide = false,
			CanQuery = false,
			Transparency = 1,
			Color = Color3.new(1, 1, 1),
			Size = Vector3.new(4, 1, 4),
			CFrame = CFrame.new(Config.unit() / 2, Config.KeyHeight + 3, startZ),
		})
		check:SetAttribute("Stage", stageIndex)

		local gate = makePart({
			Name = "Gate" .. stageIndex,
			Parent = world,
			Color = Color3.fromRGB(255, 214, 72),
			Material = Enum.Material.Neon,
			CanCollide = false,
			Size = Vector3.new(pathWidth * unit + 2, 0.4, 1.2),
			CFrame = CFrame.new(0, 0.3, startZ - 2.4),
		})
		addBillboard(gate, string.format("%s   Speed %d   +%d Wins", stage.name, stage.recommend, stage.wins))

		for row = 0, stage.rows - 1 do
			local gap = stage.gapEvery > 0 and row > 1 and row < stage.rows - 1 and (row % stage.gapEvery == 0)
			if not gap then
				for col = 0, pathWidth - 1 do
					local y = Config.KeyHeight / 2
					if stage.moving and row % 4 == 2 then
						y += 1.6
					end
					makeKey(
						keys,
						Vector3.new(originX + col * unit, y, startZ + row * unit),
						Config.labelAt(row, col),
						stageIndex,
						stage.theme
					)
				end
			end
		end

		-- Side walls along the stage.
		local wallColor = stage.theme == "candy" and Color3.fromRGB(255, 150, 188) or Color3.fromRGB(112, 64, 38)
		local midZ = startZ + stage.rows * unit / 2
		for _, x in ipairs({ -(pathWidth * unit) / 2 - 6, (pathWidth * unit) / 2 + 6 }) do
			makePart({
				Name = "StageWall",
				Parent = decor,
				Color = wallColor,
				Size = Vector3.new(2, 12, stage.rows * unit + 4),
				CFrame = CFrame.new(x, 4, midZ),
			})
		end

		local endZ = startZ + stage.rows * unit + 5
		local safe = makePart({
			Name = "Safe" .. stageIndex,
			Parent = pads,
			Color = Color3.fromRGB(255, 236, 214),
			Size = Vector3.new(pathWidth * unit + 8, 1.5, 14),
			CFrame = CFrame.new(0, 0.75, endZ),
		})
		safe:SetAttribute("Safe", true)
		safe:SetAttribute("Stage", stageIndex)

		local win = makePart({
			Name = "WinPad" .. stageIndex,
			Parent = pads,
			Color = Color3.fromRGB(255, 214, 48),
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(1.1, 7.2, 7.2),
			CFrame = CFrame.new(0, 1.7, endZ) * CFrame.Angles(0, 0, math.rad(90)),
		})
		win:SetAttribute("WinPad", true)
		win:SetAttribute("Stage", stageIndex)
		win:SetAttribute("Wins", stage.wins)
		addBillboard(win, "+" .. stage.wins .. " Wins", Color3.fromRGB(255, 230, 90))

		treadmill(world, Vector3.new(-(pathWidth * unit) / 2 - 12, 0.4, endZ), "Safe Zone Treadmill")

		cursorZ = endZ + 12
	end
end

build()
