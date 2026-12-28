local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local OnEvent = Fusion.OnEvent
local Theme = require("../../Theme")
local ModifierData = require(ReplicatedStorage.common.ZS_Shared.Data.ModifierData)
local ModifierUtil = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierUtil)

local function sortedModifierIds(modifiers)
	local keys = {}
	for key, modifier in modifiers do
		if modifier and ModifierData[key] then
			table.insert(keys, key)
		end
	end
	table.sort(keys, function(a, b)
		return ModifierData[a].Name < ModifierData[b].Name
	end)
	return keys
end

local function tooltipInfo(name: string) -- 2 equivalent calls inferred from this helper
	local modifierData = ModifierData[name]
	return {
		Name = modifierData.Name,
		Description = modifierData.Description,
		ZBucksMultiplier = modifierData.ZBucksMultiplier,
		XPMultiplier = modifierData.XPMultiplier,
		StatText = modifierData.StatText or ModifierUtil.GetModifierStatText(name),
	}
end

local function isWithin(lastImageButton, position: Vector3): boolean -- 1 equivalent call inferred from this helper
	local guiInset = GuiService:GetGuiInset()
	local x = position.X + guiInset.X
	local y = position.Y + guiInset.Y
	local absolutePosition = lastImageButton.AbsolutePosition
	local position2 = absolutePosition + lastImageButton.AbsoluteSize
	return x >= absolutePosition.X and x <= position2.X and y >= absolutePosition.Y and y <= position2.Y
end

return function(props)
	local scope = props.scope:innerScope()

	local ModifierTooltip = require(ReplicatedStorage.common.ZS_Shared.Modifiers.ModifierTooltip)

	local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local v2 = UserInputService.MouseEnabled and not v
	local touchEnabled = UserInputService.TouchEnabled
	local v3 = if v then 40 else 32
	local lastImageButton

	local function unpin() -- 2 equivalent calls inferred from this helper
		if lastImageButton then
			lastImageButton = nil
			ModifierTooltip.hide()
		end
	end

	local function toggle(imageButton, name: string) -- 1 equivalent call inferred from this helper
		if lastImageButton == imageButton then
			unpin() -- inferred equivalent call
			return
		end
		lastImageButton = imageButton

		ModifierTooltip.show(
			tooltipInfo(name), -- inferred equivalent call
			Vector2.new(imageButton.AbsolutePosition.X, imageButton.AbsolutePosition.Y + imageButton.AbsoluteSize.Y)
		)
	end

	local imageButtons = {}
	for layoutOrder, name in sortedModifierIds(props.Modifiers) do
		local imageButton
		local dict = {
			Name = name,
			Size = UDim2.fromOffset(v3, v3),
			LayoutOrder = layoutOrder,
			BackgroundColor3 = Theme.Menu.PanelInset,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Image = "",

			[scope.Children] = {
				scope:New("UICorner")({
					CornerRadius = UDim.new(0, Theme.Radius.Small),
				}),
				scope:New("UIStroke")({
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Theme.Menu.Border,
					Thickness = Theme.Stroke.Thin,
				}),
				scope:New("ImageLabel")({
					Name = "Icon",
					Image = ModifierUtil.GetModifierIcon(name) or "",
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -8, 1, -8),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ScaleType = Enum.ScaleType.Fit,
				}),
			},
		}

		if touchEnabled then
			dict[OnEvent("Activated")] = function()
				toggle(imageButton, name) -- inferred equivalent call
			end
		end

		imageButton = scope:New("ImageButton")(dict)

		if v2 then
			ModifierTooltip.bindHover(imageButton, function()
				return tooltipInfo(name) -- inferred equivalent call
			end)
		end

		table.insert(imageButtons, imageButton)
	end

	if touchEnabled then
		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input)
			if not lastImageButton then
				return
			end

			if
				input.UserInputType ~= Enum.UserInputType.Touch
				and input.UserInputType ~= Enum.UserInputType.MouseButton1
			then
				return
			end
			if not isWithin(lastImageButton, input.Position) then -- inferred equivalent call
				unpin() -- inferred equivalent call
			end
		end)
		table.insert(scope, inputBeganConnection)
	end

	table.insert(scope, function()
		ModifierTooltip.hide()
	end)

	return scope:New("Frame")({
		Name = "ModifierIcons",

		Size = props.Size or UDim2.new(1, 0, 0, 32),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.LayoutOrder or 0,
		BackgroundTransparency = 1,
		Parent = props.Parent,

		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			imageButtons,
		},
	})
end