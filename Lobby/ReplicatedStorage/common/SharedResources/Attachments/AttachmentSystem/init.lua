local ReplicatedStorage = game:GetService("ReplicatedStorage")

local attachments = ReplicatedStorage.common:WaitForChild("SharedResources"):WaitForChild("Attachments")
local common = ReplicatedStorage.common

local PaletteSystem = require("@self/PaletteSystem")
local AttachmentsRoot = require("@self/AttachmentsRoot")
local MountResolver = require("@self/MountResolver")
local WepConfig = require(common:WaitForChild("WepConfig"))
local Promise = require(common:WaitForChild("Promise"))

local lastTime = os.clock()
local attReplaceModels = {}
local folder = Instance.new("Folder")

local highlightClones = {}

local AttachmentSystem = {}

function AttachmentSystem.DressWeapon(p: string, p2, p3, instance, callback, p4, p5)
	if instance then
		local attachments = instance:FindFirstChild("Attachments")
		if attachments then
			attachments:Destroy()
		end

		local globalParts = instance:FindFirstChild("GlobalParts")
		if globalParts then
			local customPoints = globalParts:FindFirstChild("CustomPoints")
			if customPoints then
				customPoints:Destroy()
			end
		end

		local attachments2 = Instance.new("Folder", instance)
		attachments2.Name = "Attachments"

		local customPoints = Instance.new("Folder", globalParts)
		customPoints.Name = "CustomPoints"
	end
	table.clear(highlightClones)

	local now = os.clock()
	lastTime = now

	return processAttachmentQueue(p, p2, p3, now, instance, callback, p4, p5)
end

function AttachmentSystem.ResolveMounts(kind: string, p, p2)
	local nameSet = {}
	if kind ~= "" then
		local stockBasePoints = WepConfig:GetStockBasePoints(kind)
		for _, part in if stockBasePoints then stockBasePoints:GetChildren() else {} do
			if part:IsA("BasePart") then
				nameSet[part.Name] = true
			end
		end
	end
	local byName = {}
	return MountResolver.Resolve(p, p2, nameSet, function(p)
		if byName[p.Name] then
			return byName[p.Name]
		end

		local attachmentFolder = assert(
			WepConfig:GetAttachmentFolder(p.Name),
			"Attachment asset unavailable: " .. p.Name
		)
		local model = attachmentFolder:FindFirstChildOfClass("Model")
		if model and p.BaseModule then
			local attachmentFolder2 = assert(
				WepConfig:GetAttachmentFolder(p.BaseModule),
				"Attachment base asset unavailable"
			)
			model = assert(attachmentFolder2:FindFirstChildOfClass("Model"), "Attachment base model unavailable")
		end
		local v = { RequiresMount = model ~= nil or p.BaseModule ~= nil, RootMounts = {}, ChildMounts = {} }
		if model then
			for _, childName in { "CustomPoints", "NodeParts" } do
				local child = model:FindFirstChild(childName)
				for _, part in if child then child:GetChildren() else {} do
					if part:IsA("BasePart") then
						local mounts = if childName == "CustomPoints" then v.RootMounts else v.ChildMounts
						mounts[if childName == "NodeParts" then part:GetAttribute("NodeName") or part.Name else part.Name] = true
					end
				end
			end
		end
		byName[p.Name] = v
		return v
	end)
end

AttachmentSystem.ApplyMountCleanup = MountResolver.Apply
AttachmentSystem.UpdateSavedLoadout = MountResolver.UpdateSavedLoadout

