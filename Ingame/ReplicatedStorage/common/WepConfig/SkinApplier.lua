local function findClosestPart2(p, p2, p3, parts)
	local closestPart2
	local minDistance = math.huge
	local minDistance2 = math.huge

	for _, part in ipairs(parts) do
		if part:IsA("BasePart") and part ~= p then
			local distance = (p2 - part.Position).Magnitude
			if distance < minDistance then
				closestPart2 = part
				minDistance = distance
			end
		end
	end

	if closestPart2 then return closestPart2 end

	for _, part in ipairs(parts) do
		if part:IsA("BasePart") and part ~= p and (p2 - part.Position).Magnitude < 1 then
			local distance = (p3 - part.Size).Magnitude
			if distance < minDistance2 then
				minDistance2 = distance
				closestPart2 = part
			end
		end
	end

	return closestPart2
end

local function split(color, separator)
	local list = {}
	local text = ("([^%s]+)"):format(separator)
	for match in color:gmatch(text) do
		table.insert(list, tonumber(match))
	end
	return unpack(list)
end

local HttpService = game:GetService("HttpService")

local SkinApplier = {}

local function RecolorKeyParts(keyParts, keyParts2)
	for _, part in keyParts:GetChildren() do
		local keyPartsPart = keyParts2:FindFirstChild(part.Name)
		if keyPartsPart then
			if
				part:IsA("MeshPart")
				and keyPartsPart:IsA("MeshPart")
				and part.MeshContent == keyPartsPart.MeshContent
			then
				part.Color = keyPartsPart.Color
				for _, surfaceAppearance in part:GetChildren() do
					if surfaceAppearance:IsA("SurfaceAppearance") then
						surfaceAppearance:Destroy()
					end
				end
				for _, surfaceAppearance in keyPartsPart:GetChildren() do
					if surfaceAppearance:IsA("SurfaceAppearance") then
						surfaceAppearance:Clone().Parent = part
					end
				end
			end
			RecolorKeyParts(part, keyPartsPart)
		end
	end
end

local function WeldTogether(part0, part1, value: string?, parent, flag) -- 10 equivalent calls inferred from this helper
	local instance = Instance.new(value or "Weld")
	instance.Name = part0.Name .. ":" .. part1.Name
	instance.Part0 = part0
	instance.Part1 = part1
	if not flag then
		instance.C0 = CFrame.new()
		instance.C1 = part1.CFrame:toObjectSpace(part0.CFrame)
	end
	instance.Parent = parent or part0

	return instance
end

local function ApplyAttributes(object, instance)
	for attributeName, attribute in object:GetAttributes() do
		if attributeName ~= "Skin" then
			instance:SetAttribute(attributeName, attribute)
		end
	end
end

