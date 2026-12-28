local WeaponNameUtil = {}

function WeaponNameUtil.GetDisplayName(p: string, data)
	if not data then
		return p
	end

	if data.CustomName then
		return data.CustomName
	end

	local text = p

	if data.Prefix then
		text = data.Prefix .. text
	end

	if data.Suffix then
		text ..= data.Suffix
	end

	return text
end

return WeaponNameUtil