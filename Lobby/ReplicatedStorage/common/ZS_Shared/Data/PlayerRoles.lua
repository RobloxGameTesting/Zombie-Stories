local PlayerRoles = {}

local function color(red, green, blue): Color3 -- 57 equivalent calls inferred from this helper
	return Color3.fromRGB(red, green, blue)
end

local function gradient(color2, color3): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, color2),
		ColorSequenceKeypoint.new(1, color3),
	})
end

local default = {
	Primary = nil,
	Name = color(200, 205, 215), -- inferred equivalent call
	Background = color(6, 14, 24), -- inferred equivalent call
	Pattern = color(26, 42, 59), -- inferred equivalent call
	PanelTop = color(43, 71, 98), -- inferred equivalent call
	PanelBottom = color(10, 24, 40), -- inferred equivalent call
	Border = color(70, 96, 122), -- inferred equivalent call
}
default.PanelGradient = gradient(default.PanelTop, default.PanelBottom)

PlayerRoles.Config = table.freeze({
	Enabled = true,
	GroupId = 3532462,
	AlphaBadge = 2124478718,
})

PlayerRoles.Definitions = table.freeze({
	{
		id = "Owner", label = "OWNER", chatTagText = "[DEV]", minRank = 251, icon = "rbxassetid://11322089611",

		Chat = { Tag = color(146, 43, 255), Name = color(146, 43, 255), Body = color(102, 247, 255) }, -- inferred equivalent call
		UI = {
			Primary = color(168, 85, 247), -- inferred equivalent call
			Name = color(216, 180, 254), -- inferred equivalent call
			Background = color(18, 8, 30), -- inferred equivalent call
			Pattern = color(45, 23, 73), -- inferred equivalent call
			PanelTop = color(76, 29, 149), -- inferred equivalent call
			PanelBottom = color(24, 10, 48), -- inferred equivalent call
			Border = color(133, 92, 205), -- inferred equivalent call
		},
	},
	{
		id = "Admin", label = "ADMIN", chatTagText = "[MOD*]", minRank = 201, maxRank = 250, icon = "rbxassetid://11322093465",

		Chat = { Tag = color(140, 77, 255), Name = color(140, 77, 255), Body = color(193, 145, 255) }, -- inferred equivalent call
		UI = {
			Primary = color(140, 77, 255), -- inferred equivalent call
			Name = color(140, 77, 255), -- inferred equivalent call
			Background = color(12, 10, 26), -- inferred equivalent call
			Pattern = color(35, 28, 59), -- inferred equivalent call
			PanelTop = color(58, 42, 110), -- inferred equivalent call
			PanelBottom = color(16, 12, 36), -- inferred equivalent call
			Border = color(105, 84, 170), -- inferred equivalent call
		},
	},
	{
		id = "Moderator", label = "MODERATOR", chatTagText = "[MOD]", minRank = 200, maxRank = 200, icon = "rbxassetid://11322093465",

		Chat = { Tag = color(255, 0, 0), Name = color(255, 181, 181), Body = color(255, 181, 181) }, -- inferred equivalent call
		UI = {
			Primary = color(255, 73, 73), -- inferred equivalent call
			Name = color(255, 181, 181), -- inferred equivalent call
			Background = color(24, 8, 10), -- inferred equivalent call
			Pattern = color(62, 24, 29), -- inferred equivalent call
			PanelTop = color(104, 32, 36), -- inferred equivalent call
			PanelBottom = color(34, 10, 14), -- inferred equivalent call
			Border = color(181, 70, 74), -- inferred equivalent call
		},
	},
	{
		id = "Contributor", label = "CONTRIBUTOR", chatTagText = "[CONTR.]", minRank = 3, maxRank = 199, icon = "rbxassetid://13738539975",

		Chat = { Tag = color(255, 44, 227), Name = color(255, 73, 237), Body = color(255, 143, 229) }, -- inferred equivalent call
		UI = {
			Primary = color(255, 44, 227), -- inferred equivalent call
			Name = color(255, 73, 237), -- inferred equivalent call
			Background = color(24, 6, 22), -- inferred equivalent call
			Pattern = color(61, 18, 57), -- inferred equivalent call
			PanelTop = color(104, 26, 94), -- inferred equivalent call
			PanelBottom = color(34, 8, 30), -- inferred equivalent call
			Border = color(192, 67, 174), -- inferred equivalent call
		},
	},
	{
		id = "Alpha", label = "ALPHA TESTER", chatTagText = "[α]", icon = "rbxassetid://15522534635",

		Chat = { Tag = color(199, 252, 255), Name = nil, Body = nil }, -- inferred equivalent call
		UI = {
			Primary = color(199, 252, 255), -- inferred equivalent call
			Name = color(199, 252, 255), -- inferred equivalent call
			Background = color(6, 20, 24), -- inferred equivalent call
			Pattern = color(18, 53, 62), -- inferred equivalent call
			PanelTop = color(40, 84, 94), -- inferred equivalent call
			PanelBottom = color(10, 26, 32), -- inferred equivalent call
			Border = color(91, 167, 182), -- inferred equivalent call
		},
	},
})

PlayerRoles.Secondary = table.freeze({
	Alpha = table.freeze({ icon = "rbxassetid://15522534635", Primary = color(199, 252, 255), Tint = true }), -- inferred equivalent call

	Verified = table.freeze({ icon = "rbxassetid://134830771376709", Primary = color(0, 162, 255), Tint = false }), -- inferred equivalent call
	Premium = table.freeze({ icon = "rbxassetid://10885647358", Primary = color(255, 209, 71), Tint = true }), -- inferred equivalent call
})

local byId = {}
local chatIndexById = {}
for i, definition in ipairs(PlayerRoles.Definitions) do
	definition.UI.PanelGradient = gradient(definition.UI.PanelTop, definition.UI.PanelBottom)
	byId[definition.id] = definition
	chatIndexById[definition.id] = i
end

PlayerRoles.Default = table.freeze(default)
PlayerRoles.ById = table.freeze(byId)
PlayerRoles.ChatIndexById = table.freeze(chatIndexById)

function PlayerRoles.Get(key)
	if not PlayerRoles.Config.Enabled then
		return PlayerRoles.Default
	end
	return PlayerRoles.ById[key] or PlayerRoles.Default
end

function PlayerRoles.ResolveFromRank(x)
	if not PlayerRoles.Config.Enabled then
		return nil
	end
	for _, definition in ipairs(PlayerRoles.Definitions) do
		if definition.minRank and x >= definition.minRank and (not definition.maxRank or x <= definition.maxRank) then
			return definition.id
		end
	end
	return nil
end

function PlayerRoles.ResolveDisplayIcon(p, flag, flag2)
	local playerRole = PlayerRoles.Get(p)
	if playerRole.id and playerRole.icon ~= "" then
		return { Id = playerRole.id, Image = playerRole.icon, Color = playerRole.UI.Primary, Tint = true }
	end
	if flag and PlayerRoles.Secondary.Verified.icon ~= "" then
		return {
			Id = "Verified",
			Image = PlayerRoles.Secondary.Verified.icon,
			Color = PlayerRoles.Secondary.Verified.Primary,
			Tint = PlayerRoles.Secondary.Verified.Tint,
		}
	end
	if flag2 and PlayerRoles.Secondary.Premium.icon ~= "" then
		return {
			Id = "Premium",
			Image = PlayerRoles.Secondary.Premium.icon,
			Color = PlayerRoles.Secondary.Premium.Primary,
			Tint = PlayerRoles.Secondary.Premium.Tint,
		}
	end
	return nil
end

return table.freeze(PlayerRoles)