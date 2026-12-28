return function(instance, instance2)
	for _, uid in {
		instance:GetAttribute("attuid3"),
		instance:GetAttribute("attuid2"),
		instance:GetAttribute("attuid1"),
	} do
		if uid and uid ~= "None" then
			local foundPart
			for _, part in instance:GetDescendants() do
				if part:IsA("BasePart") and part:GetAttribute("uid") == uid then
					foundPart = part
					break
				end
			end
			if foundPart then
				local textures = {}
				for _, texture in foundPart:GetChildren() do
					if texture:IsA("Texture") and not textures[texture.Texture] then
						textures[texture.Texture] = texture
					end
				end
				for _, part in instance2:GetDescendants() do
					if part:IsA("BasePart") and part.Transparency == 0 then
						for _, texture in textures do
							for _, face in Enum.NormalId:GetEnumItems() do
								local clone = texture:Clone()
								clone.Face = face

								local transparency = clone.Transparency
								local partTransparency = part.Transparency
								clone.Transparency = transparency + (1 - transparency) * partTransparency

								clone.Parent = part
							end
						end

						part.Color = foundPart.Color
						part.Material = foundPart.Material
						if part.Transparency == 0 then
							part.Transparency = foundPart.Transparency
						end
						part.Reflectance = foundPart.Reflectance
						if part:IsA("UnionOperation") then
							part.UsePartColor = true
						end
					end
				end
			end
		end
	end
end