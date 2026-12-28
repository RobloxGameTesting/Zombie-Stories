local AttachmentText = require(game.ReplicatedStorage.common.RichText.AttachmentText)
local ScrollBar = require(game.ReplicatedStorage.common.ScrollBar)
local ProsConsLayout = {}
ProsConsLayout.__index = ProsConsLayout

function ProsConsLayout.new(panel, template, screen)
	local self = setmetatable({
		_panel = panel,
		_template = template,
		_screen = screen,
		_columns = {},
		_connections = {},
		_data = {},
		_textSize = 14,
	}, ProsConsLayout)

	for _, childName in ipairs({ "Pros", "Cons" }) do
		local child = panel:FindFirstChild(childName)
		local header = child:FindFirstChild("Header")
		header.Size = UDim2.new(1, 0, 0, 24)
		child:FindFirstChild("List"):Destroy()
		local list = Instance.new("ScrollingFrame")
		list.Name = "List"
		list.BackgroundTransparency, list.BorderSizePixel = 1, 0
		list.Position = UDim2.fromOffset(6, 30)
		list.Size = UDim2.new(1, -12, 1, -36)
		list.CanvasSize = UDim2.fromOffset(0, 0)
		list.AutomaticCanvasSize = Enum.AutomaticSize.None
		list.ScrollingDirection = Enum.ScrollingDirection.Y
		list.ScrollBarThickness = 0
		list.ClipsDescendants, list.Active = true, true
		list.ZIndex = child.ZIndex + 1
		list.Parent = child

		local scrollbar = Instance.new("Frame")
		scrollbar.Name, scrollbar.AnchorPoint = "Scrollbar", Vector2.new(1, 0)
		scrollbar.BackgroundColor3, scrollbar.BackgroundTransparency = Color3.new(0, 0, 0), 0.7
		scrollbar.BorderSizePixel, scrollbar.Visible = 0, false
		scrollbar.Position = UDim2.new(1, -6, 0, 30)
		scrollbar.Size = UDim2.new(0, 4, 1, -36)
		scrollbar.ZIndex = list.ZIndex
		local scrollButton = Instance.new("ImageButton")
		scrollButton.Name, scrollButton.AnchorPoint = "ScrollButton", Vector2.new(0.5, 0)
		scrollButton.BackgroundColor3, scrollButton.BorderSizePixel = Color3.new(1, 1, 1), 0
		scrollButton.AutoButtonColor, scrollButton.Position = false, UDim2.fromScale(0.5, 0)
		local udim = UDim2.fromScale(1, 1)
		local zIndex = scrollbar.ZIndex + 1
		scrollButton.Size = udim
		scrollButton.ZIndex = zIndex
		scrollButton.Parent = scrollbar
		scrollbar.Parent = child
		local scrollBar = ScrollBar.new(scrollbar, list, "Y")
		local rows = Instance.new("Frame")
		rows.Name, rows.BackgroundTransparency, rows.BorderSizePixel = "Rows", 1, 0

		rows.Size, rows.AutomaticSize = UDim2.new(1, -8, 0, 0), Enum.AutomaticSize.Y
		rows.ZIndex = list.ZIndex
		rows.Parent = list
		local uiListLayout = Instance.new("UIListLayout")
		local layoutOrder = Enum.SortOrder.LayoutOrder
		local udim_2 = UDim.new(0, 4)
		uiListLayout.SortOrder = layoutOrder
		uiListLayout.Padding = udim_2
		uiListLayout.Parent = rows
		table.insert(self._columns, {
			Name = childName,
			Header = header,
			List = list,
			Rows = rows,
			Flow = uiListLayout,
			Track = scrollbar,
			ScrollBar = scrollBar,
		})
		table.insert(
			self._connections,
			uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				self:_schedule()
			end)
		)
	end

	for _, v in ipairs({
		{ screen, "AbsoluteSize" },
		{ panel, "AbsolutePosition" },
		{ panel, "Visible" },
		{ screen:FindFirstChild("Header"), "AbsoluteSize" },
		{ screen:FindFirstChild("Header"), "AbsolutePosition" },
	}) do
		table.insert(
			self._connections,
			v[1]:GetPropertyChangedSignal(v[2]):Connect(function()
				self:_schedule()
			end)
		)
	end

	table.insert(
		self._connections,
		panel.Destroying:Connect(function()
			self:Destroy()
		end)
	)

	self:_schedule()
	return self
end

