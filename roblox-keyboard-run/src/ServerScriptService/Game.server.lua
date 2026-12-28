-- Speed farm, stage wins, treadmills, trails, teleport, and rebirth.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local MarketplaceService = game:GetService("MarketplaceService")
local DataStoreService = game:GetService("DataStoreService")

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
local TeleportStage = remote("TeleportStage")
local PromptBuy = remote("PromptBuy")
local OpenShop = remote("OpenShop")
local BuySpeed = remote("BuySpeed")
local RedeemCode = remote("RedeemCode")
local AdminAction = remote("AdminAction")

local world = Workspace:WaitForChild("KeyboardWorld")
for _, gui in ipairs(world:GetDescendants()) do
	if gui:IsA("BillboardGui") then
		gui.AlwaysOnTop = false
		gui.MaxDistance = 42
		gui.Size = UDim2.fromOffset(150, 34)
		gui.StudsOffset = Vector3.new(0, 4.2, 0)
	end
end
local keysFolder = world:WaitForChild("Keys")
local checks = world:WaitForChild("Checkpoints")

local sessions = {}
local pressed = {}
local refreshPasses
local receiptStore = DataStoreService:GetDataStore("SpeedEscapeReceipts")
local grantedReceipts = {}

local function checkpointFor(stage)
	return checks:FindFirstChild("Checkpoint" .. tostring(stage)) or checks:FindFirstChild("Checkpoint0")
end

local function trailPayload(color)
	if not color then
		return nil
	end
	return { color.R, color.G, color.B }
end

local function isAdmin(player)
	if RunService:IsStudio() then
		return true
	end
	if game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId then
		return true
	end
	for _, userId in ipairs(Config.Admins) do
		if player.UserId == userId then
			return true
		end
	end
	return false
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
		trailColor = trailPayload(s.trailColor),
		canRebirth = Config.levelFromSpeed(s.speed) >= Config.RebirthLevel,
		passes = s.passes,
		donated = s.donated,
		codeUsed = s.codeUsed == true,
		recommend = (Config.Stages[math.min(#Config.Stages, s.stage + 1)] or Config.Stages[1]).recommend,
		isAdmin = isAdmin(player),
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

local function addSpeed(player, amount)
	local s = sessions[player]
	if not s then
		return
	end
	local gained = math.max(1, math.floor(amount * s.mult * s.step * (s.passSpeed or 1)))
	s.speed += gained
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Speed.Value = s.speed
		stats.Level.Value = Config.levelFromSpeed(s.speed)
		stats.Wins.Value = s.wins
	end
	applySpeed(player)
	Popup:FireClient(player, "+" .. gained)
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

local function tag(inst, name)
	if not inst then
		return nil
	end
	local value = inst:GetAttribute(name)
	if value ~= nil then
		return value
	end
	local child = inst:FindFirstChild(name)
	if child and (child:IsA("BoolValue") or child:IsA("NumberValue") or child:IsA("IntValue") or child:IsA("StringValue")) then
		return child.Value
	end
	return nil
end

local function setPressed(key, down)
	if not key or tag(key, "RestY") == nil then
		return
	end
	local restY = tag(key, "RestY")
	local y = down and (restY - 0.28) or restY
	local pos = key.Position
	TweenService:Create(key, TweenInfo.new(0.07), {
		CFrame = CFrame.new(pos.X, y, pos.Z),
	}):Play()
	local cap = key:FindFirstChild("Cap")
	if cap and cap.Anchored then
		TweenService:Create(cap, TweenInfo.new(0.07), {
			CFrame = CFrame.new(pos.X, y + Config.KeyHeight / 2 + 0.08, pos.Z),
		}):Play()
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
	for _, name in ipairs({ "Speed", "Wins", "Level", "Donated" }) do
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
		trailColor = nil,
		owned = {},
		lastKey = nil,
		treadAcc = 0,
		passes = {},
		passSpeed = 1,
		passWins = 1,
		donated = 0,
		shopTouch = 0,
		codeUsed = false,
	}

	local function onCharacter(character)
		local humanoid = character:WaitForChild("Humanoid")
		humanoid.JumpPower = 52
		task.wait(0.15)
		applySpeed(player)
		teleport(player, sessions[player].attempt)
		refreshPasses(player)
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
	if pressed[player] then
		setPressed(pressed[player], false)
	end
	pressed[player] = nil
	sessions[player] = nil
end)

local function findShop(itemId)
	for _, entry in ipairs(Config.Shop) do
		if entry.id == itemId then
			return entry
		end
	end
	return nil
end

BuyItem.OnServerEvent:Connect(function(player, itemId)
	local s = sessions[player]
	if not s or type(itemId) ~= "string" then
		return
	end
	local item = findShop(itemId)
	if not item or s.owned[item.id] or s.wins < item.cost then
		return
	end
	s.wins -= item.cost
	s.owned[item.id] = true
	if item.stepMult then
		s.step = math.max(s.step, item.stepMult)
	end
	if item.mult then
		s.mult *= item.mult
	end
	if item.trail then
		s.trailColor = item.trail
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
	s.mult = (1 + s.rebirths * Config.RebirthBonus) * (s.owned.green and 1.5 or 1) * (s.owned.blue and 2 or 1)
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
	Popup:FireClient(player, "Rebirth x" .. string.format("%.1f", s.mult))
	pushHud(player)
end)

refreshPasses = function(player)
	local s = sessions[player]
	if not s then
		return
	end
	s.passSpeed = 1
	s.passWins = 1
	for _, pass in ipairs(Config.Donate.passes) do
		local owns = s.passes[pass.id] == true
		if not owns and pass.passId > 0 then
			local ok, result = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.passId)
			end)
			owns = ok and result == true
		end
		s.passes[pass.id] = owns
		if owns then
			if pass.speedMult then
				s.passSpeed *= pass.speedMult
			end
			if pass.winsMult then
				s.passWins *= pass.winsMult
			end
		end
	end
	pushHud(player)
