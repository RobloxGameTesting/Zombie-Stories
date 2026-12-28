repeat
	wait()
until game.Players.LocalPlayer
local LocalPlayer = game.Players.LocalPlayer
local valuesByKey = {}

local SettingsGui = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("SettingsGui")
local commander = { Visible = false }

task.defer(function()
	local panel = LocalPlayer.PlayerGui:WaitForChild("Panel", 30)
	if panel then
		commander = panel:WaitForChild("Elements"):WaitForChild("Commander")
	end
end)

local function findSurfaceGui(uiObj)
	local surfaceGui = uiObj
	while true do
		if surfaceGui.Parent and surfaceGui.Parent:IsA("ScreenGui") then
			surfaceGui = surfaceGui.Parent
			break
		elseif not surfaceGui.Parent then
			break
		end
		surfaceGui = surfaceGui.Parent
	end

	return surfaceGui
end

local function isPartOfNotify(uiObj)
	local currentUiObj = uiObj
	local found
	while true do
		if currentUiObj.Parent and currentUiObj.Parent:IsA("ScreenGui") and currentUiObj.Parent.Name == "Notify" then
			local _parent = currentUiObj.Parent
			found = true
			break
		elseif not currentUiObj.Parent then
			break
		end
		currentUiObj = currentUiObj.Parent
	end

	return found
end

local MouseModule = {}
function MouseModule.MouseEnterLeaveEvent(uiObj)
	if valuesByKey[uiObj] then
		return
			valuesByKey[uiObj].EnteredEvent.Event,
			valuesByKey[uiObj].LeaveEvent.Event,
			valuesByKey[uiObj].ClickEvent.Event,
			valuesByKey[uiObj].DownEvent.Event,
			valuesByKey[uiObj].UpEvent.Event
	end

	uiObj.Active = false

	local v = {}
	local byGuiObject = {}
	v.UIObj = uiObj
	local bindableEvent = Instance.new("BindableEvent")
	local bindableEvent2 = Instance.new("BindableEvent")
	local bindableEvent3 = Instance.new("BindableEvent")
	local bindableEvent4 = Instance.new("BindableEvent")
	local bindableEvent5 = Instance.new("BindableEvent")
	v.EnteredEvent = bindableEvent
	v.MouseIn = false
	v.MouseDownOnObj = false
	v.LeaveEvent = bindableEvent2
	v.ClickEvent = bindableEvent3
	v.DownEvent = bindableEvent4
	v.UpEvent = bindableEvent5
	v.SurfaceGui = findSurfaceGui(uiObj)
	v.IsPartOfNotify = isPartOfNotify(uiObj)
	valuesByKey[uiObj] = v
	uiObj.Destroying:Connect(function()
		print("removing", uiObj)
		bindableEvent:Destroy()
		bindableEvent2:Destroy()
		bindableEvent3:Destroy()
		bindableEvent4:Destroy()
		bindableEvent5:Destroy()
		if uiObj and valuesByKey[uiObj] and valuesByKey[uiObj].SelectRS then
			valuesByKey[uiObj].SelectRS:Disconnect()
		end
		valuesByKey[uiObj] = nil
		byGuiObject = nil
	end)

	valuesByKey[uiObj].SelectRS = game:GetService("RunService").RenderStepped:connect(function()
		for guiObject, v in pairs(byGuiObject) do
			local alpha = v[1]
			local entry = v[2]
			alpha += 0.1
			guiObject.BackgroundColor3 = guiObject.BackgroundColor3:lerp(entry, alpha)
			if alpha >= 1 then
				byGuiObject[guiObject] = nil
			end
		end
	end)

	return
		bindableEvent.Event,
		bindableEvent2.Event,
		bindableEvent3.Event,
		bindableEvent4.Event,
		bindableEvent5.Event,
		bindableEvent3
end

local mouse = LocalPlayer:GetMouse()

local function IsInFrame(guiObject)
	if guiObject.Visible == true then
		local x = mouse.X
		local y = mouse.Y
		return x > guiObject.AbsolutePosition.X
			and y > guiObject.AbsolutePosition.Y
			and x < guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X
			and y < guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
	end
end

