local DescriptionPanel = {}
DescriptionPanel.__index = DescriptionPanel

function DescriptionPanel.new(parent, p, guiObject, guiObject2)
	local self = setmetatable({ _connections = {}, _hasDescription = false }, DescriptionPanel)
	local attachmentDescription = Instance.new("Frame")
	attachmentDescription.Name, attachmentDescription.Visible = "AttachmentDescription", false
	attachmentDescription.Position, attachmentDescription.Size = UDim2.new(0, 0, 1, 8), UDim2.new(1, 0, 0, 60)
	attachmentDescription.BackgroundColor3, attachmentDescription.BackgroundTransparency = Color3.fromRGB(22, 22, 22), 0.05
	attachmentDescription.BorderSizePixel, attachmentDescription.ClipsDescendants = 0, true
	attachmentDescription.ZIndex = parent.ZIndex + 1
	attachmentDescription.Parent = parent
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 6)
	uiCorner.Parent = attachmentDescription
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.fromRGB(60, 60, 60)
	uiStroke.Thickness = 1
	uiStroke.Parent = attachmentDescription

	local title = Instance.new("TextLabel")
	title.Name, title.BackgroundTransparency = "Title", 1
	title.Position, title.Size = UDim2.fromOffset(10, 10), UDim2.new(1, -20, 0, 18)
	title.FontFace = Font.new(p.Family, Enum.FontWeight.Bold, p.Style)
	title.TextSize, title.TextColor3 = 14, Color3.fromRGB(235, 235, 235)
	title.TextXAlignment, title.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	title.TextTruncate, title.Text = Enum.TextTruncate.AtEnd, ""
	title.ZIndex = attachmentDescription.ZIndex + 1
	title.Parent = attachmentDescription

	local descriptionScroll = Instance.new("ScrollingFrame")
	descriptionScroll.Name, descriptionScroll.BackgroundTransparency, descriptionScroll.BorderSizePixel = "DescriptionScroll", 1, 0
	descriptionScroll.Position, descriptionScroll.Size = UDim2.fromOffset(10, 32), UDim2.new(1, -20, 1, -42)
	descriptionScroll.CanvasSize, descriptionScroll.AutomaticCanvasSize = UDim2.fromOffset(0, 0), Enum.AutomaticSize.Y
	descriptionScroll.ScrollingDirection, descriptionScroll.ScrollBarThickness = Enum.ScrollingDirection.Y, 3
	descriptionScroll.ScrollBarImageColor3 = Color3.fromRGB(140, 140, 140)
	descriptionScroll.ClipsDescendants, descriptionScroll.Active = true, true
	descriptionScroll.ZIndex = attachmentDescription.ZIndex + 1
	descriptionScroll.Parent = attachmentDescription
	local description = Instance.new("TextLabel")
	description.Name, description.BackgroundTransparency = "Description", 1
	description.Size, description.AutomaticSize = UDim2.new(1, -8, 0, 18), Enum.AutomaticSize.Y
	description.FontFace = Font.new(p.Family, Enum.FontWeight.Regular, p.Style)
	description.Text, description.TextSize, description.LineHeight = "", 14, 1.2
	description.TextColor3 = Color3.fromRGB(210, 210, 210)
	description.TextWrapped, description.TextScaled, description.RichText = true, false, false
	description.TextXAlignment, description.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	description.ZIndex = descriptionScroll.ZIndex + 1
	description.Parent = descriptionScroll
	self._panel = attachmentDescription
	self._title = title
	self._body = description
	self._scroll = descriptionScroll

	local function update()
		local y = guiObject2.AbsolutePosition.Y - (parent.AbsolutePosition.Y + parent.AbsoluteSize.Y) - 16

		local v = math.clamp(math.ceil(description.TextBounds.Y), 18, 54) + 42
		local yOffset = math.max(0, math.min(v, y))
		attachmentDescription.Size = UDim2.new(1, 0, 0, yOffset)
		attachmentDescription.Visible = self._hasDescription
			and parent.Visible
			and not guiObject.Visible
			and yOffset >= 60
	end
	self._update = update
	for _, v in ipairs({
		{ description, "TextBounds" },
		{ parent, "Visible" },
		{ parent, "AbsolutePosition" },
		{ parent, "AbsoluteSize" },
		{ guiObject, "Visible" },
		{ guiObject2, "AbsolutePosition" },
	}) do
		table.insert(self._connections, v[1]:GetPropertyChangedSignal(v[2]):Connect(update))
	end
	table.insert(
		self._connections,
		attachmentDescription.Destroying:Connect(function()
			self:Destroy()
		end)
	)

	return self
end

function DescriptionPanel:SetData(data)
	local match = if type(data.Description) == "string" then data.Description:match("^%s*(.-)%s*$") else ""

	self._hasDescription = match ~= "" and not match:upper():find("TODO", 1, true)
	self._title.Text = data.Alias or data.Name or "Attachment"
	self._body.Text = if self._hasDescription then match else ""
	self._scroll.CanvasPosition = Vector2.zero
	self._update()
end

function DescriptionPanel:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	self._panel:Destroy()
end

return DescriptionPanel