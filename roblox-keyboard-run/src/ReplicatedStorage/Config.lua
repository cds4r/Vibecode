-- Shared layout and rules for Keyboard Run.
-- The same numbers are mirrored in preview/game.js so the visualization matches the place.

local Config = {}

Config.PlaceName = "Keyboard Run"
Config.KeySize = 4
Config.KeyHeight = 1.35
Config.Gap = 0.55
Config.PressDepth = 0.38
Config.ChassisPadding = 2.4
Config.ChassisHeight = 2.2

Config.RoundSeconds = 60
Config.BaseScore = 10
Config.ComboWindow = 3.2
Config.MaxCombo = 8
Config.FallY = -12

Config.TargetPool = {
	"A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
	"N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",
	"1", "2", "3", "4", "5", "6", "7", "8", "9", "0",
}

-- width is in key units. id is unique; label is what the player sees.
Config.Rows = {
	{
		{ id = "Esc", label = "Esc", width = 1.2 },
		{ id = "GapA", gap = 0.6 },
		{ id = "F1", label = "F1", width = 1 },
		{ id = "F2", label = "F2", width = 1 },
		{ id = "F3", label = "F3", width = 1 },
		{ id = "F4", label = "F4", width = 1 },
		{ id = "GapB", gap = 0.45 },
		{ id = "F5", label = "F5", width = 1 },
		{ id = "F6", label = "F6", width = 1 },
		{ id = "F7", label = "F7", width = 1 },
		{ id = "F8", label = "F8", width = 1 },
		{ id = "GapC", gap = 0.45 },
		{ id = "F9", label = "F9", width = 1 },
		{ id = "F10", label = "F10", width = 1 },
		{ id = "F11", label = "F11", width = 1 },
		{ id = "F12", label = "F12", width = 1 },
	},
	{
		{ id = "Backquote", label = "`", width = 1 },
		{ id = "1", label = "1", width = 1 },
		{ id = "2", label = "2", width = 1 },
		{ id = "3", label = "3", width = 1 },
		{ id = "4", label = "4", width = 1 },
		{ id = "5", label = "5", width = 1 },
		{ id = "6", label = "6", width = 1 },
		{ id = "7", label = "7", width = 1 },
		{ id = "8", label = "8", width = 1 },
		{ id = "9", label = "9", width = 1 },
		{ id = "0", label = "0", width = 1 },
		{ id = "Minus", label = "-", width = 1 },
		{ id = "Equal", label = "=", width = 1 },
		{ id = "Backspace", label = "Back", width = 2 },
	},
	{
		{ id = "Tab", label = "Tab", width = 1.5 },
		{ id = "Q", label = "Q", width = 1 },
		{ id = "W", label = "W", width = 1 },
		{ id = "E", label = "E", width = 1 },
		{ id = "R", label = "R", width = 1 },
		{ id = "T", label = "T", width = 1 },
		{ id = "Y", label = "Y", width = 1 },
		{ id = "U", label = "U", width = 1 },
		{ id = "I", label = "I", width = 1 },
		{ id = "O", label = "O", width = 1 },
		{ id = "P", label = "P", width = 1 },
		{ id = "LBracket", label = "[", width = 1 },
		{ id = "RBracket", label = "]", width = 1 },
		{ id = "Backslash", label = "\\", width = 1.5 },
	},
	{
		{ id = "Caps", label = "Caps", width = 1.8 },
		{ id = "A", label = "A", width = 1 },
		{ id = "S", label = "S", width = 1 },
		{ id = "D", label = "D", width = 1 },
		{ id = "F", label = "F", width = 1 },
		{ id = "G", label = "G", width = 1 },
		{ id = "H", label = "H", width = 1 },
		{ id = "J", label = "J", width = 1 },
		{ id = "K", label = "K", width = 1 },
		{ id = "L", label = "L", width = 1 },
		{ id = "Semicolon", label = ";", width = 1 },
		{ id = "Quote", label = "'", width = 1 },
		{ id = "Enter", label = "Enter", width = 2.2 },
	},
	{
		{ id = "LShift", label = "Shift", width = 2.3 },
		{ id = "Z", label = "Z", width = 1 },
		{ id = "X", label = "X", width = 1 },
		{ id = "C", label = "C", width = 1 },
		{ id = "V", label = "V", width = 1 },
		{ id = "B", label = "B", width = 1 },
		{ id = "N", label = "N", width = 1 },
		{ id = "M", label = "M", width = 1 },
		{ id = "Comma", label = ",", width = 1 },
		{ id = "Period", label = ".", width = 1 },
		{ id = "Slash", label = "/", width = 1 },
		{ id = "RShift", label = "Shift", width = 2.7 },
	},
	{
		{ id = "LCtrl", label = "Ctrl", width = 1.4 },
		{ id = "LWin", label = "Win", width = 1.2 },
		{ id = "LAlt", label = "Alt", width = 1.3 },
		{ id = "Space", label = "Space", width = 6.4 },
		{ id = "RAlt", label = "Alt", width = 1.3 },
		{ id = "RWin", label = "Win", width = 1.2 },
		{ id = "Menu", label = "Menu", width = 1.2 },
		{ id = "RCtrl", label = "Ctrl", width = 1.4 },
	},
}

function Config.unit()
	return Config.KeySize + Config.Gap
end

function Config.rowWidth(row)
	local units = 0
	for _, key in ipairs(row) do
		if key.gap then
			units += key.gap
		else
			units += key.width
		end
	end
	return units
end

function Config.boardSize()
	local maxUnits = 0
	for _, row in ipairs(Config.Rows) do
		maxUnits = math.max(maxUnits, Config.rowWidth(row))
	end
	local unit = Config.unit()
	local width = maxUnits * unit - Config.Gap
	local depth = #Config.Rows * unit - Config.Gap
	return width, depth
end

return Config