function ProsConsLayout:_schedule()
	if self._destroyed or self._scheduled then
		return
	end
	self._scheduled = true
	task.defer(function()
		self._scheduled = false
		if self._destroyed then
			return
		end

		local absoluteSize = self._screen.AbsoluteSize

		local textSize = math.clamp(math.round(math.min(absoluteSize.X / 1280, absoluteSize.Y / 720) * 14), 14, 100)
		local scaledTextSize = textSize / 14
		local yOffset = math.round(scaledTextSize * 24)
		local xOffset = math.round(scaledTextSize * 6)
		if self._textSize ~= textSize then
			self._textSize = textSize
			for _, column in ipairs(self._columns) do
				column.Header.Size = UDim2.new(1, 0, 0, yOffset)
				column.List.Position = UDim2.fromOffset(xOffset, yOffset + xOffset)
				column.List.Size = UDim2.new(1, -xOffset * 2, 1, -yOffset - xOffset * 2)
				column.Track.Position = UDim2.new(1, -xOffset, 0, yOffset + xOffset)
				column.Track.Size = UDim2.new(0, math.round(scaledTextSize * 4), 1, -yOffset - xOffset * 2)
				column.Rows.Size = UDim2.new(1, -math.round(scaledTextSize * 8), 0, 0)
				column.Flow.Padding = UDim.new(0, math.round(scaledTextSize * 4))
			end
			self:_renderRows(false)
		end
		local maxValue = 0
		for _, column in ipairs(self._columns) do
			local y = math.ceil(column.Flow.AbsoluteContentSize.Y)
			column.List.CanvasSize = UDim2.fromOffset(0, y)
			maxValue = math.max(maxValue, y)
		end
		local panel = self._panel
		local header = self._screen:FindFirstChild("Header")
		local y = panel.AbsolutePosition.Y + panel.AbsoluteSize.Y
		local y2 = header.AbsolutePosition.Y + header.AbsoluteSize.Y + xOffset * 2
		local max = math.max(yOffset + xOffset * 2 + textSize + 4, y - y2)
		local min = math.min(max, self._screen.AbsoluteSize.Y * 0.2)
		local yOffset2 = math.ceil(math.clamp(maxValue + yOffset + xOffset * 2, min, max))
		if panel.Size.Y.Scale ~= 0 or panel.Size.Y.Offset ~= yOffset2 then
			panel.Size = UDim2.new(panel.Size.X.Scale, panel.Size.X.Offset, 0, yOffset2)
		end
	end)
end

function ProsConsLayout:SetData(data, stats)
	self._data = data
	self._stats = stats
	self:_renderRows(true)
	self:_schedule()
end

function ProsConsLayout:RefreshStats(dict, stats)
	if self._data ~= dict then
		return
	end
	self._stats = stats
	for _, key in ipairs({ "Pros", "Cons" }) do
		for _, v in ipairs(dict[key] or {}) do
			if v:find("<stat", 1, true) then
				self:_renderRows(false)
				return
			end
		end
	end
end

function ProsConsLayout:_renderRows(flag)
	for _, column in ipairs(self._columns) do
		for _, guiObject in ipairs(column.Rows:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				guiObject:Destroy()
			end
		end
		if flag then
			column.List.CanvasPosition = Vector2.zero
		end
		local text = column.Name == "Pros" and '<font color="#75ff75">+</font>' or '<font color="#ff6363">-</font>'

		for layoutOrder, v in ipairs(self._data[column.Name] or {}) do
			local attachmentRow = self._template:Clone()
			attachmentRow.Name = "AttachmentRow"
			attachmentRow.LayoutOrder = layoutOrder
			attachmentRow.Visible = true
			attachmentRow.TextSize, attachmentRow.RichText = self._textSize, true
			attachmentRow.Size, attachmentRow.ZIndex = UDim2.new(1, 0, 0, self._textSize + 4), column.Rows.ZIndex
			attachmentRow.Parent = column.Rows
			AttachmentText(attachmentRow, v, text, self._stats)
			local xOffset = math.round(16 * self._textSize / 14)
			local attachmentRichText = attachmentRow:FindFirstChild("AttachmentRichText")
			attachmentRichText.Position, attachmentRichText.Size = UDim2.fromOffset(xOffset, 0), UDim2.new(1, -xOffset, 1, 0)
		end
	end
end

function ProsConsLayout:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	for _, column in ipairs(self._columns) do
		column.ScrollBar:Destroy()
		column.List:Destroy()
	end
end

return ProsConsLayout