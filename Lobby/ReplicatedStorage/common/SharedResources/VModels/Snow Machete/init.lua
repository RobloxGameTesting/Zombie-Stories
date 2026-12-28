return function(instance)
	for _, part in instance:GetDescendants() do
		if part:IsA("MeshPart") then
			part.TextureID = "rbxassetid://4967264523"
		end
	end
end