end

local function grantProduct(player, product)
	local s = sessions[player]
	if not s or not product then
		return false
	end
	if product.kind == "speed" then
		s.speed += product.amount or 0
	elseif product.kind == "wins" then
		s.wins += product.amount or 0
	elseif product.kind == "donate" then
		s.donated += product.robux or 0
	end
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Speed.Value = s.speed
		stats.Wins.Value = s.wins
		stats.Level.Value = Config.levelFromSpeed(s.speed)
		stats.Donated.Value = s.donated
	end
	applySpeed(player)
	Popup:FireClient(player, product.kind == "donate" and "Спасибо за донат!" or product.name)
	pushHud(player)
	return true
end

PromptBuy.OnServerEvent:Connect(function(player, kind, id)
	local s = sessions[player]
	if not s or type(kind) ~= "string" or type(id) ~= "string" then
		return
	end
	if kind == "product" then
		local product = Config.findProduct(id)
		if not product then
			return
		end
		if product.productId > 0 then
			MarketplaceService:PromptProductPurchase(player, product.productId)
		elseif RunService:IsStudio() then
			grantProduct(player, product)
		else
			Popup:FireClient(player, "Укажи ProductId в Config")
		end
	elseif kind == "pass" then
		local pass = Config.findPass(id)
		if not pass then
			return
		end
		if pass.passId > 0 then
			MarketplaceService:PromptGamePassPurchase(player, pass.passId)
		elseif RunService:IsStudio() then
			s.passes[pass.id] = true
			refreshPasses(player)
			Popup:FireClient(player, pass.name)
		else
			Popup:FireClient(player, "Укажи PassId в Config")
		end
	end
end)

MarketplaceService.ProcessReceipt = function(receipt)
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local product = Config.findProduct(receipt.ProductId)
	if not player or not sessions[player] or not product then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local purchaseId = tostring(receipt.PurchaseId)
	if grantedReceipts[purchaseId] then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	local loaded, already = pcall(function()
		return receiptStore:GetAsync(purchaseId)
	end)
	if loaded and already then
		grantedReceipts[purchaseId] = true
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	if not loaded and not RunService:IsStudio() then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	if not grantProduct(player, product) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	grantedReceipts[purchaseId] = true
	pcall(function()
		receiptStore:SetAsync(purchaseId, true)
	end)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, bought)
	if bought then
		refreshPasses(player)
	end
end)

BuySpeed.OnServerEvent:Connect(function(player, packId)
	local s = sessions[player]
	if not s or type(packId) ~= "string" then
		return
	end
	local pack
	for _, entry in ipairs(Config.SpeedPacks) do
		if entry.id == packId then
			pack = entry
			break
		end
	end
	if not pack or s.wins < pack.cost then
		Popup:FireClient(player, pack and ("Нужно " .. pack.cost .. " Wins") or "Нет такого набора")
		return
	end
	s.wins -= pack.cost
	s.speed += pack.amount
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Wins.Value = s.wins
		stats.Speed.Value = s.speed
		stats.Level.Value = Config.levelFromSpeed(s.speed)
	end
	applySpeed(player)
	Popup:FireClient(player, "+" .. pack.amount)
	pushHud(player)
end)

RedeemCode.OnServerEvent:Connect(function(player, code)
	local s = sessions[player]
	if not s or type(code) ~= "string" then
		return
	end
	if s.codeUsed then
		Popup:FireClient(player, "Код уже получен")
		return
	end
	if string.upper((code:gsub("%s+", ""))) ~= Config.SocialCode.code then
		Popup:FireClient(player, "Неверный код")
		return
	end
	s.codeUsed = true
	s.speed += Config.SocialCode.reward
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Speed.Value = s.speed
		stats.Level.Value = Config.levelFromSpeed(s.speed)
	end
	applySpeed(player)
	Popup:FireClient(player, "+" .. Config.SocialCode.reward)
	pushHud(player)
end)