function processAttachmentQueue(p, p2, p3, now, instance, callback, p4, flag)
	return Promise.new(function(resolve, reject, onCancel)
		local flag2 = false
		onCancel(function()
			flag2 = true
		end)
		local function isCancelled() -- 2 equivalent calls inferred from this helper
			return flag2 or instance and lastTime ~= now and not p4
		end
		local mounts = AttachmentSystem.ResolveMounts(p, p2, p3)
		if isCancelled() then -- inferred equivalent call
			resolve()
			return
		end

		if not flag then
			MountResolver.Apply(mounts)
		end
		local byObject = {}
		local byObject2 = {}
		for _, entry in mounts.Entries do
			if isCancelled() then -- inferred equivalent call
				resolve()
				return
			end
			local foundInstance
			if entry.Parent and instance then
				if not byObject2[entry.Parent.Object] then
					continue
				end
				for _, instance2 in byObject[entry.Parent.Object] or {} do
					if (instance2:GetAttribute("NodeName") or instance2.Name) == entry.Name then
						foundInstance = instance2
						break
					end
				end
				if not foundInstance then
					continue
				end
			end
			local success, v, v2 = attachSingleNode(
				entry.Object,
				entry.Data,
				p3,
				now,
				instance,
				entry.Name,
				foundInstance,
				callback,
				p4,
				isCancelled
			):await()
			if not success then
				reject(v)
				return
			end
			byObject2[entry.Object] = v ~= nil
			byObject[entry.Object] = v2
		end
		resolve(mounts)
	end)
end

