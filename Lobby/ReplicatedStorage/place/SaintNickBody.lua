local SaintNickBody = {}

local color = Color3.fromRGB(214, 144, 106)

local cframe = CFrame.new(0, -0.835, 0)

function SaintNickBody.ShowHead(p)
	local head = p.Head
	head.Transparency, head.Color = 0, color
	local decal = head:FindFirstChildOfClass("Decal")
	decal.Texture = "rbxasset://textures/face.png"
	decal.Transparency = 0
	return p
end

function SaintNickBody.Dress(parent)
	SaintNickBody.ShowHead(parent)
	for _, v in { "Left", "Right" } do
		local part0 = parent[v .. " Arm"]
		local part = Instance.new("Part")
		part.Name = v .. "Hand"
		part.Size = Vector3.new(1.04, 0.37, 1.04)
		part.Color, part.Material = color, part0.Material
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
		part.Massless = true
		part.CFrame = part0.CFrame * cframe
		local weld = Instance.new("Weld")
		weld.Part0 = part0
		weld.Part1 = part
		weld.C0 = cframe
		weld.Parent = part
		part.Parent = parent
	end
	return parent
end

return SaintNickBody