TeleportStage.OnServerEvent:Connect(function(player)
	local s = sessions[player]
	if not s then
		return
	end
	local nextStage = math.min(#Config.Stages, s.stage + 1)
	local cost = nextStage * 2
	if s.wins < cost then
		Popup:FireClient(player, "Нужно " .. cost .. " Wins")
		return
	end
	s.wins -= cost
	s.attempt = nextStage
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		stats.Wins.Value = s.wins
	end
	teleport(player, nextStage)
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
			local key = part
			if key and key.Name == "Cap" then
				key = key.Parent
			end

			if pressed[player] ~= key or not (key and tag(key, "SpeedKey")) then
				if pressed[player] then
					setPressed(pressed[player], false)
				end
				if key and tag(key, "SpeedKey") then
					setPressed(key, true)
					pressed[player] = key
				else
					pressed[player] = nil
				end
			end

			if key and tag(key, "SpeedKey") and key ~= s.lastKey then
				s.lastKey = key
				addSpeed(player, 1)
				local stage = tag(key, "Stage") or 0
				if stage > s.stage + 1 then
					teleport(player, s.attempt)
				else
					s.attempt = stage
				end
			elseif part and (tag(part, "Treadmill") or (part.Parent and tag(part.Parent, "Treadmill"))) then
				local tread = tag(part, "Treadmill") and part or part.Parent
				local need = tag(tread, "Pass")
				if need and not s.passes[need] then
					if os.clock() - (s.shopTouch or 0) > 2 then
						s.shopTouch = os.clock()
						Popup:FireClient(player, "Нужен геймпасс")
						OpenShop:FireClient(player)
					end
				else
					s.treadAcc += dt
					if s.treadAcc >= Config.TreadmillInterval then
						s.treadAcc = 0
						addSpeed(player, tag(tread, "Mult") or 1)
					end
				end
			elseif part and tag(part, "DonateStand") then
				if os.clock() - (s.shopTouch or 0) > 1.5 then
					s.shopTouch = os.clock()
					OpenShop:FireClient(player)
				end
			elseif part and tag(part, "WinPad") then
				local stage = tag(part, "Stage")
				if stage == s.stage + 1 and not s.cleared[stage] then
					s.cleared[stage] = true
					s.stage = stage
					s.attempt = 0
					local reward = math.floor((tag(part, "Wins") or 1) * (s.passWins or 1))
					s.wins += reward
					local stats = player:FindFirstChild("leaderstats")
					if stats then
						stats.Wins.Value = s.wins
					end
					Popup:FireClient(player, "+" .. reward .. " Wins")
					pushHud(player)
					task.delay(0.45, function()
						if sessions[player] then
							teleport(player, 0)
						end
					end)
				end
			elseif not (key and tag(key, "SpeedKey")) then
				s.lastKey = nil
			end
		end
	end
end)

local function findTarget(name, fallback)
	if type(name) ~= "string" or name == "" then
		return fallback
	end
	local needle = string.lower(name)
	for _, other in ipairs(Players:GetPlayers()) do
		if string.lower(other.Name) == needle or string.lower(other.DisplayName) == needle then
			return other
		end
	end
	return nil
end

local function syncPlayer(target)
	local s = sessions[target]
	if not s then
		return
	end
	local stats = target:FindFirstChild("leaderstats")
	if stats then
		stats.Speed.Value = s.speed
		stats.Wins.Value = s.wins
		stats.Level.Value = Config.levelFromSpeed(s.speed)
	end
	applySpeed(target)
	pushHud(target)
end

AdminAction.OnServerEvent:Connect(function(player, action, targetName, amount)
	if not isAdmin(player) or type(action) ~= "string" then
		return
	end
	if action == "announce" then
		if type(targetName) ~= "string" or targetName == "" then
			return
		end
		local text = string.sub(targetName, 1, 80)
		for _, other in ipairs(Players:GetPlayers()) do
			Popup:FireClient(other, text)
		end
		return
	end

	local target = findTarget(targetName, player)
	local s = target and sessions[target]
	if not target or not s then
		Popup:FireClient(player, "Игрок не найден")
		return
	end

	local value = math.clamp(math.floor(tonumber(amount) or 0), 0, 1000000)
	if action == "speed" then
		s.speed += math.max(1, value)
		syncPlayer(target)
		Popup:FireClient(target, "+" .. math.max(1, value))
	elseif action == "wins" then
		s.wins += math.max(1, value)
		syncPlayer(target)
		Popup:FireClient(target, "+" .. math.max(1, value) .. " Wins")
	elseif action == "stage" then
		local stage = math.clamp(value, 0, #Config.Stages)
		s.attempt = stage
		teleport(target, stage)
		Popup:FireClient(player, "Телепорт: " .. target.Name)
	elseif action == "passes" then
		for _, pass in ipairs(Config.Donate.passes) do
			s.passes[pass.id] = true
		end
		refreshPasses(target)
		Popup:FireClient(target, "Все геймпассы")
	elseif action == "reset" then
		s.speed = 0
		s.wins = 0
		s.stage = 0
		s.attempt = 0
		s.cleared = {}
		syncPlayer(target)
		teleport(target, 0)
		Popup:FireClient(target, "Сброс")
	elseif action == "kick" then
		if target ~= player then
			target:Kick("Кик от администратора")
		end
	end
end)
