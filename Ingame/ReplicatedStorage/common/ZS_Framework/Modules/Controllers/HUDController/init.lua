local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local common = ReplicatedStorage.common

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Resources = script:WaitForChild("Resources")
local deselect = Resources:FindFirstChild("deselect")
local selection = Resources:FindFirstChild("select")
local hud = Resources:WaitForChild("HUD")

local weapons = hud:WaitForChild("Weapons")
weapons.AnchorPoint = Vector2.new(0.5, 1)
local uiScale = Instance.new("UIScale")
uiScale.Parent = hud
local template = weapons:WaitForChild("Template")

local Utils = script:WaitForChild("Utils")

local HUDElements = script:WaitForChild("HUDElements")

local Settings = require(common.Settings)
local peek = require(game:GetService("ReplicatedStorage").Packages.Fusion).peek
local ItemData = require(common:WaitForChild("ItemData"))
local WepConfig = require(common:WaitForChild("WepConfig"))
local HUDService = require(common:WaitForChild("HUDService"))
local BottomStack = require(common:WaitForChild("HUDService"):WaitForChild("BottomStack"))
local BindUtil = require(common.BindUtil)
local CameraController = require("./CameraController")
local ViewportModel = require(Utils.ViewportModel)
local WeaponNameUtil = require(common.ZS_Framework.Modules.Utils.WeaponNameUtil)
local LocalPlayerController

local Fade = require(HUDElements:WaitForChild("Fade"))
local HealthUI = require(HUDElements:WaitForChild("HealthUI"))
local StaminaDisplay = require(HUDElements:WaitForChild("StaminaDisplay"))
local DPadSelectionUI = require(HUDElements:WaitForChild("DPadSelectionUI"))
local Objectives = require(HUDElements:WaitForChild("Objectives"))
local MobileControls = require(HUDElements:WaitForChild("MobileControls"))
local AmmoDisplay = require(HUDElements:WaitForChild("AmmoDisplay"))
local ProgressionPopups = require(HUDElements:WaitForChild("ProgressionPopups"))
local Crosshair = require(HUDElements:WaitForChild("Crosshair"))
local BossHealth = require(HUDElements:WaitForChild("BossHealth"))
local ActiveModifierIcons = require(HUDElements:WaitForChild("ActiveModifierIcons"))
local PlayerStatusBar = require(HUDElements:WaitForChild("PlayerStatusBar"))
local TurkeyHuntBoostIndicators = require(HUDElements:WaitForChild("TurkeyHuntBoostIndicators"))
local CandyCounter = require(HUDElements:WaitForChild("CandyCounter"))
local AbilityDisplay = require(HUDElements:WaitForChild("AbilityDisplay"))
local SecondWindUI = require(HUDElements:WaitForChild("SecondWindUI"))
local ControlHints = require(common:WaitForChild("ControlHints"))

local v = {}
local v2
local WeaponController
local list = {}

local flag = false

local function hasWeaponBarButtons(): boolean -- 2 equivalent calls inferred from this helper
	for _, frame in weapons:GetChildren() do
		if frame:IsA("Frame") then
			return true
		end
	end
	return false
end

local function weaponBarContentHeight()
	local maxY = 0
	for _, frame in weapons:GetChildren() do
		if frame:IsA("Frame") then
			maxY = math.max(maxY, frame.AbsoluteSize.Y)
		end
	end
	return if maxY > 0 then maxY else weapons.AbsoluteSize.Y
end

local result = BottomStack.Register({
	Name = "WeaponBar",
	Layer = BottomStack.Layers.Hotbar,
	Reserve = function()
		local currentCamera = workspace.CurrentCamera
		local y = if currentCamera then currentCamera.ViewportSize.Y else 0
		return 0.015 * y + weaponBarContentHeight()
	end,
	Bottom = function()
		local currentCamera = workspace.CurrentCamera
		return 0.015 * (if currentCamera then currentCamera.ViewportSize.Y else 0)
	end,
	Apply = function() end,
})

local function updateWeaponBarStack() -- 10 equivalent calls inferred from this helper
	result:SetOccupying(flag and hud.Enabled and hasWeaponBarButtons()) -- inferred equivalent call
end

weapons:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	result:Invalidate()
end)

