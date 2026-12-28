local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek

local Settings = require(ReplicatedStorage.common:WaitForChild("Settings"))
local BindUtil = require(ReplicatedStorage.common:WaitForChild("BindUtil"))
local Icons = require(script:WaitForChild("Icons"))
local Sorting = require(script:WaitForChild("Sorting"))

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local v
local v2

local buttons = {
	[Enum.UserInputType.MouseButton1] = Enum.KeyCode.MouseLeftButton,
	[Enum.UserInputType.MouseButton2] = Enum.KeyCode.MouseRightButton,
	[Enum.UserInputType.MouseButton3] = Enum.KeyCode.MouseMiddleButton,
}

local keys = {}
for key, button in buttons do
	keys[button] = key
end

local function getIconId(key, key2: string?, flag: boolean?)
	local flag2 = flag == true

	if key2 then
		if key2 == "keyboard" then
			local v = if flag2 then Icons.keyboard_solid else Icons.keyboard
			return v[key] or ""
		end
		local icon = if flag2 then Icons[key2 .. "_solid"] else Icons[key2]
		return icon and icon[key] or ""
	end

	if BindUtil.getInputMethod() ~= "Gamepad" then
		local v = if flag2 then Icons.keyboard_solid else Icons.keyboard
		return v[key] or ""
	end
	return Icons.Resolve(key, flag2)
end

local function alive(): boolean -- 2 equivalent calls inferred from this helper
	if not v2 then
		return false
	end
	return not v2.States.IsDead
end

local function hasGun(): boolean -- 1 equivalent call inferred from this helper
	if not alive() or not v then -- inferred equivalent call
		return false
	end
	local currentWeapon = v:GetCurrentWeapon()
	return currentWeapon ~= nil and not currentWeapon.Config.IsMelee
end

local function hasMelee(): boolean -- 1 equivalent call inferred from this helper
	if not alive() or not v then -- inferred equivalent call
		return false
	end
	local currentWeapon = v:GetCurrentWeapon()
	return currentWeapon ~= nil and currentWeapon.Config.IsMelee == true
end

local function hasCharge(): boolean
	if not hasMelee() or not v then -- inferred equivalent call
		return false
	end
	local currentWeapon = v:GetCurrentWeapon()
	return currentWeapon ~= nil and currentWeapon.Config.ChargeTime ~= nil
end

local function hasMultiFireMode(): boolean
	if not hasGun() or not v then -- inferred equivalent call
		return false
	end
	local currentWeapon = v:GetCurrentWeapon()
	return currentWeapon ~= nil and currentWeapon.Config.FireMode ~= nil and #currentWeapon.Config.FireMode > 1
end

local hintDefs = {
	{ id = "Shoot", label = "Shoot", actions = { "PrimaryAttack" }, priority = 1, condition = hasGun },
	{ id = "Aim", label = "Aim", actions = { "SecondaryAttack" }, priority = 2, condition = hasGun },
	{ id = "Reload", label = "Reload", actions = { "Reload" }, priority = 3, condition = hasGun },
	{ id = "Firemode", label = "Fire Mode", actions = { "Firemode" }, priority = 4, condition = hasMultiFireMode },

	{ id = "Attack", label = "Attack", actions = { "PrimaryAttack" }, priority = 1, condition = hasMelee },
	{ id = "Block", label = "Block", actions = { "SecondaryAttack" }, priority = 2, condition = hasMelee },
	{ id = "Charge", label = "Hold to Charge", actions = { "PrimaryAttack" }, priority = 3, condition = hasCharge },

	{
		id = "ToggleControlHints",
		label = "Toggle Controls",
		actions = { "ToggleControlHints" },
		priority = 0,
		condition = function(): boolean
			return true
		end,
	},
	{ id = "Ability", label = "Ability", actions = { "OffHandUse" }, priority = 5, condition = alive },
	{ id = "QuickMelee", label = "Quick Melee", actions = { "QuickMeleeAndBlock" }, priority = 6, condition = hasGun },
	{ id = "Sprint", label = "Sprint", actions = { "SprintHold", "SprintToggle" }, priority = 10, condition = alive },
	{
		id = "Crouch",
		label = "Crouch",
		actions = { "CrouchToggle", "CrouchHold", "CrouchProneToggle" },
		priority = 11,
		condition = alive,
	},
	{ id = "Prone", label = "Prone", actions = { "ProneToggle" }, priority = 12, condition = alive },
	{
		id = "ThirdPerson",
		label = "Third Person (Hold)",
		actions = { "Thirdperson" },
		priority = 13,
		condition = alive,
	},
	{ id = "NVG", label = "Night Vision", actions = { "NVGToggle" }, priority = 14, condition = alive },
}