function attachSingleNode(key, data, _, now, instance, childName, part1, callback, flag, callback2)
	if not data then return Promise.resolve() end
	local attachments = instance and instance.Attachments
	local success, instance2 = getAttachmentFolder(data.Name):await()
	if callback2 and callback2() then
		return Promise.resolve()
	end
	if success then
		return Promise.new(function(resolve, _, _)
			if instance and lastTime ~= now and not flag then
				resolve()
				return
			end
			if callback2 and callback2() then
				resolve()
				return
			end

			local clone
			if instance then
				clone = GetReplacementModel(instance):FindFirstChild(data.Name)
			end
			if not clone and instance2 and instance2:FindFirstChildOfClass("Model") then
				clone = instance2:FindFirstChildOfClass("Model"):Clone()
			end
			local v

			local children

			local names = {}
			local customPoints = clone and clone:FindFirstChild("CustomPoints")
			if customPoints then
				for _, child in customPoints:GetChildren() do
					table.insert(names, child.Name)
				end
			end
			if instance and clone then
				if not clone.PrimaryPart then
					clone.PrimaryPart = clone:FindFirstChild("AttachmentPoint")
						or clone:FindFirstChildOfClass("BasePart")
					warn("No existing PrimaryPart for " .. clone.Name)
				end
				part1 = part1 or nil

				if not part1 then
					local globalParts = instance:FindFirstChild("GlobalParts")
					if globalParts then
						local globalPartsCustomPoints = globalParts:FindFirstChild("CustomPoints")

						local customPoint = globalPartsCustomPoints
							and globalPartsCustomPoints:FindFirstChild(childName)
						if not part1 then
							local basePoints = globalParts:FindFirstChild("BasePoints")
							part1 = customPoint or basePoints and basePoints:FindFirstChild(childName)
						end
					end
				end

				if part1 then
					clone = clone:Clone()

					local primaryPart = clone.PrimaryPart
					for _, part in clone:GetDescendants() do
						if part:IsA("BasePart") then
							part.CastShadow = false
							if part ~= primaryPart then
								local weldConstraint = Instance.new("WeldConstraint")
								weldConstraint.Part0 = primaryPart
								weldConstraint.Part1 = part
								weldConstraint.Parent = part
								part.Anchored = false
							end
						end
					end

					if data.BaseModule then
						local instance3 = getAttachmentFolder(data.BaseModule):expect()
						local modelClone = instance3:FindFirstChildOfClass("Model"):Clone()
						clone.Parent = modelClone
						local weld = Instance.new("Weld")
						weld.Part0 = modelClone.SwingingPart
						weld.Part1 = clone.PrimaryPart
						weld.Parent = clone
						clone = modelClone
					end

					highlightClones[key] = script.Highlight:Clone()
					highlightClones[key].Parent = clone

					clone:ScaleTo(findScale(part1, clone.PrimaryPart))

					clone:PivotTo(part1.CFrame)
					local weld = Instance.new("Weld")
					weld.Part0 = clone.PrimaryPart
					weld.Part1 = part1
					weld.Parent = clone

					if not WepConfig:IsStock(instance.Name) and instance2.Parent.Name ~= "Charm" then
						PaletteSystem(instance, clone)
					end

					clone.Parent = attachments

					local list = { instance, part1.Name, data.Name, clone }

					local weaponConfig = WepConfig:GetWeaponConfig(instance.Name)

					local attachedAttachment = weaponConfig.AttachedAttachment
						and weaponConfig.AttachedAttachment(unpack(list))
						or not weaponConfig.AttachedAttachment and not weaponConfig.DontRunDefaultAttachedAttachment
					if attachedAttachment then
						AttachedAttachment(unpack(list))
					end

					if weaponConfig.SkipAttachmentModel and weaponConfig.SkipAttachmentModel[childName] then
						for _, part in clone:GetDescendants() do
							if part:IsA("BasePart") then
								part.Transparency = 1
							end
						end
					end

					local cloneCustomPoints = clone:FindFirstChild("CustomPoints")
					if cloneCustomPoints then
						local globalParts = instance:FindFirstChild("GlobalParts")
						if globalParts then
							local globalPartsCustomPoints = globalParts:FindFirstChild("CustomPoints")
							if globalPartsCustomPoints then
								for _, part1_2 in cloneCustomPoints:GetChildren() do
									local weld2 = Instance.new("Weld")
									weld2.Part0 = clone.PrimaryPart
									weld2.Part1 = part1_2
									weld2.C0 = weld2.Part0.CFrame:Inverse() * weld2.Part1.CFrame
									weld2.Parent = part1_2
									part1_2.Parent = globalPartsCustomPoints
								end
							end
						end
					end

					local destroyingConnection
					destroyingConnection = clone.Destroying:Connect(function()
						destroyingConnection:Disconnect()
						destroyingConnection = nil

						local detachedAttachment = weaponConfig.DetachedAttachment
							and weaponConfig.DetachedAttachment(unpack(list))
							or not weaponConfig.DetachedAttachment and not weaponConfig.DontRunDefaultDetachedAttachment
						if detachedAttachment then
							DetachedAttachment(unpack(list))
						end
						list = nil
					end)

					v = clone

					local nodeParts = clone:FindFirstChild("NodeParts")
					children = nodeParts and nodeParts:GetChildren()
				else
					warn("NO VALID NODEPART TO WELD TO.")

					resolve()
					return
				end
			elseif instance then
				part1 = part1 or nil

				if not part1 then
					local globalParts = instance:FindFirstChild("GlobalParts")
					if globalParts then
						local globalPartsCustomPoints = globalParts:FindFirstChild("CustomPoints")

						local customPoint = globalPartsCustomPoints
							and globalPartsCustomPoints:FindFirstChild(childName)
						if not part1 then
							local basePoints = globalParts:FindFirstChild("BasePoints")
							part1 = customPoint or basePoints and basePoints:FindFirstChild(childName)
						end
					end
				end

				local weaponConfig = WepConfig:GetWeaponConfig(instance.Name)

				if part1 and weaponConfig.AttachedAttachment then
					local list = { instance, part1.Name, data.Name }

					weaponConfig.AttachedAttachment(unpack(list))

					local destroyingConnection
					destroyingConnection = attachments.Destroying:Connect(function()
						destroyingConnection:Disconnect()
						destroyingConnection = nil

						local detachedAttachment = weaponConfig.DetachedAttachment
							and weaponConfig.DetachedAttachment(unpack(list))
							or not weaponConfig.DetachedAttachment and not weaponConfig.DontRunDefaultDetachedAttachment
						if detachedAttachment then
							DetachedAttachment(unpack(list))
						end
						list = nil
					end)
				end
			end

			local attachmentModule
			if instance2 then
				getAttachmentFolder(instance2.Parent.Name .. "_Shared"):expect()
				attachmentModule = instance2:FindFirstChild("AttachmentModule")
				if not attachmentModule then
					local instance3 = getAttachmentFolder(instance2.Parent.Name .. "_Shared"):expect()
					attachmentModule = instance3 and instance3:FindFirstChild("AttachmentModule")
				end
				if not attachmentModule and data.SharedModule then
					local instance3 = getAttachmentFolder(data.SharedModule):expect()
					attachmentModule = instance3 and instance3:FindFirstChild("AttachmentModule")
				end
			end

			local result

			if callback then
				local v2 = if instance then v else clone
				result = callback(key, v2, attachmentModule, highlightClones)
			end

			if instance and attachmentModule and result and result.SettingChanges then
				local _keyParts = instance:WaitForChild("KeyParts", 5)
				local barrel = instance.KeyParts:FindFirstChild("Barrel")
				if barrel and result.SettingChanges.BarrelAttachment then
					for _, attachment in barrel:GetChildren() do
						if attachment:IsA("Attachment") then
							for _, child in attachment:GetChildren() do
								child.Parent = result.SettingChanges.BarrelAttachment
							end
						else
							attachment.Parent = result.SettingChanges.BarrelAttachment
						end
					end

					local destroyingConnection
					destroyingConnection = clone.Destroying:connect(function()
						destroyingConnection:Disconnect()
						destroyingConnection = nil
						local attachment = barrel:FindFirstChildOfClass("Attachment")
						for _, child in result.SettingChanges.BarrelAttachment:GetChildren() do
							child.Parent = attachment or barrel
						end
					end)
				end
			end

			resolve(v, children, if instance and not v then nil else names)
		end)
	end
	warn("Failed to get folder for", data.Name)
	return Promise.resolve()
