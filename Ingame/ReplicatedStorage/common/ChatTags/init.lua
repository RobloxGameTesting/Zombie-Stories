local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerRoles = require(ReplicatedStorage.common.ZS_Shared.Data.PlayerRoles)

local ChatTags = {}
if PlayerRoles.Config.Enabled then
	for _, definition in ipairs(PlayerRoles.Definitions) do
		table.insert(ChatTags, {
			Id = definition.id,
			TagText = definition.chatTagText,
			TagColor = definition.Chat.Tag,
			NameColor = definition.Chat.Name,
			ChatColor = definition.Chat.Body,
		})
	end
end

return table.freeze(ChatTags)