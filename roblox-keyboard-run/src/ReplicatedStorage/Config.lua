-- Candy & chocolate keyboard escape: every step adds Speed, stages pay Wins.

local Config = {}

Config.PlaceName = "+1 Speed Keyboard Escape"
Config.KeySize = 3.6
Config.KeyHeight = 1.55
Config.Gap = 0.38
Config.BaseWalkSpeed = 16
Config.SpeedToWalk = 0.045
Config.MaxWalkSpeed = 90
Config.SpeedPerLevel = 40
Config.RebirthLevel = 15
Config.RebirthBonus = 0.5
Config.TreadmillInterval = 0.22
Config.FallY = -6

Config.Shop = {
	{ id = "green", name = "Green Trail", cost = 5, mult = 1.5, trail = Color3.fromRGB(80, 220, 90) },
	{ id = "blue", name = "Blue Trail", cost = 15, mult = 2, trail = Color3.fromRGB(70, 150, 255) },
	{ id = "step2", name = "+2 Speed", cost = 8, stepMult = 2 },
}

Config.Stages = {
	{ name = "Stage 1", wins = 1, rows = 14, width = 8, gapEvery = 0, theme = "choco", recommend = 0 },
	{ name = "Stage 2", wins = 3, rows = 16, width = 8, gapEvery = 7, theme = "candy", recommend = 40 },
	{ name = "Stage 3", wins = 10, rows = 16, width = 7, gapEvery = 5, theme = "choco", moving = true, recommend = 90 },
	{ name = "Stage 4", wins = 20, rows = 15, width = 6, gapEvery = 4, theme = "candy", recommend = 150 },
	{ name = "Stage 5", wins = 50, rows = 18, width = 7, gapEvery = 4, theme = "cream", recommend = 220 },
}

Config.Rows = {
	{ "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P" },
	{ "A", "S", "D", "F", "G", "H", "J", "K", "L" },
	{ "Z", "X", "C", "V", "B", "N", "M" },
}

Config.Themes = {
	choco = {
		base = Color3.fromRGB(92, 52, 28),
		top = Color3.fromRGB(138, 82, 46),
		text = Color3.fromRGB(48, 26, 14),
	},
	candy = {
		base = Color3.fromRGB(232, 112, 158),
		top = Color3.fromRGB(255, 176, 206),
		text = Color3.fromRGB(92, 36, 64),
	},
	cream = {
		base = Color3.fromRGB(214, 196, 176),
		top = Color3.fromRGB(255, 246, 236),
		text = Color3.fromRGB(42, 32, 28),
	},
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

function Config.labelAt(row, col)
	local line = Config.Rows[(row % #Config.Rows) + 1]
	return line[(col % #line) + 1]
end

return Config
