-- Speed farm, stage wins, treadmill, shop, and rebirth.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage

local function remote(name)
	local event = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
	event.Name = name
	event.Parent = remotes
	return event
end

local HudChanged = remote("HudChanged")
local Popup = remote("Popup")
local BuyItem = remote("BuyItem")
local Rebirth = remote("Rebirth")

local world = Workspace:WaitForChild("KeyboardWorld")
local keysFolder = world:WaitForChild("Keys")
local pads = world:WaitForChild("Pads")
local checks = world:WaitForChild("Checkpoints")
local treadmill = world:WaitForChild("Treadmill")
local spawn = world:WaitForChild("Spawn")

local sessions = {}

local function checkpointFor(stage)
	local part = checks:FindFirstChild("Checkpoint" .. tostring(stage))
	return part or checks:FindFirstChild("Checkpoint0")
end

local function pushHud(player)
	local s = sessions[player]
	if not s then
		return
	end
	HudChanged:FireClient(player, {
		speed = s.speed,
		level = Config.levelFromSpeed(s.speed),
		wins = s.wins,
		stage = s.stage,
		mult = s.mult,
		step = s.step,
		rebirths = s.rebirths,
		trail = s.trail,
		canRebirth = Config.levelFromSpeed(s.speed) >= Config.RebirthLevel,
	})
end

local function applySpeed(player)
	local s = sessions[player]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if s and humanoid then
		humanoid.WalkSpeed = Config.walkSpeed(s.speed)
	end
end

local function addSpeed(player, amount, reason)
	local s = sessions[player]
	if not s then
		return
	end
	local gained = math.max(1, math.floor(amount * s.mult * s.step))
	s.speed += gained
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Speed.Value = s.speed
		stats.Level.Value = Config.levelFromSpeed(s.speed)
	end
	applySpeed(player)
	Popup:FireClient(player, "+" .. gained, reason or "step")
	pushHud(player)
end

local function teleport(player, stage)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local check = checkpointFor(stage)
	if root and check then
		root.CFrame = check.CFrame
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

local function rayHit(character)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	return Workspace:Raycast(root.Position, Vector3.new(0, -8, 0), params)
end

local function ensureStats(player)
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		return stats
	end
	stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	stats.Parent = player
	for _, name in ipairs({ "Speed", "Wins", "Level" }) do
		local value = Instance.new("IntValue")
		value.Name = name
		value.Parent = stats
	end
	stats.Level.Value = 1
	return stats
end

local function onPlayer(player)
	ensureStats(player)
	sessions[player] = {
		speed = 0,
		wins = 0,
		stage = 0,
		cleared = {},
		attempt = 0,
		mult = 1,
		step = 1,
		rebirths = 0,
		trail = false,
		owned = {},
		lastKey = nil,
		treadAcc = 0,
	}

	local function onCharacter(character)
		local humanoid = character:WaitForChild("Humanoid")
		humanoid.JumpPower = 52
		task.wait(0.15)
		applySpeed(player)
		teleport(player, sessions[player].attempt)
		pushHud(player)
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
	sessions[player] = nil
end)

BuyItem.OnServerEvent:Connect(function(player, itemId)
	local s = sessions[player]
	if not s or type(itemId) ~= "string" then
		return
	end
	local item
	for _, entry in ipairs(Config.Shop) do
		if entry.id == itemId then
			item = entry
			break
		end
	end
	if not item or s.owned[item.id] or s.wins < item.cost then
		return
	end
	s.wins -= item.cost
	s.owned[item.id] = true
	if item.stepMult then
		s.step = math.max(s.step, item.stepMult)
	end
	if item.trail then
		s.trail = true
	end
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Wins.Value = s.wins
	end
	pushHud(player)
end)

Rebirth.OnServerEvent:Connect(function(player)
	local s = sessions[player]
	if not s or Config.levelFromSpeed(s.speed) < Config.RebirthLevel then
		return
	end
	s.rebirths += 1
	s.mult = 1 + s.rebirths * Config.RebirthBonus
	s.speed = 0
	s.stage = 0
	s.attempt = 0
	s.cleared = {}
	s.lastKey = nil
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Speed.Value = 0
		stats.Level.Value = 1
	end
	applySpeed(player)
	teleport(player, 0)
	Popup:FireClient(player, "Rebirth x" .. string.format("%.1f", s.mult), "rebirth")
	pushHud(player)
end)

RunService.Heartbeat:Connect(function(dt)
	for _, player in ipairs(Players:GetPlayers()) do
		local s = sessions[player]
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if s and root then
			if root.Position.Y < Config.FallY then
				teleport(player, s.attempt)
			end

			local hit = rayHit(character)
			local part = hit and hit.Instance
			if part then
				if part:GetAttribute("SpeedKey") and part ~= s.lastKey then
					s.lastKey = part
					addSpeed(player, 1, "step")
					local stage = part:GetAttribute("Stage") or 0
					if stage > s.stage + 1 then
						teleport(player, s.attempt)
					elseif stage == s.stage + 1 or stage == 0 or stage <= s.stage then
						s.attempt = stage
					end
				elseif part:GetAttribute("Treadmill") or part.Parent == treadmill then
					s.treadAcc += dt
					if s.treadAcc >= Config.TreadmillInterval then
						s.treadAcc = 0
						addSpeed(player, 1, "treadmill")
					end
				elseif part:GetAttribute("WinPad") then
					local stage = part:GetAttribute("Stage")
					if stage == s.stage + 1 and not s.cleared[stage] then
						s.cleared[stage] = true
						s.stage = stage
						local reward = part:GetAttribute("Wins") or 1
						s.wins += reward
						local stats = player:FindFirstChild("leaderstats")
						if stats then
							stats.Wins.Value = s.wins
						end
						Popup:FireClient(player, "+" .. reward .. " Wins", "win")
						pushHud(player)
					end
				elseif part:GetAttribute("Safe") then
					local stage = part:GetAttribute("Stage")
					if stage and stage > s.stage and s.cleared[stage] then
						s.stage = stage
					end
				else
					if not part:GetAttribute("SpeedKey") then
						s.lastKey = nil
					end
				end
			end
		end
	end
end)