function SkinApplier:ApplyFolder(instance, instance2)
	if not instance2:GetAttribute("DontHideGun") then
		instance.Weapon:ClearAllChildren()
	end
	for _, model in instance2:GetChildren() do
		if model:IsA("Model") then
			local clone = model:Clone()
			if not clone:GetAttribute("CustomWelded") then
				for _, part in clone:QueryDescendants("BasePart") do
					if part ~= clone.PrimaryPart then
						WeldTogether(clone.PrimaryPart, part) -- inferred equivalent call
					end
					part.Anchored = false
					part.CanCollide = false
					part.CanTouch = false
					part.CanQuery = false
				end
			end
			local overidden = instance.KeyParts[clone.Name]

			WeldTogether(clone.PrimaryPart, overidden, nil, nil, true) -- inferred equivalent call
			for _, child in clone:GetChildren() do
				if child.Name == "Override" then
					child.Name = overidden.Name
					overidden.Name = "Overidden"
					child.Parent = overidden.Parent
				elseif child ~= clone.PrimaryPart then
					child.Parent = instance.Weapon
				end
			end
			clone.Parent = instance.Weapon
		end
	end
	ApplyAttributes(instance2, instance)

	if instance:FindFirstChild("Animations") and instance2:FindFirstChild("Animations") then
		for _, child in instance.Animations:GetChildren() do
			local animation = instance2.Animations:FindFirstChild(child.Name)
			if animation then
				animation:Clone().Parent = child.Parent
				child:Destroy()
			end
		end
	end

	instance.Parent = workspace

	local globalParts = instance:FindFirstChild("GlobalParts")
	local globalParts2 = instance2:FindFirstChild("GlobalParts")
	local handle = instance2:FindFirstChild("Handle")

	if globalParts2 and globalParts and handle and handle.PrimaryPart then
		local globalPartsClone = globalParts2:Clone()
		local primaryPartClone = handle.PrimaryPart:Clone()
		local model = Instance.new("Model")
		primaryPartClone.Parent = model
		globalPartsClone.Parent = model
		model.PrimaryPart = primaryPartClone

		local keyPartsHandle = instance.KeyParts.Handle
		model:PivotTo(keyPartsHandle.CFrame)

		globalPartsClone.Parent = nil
		model:Destroy()

		local partsByName = {}

		for _, instance3 in globalParts:QueryDescendants("BasePart") do
			for _, jointInstance in instance3:GetJoints() do
				if jointInstance:IsA("JointInstance") then
					local part = if jointInstance.Part0 == instance3 then jointInstance.Part1 else jointInstance.Part0
					if part then
						if part.Name ~= "Handle" then
							partsByName[instance3.Name] = part
							break
						elseif not partsByName[instance3.Name] then
							partsByName[instance3.Name] = part
						end
					end
				end
			end
			local basePoint = globalPartsClone.BasePoints:FindFirstChild(instance3.Name)
			if basePoint then
				WeldTogether( -- inferred equivalent call
					if partsByName[instance3.Name] then partsByName[instance3.Name] else keyPartsHandle,
					basePoint
				)
				basePoint.Parent = instance3.Parent
				instance3:Destroy()
			end
		end
	end
	instance.Parent = nil
end

function SkinApplier:DecodeSkin(instance, instance2)
	ApplyAttributes(instance2, instance)

	local skin = instance2:GetAttribute("Skin")

	if not skin then return end
	local uidSet = {}

	for uid, v in pairs(HttpService:JSONDecode(skin)) do
		for _, part in instance.Weapon:QueryDescendants("BasePart") do
			if part:GetAttribute("uid") == uid then
				uidSet[part:GetAttribute("uid")] = true

				if v.Color then part.Color = Color3.new(split(v.Color, ",")) end
				if v.Material then part.Material = Enum.Material[v.Material] end
				if v.Reflectance then part.Reflectance = v.Reflectance end
				if v.Transparency then part.Transparency = v.Transparency end
				if not part:IsA("UnionOperation") or not v.UsePartColor then
					break
				end
				part.UsePartColor = v.UsePartColor
				break
			end
		end
	end
end

