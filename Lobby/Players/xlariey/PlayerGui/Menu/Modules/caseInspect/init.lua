local CrateHandler = require(game.ReplicatedStorage.common:WaitForChild("CrateHandler"))

local function initInspect(
	instance,
	p,
	callback,
	p2,
	layoutOrders,
	data,
	callback2,
	callback3,
	callback4,
	callback5,
	callback6
)
	local scrollingFrame = instance:WaitForChild("CasePreview")
		:WaitForChild("SelectItem")
		:WaitForChild("ScrollingFrame")
	local uiGridLayout = scrollingFrame:WaitForChild("UIGridLayout")
	local casePreview = instance.CasePreview
	local v
	local function updateItemsCanvasSize() -- 1 equivalent call inferred from this helper
		scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, uiGridLayout.AbsoluteContentSize.Y + 12)
	end
	uiGridLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateItemsCanvasSize)

	local function finishCloseCallback() -- 1 equivalent call inferred from this helper
		local callback = v
		v = nil
		if callback then
			task.defer(callback)
		end
	end

	local headerContainer = casePreview:FindFirstChild("HeaderContainer")
	if not headerContainer then
		headerContainer = Instance.new("Frame")
		headerContainer.Name = "HeaderContainer"
		headerContainer.AnchorPoint = Vector2.new(0.5, 0)
		headerContainer.Position = UDim2.new(0.5, 0, 0, 20)
		headerContainer.Size = UDim2.new(0.9, 0, 0, 40)
		headerContainer.BackgroundTransparency = 1
		headerContainer.Active = false
		headerContainer.ZIndex = 35
		headerContainer.Parent = casePreview
		headerContainer.Visible = false
	end

	local probabilityRow = headerContainer:FindFirstChild("ProbabilityRow")
	if not probabilityRow then
		probabilityRow = Instance.new("Frame")
		probabilityRow.Name = "ProbabilityRow"
		probabilityRow.BackgroundTransparency = 1
		probabilityRow.Size = UDim2.new(1, 0, 0, 22)
		probabilityRow.Position = UDim2.new(0.5, 0, 0, 0)
		probabilityRow.AnchorPoint = Vector2.new(0.5, 0)
		probabilityRow.ZIndex = 36
		probabilityRow.Parent = headerContainer

		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.FillDirection = Enum.FillDirection.Horizontal
		uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout.Padding = UDim.new(0, 12)
		uiListLayout.Parent = probabilityRow
	end

	local function updateProbabilityRow(probabilityTable) -- 2 equivalent calls inferred from this helper
		for _, label in pairs(probabilityRow:GetChildren()) do
			if label:IsA("TextLabel") then
				label:Destroy()
			end
		end

		if not probabilityTable then
			probabilityRow.Visible = false
			return
		end

		probabilityRow.Visible = true

		local list = { "Typical", "Unique", "Rare", "Mythical", "Exclusive", "Outfit" }
		local layoutOrders = {}
		for layoutOrder, item in ipairs(list) do
			layoutOrders[item] = layoutOrder
		end

		local flag = false

		for _, item in ipairs(list) do
			local probability = probabilityTable[item]
			if probability and probability > 0 then
				flag = true
				local textLabel = Instance.new("TextLabel")
				textLabel.Name = item .. "Label"
				textLabel.BackgroundTransparency = 1
				textLabel.Font = Enum.Font.GothamSemibold
				textLabel.TextScaled = true
				textLabel.Text = string.format("%d%% %s", probability, item)
				textLabel.TextColor3 = data.RarityColors[item] and data.RarityColors[item].Main
					or Color3.fromRGB(220, 220, 220)
				textLabel.ZIndex = 37
				textLabel.Size = UDim2.new(0, 0, 1, 0)
				textLabel.AutomaticSize = Enum.AutomaticSize.X
				textLabel.LayoutOrder = layoutOrders[item] or 999
				textLabel.Parent = probabilityRow
			end
		end

		if not flag then
			probabilityRow.Visible = false
		end
	end

	for _, guiObject in pairs(instance.CasePreview:GetDescendants()) do
		if guiObject:IsA("GuiObject") then
			guiObject.ZIndex += 19
		end
	end

	casePreview:GetPropertyChangedSignal("Visible"):Connect(function()
		require(game:GetService("ReplicatedStorage").common.ProximityPromptZS).SetInteractionSuppressed(
			"LobbyCaseInspect",
			casePreview.Visible
		)
		if not casePreview.Visible then
			_G.PromptActive = false
			finishCloseCallback() -- inferred equivalent call
		end
	end)

	p.MouseEnterLeaveEvent(scrollingFrame.Parent)

	local template = scrollingFrame:WaitForChild("Template")
	template.Parent = script

	local back = scrollingFrame.Parent:WaitForChild("Back")
	local result = callback(back)
	local function closeInspect()
		if not casePreview.Visible then
			return
		end
		p2.button:Play()
		casePreview.Visible = false

		_G.PromptActive = false
		for _, image in pairs(scrollingFrame:GetChildren()) do
			if image:IsA("ImageLabel") then
				image:Destroy()
			end
		end
	end
	result:Connect(closeInspect)

	back.Active = true
	local nativeActivation = Instance.new("TextButton")
	nativeActivation.Name = "NativeActivation"
	nativeActivation.Size = UDim2.fromScale(1, 1)
	nativeActivation.BackgroundTransparency = 1
	nativeActivation.Text = ""
	nativeActivation.AutoButtonColor = false
	nativeActivation.Active = true
	nativeActivation.Selectable = true
	nativeActivation.ZIndex = back.ZIndex + 1
	nativeActivation.Parent = back
	nativeActivation.Activated:Connect(closeInspect)

	local settings = scrollingFrame.Parent.Parent:WaitForChild("Settings")
	local flag = false

	local openInspect

	local result2 = callback(settings:WaitForChild("Button"):WaitForChild("Other"))
	result2:connect(function()
		p2.button:Play()
		if flag then
			flag = false
			settings:TweenPosition(UDim2.new(0.95, 0, 0.91, 0), "Out", "Quad", 0.3, true)
		else
			flag = true
			settings:TweenPosition(UDim2.new(0.95, 0, 0.1, 0), "Out", "Quad", 0.3, true)
		end
	end)
	local result3 = callback(settings:WaitForChild("Close"))
	result3:connect(function()
		p2.button:Play()
		flag = false
		settings:TweenPosition(UDim2.new(0.95, 0, 0.91, 0), "Out", "Quad", 0.3, true)
	end)
	local clones = {}

	local othersTemplate = settings:WaitForChild("Frame"):WaitForChild("Others"):WaitForChild("Template")
	othersTemplate.Parent = script
	for text, layoutOrder in pairs(layoutOrders) do
		if text ~= "Gamepass" and text ~= "Outfit" then
			local clone = othersTemplate:Clone()
			clone.LayoutOrder = layoutOrder
			clone.NameLabel.TextColor3 = data.RarityColors[text].Main
			clone.NameLabel.Text = text
			clone.ImageColor3 = data.RarityColors[text].Main
			clone:WaitForChild("Fill").ImageColor3 = data.RarityColors[text].Back

			if text == "Stock" then
				clone.NameLabel.Text = "All"
			end

			local result4 = callback(clone)
			result4:connect(function()
				p2.button:Play()
				flag = false
				settings:TweenPosition(UDim2.new(0.95, 0, 0.91, 0), "Out", "Quad", 0.3, true)
				openInspect(nil, text == "Stock" and "All" or text)
			end)

			clone.Parent = settings.Frame.Others
			clones[text] = clone
		end
	end

	local v2
	function openInspect(p, kind, list, flag, p3)
		if p3 ~= nil then
			v = p3
		end
		for _, image in pairs(scrollingFrame:GetChildren()) do
			if image:IsA("ImageLabel") then
				image:Destroy()
			end
		end

		local v3 = p or v2
		local lootBox = v3 and data.LootBoxes[v3]
		local slot = lootBox and lootBox.Slot or v3

		local flag2 = list ~= nil
		local set
		if lootBox and lootBox.ProbabilityTable then
			set = {}
			for k, probability in pairs(lootBox.ProbabilityTable) do
				if probability and probability > 0 then
					set[k] = true
				end
			end
		end

		if flag2 then
			headerContainer.Visible = false
			updateProbabilityRow() -- inferred equivalent call
		elseif lootBox then
			headerContainer.Visible = true
			updateProbabilityRow(lootBox.ProbabilityTable or data.probabilityTable)
		else
			if v3 then
				headerContainer.Visible = true
			else
				headerContainer.Visible = false
			end
			updateProbabilityRow() -- inferred equivalent call
		end

		if v3 then
			v2 = v3
		end

		if list then
			instance.CasePreview.Settings.Visible = false
		else
			instance.CasePreview.Settings.Visible = true
			list = {}

			if slot == "Outfit" then
				kind = "All"
				settings.Visible = false
			else
				settings.Visible = true
				if set then
					for k, clone in pairs(clones) do
						if clone then
							if k == "Stock" then
								clone.Visible = true
							else
								clone.Visible = set[k] or false
							end
						end
					end
				else
					for _, clone in pairs(clones) do
						if clone then
							clone.Visible = true
						end
					end
				end
			end

			local function addItemsToList(list2)
				for _, item in ipairs(list2) do
					local item2 = data.List[item]
					if not item2 then
						warn(
							"caseInspect addItemsToList: Item with ID '" .. tostring(item)
								.. "' not found in Items.List"
						)
					elseif not set or kind ~= "All" or set[item2.Rarity] then
						table.insert(list, item)
					end
				end
			end

			if slot then
				local found = "Typical"
				if lootBox then
					local probabilityTable = lootBox.ProbabilityTable or data.probabilityTable
					for _, v4 in ipairs({ "Typical", "Unique", "Rare", "Mythical", "Exclusive" }) do
						local probability = probabilityTable and probabilityTable[v4]
						if probability and probability > 0 then
							found = v4
							break
						end
					end
				end
				addItemsToList(CrateHandler.GetItemsByRarity(v3, kind or found))
			end
		end

		local byName = {}

		for _, item in pairs(list) do
			local entry
			if flag then
				entry = item[2]
				item = item[1]
			end

			local item2 = data.List[item]
			if not item2 then
				warn("caseInspect: Item with ID '" .. tostring(item) .. "' not found in Items.List")
			else
				local clone = template:Clone()
				local rarity = item2.Rarity
				local flag3
				clone.Name = item2.Name
				clone:WaitForChild("NameLabel").Text = item2.Name
				clone.NameLabel.TextColor3 = data.RarityColors[rarity].Main
				clone.ImageColor3 = data.RarityColors[rarity].Main
				clone:WaitForChild("Fill").ImageColor3 = data.RarityColors[rarity].Back
				clone.LayoutOrder = layoutOrders[rarity] or 99

				if byName[clone.Name] or scrollingFrame:FindFirstChild(item2.Name) then
					flag3 = true
					if not byName[clone.Name] then
						byName[clone.Name] = { scrollingFrame[item2.Name], 1 }
					end
					byName[clone.Name][2] = byName[clone.Name][2] + 1
				end

				clone.Parent = scrollingFrame

				local _, fn = callback6(item, clone:WaitForChild("ViewportFrame"))
				fn(CFrame.Angles(0, math.rad(90), 0))
				if tonumber(item) >= 4000 then
					fn(CFrame.Angles(0, math.pi, 0))
				end

				local v4, _, v5, v6 = callback(clone)

				v4:connect(function()
					callback2(item, entry)
				end)

				local result
				v5:Connect(function()
					callback3(item)
					result = callback4()
				end)
				v6:Connect(function()
					callback5(result)
				end)

				if flag3 then
					clone:Destroy()
					byName[clone.Name][1]:WaitForChild("Duplicates").Text = "x" .. byName[clone.Name][2]
				end
			end
		end

		updateItemsCanvasSize() -- inferred equivalent call
	end

	return openInspect
end

return initInspect