local HUDController = {}
HUDController.Inaccuracy = 0
HUDController.ReloadOffset = Vector2.new(0, 0)
HUDController.IsVisible = true

local function applyWeaponBarVisibility() -- 2 equivalent calls inferred from this helper
	hud.Enabled = HUDController.IsVisible and #list == 0
	updateWeaponBarStack() -- inferred equivalent call
end

function HUDController:Init()
	LocalPlayerController = require("./LocalPlayerController")

	game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)

	HUDService:AddElement("Fade", Fade)
	HUDService:AddElement("HealthUI", HealthUI)
	HUDService:AddElement("StaminaDisplay", StaminaDisplay)
	HUDService:AddElement("DPadSelection", DPadSelectionUI)
	HUDService:AddElement("Objectives", Objectives)
	HUDService:AddElement("MobileControls", MobileControls)
	HUDService:AddElement("AmmoDisplay", AmmoDisplay)
	HUDService:AddElement("ProgressionPopups", ProgressionPopups)
	HUDService:AddElement("Crosshair", Crosshair)
	HUDService:AddElement("BossHealth", BossHealth)
	HUDService:AddElement("ActiveModifierIcons", ActiveModifierIcons)
	HUDService:AddElement("PlayerStatusBar", PlayerStatusBar)
	HUDService:AddElement("TurkeyHuntBoostIndicators", TurkeyHuntBoostIndicators)
	HUDService:AddElement("CandyCounter", CandyCounter)

	HUDService:AddElement("CandyPickups", require(HUDElements:WaitForChild("CandyPickups")))
	HUDService:AddElement("AbilityDisplay", AbilityDisplay)
	HUDService:AddElement("SecondWindUI", SecondWindUI)
	HUDService:AddElement("ControlHints", ControlHints)

	HUDService:ShowElement("ActiveModifierIcons")
	HUDService:ShowElement("PlayerStatusBar")
	HUDService:ShowElement("TurkeyHuntBoostIndicators")
	HUDService:ShowElement("CandyCounter")
	HUDService:ShowElement("CandyPickups")
	HUDService:ShowElement("AbilityDisplay")

	template.Parent = nil

	WeaponController = require("./WeaponController")

	ControlHints:Init(WeaponController, LocalPlayerController)
	HUDService:ShowElement("ControlHints")

	WeaponController.EquippedSlot:Connect(function(p)
		HUDController:EquippedSlot(p)
	end)
	WeaponController.WeaponEquipped:Connect(function(p)
		HUDController:WeaponEquipped(p)
	end)
	WeaponController.WeaponUnequipped:Connect(function()
		HUDController:WeaponUnequipped()
	end)
	WeaponController.InventoryChanged:Connect(function(p)
		HUDController:InventoryUpdated(p)
	end)
	WeaponController.TargetChanged:Connect(function(flag)
		if flag then
			Crosshair:UpdateCrosshairColor(Color3.new(1, 0.509804, 0.509804))
		else
			Crosshair:UpdateCrosshairColor(Color3.new(1, 1, 1))
		end
	end)
	WeaponController.InaccuracyUpdated:Connect(function()
		Crosshair:UpdateCrosshair(v2, HUDController.ReloadOffset)
		local crossVisible = true
		if v2 and v2.Aiming and not LocalPlayerController.ThirdPerson then
			crossVisible = false
			if v2 and v2.Viewmodel then
				Crosshair:HitmarkerUpdateLense(v2.Viewmodel.Reticle)
			end
		elseif v2 and v2.Viewmodel then
			Crosshair:HitmarkerUpdateLense(nil)
		end

		Crosshair:SetCrossVisible(crossVisible)
	end)

	local Weapon = require("../Classes/Weapon")
	Weapon.HitEntity:Connect(function(kind: string, p)
		if kind == "Kill" then
			Crosshair:EmitHitmarker(Color3.new(1, 0, 0), nil, p)
		elseif kind == "Headshot" then
			Crosshair:EmitHitmarker(Color3.new(1, 0.666667, 0), nil, p)
		elseif kind == "ArmorBreak" then
			Crosshair:EmitHitmarker(Color3.new(0, 0.65098, 1), "BrokeArmor", p)
		elseif kind == "HitArmor" then
			Crosshair:EmitHitmarker(nil, "HitArmor", p)
		elseif kind == "Flesh" then
			Crosshair:EmitHitmarker(nil, nil, p)
		end
	end)

	local v = false
	local inputMethod = BindUtil.getInputMethod()
	local function updateMobileVisibility() -- 2 equivalent calls inferred from this helper
		if not v and inputMethod == "Touch" then
			HUDService:ShowElement("MobileControls")
		else
			HUDService:HideElement("MobileControls")
		end
	end

	Settings.OpenChanged:Connect(function(flag: boolean)
		v = flag
		updateMobileVisibility() -- inferred equivalent call
	end)

	BindUtil.InputMethodChanged:Connect(function(p: string)
		inputMethod = p
		updateMobileVisibility() -- inferred equivalent call
	end)

	if game.UserInputService.TouchEnabled then
		task.wait(5)
		HUDService:ShowElement("MobileControls")
	end

	hud.Parent = PlayerGui
