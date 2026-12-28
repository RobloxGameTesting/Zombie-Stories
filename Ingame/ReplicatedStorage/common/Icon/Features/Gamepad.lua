-- 10 of 11 functions are the same as in topbarplus 3.0.2 (1ForeverHD/TopbarPlus, MPL-2.0) and take their names from there; others: 1 without a name

local GamepadService = game:GetService("GamepadService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local Gamepad = {}
local Icon

function Gamepad.start(incomingIcon)
	Icon = incomingIcon
	Icon.highlightKey = Enum.KeyCode.DPadUp
	Icon.highlightIcon = false

	task.delay(1, function()
		local iconsDict = Icon.iconsDictionary
		local function getIconFromSelectedObject() -- 2 equivalent calls inferred from this helper
			local clickRegion = GuiService.SelectedObject
			local iconUID = clickRegion and clickRegion:GetAttribute("CorrespondingIconUID")
			return iconUID and iconsDict[iconUID]
		end

		local previousHighlightedIcon

		local usedIndicatorOnce = false
		local usedBOnce = false
		local _Utility = require("../Utility")
		local Selection = require("../Elements/Selection")
		local function updateSelectedObject()
			local icon = getIconFromSelectedObject() -- inferred equivalent call
			local gamepadEnabled = UserInputService.GamepadEnabled
			if icon then
				if gamepadEnabled then
					local clickRegion = icon:getInstance("ClickRegion")
					local selection = icon.selection
					if not selection then
						selection = icon.janitor:add(Selection(Icon))
						selection:SetAttribute("IgnoreVisibilityUpdater", true)
						selection.Parent = icon.widget
						icon.selection = selection
						icon:refreshAppearance(selection)
					end
					clickRegion.SelectionImageObject = selection.Selection
				end
				if previousHighlightedIcon and previousHighlightedIcon ~= icon then
					previousHighlightedIcon:setIndicator()
				end
				local newIndicator
				if gamepadEnabled and not usedBOnce and not icon.parentIconUID then
					newIndicator = Enum.KeyCode.ButtonB
				end
				previousHighlightedIcon = icon
				Icon.lastHighlightedIcon = icon
				icon:setIndicator(newIndicator)
			else
				local newIndicator = if gamepadEnabled and not usedIndicatorOnce then Icon.highlightKey else nil
				if not previousHighlightedIcon then
					previousHighlightedIcon = Gamepad.getIconToHighlight()
				end
				if newIndicator == Icon.highlightKey then
					usedIndicatorOnce = true
				end

				if previousHighlightedIcon then
					previousHighlightedIcon:setIndicator(newIndicator)
				end
			end
		end
		GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(updateSelectedObject)

		local function checkGamepadEnabled() -- 1 equivalent call inferred from this helper
			local gamepadEnabled = UserInputService.GamepadEnabled
			if not gamepadEnabled then
				usedIndicatorOnce = false
				usedBOnce = false
			end
			updateSelectedObject()
		end
		UserInputService:GetPropertyChangedSignal("GamepadEnabled"):Connect(checkGamepadEnabled)
		checkGamepadEnabled() -- inferred equivalent call

		UserInputService.InputBegan:Connect(function(input, touchingAnObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				if getIconFromSelectedObject() then -- inferred equivalent call
					GuiService.SelectedObject = nil
				end
				return
			end
			if input.KeyCode ~= Icon.highlightKey then
				return
			end
			local iconToHighlight = Gamepad.getIconToHighlight()
			if iconToHighlight then
				if GamepadService.GamepadCursorEnabled then
					task.wait(0.2)
					GamepadService:DisableGamepadCursor()
				end
				local clickRegion = iconToHighlight:getInstance("ClickRegion")
				GuiService.SelectedObject = clickRegion
			end
		end)
	end)
end

function Gamepad.getIconToHighlight()
	local iconsDict = Icon.iconsDictionary
	local iconToHighlight = Icon.highlightIcon or Icon.lastHighlightedIcon
	if not iconToHighlight then
		local currentX
		for _, icon in pairs(iconsDict) do
			if icon.parentIconUID then
				continue
			end
			local thisX = icon.widget.AbsolutePosition.X
			if not currentX or thisX < currentX then
				iconToHighlight = icon
				currentX = iconToHighlight.widget.AbsolutePosition.X
			end
		end
	end
	return iconToHighlight
end

function Gamepad.registerButton(buttonInstance)
	local inputBegan = false
	buttonInstance.InputBegan:Connect(function(input)
		inputBegan = true
		task.wait()
		task.wait()
		inputBegan = false
	end)
	local connection = UserInputService.InputBegan:Connect(function(input)
		task.wait()
		if input.KeyCode == Enum.KeyCode.ButtonA and inputBegan then
			task.wait(0.2)
			GamepadService:DisableGamepadCursor()
			GuiService.SelectedObject = buttonInstance
			return
		end
		local isSelected = GuiService.SelectedObject == buttonInstance
		local unselectKeyCodes = { "ButtonB", "ButtonSelect" }
		local keyName = input.KeyCode.Name
		if
			table.find(unselectKeyCodes, keyName)
			and isSelected
			and (keyName ~= "ButtonSelect" or GamepadService.GamepadCursorEnabled)
		then
			GuiService.SelectedObject = nil
		end
	end)
	buttonInstance.Destroying:Once(function()
		connection:Disconnect()
	end)
end

return Gamepad