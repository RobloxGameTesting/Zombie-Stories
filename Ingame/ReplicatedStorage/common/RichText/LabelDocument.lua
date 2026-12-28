local Parser = require(script.Parent.Parser)
local LabelDocument = {}
function LabelDocument.Compile(p)
	local flag, flag2 = false, false
	for _, token in ipairs(p.Tokens) do
		if token.Kind ~= "Text" then
			flag2 = true
		end
		if token.Tooltip and token.Tooltip:match("%S") then
			flag = true
		end
	end
	local texts = {}
	for _, token in ipairs(p.Tokens) do
		local text = if token.Kind == "Text" then token.Text else "[" .. token.Text .. "]"
		if flag then
			text = Parser.Escape(text)
			if token.Tooltip and token.Tooltip:match("%S") then
				text = "<b><u>" .. text .. "</u></b>"
			end
		end
		table.insert(texts, text)
	end
	return table.concat(texts), flag, flag2
end
return table.freeze(LabelDocument)