end

function HUDController:SetVisible(visible: boolean)
	HUDController.IsVisible = visible
	applyWeaponBarVisibility() -- inferred equivalent call
	HUDService:SetAllVisibility(visible)
end

function HUDController:SetWeaponBarSuppressed(p: string, suppressed: boolean)
	local index = table.find(list, p)
	if suppressed and not index then
		table.insert(list, p)
	elseif not suppressed and index then
		table.remove(list, index)
	end
	applyWeaponBarVisibility() -- inferred equivalent call
end

function HUDController:MobileActive()
	AmmoDisplay:MobileActive()
end

function HUDController:MobileInactive()
	AmmoDisplay:MobileInactive()
end

function HUDController:InventoryUpdated(p)
	v = p
	if not v then
		v = {}
	end
	UpdateBarIcons()
end

function HUDController:EquippedSlot(p)
	if not p then
		if deselect then deselect:Play() end
	elseif selection then
		selection:Play()
	end

	updateWeaponBarEquipped(p)
	DPadSelectionUI:UpdateSelected(p)
end

function HUDController:WeaponUnequipped()
	v2 = nil
	Crosshair:SetType("dot")
	AmmoDisplay:WeaponUnequipped()
end

function HUDController:WeaponEquipped(p)
	v2 = p
	Crosshair:SetType("cross")
	AmmoDisplay:WeaponEquipped(p)
end

function HUDController:UpdateStamina(p: number)
	StaminaDisplay:SetPercentage(p / 100)
end

function UpdateBarIcons()
	for _, uiListLayout in hud.Weapons:GetChildren() do
		if not uiListLayout:IsA("UIListLayout") then
			uiListLayout:Destroy()
		end
	end
	DPadSelectionUI:ResetInventory()

	for i, v3 in v do
		if v3.Config then
			local hideFromHotbar = v3.Config.HideFromHotbar
			if type(hideFromHotbar) == "function" then
				hideFromHotbar = hideFromHotbar(v3.Config, v3)
			end
			if hideFromHotbar then
				continue
			end
		end
		local clone = template:Clone()
		clone.NumberLabel.Text = v3.HotbarSlot
		clone.LayoutOrder = v3.HotbarSlot * 100 + i
		clone.Name = v3.Slot
		clone.Parent = weapons
		clone:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			result:Invalidate()
		end)
		local weaponId = v3.WeaponId
		if weaponId then
			WepConfig:StreamViewmodel(weaponId):andThen(function(model)
				if not clone.Parent then return end
				model = model:Clone()
				resolveWeldPositions(model)
				cleanVModel(model)
				local viewportFrame = clone.ViewportFrame

				viewportFrame:ClearAllChildren()

				local camera = Instance.new("Camera")
				camera.FieldOfView = 70
				camera.Parent = clone.ViewportFrame

				viewportFrame.CurrentCamera = camera

				local viewportModel = ViewportModel.new(viewportFrame, camera)

				viewportModel:SetModel(model)

				camera.CFrame = viewportModel:GetMinimumFitCFrame(CFrame.Angles(0, math.rad(90), 0))

				model.Parent = clone:WaitForChild("ViewportFrame")

				clone.Fill.UIStroke.Color = ItemData.RarityColors[v3.Rarity].Main
				clone.Fill.BackgroundColor3 = ItemData.RarityColors[v3.Rarity].Back
				clone.NameLabel.TextColor3 = ItemData.RarityColors[v3.Rarity].Main
				clone.NameLabel.Text = WeaponNameUtil.GetDisplayName(v3.Name, v3.Config)

				DPadSelectionUI:AddItem(v3, clone)
			end)
		else
			clone.ViewportFrame:ClearAllChildren()
			clone.Fill.UIStroke.Color = ItemData.RarityColors.Stock.Main
			clone.Fill.BackgroundColor3 = ItemData.RarityColors.Stock.Back
			clone.NameLabel.TextColor3 = ItemData.RarityColors.Stock.Main
			clone.NameLabel.Text = "Empty"
		end
		clone.Visible = true
		v3.WeaponButton = clone

		local tapButton = Instance.new("TextButton")
		tapButton.Name = "TapButton"
		tapButton.Size = UDim2.new(1, 0, 1, 0)
		tapButton.BackgroundTransparency = 1
		tapButton.Text = ""
		tapButton.TextTransparency = 1
		tapButton.ZIndex = 10
		tapButton.Visible = BindUtil.getInputMethod() == "Touch" and peek(Settings.Controls.MobileSelectionMode) == 1
		tapButton.Parent = clone
		tapButton.MouseButton1Click:Connect(function()
			WeaponController:SwapWeapon(v3.HotbarSlot)
		end)
	end

	if not hasWeaponBarButtons() then -- inferred equivalent call
		flag = false
	end

	updateWeaponBarStack() -- inferred equivalent call
	task.defer(function()
		result:Invalidate()
	end)
