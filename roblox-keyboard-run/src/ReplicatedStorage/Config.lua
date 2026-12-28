-- +1 Speed Keyboard Escape: every key step adds Speed, stages pay Wins.

local Config = {}

Config.PlaceName = "+1 Speed Keyboard Escape"
Config.KeySize = 4
Config.KeyHeight = 1.2
Config.Gap = 0.45
Config.BaseWalkSpeed = 16
Config.SpeedToWalk = 0.045
Config.MaxWalkSpeed = 90
Config.SpeedPerLevel = 40
Config.RebirthLevel = 10
Config.RebirthBonus = 0.5
Config.TreadmillInterval = 0.22
Config.FallY = -8

Config.Shop = {
	{ id = "step2", name = "Шаг x2", cost = 5, stepMult = 2 },
	{ id = "step3", name = "Шаг x3", cost = 15, stepMult = 3 },
	{ id = "trail", name = "След", cost = 3, trail = true },
}

Config.Stages = {
	{ name = "Stage 1", wins = 1, rows = 16, width = 5, gapEvery = 0, recommend = 0 },
	{ name = "Stage 2", wins = 3, rows = 18, width = 5, gapEvery = 6, recommend = 40 },
	{ name = "Stage 3", wins = 10, rows = 20, width = 4, gapEvery = 5, moving = true, recommend = 90 },
	{ name = "Stage 4", wins = 20, rows = 18, width = 3, gapEvery = 4, recommend = 150 },
	{ name = "Stage 5", wins = 50, rows = 22, width = 4, gapEvery = 3, recommend = 220 },
}

Config.KeyLabels = {
	"Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P",
	"A", "S", "D", "F", "G", "H", "J", "K", "L",
	"Z", "X", "C", "V", "B", "N", "M",
}

Config.Palette = {
	Color3.fromRGB(255, 122, 162),
	Color3.fromRGB(255, 196, 84),
	Color3.fromRGB(126, 214, 255),
	Color3.fromRGB(156, 232, 150),
	Color3.fromRGB(196, 156, 255),
	Color3.fromRGB(255, 156, 112),
}

function Config.unit()
	return Config.KeySize + Config.Gap
end

function Config.levelFromSpeed(speed)
	return 1 + math.floor(speed / Config.SpeedPerLevel)
end

function Config.walkSpeed(speed)
	return math.clamp(Config.BaseWalkSpeed + speed * Config.SpeedToWalk, Config.BaseWalkSpeed, Config.MaxWalkSpeed)
end

return Config