function SkinApplier:AddGlobalParts(parent, model)
	model = model:Clone()

	model.Parent = workspace.Ignore

	if not parent.KeyParts:FindFirstChild("BulletEjection", true) then
		local bulletEjection = model.KeyParts:FindFirstChild("BulletEjection", true)
		if bulletEjection then
			bulletEjection:Clone().Parent = parent.KeyParts.Handle
		end
	end

	if not parent:FindFirstChild("Animations") then
		model.Animations:Clone().Parent = parent
	elseif parent:FindFirstChild("Animations") then
		for _, child in model:WaitForChild("Animations"):GetChildren() do
			if
				child.Name ~= "3P"
				and child.Name ~= "Idle"
				and child.Name ~= "Shoot"
				and not parent.Animations:FindFirstChild(child.Name)
			then
				child:Clone().Parent = parent.Animations
			end
		end
	end

	local globalParts = model:FindFirstChild("GlobalParts")
	local instance = parent:FindFirstChild("GlobalParts")

	if globalParts then
		parent:PivotTo(model.PrimaryPart.CFrame)
		local globalPartsClone = globalParts:Clone()

		local byName = {}

		if instance then
			if globalPartsClone:FindFirstChild("BasePoints") and instance:FindFirstChild("BasePoints") then
				for _, child in instance.BasePoints:GetChildren() do
					if globalPartsClone.BasePoints:FindFirstChild(child.Name) then
						byName[child.Name] = false
						globalPartsClone.BasePoints[child.Name]:Destroy()
					end
					child.Parent = globalPartsClone.BasePoints
				end
			end

			for _, folder in globalPartsClone:GetChildren() do
				if folder.Name ~= "BasePoints" and folder:IsA("Folder") and instance:FindFirstChild(folder.Name) then
					folder:Destroy()
				end
			end
		end

		for _, part0 in globalParts:QueryDescendants("BasePart") do
			if byName[part0.Name] ~= false then
				local name
				for _, jointInstance in part0:GetJoints() do
					if jointInstance:IsA("JointInstance") then
						local part = if jointInstance.Part0 == part0 then jointInstance.Part1 else jointInstance.Part0
						if part then
							if part.Name ~= "Handle" then
								name = part.Name
								break
							elseif not name then
								name = part.Name
							end
						end
					end
				end
				if name then
					byName[part0.Name] = name
				end
			end
		end

		for _, part1 in globalPartsClone:QueryDescendants("BasePart") do
			part1:BreakJoints()
			if byName[part1.Name] then
				WeldTogether(parent.KeyParts:FindFirstChild(byName[part1.Name]) or parent.KeyParts.Handle, part1) -- inferred equivalent call
			end
		end

		if instance then
			for _, child in globalPartsClone:GetChildren() do
				if child.Name == "BasePoints" then
					for _, child2 in child:GetChildren() do
						child2.Parent = instance.BasePoints
					end
				else
					child.Parent = instance
				end
			end
			globalPartsClone:Destroy()
		else
			globalPartsClone.Parent = parent
			instance = globalPartsClone
		end

		if instance and instance:FindFirstChild("ToWeapon") then
			for _, part1 in instance.ToWeapon:QueryDescendants("BasePart") do
				WeldTogether(parent.KeyParts.Handle, part1) -- inferred equivalent call
			end
			for _, child in instance.ToWeapon:GetChildren() do
				if parent.Weapon:FindFirstChild(child.Name) then
					for _, child2 in child:GetChildren() do
						child2.Parent = parent.Weapon[child.Name]
					end
					child:Destroy()
				else
					child.Parent = parent.Weapon
				end
			end
		end
	end

	model:Destroy()
end