local controlHints = Instance.new("ScreenGui")
controlHints.Name = "ControlHints"
controlHints.ResetOnSpawn = false
controlHints.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
controlHints.IgnoreGuiInset = true
controlHints.DisplayOrder = 5
controlHints.Parent = PlayerGui

local hintsFrame = Instance.new("Frame")
hintsFrame.Name = "HintsFrame"
hintsFrame.AnchorPoint = Vector2.new(1, 0.5)
hintsFrame.BackgroundTransparency = 1
hintsFrame.Position = UDim2.new(1, -10, 0.5, 0)
hintsFrame.Size = UDim2.fromScale(0.15, 0.3)
hintsFrame.Parent = controlHints

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Name = "UIListLayout"
uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
uiListLayout.Parent = hintsFrame

local uiSizeConstraint = Instance.new("UISizeConstraint")
uiSizeConstraint.MaxSize = Vector2.new(math.huge, 300)
uiSizeConstraint.MinSize = Vector2.new(150, 150)
uiSizeConstraint.Parent = hintsFrame

local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
uiAspectRatioConstraint.AspectRatio = 1.078
uiAspectRatioConstraint.Parent = hintsFrame

local hintTemplate = Instance.new("Frame")
hintTemplate.Name = "HintTemplate"
hintTemplate.AnchorPoint = Vector2.new(1, 0.5)
hintTemplate.BackgroundTransparency = 1
hintTemplate.Size = UDim2.fromScale(1, 0.12)
hintTemplate.Visible = false

local uiListLayout2 = Instance.new("UIListLayout")
uiListLayout2.FillDirection = Enum.FillDirection.Horizontal
uiListLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Right
uiListLayout2.Padding = UDim.new(0, 4)
uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout2.VerticalAlignment = Enum.VerticalAlignment.Center
uiListLayout2.Parent = hintTemplate

local actionText = Instance.new("TextLabel")
actionText.Name = "ActionText"
actionText.AnchorPoint = Vector2.new(1, 0.5)
actionText.AutomaticSize = Enum.AutomaticSize.X
actionText.BackgroundTransparency = 1
actionText.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium)
actionText.Position = UDim2.fromScale(0.795, 0.5)
actionText.Size = UDim2.fromScale(0.7, 0.7)
actionText.Text = "Action"
actionText.TextColor3 = Color3.new(1, 1, 1)
actionText.TextScaled = true
actionText.TextXAlignment = Enum.TextXAlignment.Right
actionText.Parent = hintTemplate

local iconImage = Instance.new("ImageLabel")
iconImage.Name = "IconImage"
iconImage.BackgroundTransparency = 1
iconImage.Image = ""
iconImage.LayoutOrder = 1
iconImage.ScaleType = Enum.ScaleType.Fit
iconImage.Size = UDim2.fromScale(0.3, 1)

local uiAspectRatioConstraint2 = Instance.new("UIAspectRatioConstraint")
uiAspectRatioConstraint2.Parent = iconImage

iconImage.Parent = hintTemplate

local separator = Instance.new("TextLabel")
separator.Name = "Separator"
separator.AnchorPoint = Vector2.new(1, 0.5)
separator.AutomaticSize = Enum.AutomaticSize.X
separator.BackgroundTransparency = 1
separator.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
separator.LayoutOrder = 2
separator.Position = UDim2.fromScale(0.795, 0.5)
separator.Size = UDim2.fromScale(0.01, 0.5)
separator.Text = "/"
separator.TextColor3 = Color3.new(1, 1, 1)
separator.TextScaled = true
separator.Visible = false
separator.Parent = hintTemplate

