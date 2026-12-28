local LeaderboardDropdownMenu = {}

local object = setmetatable({}, { __mode = "k" })

local function prettify(text): (string, number) -- 3 equivalent calls inferred from this helper
	local text2 = text:gsub("(%l)(%u)", "%1 %2")
	return text2:gsub("^%l", string.upper)
end

function LeaderboardDropdownMenu.Init(button, list, saved, callback)
	assert(typeof(list) == "table" and #list > 0, "Need at least one option")

	local currentText = saved and table.find(list, saved) and saved or list[1]
	local options = button:FindFirstChild("Options")
	assert(options, "DropdownMenu: no child named 'OptionsFrame' under " .. button:GetFullName())

	if object[button] then
		object[button]:Disconnect()
		object[button] = nil
	end

	button.TextLabel.Text = prettify(currentText) -- inferred equivalent call
	callback(currentText)

	local uiListLayout = options:FindFirstChildOfClass("UIListLayout")

	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, 0)

	for _, button2 in ipairs(options:GetChildren()) do
		if button2:IsA("TextButton") then button2:Destroy() end
	end

	local function optionButtonSelected(parent)
		local imageLabel = Instance.new("ImageLabel", parent)
		imageLabel.BackgroundTransparency = 1
		imageLabel.AnchorPoint = Vector2.new(0, 0.5)
		imageLabel.Size = UDim2.new(0.5, 0, 0.5, 0)
		imageLabel.Position = UDim2.new(0.85, 0, 0.5, 0)
		imageLabel.ZIndex = 55
		imageLabel.Image = "http://www.roblox.com/asset/?id=11242915823"
		imageLabel.ImageColor3 = Color3.fromRGB(255, 255, 255)

		local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint", imageLabel)
		uiAspectRatioConstraint.AspectRatio = 1

		parent.BackgroundColor3 = Color3.fromRGB(60, 80, 99)

		for _, button in options:GetChildren() do
			if
				button:IsA("TextButton")
				and button ~= parent
				and button.BackgroundColor3 == Color3.fromRGB(60, 80, 99)
			then
				for _, descendant in button:GetDescendants() do
					descendant:Destroy()
				end
				button.BackgroundColor3 = Color3.fromRGB(40, 59, 77)
			end
		end
	end

	for layoutOrder, text in ipairs(list) do
		local textButton = Instance.new("TextButton")
		textButton.Name = "Option_" .. text
		textButton.Text = prettify(text) -- inferred equivalent call
		textButton.Size = UDim2.new(1, 0, 0, button.AbsoluteSize.Y)
		textButton.BackgroundColor3 = Color3.fromRGB(40, 59, 77)
		textButton.BorderSizePixel = 0
		textButton.ZIndex = 60
		textButton.TextColor3 = Color3.fromRGB(255, 255, 255)
		textButton.TextSize = 14
		textButton.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular)
		textButton.TextScaled = false
		textButton.LayoutOrder = layoutOrder
		textButton.Parent = options

		if text == currentText then
			optionButtonSelected(textButton, options)
		end

		textButton.MouseButton1Click:Connect(function()
			currentText = text
			optionButtonSelected(textButton, options)
			button.TextLabel.Text = prettify(text) -- inferred equivalent call
			options.Visible = false
			callback(text)
		end)
	end

	options.Size = UDim2.new(1, 0, 0, button.AbsoluteSize.Y * #list)

	object[button] = button.MouseButton1Click:Connect(function()
		options.Visible = not options.Visible
	end)
end

return LeaderboardDropdownMenu