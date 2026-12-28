local ObjectivesUI = script:WaitForChild("ObjectivesUI")
local ObjectiveList = ObjectivesUI.ObjectiveList
local Template = ObjectiveList.Template
local InnerFrame = ObjectivesUI.NewObjective.InnerFrame
local innerFrame = ObjectivesUI.ObjectiveCompleted.InnerFrame
local Markers = ObjectivesUI.Markers
local template = Markers.Template
local ImageLabel = ObjectivesUI.CheckFrame.ImageLabel
local Sounds = ObjectivesUI.Sounds
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

require(game.ReplicatedStorage.common:WaitForChild("HUDService"))

local images = {
	kill = "rbxassetid://14066162181",
	collect = "rbxassetid://14066160240",
	find = "rbxassetid://14066161325",
	move = "rbxassetid://14066155074",
	interact = "rbxassetid://14101485038",
}
local colors = {
	kill = Color3.fromRGB(255, 98, 98),
	collect = Color3.fromRGB(255, 175, 94),
	find = Color3.fromRGB(189, 172, 255),
	move = Color3.fromRGB(157, 247, 255),
	interact = Color3.fromRGB(138, 255, 130),
}

local statesByIdentifier = {}
local valuesByKey = {}

local Objectives = {}
Objectives.IsShowing = true

function Objectives:Show()
	ObjectivesUI.Enabled = true
	Objectives.IsShowing = true
end

function Objectives:Hide()
	ObjectivesUI.Enabled = false
	Objectives.IsShowing = false
end

function Objectives:AddObjective(state, identifier: string?)
	state.Identifier = identifier or HttpService:GenerateGUID(false)
	state.IsPrimary = state.IsPrimary or false
	state.Progress = if state.Progress then state.Progress else 0
	state.ObjectiveType = state.Type

	local clone = Template:Clone()
	clone.Name = state.Identifier
	clone.IsPrimaryLabel.Visible = state.IsPrimary
	clone.TextLabel.Text = state.Text

	if state.ImageID then
		clone.ImageLabel.Image = state.ImageID
	else
		clone.ImageLabel.Image = images[state.ObjectiveType]
	end

	local color
	if state.AccentColor then
		color = state.AccentColor
	elseif state.ImageID then
		color = Color3.new(1, 1, 1)
	else
		color = colors[state.ObjectiveType]
	end

	clone.ImageLabel.ImageColor3 = color
	clone.ProgressLabel.TextColor3 = color

	clone.Visible = true

	state.ListElement = clone
	state.CreationTime = os.clock()

	statesByIdentifier[state.Identifier] = state

	evaluateLayoutOrder()
	updateListItemProgress(statesByIdentifier[state.Identifier])
	showNewOrCompletedObjective(state)
	clone.Parent = ObjectiveList

	return state.Identifier
end

function Objectives:SetObjectiveText(key: string, text: string)
	local state = statesByIdentifier[key]
	if state then
		state.Text = text
		state.ListElement.TextLabel.Text = text
	end
end

function Objectives:UpdateProgress(key: string, progress: number?, progressTotal: number?)
	local state = statesByIdentifier[key]

	if state then
		if progress then
			state.Progress = progress
		end
		if progressTotal then
			state.ProgressTotal = progressTotal
		end
		updateListItemProgress(state)
	end
end

function Objectives:SetText(key: string, text: string)
	local state = statesByIdentifier[key]

	if state then
		state.Text = text
		state.ListElement.TextLabel.Text = text
	end
end

function Objectives:SetIsPrimary(key: string, flag: boolean)
	local state = statesByIdentifier[key]

	if state then
		local listElement = state.ListElement
		state.IsPrimary = flag
		listElement.IsPrimaryLabel.Visible = flag
		evaluateLayoutOrder()
	end
end

function Objectives:AddMarker(data, location, p: string?, objectiveIdentifier: string?): string
	local identifier = p or HttpService:GenerateGUID(false)

	local color
	if data.AccentColor then
		color = data.AccentColor
	elseif data.ImageID then
		color = Color3.new(1, 1, 1)
	else
		color = colors[data.ObjectiveType]
	end

	local clone = template:Clone()
	clone.Visible = true
	clone.ImageLabel.Image = data.ImageID or images[data.ObjectiveType]
	clone.ImageLabel.ImageColor3 = color
	clone.TextLabel.TextColor3 = color
	clone.TextLabel.Text = data.Text
	clone.Parent = Markers

	local v = {
		Identifier = identifier,
		ObjectiveType = data.ObjectiveType,
		Text = data.Text,
		Location = location,
		UIElement = clone,
		ObjectiveIdentifier = objectiveIdentifier,
	}

	valuesByKey[identifier] = v
	updateMarkerTextTransparency()

	return identifier
