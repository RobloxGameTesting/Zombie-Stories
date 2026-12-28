-- 4 of 11 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there; others: UpdateContainerSize, UpdatePosition, Show, refit, the main chunk and 2 more

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local TouchLayout = require(script.Parent:WaitForChild("TouchLayout"))

return function(p)
	local AutoComplete = {
		Items = {},
		ItemOptions = {},
		SelectedItem = 0,
	}

	local Util = p.Util

	local Gui = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Cmdr"):WaitForChild("Autocomplete")
	local AutoItem = Gui:WaitForChild("TextButton")
	local Title = Gui:WaitForChild("Title")
	local Description = Gui:WaitForChild("Description")
	local entry = Gui.Parent:WaitForChild("Frame"):WaitForChild("Entry")
	AutoItem.Parent = nil

	if TouchLayout.IsTouch then
		AutoItem.Size = UDim2.new(AutoItem.Size.X.Scale, AutoItem.Size.X.Offset, 0, TouchLayout.SUGGESTION_HEIGHT)
		AutoItem.Typed.TextSize = TouchLayout.TEXT_SIZE
		AutoItem.Suggest.TextSize = TouchLayout.TEXT_SIZE
	end

	local defaultBarThickness = Gui.ScrollBarThickness
	local x = 0

	local function SetText(obj, textObj, text, sizeFromContents) -- 2 equivalent calls inferred from this helper
		obj.Visible = text ~= nil
		textObj.Text = text or ""

		if sizeFromContents then
			textObj.Size = UDim2.new(
				0,
				Util.GetTextSize(text or "", textObj, Vector2.new(1000, 1000), 1, 0).X,
				obj.Size.Y.Scale,
				obj.Size.Y.Offset
			)
		end
	end

	local function UpdateContainerSize()
		local keyboardTop = TouchLayout.GetKeyboardTop(entry.TextBox) or Gui.Parent.AbsoluteSize.Y
		Gui.Size = UDim2.new(
			0,
			math.max(Title.Field.TextBounds.X + Title.Field.Type.TextBounds.X, Gui.Size.X.Offset),
			0,
			math.max(0, math.min(Gui.UIListLayout.AbsoluteContentSize.Y, keyboardTop - Gui.AbsolutePosition.Y - 10))
		)
	end

	local function UpdatePosition()
		local xOffset = x
		if TouchLayout.IsTouch then
			xOffset = math.max(0, math.min(xOffset, Gui.Parent.AbsoluteSize.X - Gui.Size.X.Offset - 10))
		end
		Gui.Position = UDim2.new(0, xOffset, 0, entry.TextBox.AbsolutePosition.Y + entry.TextBox.AbsoluteSize.Y + 10)
	end

	local function UpdateInfoDisplay(options)
		SetText(Title, Title.Field, options.name, true)

		SetText( -- inferred equivalent call
			Title.Field.Type,
			Title.Field.Type,
			options.type and ": " .. options.type:sub(1, 1):upper() .. options.type:sub(2)
		)

		SetText(Description, Description.Label, options.description) -- inferred equivalent call

		Description.Label.TextColor3 = options.invalid and Color3.fromRGB(255, 73, 73) or Color3.fromRGB(255, 255, 255)
		Description.Size = UDim2.new(1, 0, 0, 40)

		while not Description.Label.TextFits do
			Description.Size += UDim2.new(0, 0, 0, 2)

			if Description.Size.Y.Offset > 500 then
				break
			end
		end

		task.wait()
		Gui.UIListLayout:ApplyLayout()
		UpdateContainerSize()
		Gui.ScrollBarThickness = defaultBarThickness
	end

	function AutoComplete:Show(items, options)
		options = options or {}

		for _, item in pairs(self.Items) do
			if item.gui then
				item.gui:Destroy()
			end
		end

		self.SelectedItem = 1
		self.Items = items
		self.Prefix = options.prefix or ""
		self.LastItem = options.isLast or false
		self.Command = options.command
		self.Arg = options.arg
		self.NumArgs = options.numArgs
		self.IsPartial = options.isPartial

		local maxValue = 200

		Gui.ScrollBarThickness = 0

		for selectedItem, item in pairs(self.Items) do
			local entry2 = item[1]
			local text = item[2]

			local autoItemClone = AutoItem:Clone()
			autoItemClone.Name = entry2 .. text
			autoItemClone.BackgroundTransparency = if selectedItem == self.SelectedItem then 0.5 else 1

			local start, finish = string.find(text:lower(), entry2:lower(), 1, true)
			autoItemClone.Typed.Text = string.rep(" ", start - 1) .. entry2
			autoItemClone.Suggest.Text = string.sub(text, 0, start - 1) .. string.rep(" ", #entry2)
				.. string.sub(text, finish + 1)

			autoItemClone.Parent = Gui
			autoItemClone.LayoutOrder = selectedItem

			if TouchLayout.IsTouch then
				autoItemClone.Activated:Connect(function()
					self.SelectedItem = selectedItem
					if self.OnItemActivated then
						self.OnItemActivated()
					end
				end)
			end

			local v = math.max(autoItemClone.Typed.TextBounds.X, autoItemClone.Suggest.TextBounds.X) + 20
			if v > maxValue then
				maxValue = v
			end

			item.gui = autoItemClone
		end

		Gui.UIListLayout:ApplyLayout()

		local text = entry.TextBox.Text
		local list = Util.SplitString(text)
		if text:sub(#text, #text) == " " and not options.at then
			list[#list + 1] = "e"
		end
		table.remove(list, #list)

		local halfTextSize = entry.TextBox.TextSize / 2
		local product = (options.at and options.at or #table.concat(list, " ") + 1) * halfTextSize

		x = entry.TextBox.AbsolutePosition.X - 10 + product
		Gui.Size = UDim2.new(0, maxValue, 0, Gui.UIListLayout.AbsoluteContentSize.Y)
		UpdatePosition()
		Gui.Visible = true

		UpdateInfoDisplay(self.Items[1] and self.Items[1].options or options)
	end

	function AutoComplete:GetSelectedItem()
		if Gui.Visible == false then
			return nil
		end

		return AutoComplete.Items[AutoComplete.SelectedItem]
	end

	function AutoComplete:Hide()
		Gui.Visible = false
	end

	function AutoComplete:IsVisible()
		return Gui.Visible
	end

	function AutoComplete:Select(delta)
		if not Gui.Visible then
			return
		end

		self.SelectedItem += delta

		if self.SelectedItem > #self.Items then
			self.SelectedItem = 1
		elseif self.SelectedItem < 1 then
			self.SelectedItem = #self.Items
		end

		for selectedItem, item in pairs(self.Items) do
			item.gui.BackgroundTransparency = if selectedItem == self.SelectedItem then 0.5 else 1
		end

		Gui.CanvasPosition = Vector2.new(
			0,
			math.max(
				0,
				Title.Size.Y.Offset
					+ Description.Size.Y.Offset
					+ self.SelectedItem * AutoItem.Size.Y.Offset
					- Gui.Size.Y.Offset
			)
		)

		if self.Items[self.SelectedItem] and self.Items[self.SelectedItem].options then
			UpdateInfoDisplay(self.Items[self.SelectedItem].options or {})
		end
	end

	Gui.Parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateContainerSize)

	if TouchLayout.IsTouch then
		local function refit()
			if Gui.Visible then
				UpdatePosition()
				UpdateContainerSize()
			end
		end
		entry.TextBox:GetPropertyChangedSignal("AbsolutePosition"):Connect(refit)
		TouchLayout.OnKeyboardChanged(entry.TextBox, function()
			task.defer(refit)
		end)
	end

	return AutoComplete
end