end

function GetReplacementModel(instance)
	local attReplaceModels2 = attReplaceModels[instance] or instance:FindFirstChild("AttReplaceModels") or folder
	if not attReplaceModels[instance] then
		attReplaceModels[instance] = attReplaceModels2
		if attReplaceModels2 ~= folder then
			instance.Destroying:Connect(function()
				attReplaceModels2:Destroy()
			end)
		end
		attReplaceModels2.Parent = nil
	end
	if not instance:FindFirstChild("Attachments") then
		local attachments = Instance.new("Folder", instance)
		attachments.Name = "Attachments"
	end
	return attReplaceModels2
end

function AttachedAttachment(instance, p, replaceAttachment, model, _)
	local weapon = instance:FindFirstChild("Weapon")
	if weapon then
		local child = weapon:FindFirstChild(p .. "_Hide")
		local weaponChild = weapon:FindFirstChild(p .. "_Show")
		for k, instance2 in pairs({ child, weaponChild }) do
			for _, descendant in pairs(instance2:GetDescendants()) do
				if descendant:IsA("BasePart") or descendant:IsA("Texture") or descendant:IsA("Decal") then
					descendant.Transparency = if k == 1 then 1 else 0
				elseif descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
					descendant.Enabled = false
				end
			end
		end

		for _, model2 in weapon:GetChildren() do
			if model2:IsA("Model") then
				local visibilityRule = model2:GetAttribute("VisibilityRule")
				local visibilityTarget = model2:GetAttribute("VisibilityTarget")
				if visibilityRule and visibilityTarget and visibilityTarget == p then
					if visibilityRule == "Hide" then
						for _, descendant in model2:GetDescendants() do
							if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
								if descendant:GetAttribute("VisibilityOrigTransparency") == nil then
									descendant:SetAttribute("VisibilityOrigTransparency", descendant.Transparency)
								end
								descendant.Transparency = 1
							elseif
								descendant:IsA("Beam")
								or descendant:IsA("ParticleEmitter")
								or descendant:IsA("SurfaceGui")
							then
								if descendant:GetAttribute("VisibilityOrigEnabled") == nil then
									descendant:SetAttribute("VisibilityOrigEnabled", descendant.Enabled)
								end
								descendant.Enabled = false
							end
						end
					elseif visibilityRule == "Show" then
						for _, descendant in model2:GetDescendants() do
							if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
								descendant.Transparency = descendant:GetAttribute("VisibilityOrigTransparency") or 0
							elseif descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") then
								local visibilityOrigEnabled = descendant:GetAttribute("VisibilityOrigEnabled")
								descendant.Enabled = visibilityOrigEnabled == nil or visibilityOrigEnabled
							end
						end
					elseif
						visibilityRule == "Replace"
						and model2:GetAttribute("ReplaceAttachment") == replaceAttachment
					then
						if model and model.PrimaryPart and model2.PrimaryPart then
							local replaceOffset = model2:GetAttribute("_ReplaceOffset") or CFrame.new()
							model2.PrimaryPart.Anchored = false
							local replaceNodeWeld = Instance.new("Weld")
							replaceNodeWeld.Name = "ReplaceNodeWeld"
							replaceNodeWeld.Part0 = model2.PrimaryPart
							replaceNodeWeld.Part1 = model.PrimaryPart
							replaceNodeWeld.C1 = replaceOffset
							replaceNodeWeld.Parent = model2
						end

						if model then
							for _, descendant in model:GetDescendants() do
								if
									descendant:IsA("BasePart")
									or descendant:IsA("Decal")
									or descendant:IsA("Texture")
								then
									descendant:SetAttribute("ReplacedTransparency", descendant.Transparency)
									descendant.Transparency = 1
								elseif descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") then
									descendant:SetAttribute("ReplacedEnabled", descendant.Enabled)
									descendant.Enabled = false
								end
							end
						end

						for _, descendant in model2:GetDescendants() do
							if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
								descendant.Transparency = descendant:GetAttribute("VisibilityOrigTransparency") or 0
							elseif descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") then
								local visibilityOrigEnabled = descendant:GetAttribute("VisibilityOrigEnabled")
								descendant.Enabled = visibilityOrigEnabled == nil or visibilityOrigEnabled
							end
						end

						if model then
							local highlight = model:FindFirstChildWhichIsA("Highlight")
							if highlight then
								highlight.Adornee = model2
							end
						end

						local aimPart = model2:FindFirstChild("AimPart", true)
						if aimPart and aimPart:IsA("BasePart") then
							local keyParts = instance:FindFirstChild("KeyParts")
							local aimpart = keyParts and keyParts:FindFirstChild("Aimpart")
							if aimpart then
								aimpart:SetAttribute("OrigAimpartCFrame", aimpart.CFrame)
								aimpart.CFrame = aimPart.CFrame
							end
						end
					end
				end
			end
		end
	end