function SkinApplier:ApplyCreatorSkin(model, instance)
	if instance:GetAttribute("RecolorKeyParts") == true then
		local keyParts = instance:FindFirstChild("KeyParts")
		local keyParts2 = model:FindFirstChild("KeyParts")
		if keyParts and keyParts2 then
			RecolorKeyParts(keyParts2, keyParts)
		end
	end

	if not instance:GetAttribute("DontHideGun") then
		model.Weapon:ClearAllChildren()
	end

	model.Parent = workspace

	local geometry = instance:FindFirstChild("Geometry")
	if geometry then
		for _, model2 in geometry:GetChildren() do
			if model2:IsA("Model") then
				local clone = model2:Clone()
				local weldTarget = clone:GetAttribute("WeldTarget") or "Handle"
				local keyPart = model.KeyParts:FindFirstChild(weldTarget) or model.KeyParts.Handle

				local attachmentWeld = clone:FindFirstChild("AttachmentWeld", true)
				if attachmentWeld and attachmentWeld:IsA("BasePart") then
					clone.PrimaryPart = attachmentWeld
				elseif not clone.PrimaryPart then
					for _, part in clone:GetDescendants() do
						if part:IsA("BasePart") then
							clone.PrimaryPart = part
							break
						end
					end
				end

				local visibilityRule = clone:GetAttribute("VisibilityRule")
				local isReplace = visibilityRule == "Replace"

				if isReplace then
					if clone.PrimaryPart then
						clone:PivotTo(keyPart.CFrame)
					end
				elseif clone.PrimaryPart then
					clone:PivotTo(keyPart.CFrame * clone:GetPivot())
				end

				if clone.PrimaryPart and not clone:GetAttribute("CustomWelded") then
					for _, part in clone:GetDescendants() do
						if part:IsA("BasePart") then
							if part ~= clone.PrimaryPart then
								WeldTogether(clone.PrimaryPart, part) -- inferred equivalent call
							end

							if not isReplace or part ~= clone.PrimaryPart then
								part.Anchored = false
							end
							part.CanCollide = false
							part.CanTouch = false
							part.CanQuery = false
						end
					end
				end

				if not isReplace and clone.PrimaryPart then
					WeldTogether(keyPart, clone.PrimaryPart) -- inferred equivalent call
				end

				clone.Parent = model.Weapon

				if visibilityRule == "Show" or isReplace then
					for _, descendant in clone:GetDescendants() do
						if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
							descendant:SetAttribute("VisibilityOrigTransparency", descendant.Transparency)
							descendant.Transparency = 1
						elseif descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") then
							descendant:SetAttribute("VisibilityOrigEnabled", descendant.Enabled)
							descendant.Enabled = false
						end
					end
				end
			end
		end
	end

	local basePoints = instance:FindFirstChild("BasePoints")
	local globalParts = model:FindFirstChild("GlobalParts")
	if basePoints and globalParts then
		local globalPartsBasePoints = globalParts:FindFirstChild("BasePoints")
		if globalPartsBasePoints then
			for _, part in basePoints:GetChildren() do
				if part:IsA("BasePart") then
					local basePoint = globalPartsBasePoints:FindFirstChild(part.Name)
					local weldTarget = part:GetAttribute("WeldTarget") or "Handle"
					local keyPart = model.KeyParts:FindFirstChild(weldTarget) or model.KeyParts.Handle

					local weld = part:FindFirstChildWhichIsA("Weld")
					local v = weld and weld.C0 or CFrame.new()

					local clone = part:Clone()
					clone.Anchored = false
					clone.CanCollide = false
					clone.CanTouch = false
					clone.CanQuery = false
					local cloneWeld = clone:FindFirstChildWhichIsA("Weld")
					if cloneWeld then
						cloneWeld:Destroy()
					end

					clone.CFrame = keyPart.CFrame * v
					WeldTogether(keyPart, clone) -- inferred equivalent call
					clone.Parent = globalPartsBasePoints

					if basePoint then
						basePoint:BreakJoints()
						basePoint:Destroy()
					end
				end
			end
		end
	end

	local animations = instance:FindFirstChild("Animations")
	if animations and model:FindFirstChild("Animations") then
		for _, animation in animations:GetChildren() do
			if animation:IsA("Animation") then
				local animation2 = model.Animations:FindFirstChild(animation.Name)
				if animation2 then
					animation2:Destroy()
				end
				animation:Clone().Parent = model.Animations
			end
		end
	end

	local set = { SkinSDKVersion = true, BaseWeapon = true, DontHideGun = true, Author = true, Category = true }
	for attributeName, attribute in instance:GetAttributes() do
		if not set[attributeName] then
			model:SetAttribute(attributeName, attribute)
		end
	end

	local keyPartOverrides = instance:FindFirstChild("KeyPartOverrides")
	if keyPartOverrides then
		local barrelOffset = keyPartOverrides:GetAttribute("BarrelOffset")
		local barrelSize = keyPartOverrides:GetAttribute("BarrelSize")
		if barrelOffset or barrelSize then
			local barrel = model.KeyParts:FindFirstChild("Barrel")
			if barrel then
				local bulletEjection = barrel:FindFirstChild("BulletEjection")
				local cframe = bulletEjection and bulletEjection:IsA("BasePart") and bulletEjection.CFrame or nil

				if barrelOffset then
					local handle = model.KeyParts.Handle
					if keyPartOverrides:GetAttribute("ReweldBarrel") then
						for _, weld in handle:GetChildren() do
							if weld:IsA("Weld") and weld.Part1 == barrel and weld.Part0 == handle then
								weld:Destroy()
							end
						end
					end
					barrel.CFrame *= barrelOffset
					if keyPartOverrides:GetAttribute("ReweldBarrel") then
						WeldTogether(handle, barrel) -- inferred equivalent call
					end
				end

				if barrelSize then
					barrel.Size = barrelSize
				end

				if bulletEjection and cframe then
					bulletEjection:BreakJoints()
					bulletEjection.CFrame = cframe
					WeldTogether(barrel, bulletEjection) -- inferred equivalent call
				end
			end
		end

		local aimPartOffset = keyPartOverrides:GetAttribute("AimPartOffset")
		if aimPartOffset then
			model:SetAttribute("SkinAimPartOffset", aimPartOffset)
		end
	end

	if geometry then
		local valuesByKey = {}
		for _, model2 in geometry:GetChildren() do
			if model2:IsA("Model") then
				local optionGroup = model2:GetAttribute("OptionGroup")
				if optionGroup and optionGroup ~= "" then
					if not valuesByKey[optionGroup] then
						valuesByKey[optionGroup] = {}
					end
					table.insert(valuesByKey[optionGroup], {
						name = model2.Name,
						isDefault = model2:GetAttribute("OptionGroupDefault") or false,
					})
				end
			end
		end
		for _, value in valuesByKey do
			local found = false
			for _, v in value do
				if v.isDefault then
					found = true
					break
				end
			end
			for k, v in value do
				local v2 = if found then v.isDefault else k == 1
				if not v2 then
					local weapon = model:FindFirstChild("Weapon")
					local child = weapon and weapon:FindFirstChild(v.name)
					if child then
						for _, descendant in child:GetDescendants() do
							if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
								descendant:SetAttribute("OptionGroupHidden", true)
								descendant:SetAttribute("OrigTransparency", descendant.Transparency)
								descendant.Transparency = 1
							elseif descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") then
								descendant:SetAttribute("OptionGroupHidden", true)
								descendant:SetAttribute("OrigEnabled", descendant.Enabled)
								descendant.Enabled = false
							end
						end
					end
				end
			end
		end
	end

	if geometry then
		local weapon = model:FindFirstChild("Weapon")
		local set2 = {}
		for _, model2 in geometry:GetChildren() do
			if model2:IsA("Model") then
				local child = weapon and weapon:FindFirstChild(model2.Name)
				if child then
					local basePart = child:FindFirstChildWhichIsA("BasePart", true)
					if basePart and basePart:GetAttribute("OptionGroupHidden") then
						continue
					end
				end
				local lockedNodes = model2:GetAttribute("LockedNodes")
				if lockedNodes and lockedNodes ~= "" then
					for _, key in string.split(lockedNodes, ",") do
						set2[key] = true
					end
				end
			end
		end
		if next(set2) then
			local keys = {}
			for key in set2 do
				table.insert(keys, key)
			end
			model:SetAttribute("SkinLockedNodes", table.concat(keys, ","))
		else
			model:SetAttribute("SkinLockedNodes", nil)
		end
	end

	if geometry then
		local globalParts2 = model:FindFirstChild("GlobalParts")
		local globalPartsBasePoints = globalParts2 and globalParts2:FindFirstChild("BasePoints")
		if globalPartsBasePoints then
			local vectors = {}
			for _, model2 in geometry:GetChildren() do
				if model2:IsA("Model") then
					local weapon = model:FindFirstChild("Weapon")
					local child = weapon and weapon:FindFirstChild(model2.Name)
					if child then
						local basePart = child:FindFirstChildWhichIsA("BasePart", true)
						if basePart and basePart:GetAttribute("OptionGroupHidden") then
							continue
						end
					end
					for text, attribute in model2:GetAttributes() do
						if string.sub(text, 1, 13) == "NodeOverride_" then
							local text2 = string.gsub(string.sub(text, 14), "_", " ")
							local parts = string.split(tostring(attribute), ",")
							if #parts == 3 then
								vectors[text2] = Vector3.new(
									tonumber(parts[1]) or 0,
									tonumber(parts[2]) or 0,
									tonumber(parts[3]) or 0
								)
							end
						end
					end
				end
			end

			local handle = model:FindFirstChild("Handle") or model.PrimaryPart
			for childName, vector in vectors do
				local part = globalPartsBasePoints:FindFirstChild(childName)
				if part and part:IsA("BasePart") then
					local vector_2 = if handle then handle.CFrame:VectorToWorldSpace(vector) else vector

					part.CFrame = CFrame.new(part.CFrame.Position + vector_2) * part.CFrame.Rotation
				end
			end
		end
	end

	model.Parent = nil
end

return SkinApplier