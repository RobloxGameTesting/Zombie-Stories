local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DescriptionTags = require(ReplicatedStorage.common.RichText.DescriptionTags)

local color = Color3.fromRGB(22, 22, 22)
local color2 = Color3.fromRGB(60, 60, 60)
local color3 = Color3.fromRGB(210, 210, 210)

local ItemInfoTags = {}
ItemInfoTags.__index = ItemInfoTags

local function buildCard(data, layoutOrder: number)
	local tag = Instance.new("Frame")
	tag.Name = "Tag"
	tag.LayoutOrder = layoutOrder
	tag.BackgroundColor3 = color
	tag.BackgroundTransparency = 0.05
	tag.BorderSizePixel = 0
	tag.Size = UDim2.fromScale(1, 0)
	tag.AutomaticSize = Enum.AutomaticSize.Y
	tag.ZIndex = 40

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 6)
	uiCorner.Parent = tag
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color2
	uiStroke.Thickness = 1
	uiStroke.Parent = tag
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingTop = UDim.new(0, 8)
	uiPadding.PaddingBottom = UDim.new(0, 8)
	uiPadding.PaddingLeft = UDim.new(0, 8)
	uiPadding.PaddingRight = UDim.new(0, 8)
	uiPadding.Parent = tag
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, 4)
	uiListLayout.Parent = tag

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.LayoutOrder = 1
	header.BackgroundTransparency = 1
	header.Size = UDim2.new(1, 0, 0, 20)
	header.ZIndex = 40
	header.Parent = tag

	local xOffset = 0
	if data.Icon then
		local statusIcon = Instance.new("ImageLabel")
		statusIcon.Name = "StatusIcon"
		statusIcon.BackgroundTransparency = 1
		statusIcon.Size = UDim2.fromOffset(20, 20)
		statusIcon.ScaleType = Enum.ScaleType.Fit
		statusIcon.Image = data.Icon
		statusIcon.ZIndex = 41
		statusIcon.Parent = header
		xOffset = 26
	end

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(xOffset, 0)
	title.Size = UDim2.new(1, -xOffset, 1, 0)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 16
	title.TextColor3 = data.Color or Color3.new(1, 1, 1)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Text = data.Title
	title.ZIndex = 41
	title.Parent = header

	local body = Instance.new("TextLabel")
	body.Name = "Body"
	body.LayoutOrder = 2
	body.BackgroundTransparency = 1
	body.Size = UDim2.fromScale(1, 0)
	body.AutomaticSize = Enum.AutomaticSize.Y
	body.Font = Enum.Font.Gotham
	body.TextSize = 14
	body.TextColor3 = color3
	body.TextWrapped = true
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.Text = data.Body
	body.ZIndex = 41
	body.Parent = tag

	return tag
end

function ItemInfoTags.new(itemInfo)
	local innerFrame = itemInfo:WaitForChild("InnerFrame")
	local descriptionLabel = innerFrame:WaitForChild("NameLabel"):WaitForChild("DescriptionLabel")

	local itemInfoTags = Instance.new("Frame")
	itemInfoTags.Name = "ItemInfoTags"
	itemInfoTags.BackgroundTransparency = 1
	itemInfoTags.Size = UDim2.fromOffset(260, 0)
	itemInfoTags.AutomaticSize = Enum.AutomaticSize.Y
	itemInfoTags.Visible = false
	itemInfoTags.ZIndex = 40
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Padding = UDim.new(0, 6)
	uiListLayout.Parent = itemInfoTags
	itemInfoTags.Parent = itemInfo.Parent

	local self = setmetatable({
		_itemInfo = itemInfo,
		_innerFrame = innerFrame,
		_label = descriptionLabel,
		_column = itemInfoTags,
		_cards = {},
		_text = nil,
	}, ItemInfoTags)

	local function place()
		self:_place()
	end
	itemInfo:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
	itemInfo:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	itemInfo:GetPropertyChangedSignal("Visible"):Connect(place)
	innerFrame:GetPropertyChangedSignal("Position"):Connect(place)
	itemInfoTags:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)

	descriptionLabel:GetPropertyChangedSignal("Text"):Connect(function()
		if descriptionLabel.Text ~= self._text then
			self:_clear()
		end
	end)

	return self
end

function ItemInfoTags:_clear()
	for _, card in self._cards do
		card:Destroy()
	end
	table.clear(self._cards)
	self._column.Visible = false
end

function ItemInfoTags:_place()
	local itemInfo, column = self._itemInfo, self._column

	local v = #self._cards > 0 and itemInfo.Visible and self._innerFrame.Position.Y.Scale > -0.5
	local layerCollector = v and itemInfo:FindFirstAncestorWhichIsA("LayerCollector")
	if not layerCollector then
		column.Visible = false
		return
	end

	local absolutePosition, absoluteSize = layerCollector.AbsolutePosition, layerCollector.AbsoluteSize
	local itemInfoAbsolutePosition, itemInfoAbsoluteSize = itemInfo.AbsolutePosition, itemInfo.AbsoluteSize
	local x = itemInfoAbsolutePosition.X + itemInfoAbsoluteSize.X + 6
	if x + 260 > absolutePosition.X + absoluteSize.X then
		x = itemInfoAbsolutePosition.X - 6 - 260
	end
	local y = math.clamp(
		itemInfoAbsolutePosition.Y,
		absolutePosition.Y,
		math.max(absolutePosition.Y, absolutePosition.Y + absoluteSize.Y - column.AbsoluteSize.Y)
	)
	column.Position = UDim2.fromOffset(x - absolutePosition.X, y - absolutePosition.Y)
	column.Visible = true
end

function ItemInfoTags:Show(text: string?)
	self:_clear()
	if not DescriptionTags.hasTags(text) then
		self._text = text
		self._label.Text = text
		return
	end

	local resolved, v = DescriptionTags.resolve(text)
	self._text = resolved
	self._label.RichText = true
	self._label.Text = resolved
	for k, data in v do
		local card = buildCard(data, k)
		card.Parent = self._column
		table.insert(self._cards, card)
	end
	self:_place()
end

return ItemInfoTags