local function ParentsVisible(value) -- 6 equivalent calls inferred from this helper
	local function Check(guiObject)
		local surfaceGui = value.SurfaceGui
		if not guiObject.Parent then
			return false
		end
		if not surfaceGui:IsA("ScreenGui") and surfaceGui:IsA("GuiObject") then
			return surfaceGui.Visible
		end
		if
			guiObject.Parent == surfaceGui
			and guiObject:IsA("GuiObject")
			and guiObject.Visible == true
			and surfaceGui.Enabled == true
			or guiObject.Parent == surfaceGui and not guiObject:IsA("GuiObject") and surfaceGui.Enabled == true
		then
			return true
		end
		if not guiObject:IsA("GuiObject") then
			return Check(guiObject.Parent)
		end

		if guiObject.Visible == false then
			return false
		elseif guiObject.Visible == true then
			return Check(guiObject.Parent)
		end
	end
	local result = Check(value.UIObj)
	return result
end

local function checkIfNotifyAndIsApartOf(_, guiObject) -- 6 equivalent calls inferred from this helper
	local notify = LocalPlayer.PlayerGui:FindFirstChild("Notify")
	if notify then
		return valuesByKey[guiObject].IsPartOfNotify
	end
	return true
end

local function IsInClipping(uiObj)
	return (not uiObj.Parent:IsA("GuiObject") or not uiObj.Parent.ClipsDescendants or IsInFrame(uiObj.Parent))
		and (not uiObj.Parent:IsA("GuiObject") or IsInClipping(uiObj.Parent))
end

game:GetService("RunService").Heartbeat:connect(function()
	local foundGuiObject
	for guiObject, value in pairs(valuesByKey) do
		if
			IsInFrame(value.UIObj)
			and guiObject.Visible
			and ParentsVisible(value) -- inferred equivalent call
			and checkIfNotifyAndIsApartOf(nil, guiObject) -- inferred equivalent call
			and (not foundGuiObject or foundGuiObject.ZIndex < guiObject.ZIndex)
			and IsInClipping(value.UIObj)
		then
			foundGuiObject = guiObject
		elseif value.MouseIn then
			value.MouseIn = false
			value.LeaveEvent:Fire()
		end
	end

	if foundGuiObject and not valuesByKey[foundGuiObject].MouseIn then
		valuesByKey[foundGuiObject].MouseIn = true
		valuesByKey[foundGuiObject].EnteredEvent:Fire()
	end
end)

local function pointInObject(guiObject, x, y): boolean -- 3 equivalent calls inferred from this helper
	return guiObject.AbsolutePosition.X < x
		and guiObject.AbsolutePosition.Y < y
		and x < guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X
		and y < guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
end

local function inputDown(input, _, vector)
	local foundGuiObject
	for guiObject, value in pairs(valuesByKey) do
		if vector then
			if
				pointInObject(guiObject, vector.X, vector.Y) -- inferred equivalent call
				and value.UIObj.Visible
				and ParentsVisible(value) -- inferred equivalent call
				and checkIfNotifyAndIsApartOf(nil, guiObject) -- inferred equivalent call
				and (not foundGuiObject or foundGuiObject.ZIndex < guiObject.ZIndex)
				and IsInClipping(value.UIObj)
			then
				if foundGuiObject then valuesByKey[foundGuiObject].MouseDownOnObj = false end
				foundGuiObject = guiObject
			else
				value.MouseDownOnObj = false
			end
		elseif input.KeyCode == Enum.KeyCode.ButtonA or input.UserInputType == Enum.UserInputType.MouseButton1 then
			if
				value.MouseIn
				and value.UIObj.Visible
				and ParentsVisible(value) -- inferred equivalent call
				and checkIfNotifyAndIsApartOf(nil, guiObject) -- inferred equivalent call
				and (not foundGuiObject or foundGuiObject.ZIndex < guiObject.ZIndex)
				and IsInClipping(value.UIObj)
			then
				if foundGuiObject then valuesByKey[foundGuiObject].MouseDownOnObj = false end
				foundGuiObject = guiObject
			else
				value.MouseDownOnObj = false
			end
		end
	end

	if foundGuiObject then
		local notify = LocalPlayer.PlayerGui:FindFirstChild("Notify")
		local value = valuesByKey[foundGuiObject]
		if notify and value.IsPartOfNotify or not notify and not value.IsPartOfNotify then
			value.MouseDownOnObj = true
			local x, y

			if vector then
				x = vector.X
				y = vector.Y
				value.EnteredEvent:Fire()
			else
				x = mouse.X
				y = mouse.Y
			end
			if not SettingsGui.Enabled and not commander.Visible then
				value.DownEvent:Fire(x, y)
			end
		end
	end
