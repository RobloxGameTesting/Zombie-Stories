local SetupItemPreview = {}

local model = Instance.new("Model")
local ViewportModel = require(script.Parent:WaitForChild("ViewportModel"))
local sharedResources = game.ReplicatedStorage.common.SharedResources
local outfits = sharedResources.Outfits
local common = game.ReplicatedStorage.common
local dict = {}

local WepConfig = require(common.WepConfig)
local RunService = game:GetService("RunService")
local ItemFraming = require(script.Parent:WaitForChild("ItemFraming"))
ItemFraming.Debug = RunService:IsStudio()

local ItemBadgePlacement = require(common:WaitForChild("ItemBadgePlacement"))

local function dummyFunction() end
local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })
local object3 = setmetatable({}, { __mode = "k" })
local loadLabelSet = {}
local heartbeatConnection

local function setLoading(loadLabel, visible) -- 4 equivalent calls inferred from this helper
	loadLabel.Visible = visible
	if visible then
		loadLabelSet[loadLabel] = true
		if not heartbeatConnection then
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				for guiObject in pairs(loadLabelSet) do
					if guiObject.Parent and guiObject.Visible then
						guiObject.Rotation += dt * 1200
					else
						loadLabelSet[guiObject] = nil
					end
				end
				if not next(loadLabelSet) then
					heartbeatConnection:Disconnect()
					heartbeatConnection = nil
				end
			end)
		end
	else
		loadLabelSet[loadLabel] = nil
	end
end

function SetupItemPreview.cleanVModel(model)
	for _, child in pairs(model:GetChildren()) do
		if
			child.Name ~= "KeyParts"
			and child.Name ~= "Weapon"
			and child.Name ~= "Attachments"
			and child.Name ~= "GlobalParts"
			and child.Name ~= "Animations"
		then
			child:Destroy()
		end
	end
	for _, child in pairs(model.KeyParts:GetChildren()) do
		if child.Name == "Mag2" then
			child:Destroy()
		end
	end
	model.PrimaryPart = model.KeyParts.ViewCenter
end

