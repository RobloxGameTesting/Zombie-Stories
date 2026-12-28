repeat
	wait()
until game.Players.LocalPlayer
local LocalPlayer = game.Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ButtonFeedback = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.ButtonFeedback)
local UISounds = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.UISounds)
local valuesByKey = {}
local flag = true

local commander = { Visible = false }

task.defer(function()
	local panel = LocalPlayer.PlayerGui:WaitForChild("Panel", 30)
	if panel then
		commander = panel:WaitForChild("Elements"):WaitForChild("Commander")
	end
end)

local function isGuiRoot(instance): boolean -- 2 equivalent calls inferred from this helper
	return instance:IsA("ScreenGui") or instance:IsA("SurfaceGui") or instance:IsA("BillboardGui")
end

local function findSurfaceGui(uiObj)
	local surfaceGui = uiObj

	while not isGuiRoot(surfaceGui) do -- inferred equivalent call
		if not surfaceGui.Parent then
			break
		end
		surfaceGui = surfaceGui.Parent
	end

	return surfaceGui
end

local function refreshSurfaceGui(state) -- 3 equivalent calls inferred from this helper
	if not state.SurfaceGui then
		state.SurfaceGui = findSurfaceGui(state.UIObj)
	end
	return state.SurfaceGui
end

local byGuiObject
local vectorsBySurfaceGui

local function getSurfaceGuiAdornee(surfaceGui) -- 1 equivalent call inferred from this helper
	if surfaceGui.Adornee and surfaceGui.Adornee:IsA("BasePart") then
		return surfaceGui.Adornee
	end
	if surfaceGui.Parent and surfaceGui.Parent:IsA("BasePart") then
		return surfaceGui.Parent
	end
	return nil
end

local function getSurfaceGuiCanvasSize(surfaceGui)
	local success, result = pcall(function()
		return surfaceGui.AbsoluteSize
	end)
	if success and result.X > 0 and result.Y > 0 then
		return result
	end

	local canvasSize = surfaceGui.CanvasSize
	if canvasSize.X > 0 and canvasSize.Y > 0 then
		return canvasSize
	end

	return nil
end

local function getScreenPointRay(x, y) -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return nil
	end

	local success, result = pcall(function()
		return currentCamera:ScreenPointToRay(x, y)
	end)
	if success then
		return result
	end

	return currentCamera:ViewportPointToRay(x, y)
end

