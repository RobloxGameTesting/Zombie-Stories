local Parser = require(script.Parent.Parser)

local DescriptionTags = {}

local function escapeNative(title: string): string -- 1 equivalent call inferred from this helper
	return (title:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

function DescriptionTags.hasTags(text): boolean
	return type(text) == "string" and (text:find("<Status", 1, true) ~= nil or text:find("<Text", 1, true) ~= nil)
end

function DescriptionTags.resolve(text: string)
	if not DescriptionTags.hasTags(text) then
		return text, {}
	end
	local statusEffectLibrary = require(script.Parent.Parent.statusEffectLibrary)
	local list = {}
	local result = {}
	local titleSet = {}
	for _, token in ipairs(Parser.Parse(text).Tokens) do
		local text2 = text:sub(token.Start, token.Finish)
		local title, body, color, icon
		if token.Kind == "Status" then
			local entry = statusEffectLibrary[token.Text]
			title = entry and entry.Name or token.Text
			body = if token.Tooltip ~= nil then token.Tooltip else entry and entry.Description
			color = entry and entry.Color
			icon = entry and entry.Icon
		elseif token.Kind == "Text" and text2:match("^<Text[%s>]") and text2:match("</Text%s*>$") then
			title = token.Text
			body = token.Tooltip
		end
		if not title then
			table.insert(list, text2)
		else
			local v = escapeNative(title) -- inferred equivalent call
			if body and body:match("%S") then
				v = "<b><u>" .. v .. "</u></b>"
				if not titleSet[title] then
					titleSet[title] = true
					table.insert(result, {
						Title = title,
						Body = body,
						Color = color,
						Icon = if icon and icon ~= "" then icon else nil,
					})
				end
			end
			if color then
				v = string.format('<font color="#%s">%s</font>', color:ToHex(), v)
			end
			table.insert(list, v)
		end
	end
	return table.concat(list), result
end

return table.freeze(DescriptionTags)