end

local function inputEnded(input, vector)
	local foundGuiObject

	for guiObject, value in pairs(valuesByKey) do
		if vector then
			if
				pointInObject(guiObject, vector.X, vector.Y) -- inferred equivalent call
				and value.UIObj.Visible
				and value.MouseDownOnObj == true
				and checkIfNotifyAndIsApartOf(nil, guiObject) -- inferred equivalent call
				and (not foundGuiObject or foundGuiObject.ZIndex < guiObject.ZIndex)
			then
				foundGuiObject = guiObject
			end
		elseif
			(input.KeyCode == Enum.KeyCode.ButtonA or input.UserInputType == Enum.UserInputType.MouseButton1)
			and guiObject.Visible == true
			and guiObject.Visible
			and value.MouseDownOnObj == true
			and checkIfNotifyAndIsApartOf(nil, guiObject) -- inferred equivalent call
			and (not foundGuiObject or foundGuiObject.ZIndex < guiObject.ZIndex)
		then
			foundGuiObject = guiObject
		end
	end

	if foundGuiObject then
		local value = valuesByKey[foundGuiObject]
		local x, y

		if vector then
			x = vector.X
			y = vector.Y
		else
			x = mouse.X
			y = mouse.Y
		end

		if vector and ParentsVisible(value) and not SettingsGui.Enabled and not commander.Visible then -- inferred equivalent call
			if pointInObject(value.UIObj, x, y) then -- inferred equivalent call
				value.ClickEvent:Fire(x, y)
			else
				value.UpEvent:Fire(x, y)
			end
		elseif value.MouseIn and ParentsVisible(value) and not SettingsGui.Enabled and not commander.Visible then -- inferred equivalent call
			value.ClickEvent:Fire(x, y)
		elseif not value.MouseIn then
			value.UpEvent:Fire(x, y)
		end
	end
end

game:GetService("UserInputService").InputBegan:connect(function(input, gameProcessed)
	if input.KeyCode == Enum.KeyCode.ButtonA or input.UserInputType == Enum.UserInputType.MouseButton1 then
		inputDown(input, gameProcessed)
	end
end)

if game:GetService("UserInputService").TouchEnabled then
	game:GetService("UserInputService").TouchStarted:Connect(function(p, p2)
		inputDown(nil, p2, p.Position)
	end)
	game:GetService("UserInputService").TouchEnded:Connect(function(otherPart, _)
		inputEnded(nil, otherPart.Position)
	end)
end

game:GetService("UserInputService").InputEnded:connect(function(input)
	inputEnded(input)
end)

game:GetService("UserInputService").InputChanged:connect(function(input, _)
	if input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.Thumbstick1 then
		local _ = Vector2.new(input.Position.X, input.Position.Y)
		local foundGuiObject
		for guiObject, value in pairs(valuesByKey) do
			if
				IsInFrame(value.UIObj)
				and guiObject.Visible
				and ParentsVisible(value) -- inferred equivalent call
				and checkIfNotifyAndIsApartOf(nil, guiObject) -- inferred equivalent call
				and (not foundGuiObject or foundGuiObject.ZIndex < guiObject.ZIndex)
				and IsInClipping(value.UIObj)
			then
				foundGuiObject = guiObject
			elseif value.MouseIn then
				value.MouseIn = false
				value.LeaveEvent:Fire()
			end
		end

		if foundGuiObject and not valuesByKey[foundGuiObject].MouseIn then
			valuesByKey[foundGuiObject].MouseIn = true
			valuesByKey[foundGuiObject].EnteredEvent:Fire()
		end
	end
end)

return MouseModule