local function getSurfacePoint(surfaceGui, x, y): Vector2?
	local surfaceGuiAdornee = getSurfaceGuiAdornee(surfaceGui) -- inferred equivalent call
	local surfaceGuiCanvasSize = getSurfaceGuiCanvasSize(surfaceGui)
	local screenPointRay = getScreenPointRay(x, y) -- inferred equivalent call
	if not surfaceGuiAdornee or not surfaceGuiCanvasSize or not screenPointRay then
		return nil
	end

	local size = surfaceGuiAdornee.Size
	local x2 = size.X * 0.5
	local y2 = size.Y * 0.5
	local z = size.Z * 0.5
	local face = surfaceGui.Face
	local vector3, vector3_2

	if face == Enum.NormalId.Front then
		vector3 = Vector3.new(0, 0, -1)
		vector3_2 = Vector3.new(0, 0, -z)
	elseif face == Enum.NormalId.Back then
		vector3 = Vector3.zAxis
		vector3_2 = Vector3.new(0, 0, z)
	elseif face == Enum.NormalId.Right then
		vector3 = Vector3.xAxis
		vector3_2 = Vector3.new(x2, 0, 0)
	elseif face == Enum.NormalId.Left then
		vector3 = Vector3.new(-1, 0, 0)
		vector3_2 = Vector3.new(-x2, 0, 0)
	elseif face == Enum.NormalId.Top then
		vector3 = Vector3.yAxis
		vector3_2 = Vector3.new(0, y2, 0)
	elseif face == Enum.NormalId.Bottom then
		vector3 = Vector3.new(0, -1, 0)
		vector3_2 = Vector3.new(0, -y2, 0)
	else
		return nil
	end

	local worldVector = surfaceGuiAdornee.CFrame:VectorToWorldSpace(vector3)
	local worldPoint = surfaceGuiAdornee.CFrame:PointToWorldSpace(vector3_2)
	local dot = screenPointRay.Direction:Dot(worldVector)
	if math.abs(dot) < 0.00001 then
		return nil
	end

	local ratio = (worldPoint - screenPointRay.Origin):Dot(worldVector) / dot
	if ratio < 0 then
		return nil
	end

	local localPoint = surfaceGuiAdornee.CFrame:PointToObjectSpace(
		screenPointRay.Origin + screenPointRay.Direction * ratio
	)
	local ratio2
	local ratio3

	if face == Enum.NormalId.Front then
		if math.abs(localPoint.X) > x2 + 0.001 or math.abs(localPoint.Y) > y2 + 0.001 then
			return nil
		end
		ratio2 = (x2 - localPoint.X) / size.X
		ratio3 = (y2 - localPoint.Y) / size.Y
	elseif face == Enum.NormalId.Back then
		if math.abs(localPoint.X) > x2 + 0.001 or math.abs(localPoint.Y) > y2 + 0.001 then
			return nil
		end
		ratio2 = (localPoint.X + x2) / size.X
		ratio3 = (y2 - localPoint.Y) / size.Y
	elseif face == Enum.NormalId.Right then
		if math.abs(localPoint.Z) > z + 0.001 or math.abs(localPoint.Y) > y2 + 0.001 then
			return nil
		end
		ratio2 = (z - localPoint.Z) / size.Z
		ratio3 = (y2 - localPoint.Y) / size.Y
	elseif face == Enum.NormalId.Left then
		if math.abs(localPoint.Z) > z + 0.001 or math.abs(localPoint.Y) > y2 + 0.001 then
			return nil
		end
		ratio2 = (localPoint.Z + z) / size.Z
		ratio3 = (y2 - localPoint.Y) / size.Y
	elseif face == Enum.NormalId.Top then
		if math.abs(localPoint.Z) > z + 0.001 or math.abs(localPoint.X) > x2 + 0.001 then
			return nil
		end
		ratio2 = (z - localPoint.Z) / size.Z
		ratio3 = (localPoint.X + x2) / size.X
	elseif face == Enum.NormalId.Bottom then
		if math.abs(localPoint.Z) > z + 0.001 or math.abs(localPoint.X) > x2 + 0.001 then
			return nil
		end
		ratio2 = (z - localPoint.Z) / size.Z
		ratio3 = (x2 - localPoint.X) / size.X
	end

	if not ratio2 or not ratio3 or ratio2 < 0 or ratio2 > 1 or ratio3 < 0 or ratio3 > 1 then
		return nil
	end

	return Vector2.new(ratio2 * surfaceGuiCanvasSize.X, ratio3 * surfaceGuiCanvasSize.Y)
end

local function getPointerPosition(state, vector)
	local surfaceGui = refreshSurfaceGui(state) -- inferred equivalent call
	local x = vector and vector.X or mouse.X
	local y = vector and vector.Y or mouse.Y

	if surfaceGui and surfaceGui:IsA("SurfaceGui") then
		local vector_2 = vectorsBySurfaceGui and vectorsBySurfaceGui[surfaceGui]
		if vector_2 == nil then
			vector_2 = getSurfacePoint(surfaceGui, x, y)
			if vectorsBySurfaceGui then
				vectorsBySurfaceGui[surfaceGui] = vector_2 or false
			end
		end
		if vector_2 then
			return vector_2.X, vector_2.Y
		end
		return nil, nil
	end

	return x, y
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

local function isSettingsOpen() -- 3 equivalent calls inferred from this helper
	local settingsGui = LocalPlayer.PlayerGui:FindFirstChild("SettingsGui")
	return settingsGui and settingsGui.Enabled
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
	flag = true
	uiObj.AncestryChanged:Connect(function()
		v.SurfaceGui = nil
		v.IsPartOfNotify = isPartOfNotify(uiObj)
		flag = true
	end)
	uiObj.Destroying:Connect(function()
		bindableEvent:Destroy()
		bindableEvent2:Destroy()
		bindableEvent3:Destroy()
		bindableEvent4:Destroy()
		bindableEvent5:Destroy()
		valuesByKey[uiObj] = nil
		flag = true
	end)

	return
		bindableEvent.Event,
		bindableEvent2.Event,
		bindableEvent3.Event,
		bindableEvent4.Event,
		bindableEvent5.Event,
		bindableEvent3
