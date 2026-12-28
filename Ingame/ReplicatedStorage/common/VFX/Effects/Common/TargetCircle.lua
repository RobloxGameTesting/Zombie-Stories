local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local TargetCircle = {}

local green = Color3.fromRGB(0, 255, 0)
local color = Color3.fromRGB(196, 40, 28)

local list = {
	{ Size = Vector3.new(1.1, 0.055, 5.48), Offset = CFrame.new(0, 0, -1.49) },
	{
		Size = Vector3.new(0.055, 0.73, 5.48),
		Offset = CFrame.new(-0.91, 0, -1.49) * CFrame.fromOrientation(0, math.pi, math.rad(-90)),
		Mesh = "Wedge",
	},
	{
		Size = Vector3.new(0.055, 0.73, 5.48),
		Offset = CFrame.new(0.91, 0, -1.49) * CFrame.fromOrientation(0, math.pi, math.rad(90)),
		Mesh = "Wedge",
	},
	{ Size = Vector3.new(1.83, 0.055, 2.92), Offset = CFrame.new(0, 0, 2.71), Mesh = "Cylinder" },
}

local function newPart(janitor, size: Vector3, kind: string?)
	local targetCircle = Instance.new("Part")
	targetCircle.Name = "TargetCircle"
	targetCircle.Anchored = true
	targetCircle.CanCollide = false
	targetCircle.CanQuery = false
	targetCircle.CanTouch = false
	targetCircle.CastShadow = false
	targetCircle.Material = Enum.Material.Neon
	targetCircle.Color = green
	targetCircle.Size = size

	if kind == "Wedge" then
		local specialMesh = Instance.new("SpecialMesh")
		specialMesh.MeshType = Enum.MeshType.Wedge
		specialMesh.Parent = targetCircle
	elseif kind == "Cylinder" then
		Instance.new("CylinderMesh").Parent = targetCircle
	end

	targetCircle.Parent = workspace:FindFirstChild("Ignore") or workspace
	return janitor:Add(targetCircle, "Destroy")
end

function TargetCircle.Play(data, data2)
	local v = (data2.Radius or 8) / 7
	local now = workspace:GetServerTimeNow()
	local startsAt = data2.StartsAt or now
	local endsAt = data2.EndsAt or startsAt + (data2.Duration or 1)
	local stopsAt = data2.StopsAt
	local flag = data.Kind ~= "Position"

	local parts = {}
	local cframes = ({})
	for i = 1, 12 do
		table.insert(parts, newPart(data.Janitor, Vector3.new(1, 0.05, 2) * v))

		cframes[i] = CFrame.Angles(0, (i - 1) * math.rad(30), 0)
	end
	local list2 = {}
	for _, item in list do
		table.insert(parts, newPart(data.Janitor, item.Size * v, item.Mesh))
		table.insert(list2, item.Offset.Rotation + item.Offset.Position * v)
	end

	local snapped = data.Helpers.SnapToGround(data.GetCFrame())
	local cframes2 = table.create(#parts)

	local function update()
		local now = workspace:GetServerTimeNow()
		if flag then
			snapped = data.Helpers.SnapToGround(data.GetCFrame())
		end
		local cframe = CFrame.new(snapped.Position + Vector3.new(0, 0.1, 0))
		local cframe2 = CFrame.Angles(0, (now - startsAt) * 2, 0)
		local x = 7 * v

		for i = 1, 12 do
			cframes2[i] = cframe * cframe2 * cframes[i] * CFrame.new(x, 0, 0)
		end
		for i, item in list2 do
			cframes2[i + 12] = cframe * item
		end
		workspace:BulkMoveTo(parts, cframes2, Enum.BulkMoveMode.FireCFrameChanged)

		local alpha = math.clamp((now - startsAt) / math.max(endsAt - startsAt, 0.01), 0, 1)
		local greenColor = green:Lerp(color, alpha)
		for _, part in parts do
			part.Color = greenColor
		end
	end

	update()
	data.Janitor:Add(RunService.RenderStepped:Connect(update), "Disconnect")

	if stopsAt then
		data.Delay(math.max(0, stopsAt - now), data.Finish)
		return
	end
	data.Delay(math.max(0, endsAt - now), function()
		for _, instance in parts do
			TweenService:Create(instance, TweenInfo.new(0.15), { Transparency = 1 }):Play()
		end
		data.Delay(0.15, data.Finish)
	end)
end

return TargetCircle