end

function Objectives:RemoveMarker(key: string)
	local value = valuesByKey[key]
	if value then
		valuesByKey[key] = nil
		updateMarkerTextTransparency()
		value.UIElement:Destroy()
	end
end

function Objectives:SetMarkerText(key: string, text: string)
	local value = valuesByKey[key]
	if value then
		value.Text = text
		value.UIElement.TextLabel.Text = text
	end
end

function Objectives:SetMarkerType(key: string, key2: string)
	local value = valuesByKey[key]
	if value then
		local uiElement = value.UIElement
		uiElement.ImageLabel.Image = images[key2]
		uiElement.ImageLabel.ImageColor3 = colors[key2]
		uiElement.TextLabel.TextColor3 = colors[key2]
	end
end

function Objectives:GetGuiList()
	return ObjectiveList
end

function evaluateLayoutOrder()
	local keys = {}

	for key in statesByIdentifier do
		table.insert(keys, key)
	end

	table.sort(keys, function(a, b): boolean
		local isPrimary = statesByIdentifier[a].IsPrimary
		local isPrimary2 = statesByIdentifier[b].IsPrimary
		local creationTime = statesByIdentifier[a].CreationTime
		local creationTime2 = statesByIdentifier[b].CreationTime
		if isPrimary == isPrimary2 then
			return creationTime < creationTime2
		elseif isPrimary then
			return true
		end
		return false
	end)

	for layoutOrder, key in keys do
		statesByIdentifier[key].ListElement.LayoutOrder = layoutOrder
	end
end

function updateListItemProgress(state)
	local _listElement = state.ListElement
	local objectiveType = state.ObjectiveType

	if state.ProgressFormat then
		state.ListElement.ProgressLabel.Text = state.ProgressFormat:format(state.Progress, state.ProgressTotal)
	elseif
		objectiveType == "kill"
		or objectiveType == "collect"
		or objectiveType == "find"
		or objectiveType == "interact"
	then
		state.ListElement.ProgressLabel.Text = ("%d/%d"):format(state.Progress, state.ProgressTotal)
	elseif objectiveType == "move" then
		state.ListElement.ProgressLabel.Text = ("%dm"):format(state.Progress)
	end
end

local list = {}
local flag = false
local foundData

local function setPopupShown(innerFrame, visible) -- 7 equivalent calls inferred from this helper
	innerFrame.Visible = visible
	if not visible then
		innerFrame.ObjectiveLabel.Text = ""
	end
end

setPopupShown(InnerFrame, false) -- inferred equivalent call
setPopupShown(innerFrame, false) -- inferred equivalent call

ImageLabel.Visible = false

function Objectives:RemoveObjective(identifier: string, flag: boolean)
	local state = statesByIdentifier[identifier]
	if not state then
		return
	end

	statesByIdentifier[identifier] = nil
	local listElement = state.ListElement
	if flag and state.CompletionProgress ~= nil then
		state.Progress = state.CompletionProgress
		updateListItemProgress(state)

		RunService.PreRender:Once(function()
			task.delay(0.5, function()
				listElement:Destroy()
			end)
		end)
	else
		listElement:Destroy()
	end
	if flag then
		showNewOrCompletedObjective(state, true)
		return
	end

	for i = #list, 1, -1 do
		local item = list[i]
		if item.Identifier == identifier and not item.IsCompleted then
			table.remove(list, i)
		end
	end
	if foundData and foundData.Identifier == identifier then
		foundData.Cancelled = true
		setPopupShown(InnerFrame, false) -- inferred equivalent call
		InnerFrame:TweenPosition(
			UDim2.fromScale(0, -1),
			Enum.EasingDirection.Out,
			Enum.EasingStyle.Quad,
			0,
			true
		)
	end
end

local function waitForObjectivePopup(data)
	if data.IsCompleted and not data.AnnouncementGroup then
		task.wait(3)
		return
	end
	local startTime = os.clock()
	while not data.Cancelled and os.clock() - startTime < 3 do
		task.wait(0.05)
		if data.AnnouncementGroup and os.clock() - startTime >= 0.6 then
			for _, item in list do
				if item.AnnouncementGroup == data.AnnouncementGroup then
					return
				end
			end
		end
	end
end