hintTemplate.Parent = hintsFrame

local list = {}
local instances = {}
local flag = false

local function resolveKeyCodes(p, kind: string)
	local keyCodes = {}
	local set = {}

	for _, action in p.actions do
		local bind = Settings.Controls.Binds[action]
		if not bind then
			continue
		end

		if kind == "MouseKeyboard" then
			local keyboard = bind.Keyboard
			if keyboard and not set[keyboard] then
				set[keyboard] = true
				table.insert(keyCodes, keyboard)
			end
			local mouse = bind.Mouse
			if mouse then
				local keyCode = buttons[mouse]
				if keyCode and not set[keyCode] then
					set[keyCode] = true
					table.insert(keyCodes, keyCode)
				end
			end
		elseif kind == "Gamepad" then
			local gamepad = bind.Gamepad
			if gamepad and not set[gamepad] then
				set[gamepad] = true
				table.insert(keyCodes, gamepad)
			end
		end
	end

	local sort_index = if kind == "Gamepad" then Sorting.gamepad_sort_index else Sorting.keyboard_sort_index
	table.sort(keyCodes, function(a, b)
		return (sort_index[a] or math.huge) < (sort_index[b] or math.huge)
	end)

	return keyCodes
end

local ControlHints = {}
ControlHints.IsShowing = false

ControlHints.AllowedHints = if workspace:GetAttribute("PlaceType") == "Tutorial" then {} else nil

function ControlHints.ResolveActionKeys(p: string, p2: string)
	return resolveKeyCodes({ actions = { p } }, p2)
end

function ControlHints.GetIcon(p, flag: boolean?, p2: string?)
	return getIconId(p, p2, flag)
end

function ControlHints:SetAllowedHints(allowedHints)
	self.AllowedHints = allowedHints
	self:Update()
end

function ControlHints:Update()
	if not flag then
		return
	end

	local inputMethod = BindUtil.getInputMethod()

	if inputMethod == "Touch" then
		controlHints.Enabled = false
		return
	end

	if not peek(Settings.Controls.ShowControlHints) then
		controlHints.Enabled = false
		return
	end

	controlHints.Enabled = ControlHints.IsShowing

	local gamepadType = if inputMethod == "Gamepad" then Icons.GetGamepadType() else "keyboard"

	for _, frame in hintsFrame:GetChildren() do
		if frame:IsA("Frame") and frame.Name == "HintLabel" then
			frame:Destroy()
		end
	end
	table.clear(list)
	table.clear(instances)

	local list2 = {}
	for _, hintDef in hintDefs do
		if (not self.AllowedHints or self.AllowedHints[hintDef.id]) and hintDef.condition() then
			local keyCodes = resolveKeyCodes(hintDef, inputMethod)
			if #keyCodes > 0 then
				table.insert(list2, { hintDef = hintDef, keyCodes = keyCodes })
			end
		end
	end

	table.sort(list2, function(a, b)
		return a.hintDef.priority < b.hintDef.priority
	end)

	local iconIds = {}

	for _, item in list2 do
		local hintDef = item.hintDef
		local keyCodes = item.keyCodes

		local hintLabel = hintTemplate:Clone()
		hintLabel.Name = "HintLabel"
		hintLabel.LayoutOrder = hintDef.priority

		local actionText = hintLabel:FindFirstChild("ActionText")
		if actionText then
			actionText.Text = hintDef.label
		end

		local iconImage = hintLabel:FindFirstChild("IconImage")
		local separator = hintLabel:FindFirstChild("Separator")

		if iconImage and separator and #keyCodes > 0 then
			local iconId = getIconId(keyCodes[1], gamepadType, false)
			local iconId2 = getIconId(keyCodes[1], gamepadType, true)
			iconImage.Image = iconId
			iconImage.Visible = true
			separator.Visible = false

			if iconId ~= "" then
				table.insert(iconIds, iconId)
			end
			if iconId2 ~= "" then
				table.insert(iconIds, iconId2)
			end

			local layoutOrder = iconImage.LayoutOrder + 1

			for i = 2, #keyCodes do
				local separatorClone = separator:Clone()
				separatorClone.Name = "Separator" .. i - 1
				separatorClone.Text = "/"
				separatorClone.LayoutOrder = layoutOrder
				separatorClone.Visible = true
				separatorClone.Parent = hintLabel
				layoutOrder += 1

				local iconImageClone = iconImage:Clone()
				iconImageClone.Name = "IconImage" .. i
				local iconId3 = getIconId(keyCodes[i], gamepadType, false)
				local iconId4 = getIconId(keyCodes[i], gamepadType, true)
				iconImageClone.Image = iconId3
				iconImageClone.LayoutOrder = layoutOrder
				iconImageClone.Visible = true
				iconImageClone.Parent = hintLabel
				layoutOrder += 1

				if iconId3 ~= "" then
					table.insert(iconIds, iconId3)
				end
				if iconId4 ~= "" then
					table.insert(iconIds, iconId4)
				end
			end
		end

		hintLabel.Visible = true
		hintLabel.Parent = hintsFrame

		local v = { hintDef = hintDef, keyCodes = keyCodes, frame = hintLabel }
		table.insert(list, v)

		for _, keyCode in keyCodes do
			if not instances[keyCode] then
				instances[keyCode] = {}
			end
			table.insert(instances[keyCode], hintLabel)

			local key = keys[keyCode]
			if key then
				if not instances[key] then
					instances[key] = {}
				end
				table.insert(instances[key], hintLabel)
			end
		end
	end

	if #iconIds > 0 then
		task.spawn(function()
			local folder = Instance.new("Folder")
			for _, image in iconIds do
				local imageLabel = Instance.new("ImageLabel")
				imageLabel.Image = image
				imageLabel.Parent = folder
			end
			ContentProvider:PreloadAsync(folder:GetChildren())
			folder:Destroy()
		end)
	end
