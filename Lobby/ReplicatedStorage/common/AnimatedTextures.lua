local AnimatedTextures = {}

function AnimatedTextures.collect(instance)
	local textures
	for _, texture in instance:GetDescendants() do
		if texture:IsA("Texture") and texture.Name == "Animate" then
			if not textures then
				textures = {}
			end
			table.insert(textures, texture)
		end
	end
	return textures
end

function AnimatedTextures.update(items)
	local degrees = os.clock() * 1
	local v = math.rad(degrees) % (2 * math.pi) / (2 * math.pi) * 20
	for _, item in items do
		item.OffsetStudsU = v
		item.OffsetStudsV = v
	end
end

return AnimatedTextures