function showNewOrCompletedObjective(state, isCompleted: boolean?)
	if state.ShowAnnouncements == false then
		return
	end

	local accentColor
	if state.AccentColor then
		accentColor = state.AccentColor
	elseif state.ImageID then
		accentColor = Color3.new(1, 1, 1)
	else
		accentColor = colors[state.ObjectiveType]
	end

	if state.AnnouncementGroup then
		for i = #list, 1, -1 do
			local item = list[i]
			if
				item.AnnouncementGroup == state.AnnouncementGroup
				and (
					item.IsCompleted == (isCompleted or false)
					or isCompleted and item.Identifier == state.Identifier
				)
			then
				table.remove(list, i)
			end
		end
	end
	table.insert(list, {
		AnnouncementGroup = state.AnnouncementGroup,
		Identifier = state.Identifier,
		Text = state.Text,
		ImageID = state.ImageID or images[state.ObjectiveType],
		AccentColor = accentColor,
		IsCompleted = isCompleted or false,
		NewSoundId = state.NewSoundId,
		CompleteSoundId = state.CompleteSoundId,
	})

	if not flag then
		flag = true

		task.defer(function()
			while #list > 0 do
				local data = table.remove(list, 1)

				if data.IsCompleted then
					if data.CompleteSoundId then
						local sound = Instance.new("Sound", innerFrame)
						sound.SoundId = data.CompleteSoundId
						sound.Volume = 1
						sound:Play()
						sound.Ended:Connect(function() sound:Destroy() end)
					else
						Sounds.ObjectiveCompleted:Play()
					end
					setPopupShown(innerFrame, true) -- inferred equivalent call
					ImageLabel.Visible = true
					innerFrame.ObjectiveLabel.Text = data.Text
					innerFrame.ImageLabel.Image = data.ImageID
					innerFrame.ImageLabel.ImageColor3 = data.AccentColor
					innerFrame:TweenPosition(
						UDim2.fromScale(0, 0),
						Enum.EasingDirection.Out,
						Enum.EasingStyle.Quad,
						0.2,
						true
					)
					ImageLabel:TweenPosition(
						UDim2.fromScale(0, 0),
						Enum.EasingDirection.Out,
						Enum.EasingStyle.Quad,
						0.2,
						true
					)
					waitForObjectivePopup(data)
					innerFrame:TweenPosition(
						UDim2.fromScale(0, -1),
						Enum.EasingDirection.Out,
						Enum.EasingStyle.Quad,
						0.2,
						true
					)
					ImageLabel:TweenPosition(
						UDim2.fromScale(0, -1),
						Enum.EasingDirection.Out,
						Enum.EasingStyle.Quad,
						0.2,
						true
					)
					task.wait(0.25)
					setPopupShown(innerFrame, false) -- inferred equivalent call
					ImageLabel.Visible = false
				else
					foundData = data
					if data.NewSoundId then
						local sound = Instance.new("Sound", InnerFrame)
						sound.SoundId = data.NewSoundId
						sound.Volume = 1
						sound:Play()
						sound.Ended:Connect(function() sound:Destroy() end)
					else
						Sounds.NewObjective:Play()
					end
					setPopupShown(InnerFrame, true) -- inferred equivalent call
					InnerFrame.ObjectiveLabel.Text = data.Text
					InnerFrame.ImageLabel.Image = data.ImageID
					InnerFrame.ImageLabel.ImageColor3 = data.AccentColor
					InnerFrame:TweenPosition(
						UDim2.fromScale(0, 0),
						Enum.EasingDirection.Out,
						Enum.EasingStyle.Quad,
						0.2,
						true
					)
					waitForObjectivePopup(data)
					if not data.Cancelled then
						InnerFrame:TweenPosition(
							UDim2.fromScale(0, -1),
							Enum.EasingDirection.Out,
							Enum.EasingStyle.Quad,
							0.2,
							true
						)
						task.wait(0.25)
					end
					setPopupShown(InnerFrame, false) -- inferred equivalent call
					foundData = nil
				end
			end

			flag = false
		end)
	end
end

function updateMarkerFormat(uiElement, visible: boolean)
	uiElement.ArrowLabel.Visible = not visible
	uiElement.ImageLabel.AnchorPoint = if visible then Vector2.new(0.5, 1) else Vector2.new(0.5, 0.5)
	uiElement.ImageLabel.Position = UDim2.new(0.5, 0, if visible then -0.5 else 0.5, 0)
	uiElement.ImageTransparency = if visible then 0 else 1
	uiElement.TextLabel.Visible = visible
end