end

local function IsInFrame(guiObject, value, vector)
	if guiObject.Visible == true then
		local v, v2

		if value then
			v, v2 = getPointerPosition(value, vector)
		else
			v = mouse.X
			v2 = mouse.Y
		end
		if
			v
			and v2
			and v > guiObject.AbsolutePosition.X
			and v2 > guiObject.AbsolutePosition.Y
			and v < guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X
			and v2 < guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
		then
			return true
		end
		return false
	end
end

local function ParentsVisible(value) -- 6 equivalent calls inferred from this helper
	local surfaceGui = refreshSurfaceGui(value) -- inferred equivalent call
	local function visible(guiObject)
		if byGuiObject and byGuiObject[guiObject] ~= nil then
			return byGuiObject[guiObject]
		end

		local v
		if guiObject == surfaceGui then
			v = isGuiRoot(surfaceGui) and surfaceGui.Enabled -- inferred equivalent call
		else
			v = guiObject.Parent ~= nil
				and (not guiObject:IsA("GuiObject") or guiObject.Visible)
				and visible(guiObject.Parent)
		end

		if byGuiObject then
			byGuiObject[guiObject] = v
		end
		return v
	end
	return visible(value.UIObj)
end

local function checkIfNotifyAndIsApartOf(_, guiObject) -- 6 equivalent calls inferred from this helper
	local notify = LocalPlayer.PlayerGui:FindFirstChild("Notify")
	if notify then
		return valuesByKey[guiObject].IsPartOfNotify
	end
	return true
end

local function IsInClipping(uiObj, value, vector)
	return (
		not uiObj.Parent:IsA("GuiObject")
		or not uiObj.Parent.ClipsDescendants
		or IsInFrame(uiObj.Parent, value, vector)
	)
		and (not uiObj.Parent:IsA("GuiObject") or IsInClipping(uiObj.Parent, value, vector))
end

local lastX, lastY, lastCFrame
local sum = 0
local found = false
game:GetService("RunService").Heartbeat:connect(function(dt)
	local currentCamera = workspace.CurrentCamera
	local cframe = found and currentCamera and currentCamera.CFrame
	local x = mouse.X
	local y = mouse.Y
	sum += dt or 1 / 60

	if not flag and x == lastX and y == lastY and cframe == lastCFrame and sum < 0.1 then
		return
	end
	flag = false
	sum = 0
	lastX = x
	lastY = y
	lastCFrame = cframe
	local foundGuiObject
	local vector2 = Vector2.new(x, y)
	byGuiObject = {}
	vectorsBySurfaceGui = {}
	found = false
	for _, value in pairs(valuesByKey) do
		local screenGui = refreshSurfaceGui(value) -- inferred equivalent call
		if screenGui and not screenGui:IsA("ScreenGui") then
			found = true
			break
		end
	end
	for guiObject, value in pairs(valuesByKey) do
		if
			guiObject.Visible
			and ParentsVisible(value) -- inferred equivalent call
			and IsInFrame(value.UIObj, value, vector2)
			and checkIfNotifyAndIsApartOf(nil, guiObject) -- inferred equivalent call
			and (not foundGuiObject or foundGuiObject.ZIndex < guiObject.ZIndex)
			and IsInClipping(value.UIObj, value, vector2)
		then
			foundGuiObject = guiObject
		end
	end
	byGuiObject = nil
	vectorsBySurfaceGui = nil

	for k, value in pairs(valuesByKey) do
		if k ~= foundGuiObject and value.MouseIn then
			value.MouseIn = false
			value.LeaveEvent:Fire()
		end
	end
	local value = foundGuiObject and valuesByKey[foundGuiObject]
	if value and not value.MouseIn then
		value.MouseIn = true
		UISounds.Hover()
		value.EnteredEvent:Fire()
	end
end)