end

local lastTime = os.clock()
function updateWeaponBarEquipped(p, p2)
	local now = os.clock()
	lastTime = now
	if p2 ~= true then
		flag = true
		updateWeaponBarStack() -- inferred equivalent call
		weapons:TweenPosition(UDim2.new(0.5, 0, 0.985, 0), "Out", "Sine", 0.33, true)
	end

	local _ = weapons.AbsoluteSize.Y / weapons.AbsoluteSize.X

	local sum = 0

	for i, frame in weapons:GetChildren() do
		if frame:IsA("Frame") then
			if p then
				if frame.Name == tostring(p) then
					sum = sum + 0.39 + 0.015
					frame:TweenSize(UDim2.new(0.39, 0, 20, 0), "Out", "Sine", 0.2, true)
					TweenService:Create(
						frame.Cover,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ BackgroundTransparency = 1 }
					):Play()
				else
					sum = sum + 0.29 + 0.015
					frame:TweenSize(UDim2.new(0.29, 0, 20, 0), "Out", "Sine", 0.2, true)
					TweenService:Create(
						frame.Cover,
						TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ BackgroundTransparency = 0.2 }
					):Play()
				end
			else
				frame:TweenPosition(UDim2.new((i - 1) * (1 / 3), 0, 1, 0), "Out", "Sine", 0.2, true)
				frame:TweenSize(UDim2.new(0.3183333333333333, 0, 20, 0), "Out", "Sine", 0.2, true)
				TweenService:Create(frame.Cover, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					BackgroundTransparency = 0.2,
				}):Play()
			end
		end
	end

	coroutine.resume(coroutine.create(function()
		task.wait(2)
		local flag2 = BindUtil.getInputMethod() == "Touch" and peek(Settings.Controls.MobileSelectionMode) == 1
		if lastTime == now and not flag2 then
			flag = false
			updateWeaponBarStack() -- inferred equivalent call
			weapons:TweenPosition(UDim2.new(0.5, 0, 1.245, 0), "In", "Sine", 0.33, true)
		end
	end))
end

function resolveWeldPositions(model)
	local keyParts = model:FindFirstChild("KeyParts")
	local v = keyParts and keyParts:FindFirstChild("Handle") or model.PrimaryPart
	if not v then return end

	local dict = {}
	for _, jointInstance in model:GetDescendants() do
		if jointInstance:IsA("JointInstance") and jointInstance.Part0 and jointInstance.Part1 then
			if not dict[jointInstance.Part0] then
				dict[jointInstance.Part0] = {}
			end
			if not dict[jointInstance.Part1] then
				dict[jointInstance.Part1] = {}
			end
			table.insert(dict[jointInstance.Part0], { joint = jointInstance, other = jointInstance.Part1 })
			table.insert(dict[jointInstance.Part1], { joint = jointInstance, other = jointInstance.Part0 })
		end
	end

	local otherSet = { [v] = true }
	local others = { v }
	local i = 1
	while i <= #others do
		local other = others[i]
		i += 1
		if dict[other] then
			for _, v3 in dict[other] do
				if not otherSet[v3.other] then
					local joint = v3.joint
					if joint.Part0 == other then
						v3.other.CFrame = other.CFrame * joint.C0 * joint.C1:Inverse()
					else
						v3.other.CFrame = other.CFrame * joint.C1 * joint.C0:Inverse()
					end
					otherSet[v3.other] = true
					table.insert(others, v3.other)
				end
			end
		end
	end
