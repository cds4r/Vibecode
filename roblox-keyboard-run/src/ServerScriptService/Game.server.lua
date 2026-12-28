-- Round loop: light a key, wait until the player stands on it, score, repeat.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local remotes = ReplicatedStorage:FindFirstChild("Remotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "Remotes"
	remotes.Parent = ReplicatedStorage
end

local function remote(name)
	local event = remotes:FindFirstChild(name)
	if not event then
		event = Instance.new("RemoteEvent")
		event.Name = name
		event.Parent = remotes
	end
	return event
end

local TargetChanged = remote("TargetChanged")
local HudChanged = remote("HudChanged")
local RoundEnded = remote("RoundEnded")

local board = Workspace:WaitForChild("Keyboard")
local keysFolder = board:WaitForChild("Keys")
local spawn = board:WaitForChild("Spawn")

local keysById = {}
local targetable = {}
for _, key in ipairs(keysFolder:GetChildren()) do
	if key:IsA("BasePart") and key:GetAttribute("KeyId") then
		keysById[key:GetAttribute("KeyId")] = key
		if key:GetAttribute("Targetable") then
			table.insert(targetable, key)
		end
	end
end

local REST_COLOR = {}
for _, key in ipairs(keysFolder:GetChildren()) do
	if key:IsA("BasePart") then
		REST_COLOR[key] = key.Color
	end
end

local sessions = {}

local function keyUnder(character)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { keysFolder }
	local hit = Workspace:Raycast(root.Position, Vector3.new(0, -8, 0), params)
	if hit and hit.Instance then
		local key = hit.Instance
		if key.Name == "Cap" then
			key = key.Parent
		end
		if key and key:GetAttribute("KeyId") then
			return key
		end
	end
	return nil
end

local function setPressed(key, pressed)
	if not key then
		return
	end
	local restY = key:GetAttribute("RestY") or key.Position.Y
	local goalY = pressed and (restY - Config.PressDepth) or restY
	local pos = key.Position
	TweenService:Create(key, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = CFrame.new(pos.X, goalY, pos.Z),
	}):Play()
end

local function clearHighlight(key)
	if not key then
		return
	end
	key.Color = REST_COLOR[key] or key.Color
	key.Material = Enum.Material.SmoothPlastic
	local light = key:FindFirstChild("TargetLight")
	if light then
		light:Destroy()
	end
	local gui = key:FindFirstChild("LabelGui", true)
	local label = gui and gui:FindFirstChild("Label")
	if label then
		label.TextColor3 = Color3.fromRGB(230, 236, 255)
	end
end

local function highlight(key)
	key.Color = Color3.fromRGB(255, 196, 64)
	key.Material = Enum.Material.Neon
	local light = Instance.new("PointLight")
	light.Name = "TargetLight"
	light.Color = Color3.fromRGB(255, 210, 90)
	light.Brightness = 2.4
	light.Range = 16
	light.Parent = key
	local gui = key:FindFirstChild("LabelGui", true)
	local label = gui and gui:FindFirstChild("Label")
	if label then
		label.TextColor3 = Color3.fromRGB(28, 22, 8)
	end
end

local function pickTarget(previous)
	if #targetable == 0 then
		return nil
	end
	local choice = targetable[math.random(1, #targetable)]
	if previous and #targetable > 1 then
		local guard = 0
		while choice == previous and guard < 8 do
			choice = targetable[math.random(1, #targetable)]
			guard += 1
		end
	end
	return choice
end

local function pushHud(player)
	local session = sessions[player]
	if not session then
		return
	end
	HudChanged:FireClient(player, {
		score = session.score,
		combo = session.combo,
		best = session.best,
		timeLeft = math.max(0, math.ceil(session.endsAt - os.clock())),
		target = session.target and session.target:GetAttribute("Label") or "",
	})
end

local function setTarget(player, key)
	local session = sessions[player]
	if not session then
		return
	end
	if session.target then
		clearHighlight(session.target)
	end
	session.target = key
	session.targetAt = os.clock()
	if key then
		highlight(key)
		TargetChanged:FireClient(player, key:GetAttribute("Label"), key.Position)
	end
	pushHud(player)
end

local function finishRound(player)
	local session = sessions[player]
	if not session or session.finished then
		return
	end
	session.finished = true
	if session.target then
		clearHighlight(session.target)
		session.target = nil
	end
	session.best = math.max(session.best, session.score)
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Score.Value = session.score
		stats.Best.Value = session.best
	end
	RoundEnded:FireClient(player, session.score, session.best)
	pushHud(player)
end

local function startRound(player)
	local session = sessions[player]
	if not session then
		return
	end
	session.score = 0
	session.combo = 1
	session.finished = false
	session.endsAt = os.clock() + Config.RoundSeconds
	session.standing = nil
	setTarget(player, pickTarget(nil))
end

local function ensureStats(player)
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		return stats
	end
	stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player

	local score = Instance.new("IntValue")
	score.Name = "Score"
	score.Parent = stats

	local best = Instance.new("IntValue")
	best.Name = "Best"
	best.Parent = stats
	return stats
end

local function respawnOnBoard(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		root.CFrame = spawn.CFrame + Vector3.new(0, 3, 0)
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

local function onPlayer(player)
	ensureStats(player)
	sessions[player] = {
		score = 0,
		combo = 1,
		best = 0,
		endsAt = 0,
		target = nil,
		finished = true,
		standing = nil,
	}

	local function onCharacter(character)
		local humanoid = character:WaitForChild("Humanoid")
		humanoid.WalkSpeed = 22
		humanoid.JumpPower = 52
		task.wait(0.2)
		respawnOnBoard(player)
		startRound(player)
	end

	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayer(player)
end

Players.PlayerRemoving:Connect(function(player)
	local session = sessions[player]
	if session and session.target then
		clearHighlight(session.target)
	end
	sessions[player] = nil
end)

local pressedBy = {}

RunService.Heartbeat:Connect(function()
	for _, player in ipairs(Players:GetPlayers()) do
		local session = sessions[player]
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if session and root then
			if root.Position.Y < Config.FallY then
				session.combo = 1
				respawnOnBoard(player)
			end

			local standing = keyUnder(character)
			if pressedBy[player] ~= standing then
				if pressedBy[player] then
					setPressed(pressedBy[player], false)
				end
				if standing then
					setPressed(standing, true)
				end
				pressedBy[player] = standing
			end

			if not session.finished then
				if os.clock() >= session.endsAt then
					finishRound(player)
				elseif standing and session.target and standing == session.target and session.standing ~= standing then
					local elapsed = os.clock() - (session.targetAt or os.clock())
					if elapsed <= Config.ComboWindow then
						session.combo = math.min(Config.MaxCombo, session.combo + 1)
					else
						session.combo = 1
					end
					session.score += Config.BaseScore * session.combo
					local stats = player:FindFirstChild("leaderstats")
					if stats then
						stats.Score.Value = session.score
						stats.Best.Value = math.max(stats.Best.Value, session.score)
						session.best = stats.Best.Value
					end
					setTarget(player, pickTarget(session.target))
				end
				session.standing = standing

				if session.hudTick == nil or os.clock() - session.hudTick > 0.25 then
					session.hudTick = os.clock()
					pushHud(player)
				end
			end
		end
	end
end)

-- Clicking the target again after a round starts a new one.
RoundEnded.OnServerEvent:Connect(function(player)
	if sessions[player] and sessions[player].finished then
		startRound(player)
	end
end)