function SetupItemPreview.setupItemPreview(key, parent, p, callback, callback2, callback3, callback4, p2, p3)
	local item = p.List[key]
	object[parent] = (object[parent] or 0) + 1
	local entry = object[parent]

	task.spawn(function()
		if not parent.Parent or not item then
			return
		end
		local function isCurrent(): boolean -- 5 equivalent calls inferred from this helper
			return parent.Parent ~= nil and object[parent] == entry
		end
		local imgLabel = parent.Parent:FindFirstChild("ImgLabel")
		if not imgLabel then
			imgLabel = Instance.new("ImageLabel", parent.Parent)
			imgLabel.AnchorPoint = parent.AnchorPoint
			imgLabel.BackgroundTransparency = 1
			imgLabel.Position = parent.Position
			imgLabel.Size = parent.Size
			imgLabel.ZIndex = parent.ZIndex
			imgLabel.ScaleType = Enum.ScaleType.Fit
			imgLabel.Name = "ImgLabel"
		end

		local text = item.Name:gsub(" ", ""):gsub("-", ""):lower() .. ".png"
		local image = if dict[text] then dict[text] else "rbxgameasset://Images/" .. p.List[key].Name
		imgLabel.Image = image
		imgLabel.Visible = false

		parent:ClearAllChildren()

		local loadLabel = parent.Parent:FindFirstChild("loadLabel")
		if not loadLabel then
			loadLabel = Instance.new("ImageLabel", parent.Parent)
			loadLabel.AnchorPoint = parent.AnchorPoint
			loadLabel.BackgroundTransparency = 1
			loadLabel.Position = parent.Position
			loadLabel.Size = UDim2.new(
				parent.Size.X.Scale * 0.5,
				parent.Size.X.Offset,
				parent.Size.Y.Scale * 0.5,
				parent.Size.Y.Offset
			)
			loadLabel.ZIndex = parent.ZIndex
			loadLabel.ScaleType = Enum.ScaleType.Fit
			loadLabel.Name = "loadLabel"
			loadLabel.Image = "rbxassetid://2129974983"
		end
		setLoading(loadLabel, true) -- inferred equivalent call

		parent:ClearAllChildren()

		local fn

		local function makeVPF()
			imgLabel.Visible = false
			parent:ClearAllChildren()
			local clone, v

			if tonumber(key) < 4000 then
				local success, instance = WepConfig:StreamViewmodel(item.Name):await()
				if not isCurrent() then -- inferred equivalent call
					return
				end
				if not success or not instance then
					warn(
						"[setupItemPreview] Failed to load viewmodel: " .. tostring(item.Name)
							.. (success and "" or " (" .. tostring(instance) .. ")")
					)
					imgLabel.Image = image
					imgLabel.Visible = true
					setLoading(loadLabel, false) -- inferred equivalent call
					return
				end
				clone = instance:Clone()
				SetupItemPreview.cleanVModel(clone)
				local keyParts = clone:WaitForChild("KeyParts", 5)
				v = keyParts and keyParts:WaitForChild("ViewCenter", 5)
			else
				local outfit = outfits:FindFirstChild(item.Name)
				if not outfit then
					imgLabel.Image = image
					imgLabel.Visible = true
					setLoading(loadLabel, false) -- inferred equivalent call
					return
				end
				clone = outfit:Clone()
				v = clone:WaitForChild("HumanoidRootPart", 5)
			end
			if not isCurrent() or not v then -- inferred equivalent call
				if clone then
					clone:Destroy()
				end
				return
			end
			clone.Parent = parent

			local camera = Instance.new("Camera")
			camera.FieldOfView = 70
			camera.Parent = parent

			clone.Parent = parent
			parent.CurrentCamera = camera

			local viewportModel = ViewportModel.new(parent, camera)
			viewportModel:SetModel(clone)

			local cframe = CFrame.Angles(0, math.rad(-90), 0)
				* (tonumber(key) >= 4000 and CFrame.Angles(0, math.rad(-90), 0) or CFrame.new())
			local function fit() -- 4 equivalent calls inferred from this helper
				viewportModel:Calibrate()

				local fitTarget = ItemFraming.getFitTarget(parent, viewportModel:GetViewAspect(cframe))
				camera.CFrame = viewportModel:GetMinimumFitCFrame(cframe, fitTarget)
			end

			fit() -- inferred equivalent call

			fn = function()
				if camera.Parent == parent and isCurrent() then -- inferred equivalent call
					fit() -- inferred equivalent call
				end
			end

			if object2[parent] then
				object2[parent]:Disconnect()
			end
			object2[parent] = parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				if camera.Parent == parent then
					fit() -- inferred equivalent call
				end
			end)
			for _, duration in { 0.25, 1 } do
				task.delay(duration, function()
					if camera.Parent == parent then
						fit() -- inferred equivalent call
					end
				end)
			end

			if not isCurrent() then -- inferred equivalent call
				clone:Destroy()
				return
			end
			setLoading(loadLabel, false) -- inferred equivalent call
		end

		makeVPF()

		local weaponConfig = WepConfig:GetWeaponConfig(key)

		if weaponConfig and isCurrent() then -- inferred equivalent call
			local instance = parent.Parent:FindFirstChild("InfoBar")
			if not instance then
				instance = p2.InfoBar:Clone()
				instance.Visible = true
			end
			instance.Parent = parent.Parent
			instance:WaitForChild("Animated").Visible = if weaponConfig.AnimateTextureThink then true else false
			instance:WaitForChild("Untradable").Visible = p3 == false

			local parent2 = parent.Parent
			ItemBadgePlacement.place(instance, parent2, parent)
			if object3[parent] then
				object3[parent]:Disconnect()
			end
			object3[parent] = ItemBadgePlacement.bind(instance, parent2, parent, function()
				if fn then
					fn()
				end
			end)
			if fn then
				fn()
			end

			if not instance:GetAttribute("LoadoutPreviewInfoBound") then
				instance:SetAttribute("LoadoutPreviewInfoBound", true)
				local _, _, v, v2 = callback(instance.Animated)
				local result
				v:Connect(function()
					if instance.Animated.Visible then
						callback2("Animated Item", "This item has animated textures/parts.", "Stock", true)
						result = callback3()
					end
				end)
				v2:Connect(function()
					callback4(result)
				end)
				local _, _, v3, v4 = callback(instance.Untradable)
				local result2
				v3:Connect(function()
					if instance.Untradable.Visible then
						callback2("Cannot Trade", "This item is untradable.", "Stock", true)
						result2 = callback3()
					end
				end)
				v4:Connect(function()
					callback4(result2)
				end)
			end
		end
	end)

	return model, dummyFunction, dummyFunction
end

return SetupItemPreview