end

function cleanVModel(model)
	for _, instance in model:QueryDescendants("BasePart[Transparency = 1], #KeyParts, #GlobalParts") do
		instance:Destroy()
	end
end

local inputMethod = BindUtil.getInputMethod()
if inputMethod == "Touch" then
	HUDController:MobileActive()
	if peek(Settings.Controls.MobileSelectionMode) == 1 then
		flag = true
		updateWeaponBarStack() -- inferred equivalent call
		weapons:TweenPosition(UDim2.new(0.5, 0, 0.985, 0), "Out", "Sine", 0.33, true)
		uiScale.Scale = peek(Settings.Controls.HotbarScale)
	end
else
	HUDController:MobileInactive()
end

BindUtil.InputMethodChanged:Connect(function(p: string)
	inputMethod = p
	local isTouch = inputMethod == "Touch"
	local visible = isTouch and peek(Settings.Controls.MobileSelectionMode) == 1

	for _, child in weapons:GetChildren() do
		local tapButton = child:FindFirstChild("TapButton")
		if tapButton then
			tapButton.Visible = visible
		end
	end

	uiScale.Scale = visible and peek(Settings.Controls.HotbarScale) or 1

	if isTouch then
		HUDController:MobileActive()
		if visible then
			flag = true
			updateWeaponBarStack() -- inferred equivalent call
			weapons:TweenPosition(UDim2.new(0.5, 0, 0.985, 0), "Out", "Sine", 0.33, true)
		else
			flag = false
			updateWeaponBarStack() -- inferred equivalent call
		end
	else
		HUDController:MobileInactive()
		flag = false
		updateWeaponBarStack() -- inferred equivalent call
	end
end)

Settings.SettingsChanged:Connect(function(list)
	if
		list
		and list[1] == "Controls"
		and list[2] == "HotbarScale"
		and BindUtil.getInputMethod() == "Touch"
		and peek(Settings.Controls.MobileSelectionMode) == 1
	then
		uiScale.Scale = peek(Settings.Controls.HotbarScale)
		result:Invalidate()
	end
end)

Settings.SettingsChanged:Connect(function(list)
	if list and list[1] == "Controls" and list[2] == "MobileSelectionMode" then
		local isTouch = BindUtil.getInputMethod() == "Touch"
		if not isTouch then return end

		local visible = peek(Settings.Controls.MobileSelectionMode) == 1
		for _, child in weapons:GetChildren() do
			local tapButton = child:FindFirstChild("TapButton")
			if tapButton then
				tapButton.Visible = visible
			end
		end
		if visible then
			uiScale.Scale = peek(Settings.Controls.HotbarScale)
			flag = true
			updateWeaponBarStack() -- inferred equivalent call
			weapons:TweenPosition(UDim2.new(0.5, 0, 0.985, 0), "Out", "Sine", 0.33, true)
		else
			uiScale.Scale = 1
			flag = false
			updateWeaponBarStack() -- inferred equivalent call
			weapons:TweenPosition(UDim2.new(0.5, 0, 1.245, 0), "In", "Sine", 0.33, true)
		end
	end
end)

RunService:BindToRenderStep("HUD_UPDATE", Enum.RenderPriority.Camera.Value, function()
	local currentCamera = workspace.CurrentCamera
	local worldPoint = CameraController.AimCFrame.LookVector * 8000
	local worldPoint2 = currentCamera.CFrame.LookVector * 8000
	local viewportPoint = currentCamera:WorldToViewportPoint(worldPoint)
	local viewportPoint2 = currentCamera:WorldToViewportPoint(worldPoint2)
	HUDController.ReloadOffset = viewportPoint - viewportPoint2
end)

game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)

return HUDController