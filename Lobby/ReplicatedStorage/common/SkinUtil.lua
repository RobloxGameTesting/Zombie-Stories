local SkinUtil = {}

function SkinUtil:ApplySkinPalette(p, byPaletteIndex, _)
	for _, instance in p.Weapon:QueryDescendants("BasePart") do
		local paletteIndex = instance:GetAttribute("PaletteIndex")
		if paletteIndex and byPaletteIndex[paletteIndex] then
			for k, v in byPaletteIndex[paletteIndex] do
				instance[k] = v
			end
		end
	end
end

function SkinUtil:ApplyTexture(texture, parts, items, flag)
	local instance = flag and Instance.new("Decal") or Instance.new("Texture")
	instance.Texture = texture
	if items then
		for k, item in items do
			instance[k] = item
		end
	end

	for _, part in parts do
		if part:IsA("BasePart") then
			for _, face in Enum.NormalId:GetEnumItems() do
				local clone = instance:Clone()
				clone.Face = face
				clone.Parent = part
				clone.Transparency += part.Transparency
			end
		end
	end
end

function SkinUtil:ApplyGalaxy(instance)
	instance:SetAttribute("attuid1", nil)
	for _, v in instance.Weapon:QueryDescendants("BasePart") do
		SkinUtil:ApplyTexture("rbxassetid://1818175145", { v }, {
			Name = "Animate",
			StudsPerTileU = 2,
			StudsPerTileV = 2,
		})
	end
end

return SkinUtil