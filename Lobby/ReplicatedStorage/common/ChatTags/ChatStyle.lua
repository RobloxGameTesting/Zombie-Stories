local parentModule = require(script.Parent)
local PlayerRoles = require("@game/ReplicatedStorage/common/ZS_Shared/Data/PlayerRoles")

local ChatStyle = {}
local colors = {
	Color3.fromRGB(253, 41, 67),
	Color3.fromRGB(1, 162, 255),
	Color3.fromRGB(2, 184, 87),
	Color3.fromRGB(107, 50, 124),
	Color3.fromRGB(218, 133, 65),
	Color3.fromRGB(245, 205, 48),
	Color3.fromRGB(232, 186, 200),
	Color3.fromRGB(215, 197, 154),
}

local function color3ToHex(color): string
	local clamped = math.clamp(math.floor(color.R * 255 + 0.5), 0, 255)
	local clamped2 = math.clamp(math.floor(color.G * 255 + 0.5), 0, 255)
	local clamped3 = math.clamp(math.floor(color.B * 255 + 0.5), 0, 255)
	return string.format("#%02X%02X%02X", clamped, clamped2, clamped3)
end

function ChatStyle.Resolve(instance)
	local key = PlayerRoles.ChatIndexById[instance:GetAttribute("ZSRoleId")]
	return parentModule[key] or parentModule[instance:GetAttribute("ChatTagIndex")]
end

function ChatStyle.PrefixFor(instance)
	local text = instance.Name .. ":"
	local resolved = ChatStyle.Resolve(instance)
	if resolved then
		return string.format('<font color="%s">%s</font> %s', color3ToHex(resolved.TagColor), resolved.TagText, text)
	end
	return text
end

function ChatStyle.NameColorFor(player)
	local resolved = ChatStyle.Resolve(player)
	return resolved and resolved.NameColor or colors[player.UserId % #colors + 1]
end

function ChatStyle.BodyColorFor(instance)
	local resolved = ChatStyle.Resolve(instance)
	return resolved and resolved.ChatColor or Color3.fromRGB(255, 255, 255)
end

return table.freeze(ChatStyle)