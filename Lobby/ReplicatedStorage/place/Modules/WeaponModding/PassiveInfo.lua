local PassiveInfo = {}

PassiveInfo.PLACEHOLDER_ICON = ""
PassiveInfo.GLYPH = "!"

function PassiveInfo.Get(p)
	local passives = p and p.Passives
	if type(passives) ~= "table" then
		return nil
	end
	local passives2 = {}
	for i, passive in ipairs(passives) do
		if type(passive) == "table" and type(passive.Name) == "string" and type(passive.Description) == "string" then
			table.insert(passives2, passive)
		else
			warn(("[PassiveInfo] Passives[%d] needs a string Name and Description"):format(i))
		end
	end
	if #passives2 == 0 then
		return nil
	end
	return passives2
end

return PassiveInfo