local function pointInObject(guiObject, pointerPosition, y) -- 3 equivalent calls inferred from this helper
	return pointerPosition
		and y
		and guiObject.AbsolutePosition.X < pointerPosition
		and guiObject.AbsolutePosition.Y < y
		and pointerPosition < guiObject.AbsolutePosition.X + guiObject.AbsoluteSize.X
		and y < guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
end

local function inputDown(input, _, vector)
	local foundGuiObject
	for guiObject, value in pairs(valuesByKey) do
		if vector then
			if
				pointInObject(guiObject, getPointerPosition(value, vector)) -- inferred equivalent call
				and value.UIObj.Visible
				and ParentsVisible(value) -- inferred equivalent call
				and checkIfNotifyAndIsApartOf(nil, guiObject) -- inferred equivalent call
				and (not foundGuiObject or foundGuiObject.ZIndex < guiObject.ZIndex)
				and IsInClipping(value.UIObj, value, vector)
			then
				if foundGuiObject then valuesByKey[foundGuiObject].MouseDownOnObj = false end
				foundGuiObject = guiObject
			else
				value.MouseDownOnObj = false
			end
		elseif
			input
			and (input.KeyCode == Enum.KeyCode.ButtonA or input.UserInputType == Enum.UserInputType.MouseButton1)
		then
			if
				value.MouseIn
				and value.UIObj.Visible
				and ParentsVisible(value) -- inferred equivalent call
				and checkIfNotifyAndIsApartOf(nil, guiObject) -- inferred equivalent call
				and (not foundGuiObject or foundGuiObject.ZIndex < guiObject.ZIndex)
				and IsInClipping(value.UIObj, value)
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
			local pointerPosition, y

			if vector then
				pointerPosition, y = getPointerPosition(value, vector)
				value.EnteredEvent:Fire()
			else
				pointerPosition, y = getPointerPosition(value)
			end
			if pointerPosition and y and not commander.Visible and not isSettingsOpen() then -- inferred equivalent call
				local vector2 = Vector2.new(pointerPosition, y)
				if vector then
					vector2 = ButtonFeedback.PointFromMouseEvent(vector.X, vector.Y) or vector2
				end
				ButtonFeedback.Ripple(value.UIObj, vector2)
				value.DownEvent:Fire(pointerPosition, y)
			end
		end
	end
end

local function inputEnded(input, vector)
	local foundGuiObject

	for guiObject, value in pairs(valuesByKey) do
		if vector then
			if
				pointInObject(guiObject, getPointerPosition(value, vector)) -- inferred equivalent call
				and value.UIObj.Visible
				and value.MouseDownOnObj == true
				and checkIfNotifyAndIsApartOf(nil, guiObject) -- inferred equivalent call
				and (not foundGuiObject or foundGuiObject.ZIndex < guiObject.ZIndex)
			then
				foundGuiObject = guiObject
			end
		elseif
			input
			and (input.KeyCode == Enum.KeyCode.ButtonA or input.UserInputType == Enum.UserInputType.MouseButton1)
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
		local pointerPosition, v

		if vector then
			pointerPosition, v = getPointerPosition(value, vector)
		else
			pointerPosition, v = getPointerPosition(value)
		end
		if not pointerPosition or not v then
			return
		end

		if vector and ParentsVisible(value) and not commander.Visible and not isSettingsOpen() then -- inferred equivalent call
			if pointInObject(value.UIObj, pointerPosition, v) then -- inferred equivalent call
				value.ClickEvent:Fire(pointerPosition, v)
			else
				value.UpEvent:Fire(pointerPosition, v)
			end
		elseif value.MouseIn and ParentsVisible(value) and not commander.Visible and not isSettingsOpen() then -- inferred equivalent call
			value.ClickEvent:Fire(pointerPosition, v)
		elseif not value.MouseIn then
			value.UpEvent:Fire(pointerPosition, v)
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
				IsInFrame(value.UIObj, value)
				and guiObject.Visible
				and ParentsVisible(value) -- inferred equivalent call
				and checkIfNotifyAndIsApartOf(nil, guiObject) -- inferred equivalent call
				and (not foundGuiObject or foundGuiObject.ZIndex < guiObject.ZIndex)
				and IsInClipping(value.UIObj, value)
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