function updateMarkerArrow(p, vector2: Vector2)
	local vector2_2 = Vector2.new(ObjectivesUI.AbsoluteSize.X * 0.5, ObjectivesUI.AbsoluteSize.Y * 0.5)
	local vector = vector2 - vector2_2
	local radians = math.atan2(vector.Y, vector.X)
	p.ArrowLabel.Rotation = math.deg(radians)
end

function clampScreenPosition(vector: Vector2, p: number): (Vector2, boolean)
	local x = ObjectivesUI.AbsoluteSize.X - p * 2
	local y = ObjectivesUI.AbsoluteSize.Y - p * 2
	local vector2 = Vector2.new(ObjectivesUI.AbsoluteSize.X * 0.5, ObjectivesUI.AbsoluteSize.Y * 0.5)
	local vector_2 = vector - vector2

	local x2, y2 = vector.X, vector.Y
	if x2 < p or y2 < p or x2 > x + p or y2 > y + p then
		local v = math.sqrt(x * 0.5 * (x * 0.5) + y * 0.5 * (y * 0.5))

		local angle = math.atan2(vector_2.Y, vector_2.X)
		x2 = math.cos(angle) * v
		y2 = math.sin(angle) * v

		if x2 > x * 0.5 then
			local ratio = x * 0.5 / x2
			x2 *= ratio
			y2 *= ratio
		elseif x2 < -x * 0.5 then
			local ratio = -x * 0.5 / x2
			x2 *= ratio
			y2 *= ratio
		end
		if y2 > y * 0.5 then
			local ratio = y * 0.5 / y2
			x2 *= ratio
			y2 *= ratio
		elseif y2 < -y * 0.5 then
			local ratio = -y * 0.5 / y2
			x2 *= ratio
			y2 *= ratio
		end

		x2 += (x + p * 2) * 0.5
		y2 += (y + p * 2) * 0.5
	end

	return Vector2.new(x2, y2), x2 ~= vector.X or y2 ~= vector.Y
end

function updateMarkerTextTransparency()
	local valuesByKey2 = {}

	for _, value in valuesByKey do
		if not valuesByKey2[value.ObjectiveType] then
			valuesByKey2[value.ObjectiveType] = {}
		end
		table.insert(valuesByKey2[value.ObjectiveType], value)
	end

	for _, value in valuesByKey2 do
		local entries = {}

		for _, v in value do
			local objectiveIdentifier = v.ObjectiveIdentifier or ""
			if not entries[objectiveIdentifier] then
				entries[objectiveIdentifier] = {}
			end
			table.insert(entries[objectiveIdentifier], v)
		end

		for _, entry in entries do
			for _, v in entry do
				v.UIElement.TextLabel.TextTransparency = if #entries > 1 then 0 else 1
			end
		end
	end
end

for _, guiObject in {
	Template.TextLabel,
	Template.ProgressLabel,
	template.TextLabel,
	InnerFrame.ObjectiveLabel,
	innerFrame.ObjectiveLabel,
} do
	guiObject.Text = ""
end
ObjectivesUI.Parent = game.Players.LocalPlayer.PlayerGui

task.defer(function()
	RunService.RenderStepped:Connect(function()
		for _, value in valuesByKey do
			local worldPoint

			if typeof(value.Location) == "Instance" then
				worldPoint = value.Location.Position
			elseif typeof(value.Location) == "Vector3" then
				worldPoint = value.Location
			end

			if worldPoint then
				local uiElement = value.UIElement
				local screenPoint = workspace.CurrentCamera:WorldToScreenPoint(worldPoint)
				local vector2 = Vector2.new(screenPoint.X, screenPoint.Y)
				local z = screenPoint.Z

				local vector2_2 = Vector2.new(ObjectivesUI.AbsoluteSize.X * 0.5, ObjectivesUI.AbsoluteSize.Y * 0.5)
				local vector = vector2 - vector2_2

				if z < 0 then
				end

				local clampedScreenPosition, v

				if z > 0 then
					clampedScreenPosition, v = clampScreenPosition(vector2, value.UIElement.AbsoluteSize.X * 5)
				else
					clampedScreenPosition, v = clampScreenPosition(
						vector2_2 - vector * 1000,
						value.UIElement.AbsoluteSize.X * 5
					)
					vector = clampedScreenPosition - vector2_2
				end

				updateMarkerFormat(value.UIElement, not v)
				value.UIElement.Position = UDim2.new(0, clampedScreenPosition.X, 0, clampedScreenPosition.Y)

				if v then
					local radians = math.atan2(vector.Y, vector.X)
					uiElement.ArrowLabel.Rotation = math.deg(radians)
				end
			end
		end
	end)
end)

return Objectives