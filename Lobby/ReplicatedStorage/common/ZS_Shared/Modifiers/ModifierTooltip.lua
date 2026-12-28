local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Fusion = require(game.ReplicatedStorage.Packages.Fusion)
local Children = Fusion.Children

local scoped = Fusion.scoped
local peek = Fusion.peek or function(object) return object:get() end

local ModifierTooltip = {}
local done = false
local scope

local visible
local value
local value2
local value3
local value4
local value5
local value6
local value7

local function ensureGui()
	if done then return end
	done = true

	scope = scoped(Fusion)
	visible = scope:Value(false)
	value = scope:Value("")
	value2 = scope:Value(Color3.fromRGB(255, 255, 255))
	value3 = scope:Value("")
	value4 = scope:Value("")
	value5 = scope:Value("")
	value6 = scope:Value("")
	value7 = scope:Value(Vector2.new(0, 0))

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	scope:New("ScreenGui")({
		Name = "ModifierTooltipGui",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		Parent = playerGui,
		DisplayOrder = 50,

		[Children] = {
			scope:New("Frame")({
				Name = "Tooltip",
				Visible = visible,
				BackgroundColor3 = Color3.fromRGB(22, 22, 22),
				BackgroundTransparency = 0.05,
				BorderSizePixel = 0,
				ZIndex = 1000,
				Position = scope:Computed(function(use): UDim2
					local vector = use(value7)
					local currentCamera = workspace.CurrentCamera
					local viewportSize = currentCamera.ViewportSize

					local xOffset = vector.X + 16
					local yOffset = vector.Y + 16

					if xOffset + 260 > viewportSize.X then
						xOffset = vector.X - 260 - 16
					end

					if yOffset + 100 > viewportSize.Y then
						yOffset = vector.Y - 100 - 8
					end

					xOffset = math.max(8, xOffset)
					yOffset = math.max(8, yOffset)

					return UDim2.fromOffset(xOffset, yOffset)
				end),
				Size = UDim2.fromOffset(260, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				ClipsDescendants = true,

				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 6) }),
					scope:New("UIStroke")({
						Thickness = 1,
						Color = Color3.fromRGB(60, 60, 60),
					}),
					scope:New("UIPadding")({
						PaddingTop = UDim.new(0, 8),
						PaddingBottom = UDim.new(0, 8),
						PaddingLeft = UDim.new(0, 8),
						PaddingRight = UDim.new(0, 8),
					}),
					scope:New("UIListLayout")({
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 4),
					}),

					scope:New("TextLabel")({
						Name = "Name",
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						TextSize = 16,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextWrapped = true,
						RichText = true,
						Size = UDim2.fromScale(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						Text = scope:Computed(function(use) return use(value) end),
						TextColor3 = scope:Computed(function(use) return use(value2) end),
						ZIndex = 1001,
					}),

					scope:New("TextLabel")({
						Name = "Desc",
						LayoutOrder = 2,
						BackgroundTransparency = 1,
						Font = Enum.Font.Gotham,
						TextSize = 14,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextWrapped = true,
						Size = UDim2.fromScale(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						Text = scope:Computed(function(use) return use(value3) end),
						TextColor3 = Color3.fromRGB(210, 210, 210),
						ZIndex = 1001,
					}),

					scope:New("TextLabel")({
						Name = "Stats",
						LayoutOrder = 3,
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamSemibold,
						TextSize = 13,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextWrapped = true,
						Size = UDim2.fromScale(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						Text = scope:Computed(function(use): string
							local result = use(value6)
							local result2 = use(value4)
							local result3 = use(value5)

							if result and result ~= "" and result ~= "+0%" then
								return string.format("<b>Stats:</b> %s  %s Z$  %s XP", result, result2, result3)
							elseif result2 ~= "+0%" or result3 ~= "+0%" then
								return string.format("<b>Stats:</b> %s Z$  %s XP", result2, result3)
							end
							return ""
						end),
						RichText = true,

						TextColor3 = Color3.fromRGB(170, 200, 255),
						ZIndex = 1001,
					}),
				},
			}),
		},
	})
end

function ModifierTooltip.init()
	ensureGui()
end

function ModifierTooltip.show(data, mouseLocation)
	ensureGui()
	local statText = ""
	if data and type(data) == "table" then
		if data.StatText then
			statText = data.StatText
		elseif data.GetModifierStatText then
			statText = data.GetModifierStatText()
		end
	end

	value:set(data and data.Name or data and data.id or "Modifier")
	value2:set(data and data.NameColor or Color3.fromRGB(255, 255, 255))
	value3:set(data and data.Description or "")
	value6:set(statText)

	local text = "+0%"
	if data and data.ZBucksMultiplier then
		local rounded = math.floor(data.ZBucksMultiplier * 100)
		if rounded >= 0 then
			text = "+" .. tostring(rounded) .. "%"
		else
			text = tostring(rounded) .. "%"
		end
	end

	local text2 = "+0%"
	if data and data.XPMultiplier then
		local rounded = math.floor(data.XPMultiplier * 100)
		if rounded >= 0 then
			text2 = "+" .. tostring(rounded) .. "%"
		else
			text2 = tostring(rounded) .. "%"
		end
	end

	value4:set(text)
	value5:set(text2)
	value7:set(mouseLocation)
	visible:set(true)
end

function ModifierTooltip.hide()
	if not done then return end
	visible:set(false)
end

local function isDisplayed(instance)
	local instance2 = instance
	while instance2 do
		if instance2:IsA("GuiObject") and not instance2.Visible then
			return false
		elseif instance2:IsA("LayerCollector") then
			return instance2.Enabled
		end
		instance2 = instance2.Parent
	end
	return false
end

local function isMouseOver(guiObject): boolean -- 1 equivalent call inferred from this helper
	local mouseLocation = UserInputService:GetMouseLocation()
	local absolutePosition = guiObject.AbsolutePosition
	local position = absolutePosition + guiObject.AbsoluteSize
	return mouseLocation.X >= absolutePosition.X
		and mouseLocation.X <= position.X
		and mouseLocation.Y >= absolutePosition.Y
		and mouseLocation.Y <= position.Y
end

function ModifierTooltip.bindHover(instance, callback)
	local flag = false
	local thread
	local heartbeatConnection

	local function stopWatching() -- 2 equivalent calls inferred from this helper
		if heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
	end

	local function endHover() -- 3 equivalent calls inferred from this helper
		flag = false
		stopWatching() -- inferred equivalent call
		ModifierTooltip.hide()
	end

	local function startHover()
		flag = true
		local data = callback()
		if not data then return end
		ModifierTooltip.show(data, UserInputService:GetMouseLocation())
		stopWatching() -- inferred equivalent call

		heartbeatConnection = RunService.Heartbeat:Connect(function()
			if not isDisplayed(instance) then
				endHover() -- inferred equivalent call
			end
		end)
	end

	instance.MouseEnter:Connect(function()
		if thread then
			task.cancel(thread)
			thread = nil
		end
		startHover()
	end)

	instance.MouseLeave:Connect(function()
		thread = task.delay(0.1, function()
			thread = nil

			if isDisplayed(instance) and isMouseOver(instance) then -- inferred equivalent call
				return
			end
			endHover() -- inferred equivalent call
		end)
	end)

	instance.MouseMoved:Connect(function()
		if not flag then
			if isDisplayed(instance) then
				startHover()
			end
		elseif peek(visible) then
			value7:set(UserInputService:GetMouseLocation())
		end
	end)

	instance.Destroying:Connect(function()
		if flag then
			endHover() -- inferred equivalent call
		end
	end)
end

return ModifierTooltip