end

function ControlHints:Toggle()
	Settings.Controls.ShowControlHints:set(not peek(Settings.Controls.ShowControlHints))
end

local function updateIconsForKey(keyCode, flag: boolean)
	local inputMethod = BindUtil.getInputMethod()
	local gamepadType = if inputMethod == "Gamepad" then Icons.GetGamepadType() else "keyboard"

	local instance = instances[keyCode]
	if not instance then
		return
	end

	for _, instance2 in instance do
		for _, image in instance2:GetChildren() do
			if image:IsA("ImageLabel") and image.Name:match("^IconImage") then
				for _, item in list do
					if item.frame == instance2 then
						for k, keyCode2 in item.keyCodes do
							local childName = k == 1 and "IconImage" or "IconImage" .. k
							local child = instance2:FindFirstChild(childName)
							if child and (keyCode2 == keyCode or keys[keyCode2] == keyCode) then
								child.Image = getIconId(keyCode2, gamepadType, flag)
							end
						end

						break
					end
				end

				break
			end
		end
	end
end

function ControlHints:Show()
	ControlHints.IsShowing = true
	if flag then
		ControlHints:Update()
	elseif BindUtil.getInputMethod() ~= "Touch" then
		controlHints.Enabled = peek(Settings.Controls.ShowControlHints)
	end
end

function ControlHints:Hide()
	ControlHints.IsShowing = false
	controlHints.Enabled = false
end

function ControlHints:Init(p, p2)
	if flag then
		return
	end
	flag = true

	v = p
	v2 = p2

	v.WeaponEquipped:Connect(function()
		ControlHints:Update()
	end)
	v.WeaponUnequipped:Connect(function()
		ControlHints:Update()
	end)

	BindUtil.InputMethodChanged:Connect(function()
		ControlHints:Update()
	end)

	Settings.SettingsChanged:Connect(function(list)
		if list and list[1] == "Controls" then
			ControlHints:Update()
		end
	end)

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		local keyCode = input.KeyCode
		if keyCode == Enum.KeyCode.Unknown then
			keyCode = input.UserInputType
		end
		updateIconsForKey(keyCode, true)
	end)

	UserInputService.InputEnded:Connect(function(input)
		local keyCode = input.KeyCode
		if keyCode == Enum.KeyCode.Unknown then
			keyCode = input.UserInputType
		end
		updateIconsForKey(keyCode, false)
	end)

	ControlHints:Update()
end

return ControlHints