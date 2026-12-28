local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local AccessoryParts = require(ReplicatedStorage.common.OutfitMorph.AccessoryParts)

local DialoguePortrait = {}

local function isAccessoryDescendant(attachment, instance): boolean
	local parent = attachment.Parent
	while parent and parent ~= instance do
		if AccessoryParts.IsAccessory(parent) then
			return true
		end
		parent = parent.Parent
	end
	return false
end

local function alignAccessories(instance)
	local attachmentsByName = {}
	for _, attachment in ipairs(instance:GetDescendants()) do
		if attachment:IsA("Attachment") and not isAccessoryDescendant(attachment, instance) then
			attachmentsByName[attachment.Name] = attachmentsByName[attachment.Name] or attachment
		end
	end

	for _, child in ipairs(instance:GetChildren()) do
		if AccessoryParts.IsAccessory(child) then
			local handle = AccessoryParts.GetHandle(child)
			if handle then
				for _, attachment in ipairs(handle:GetChildren()) do
					if attachment:IsA("Attachment") then
						local attachment2 = attachmentsByName[attachment.Name]
						if attachment2 then
							handle.CFrame = attachment2.WorldCFrame * attachment.CFrame:Inverse()
							break
						end
					end
				end
			end
		end
	end
end

local function findHead(instance)
	local head = instance:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head
	end

	for _, part in ipairs(instance:GetDescendants()) do
		if part.Name == "Head" and part:IsA("BasePart") then
			return part
		end
	end

	local humanoid = instance:FindFirstChildWhichIsA("Humanoid", true)
	local parent = humanoid and humanoid.Parent
	local head2 = parent and parent:IsA("Model") and parent:FindFirstChild("Head")
	if head2 and head2:IsA("BasePart") then
		return head2
	end

	return nil
end

function DialoguePortrait.create(scope, parent, model, visible, zIndex: number): boolean
	if typeof(model) ~= "Instance" or not model:IsA("Model") then
		return false
	end

	local archivable = model.Archivable
	model.Archivable = true
	local success, result = pcall(function()
		return model:Clone()
	end)
	model.Archivable = archivable
	if not success or not result then
		return false
	end

	alignAccessories(result)

	for _, descendant in ipairs(result:GetDescendants()) do
		if descendant:IsA("LuaSourceContainer") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.CastShadow = false
			descendant.LocalTransparencyModifier = 0
		elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") then
			descendant.Enabled = false
		end
	end

	local head = findHead(result)
	if not head then
		result:Destroy()
		return false
	end

	local camera = scope:New("Camera")({
		Name = "PortraitCamera",
		FieldOfView = 28,
	})
	local viewportFrame = scope:New("ViewportFrame")({
		Name = "NpcPortrait",
		Parent = parent,
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 1, -16),
		BackgroundColor3 = Theme.Menu.PanelInset,
		BackgroundTransparency = 0,
		Ambient = Color3.fromRGB(150, 160, 180),
		LightColor = Color3.fromRGB(255, 232, 200),
		LightDirection = Vector3.new(-1, -0.5, -1),
		CurrentCamera = camera,
		Visible = visible,
		ZIndex = zIndex,
		[scope.Children] = {
			scope:New("UICorner")({
				CornerRadius = UDim.new(0, math.max(2, Theme.Menu.CornerRadius - 2)),
			}),
		},
	})
	local worldModel = scope:New("WorldModel")({
		Name = "PortraitWorld",
		Parent = viewportFrame,
	})
	camera.Parent = viewportFrame
	result.Name = "NpcBust"
	result.Parent = worldModel

	local target = head.Position + head.CFrame.UpVector * (model:GetAttribute("PortraitFocusY") or -0.3)
	local portraitDistance = model:GetAttribute("PortraitDistance") or math.max(4.5, head.Size.Magnitude * 2.15)
	local position = target + head.CFrame.LookVector * portraitDistance + head.CFrame.UpVector * 0.12
	camera.CFrame = CFrame.lookAt(position, target, head.CFrame.UpVector)
	return true
end

return DialoguePortrait