end

function DetachedAttachment(instance, p, replaceAttachment, instance2, _)
	local weapon = instance:FindFirstChild("Weapon")
	if weapon then
		local child = weapon:FindFirstChild(p .. "_Hide")
		local weaponChild = weapon:FindFirstChild(p .. "_Show")
		for k, instance3 in pairs({ child, weaponChild }) do
			for _, descendant in pairs(instance3:GetDescendants()) do
				if descendant:IsA("BasePart") or descendant:IsA("Texture") or descendant:IsA("Decal") then
					descendant.Transparency = if k == 1 then descendant:GetAttribute("Transparency") or 0 else 1
				end
			end
		end

		for _, model in weapon:GetChildren() do
			if model:IsA("Model") then
				local visibilityRule = model:GetAttribute("VisibilityRule")
				local visibilityTarget = model:GetAttribute("VisibilityTarget")
				if visibilityRule and visibilityTarget and visibilityTarget == p then
					if visibilityRule == "Hide" then
						for _, descendant in model:GetDescendants() do
							if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
								descendant.Transparency = descendant:GetAttribute("VisibilityOrigTransparency") or 0
								descendant:SetAttribute("VisibilityOrigTransparency", nil)
							elseif
								descendant:IsA("Beam")
								or descendant:IsA("ParticleEmitter")
								or descendant:IsA("SurfaceGui")
							then
								local visibilityOrigEnabled = descendant:GetAttribute("VisibilityOrigEnabled")
								descendant.Enabled = visibilityOrigEnabled == nil or visibilityOrigEnabled
								descendant:SetAttribute("VisibilityOrigEnabled", nil)
							end
						end
					elseif visibilityRule == "Show" then
						for _, descendant in model:GetDescendants() do
							if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
								descendant.Transparency = 1
							elseif descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") then
								descendant.Enabled = false
							end
						end
					elseif
						visibilityRule == "Replace"
						and model:GetAttribute("ReplaceAttachment") == replaceAttachment
					then
						local replaceNodeWeld = model:FindFirstChild("ReplaceNodeWeld")
						if replaceNodeWeld then replaceNodeWeld:Destroy() end
						if model.PrimaryPart then
							model.PrimaryPart.Anchored = true
						end

						if instance2 then
							local highlight = instance2:FindFirstChildWhichIsA("Highlight")
							if highlight then
								highlight.Adornee = nil
							end
						end

						for _, descendant in model:GetDescendants() do
							if descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") then
								descendant.Transparency = 1
							elseif descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") then
								descendant.Enabled = false
							end
						end

						if instance2 then
							for _, descendant in instance2:GetDescendants() do
								if
									descendant:IsA("BasePart")
									or descendant:IsA("Decal")
									or descendant:IsA("Texture")
								then
									local replacedTransparency = descendant:GetAttribute("ReplacedTransparency")
									if replacedTransparency ~= nil then
										descendant.Transparency = replacedTransparency
										descendant:SetAttribute("ReplacedTransparency", nil)
									end
								elseif descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") then
									local replacedEnabled = descendant:GetAttribute("ReplacedEnabled")
									if replacedEnabled ~= nil then
										descendant.Enabled = replacedEnabled
										descendant:SetAttribute("ReplacedEnabled", nil)
									end
								end
							end
						end

						local keyParts = instance:FindFirstChild("KeyParts")
						local aimpart = keyParts and keyParts:FindFirstChild("Aimpart")
						if aimpart then
							local origAimpartCFrame = aimpart:GetAttribute("OrigAimpartCFrame")
							if origAimpartCFrame then
								aimpart.CFrame = origAimpartCFrame
								aimpart:SetAttribute("OrigAimpartCFrame", nil)
							end
						end
					end
				end
			end
		end
	end
end

function getAttachmentFolder(path)
	return Promise.new(function(resolve, _, _)
		resolve(WepConfig:GetAttachmentFolder(path))
	end)
end

function findScale(part1, primaryPart)
	return part1.Size.Magnitude / primaryPart.Size.Magnitude
end

function scaleModelWithJoints(instance, amount)
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Size *= amount

			local difference = descendant.Position - instance:GetPrimaryPartCFrame().p
			local difference2 = descendant.CFrame - descendant.Position
			descendant.CFrame = CFrame.new(instance:GetPrimaryPartCFrame().p + difference * amount) * difference2
		elseif descendant:IsA("JointInstance") then
			local position = descendant.C0.p * amount
			local rx, ry, rz = descendant.C0:ToEulerAnglesXYZ()

			local position2 = descendant.C1.p * amount
			local rx2, ry2, rz2 = descendant.C1:ToEulerAnglesXYZ()

			descendant.C0 = CFrame.new(position) * CFrame.Angles(rx, ry, rz)
			descendant.C1 = CFrame.new(position2) * CFrame.Angles(rx2, ry2, rz2)
		end
	end
end

return AttachmentSystem