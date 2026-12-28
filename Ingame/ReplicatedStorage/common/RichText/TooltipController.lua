local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local lastObject

local font = Font.fromEnum(Enum.Font.GothamBold)
local font2 = Font.fromEnum(Enum.Font.Gotham)

local TooltipController = {}
TooltipController.__index = TooltipController

local function showing(instance): boolean
	local absolutePosition, absoluteSize = instance.AbsolutePosition, instance.AbsoluteSize
	local flag = false
	while instance do
		if instance:IsA("ScreenGui") then
			flag = true
		elseif instance:IsA("PlayerGui") or instance:IsA("CoreGui") then
			return true
		end
		if instance:IsA("GuiObject") and not instance.Visible then
			return false
		end
		if instance:IsA("LayerCollector") and not instance.Enabled then
			return false
		end
		if instance:IsA("GuiObject") and instance.ClipsDescendants then
			local absolutePosition2, absoluteSize2 = instance.AbsolutePosition, instance.AbsoluteSize

			if
				absolutePosition.X + absoluteSize.X <= absolutePosition2.X
				or absolutePosition.Y + absoluteSize.Y <= absolutePosition2.Y
				or absolutePosition.X >= absolutePosition2.X + absoluteSize2.X
				or absolutePosition.Y >= absolutePosition2.Y + absoluteSize2.Y
			then
				return false
			end
		end
		if instance:IsA("CanvasGroup") and instance.GroupTransparency >= 1 then
			return false
		end
		instance = instance.Parent
	end
	return not flag
end
function TooltipController.new(container, options)
	local self = setmetatable({
		_container = container,
		_options = options,
		_regions = {},
		_connections = {},
		_generation = 0,
	}, TooltipController)

	local richTextTooltip = Instance.new("TextLabel")
	richTextTooltip.Name, richTextTooltip.Visible = "RichTextTooltip", false

	richTextTooltip.BackgroundColor3, richTextTooltip.TextColor3 = Color3.fromRGB(22, 22, 22), Color3.fromRGB(210, 210, 210)
	richTextTooltip.BorderSizePixel, richTextTooltip.TextSize = 0, 14
	richTextTooltip.FontFace, richTextTooltip.RichText, richTextTooltip.TextWrapped = font2, false, true
	richTextTooltip.TextXAlignment, richTextTooltip.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	richTextTooltip.ZIndex = options.TooltipZIndex
	richTextTooltip.Parent = options.TooltipOverlay
	self._popup = richTextTooltip
	richTextTooltip.BackgroundTransparency = 0.05
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 6)
	uiCorner.Parent = richTextTooltip
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.fromRGB(60, 60, 60)
	uiStroke.Thickness = 1
	uiStroke.Parent = richTextTooltip
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local title = Instance.new("TextLabel")
	title.Name, title.BackgroundTransparency, title.RichText = "Title", 1, false
	title.FontFace = font
	title.TextSize, title.TextXAlignment = 16, Enum.TextXAlignment.Left
	title.ZIndex = options.TooltipZIndex + 1
	title.Parent = richTextTooltip
	self._title = title
	local statusIcon = Instance.new("ImageLabel")
	statusIcon.Name, statusIcon.BackgroundTransparency = "StatusIcon", 1
	statusIcon.Size, statusIcon.ScaleType = UDim2.fromOffset(20, 20), Enum.ScaleType.Fit
	statusIcon.ZIndex = options.TooltipZIndex + 1
	statusIcon.Parent = richTextTooltip
	self._icon = statusIcon
	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingTop, uiPadding.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	local udim = UDim.new(0, 8)
	local udim_2 = UDim.new(0, 8)
	uiPadding.PaddingLeft = udim
	uiPadding.PaddingRight = udim_2
	uiPadding.Parent = richTextTooltip
	self._padding = uiPadding
	table.insert(
		self._connections,
		UserInputService.InputBegan:Connect(function(input)
			if
				input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.MouseButton2
				and input.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end

			task.defer(function()
				if self._destroyed then
					return
				end
				if self._pinned and self._active and self._active.LastInput ~= input then
					self:Hide()
				end

				for _, region in ipairs(self._regions) do
					region.LastInput = nil
				end
			end)
		end)
	)

	table.insert(
		self._connections,
		UserInputService.WindowFocusReleased:Connect(function()
			self:Hide()
		end)
	)

	table.insert(
		self._connections,
		container:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
			self:Hide()
		end)
	)

	local function watchAncestors()
		for _, ancestorConnection in ipairs(self._ancestorConnections or {}) do
			ancestorConnection:Disconnect()
		end
		self._ancestorConnections = {}
		local instance = container
		while instance do
			local propertyName = instance:IsA("GuiObject") and "Visible"
				or instance:IsA("LayerCollector") and "Enabled"
				or nil

			if propertyName then
				table.insert(
					self._ancestorConnections,
					instance:GetPropertyChangedSignal(propertyName):Connect(function()
						self:Hide()
					end)
				)
			end

			if instance:IsA("CanvasGroup") then
				table.insert(
					self._ancestorConnections,
					instance:GetPropertyChangedSignal("GroupTransparency"):Connect(function()
						self:Hide()
					end)
				)
			end

			instance = instance.Parent
		end
	end
	watchAncestors()
	table.insert(
		self._connections,
		container.AncestryChanged:Connect(function()
			self:Hide()
			watchAncestors()
		end)
	)

	table.insert(
		self._connections,
		options.TooltipOverlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			self:Hide()
		end)
	)

	return self
end
function TooltipController:Hide()
	self._generation += 1
	self._active, self._pinned = nil, false
	if lastObject == self then
		lastObject = nil
	end
	self._popup.Visible = false
end
function TooltipController:Show(active, p)
	if not p and lastObject then
		return
	end
	if p and lastObject and lastObject ~= self then
		lastObject:Hide()
	end
	self:Hide()
	if self._destroyed or not active.Button.Visible or not showing(active.Button) then
		return
	end
	self._active = active
	self._pinned = p == true
	if self._pinned then
		lastObject = self
	end
	local generation = self._generation
	task.spawn(function()
		local tooltipOverlay = self._options.TooltipOverlay
		if tooltipOverlay.AbsoluteSize.X <= 16 or tooltipOverlay.AbsoluteSize.Y <= 16 then
			return
		end
		local width = math.max(1, math.min(280, tooltipOverlay.AbsoluteSize.X) - 16)
		local getTextBoundsParams = Instance.new("GetTextBoundsParams")

		local tooltip = active.Tooltip
		getTextBoundsParams.Font = font2
		getTextBoundsParams.Size = 14
		getTextBoundsParams.Text = tooltip
		getTextBoundsParams.Width = width
		getTextBoundsParams.RichText = false

		local success, textBoundsAsync = pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)
		getTextBoundsParams:Destroy()
		if self._destroyed or generation ~= self._generation or not success or not showing(active.Button) then
			return
		end
		local v = if active.Title then 26 else 0
		local vector2 = Vector2.new(width + 16, math.min(textBoundsAsync.Y + 16 + v, tooltipOverlay.AbsoluteSize.Y))
		self._padding.PaddingTop = UDim.new(0, v + 8)
		local title = self._title
		local icon = self._icon
		local visible = active.Title ~= nil
		local visible2 = active.Title ~= nil and active.Image ~= nil
		title.Visible = visible
		icon.Visible = visible2
		local _title = self._title
		local title2 = self._title
		local activeTitle = active.Title or ""
		local color = active.Color or Color3.new(1, 1, 1)
		_title.Text = activeTitle
		title2.TextColor3 = color
		local xOffset = if active.Image then 26 else 0

		self._title.Position = UDim2.fromOffset(xOffset, -v)
		self._title.Size = UDim2.fromOffset(width - xOffset, 22)
		self._icon.Position = UDim2.fromOffset(0, -v)
		self._icon.Image = active.Image or ""
		local offset = active.Button.AbsolutePosition - tooltipOverlay.AbsolutePosition
		local vector = offset + Vector2.new(0, active.Button.AbsoluteSize.Y + 5)
		if vector.Y + vector2.Y > tooltipOverlay.AbsoluteSize.Y then
			vector = Vector2.new(vector.X, vector.Y - vector2.Y - active.Button.AbsoluteSize.Y - 10)
		end
		self._popup.Text = active.Tooltip
		self._popup.Size = UDim2.fromOffset(vector2.X, vector2.Y)
		self._popup.Position = UDim2.fromOffset(
			math.clamp(vector.X, 0, math.max(0, tooltipOverlay.AbsoluteSize.X - vector2.X)),
			math.clamp(vector.Y, 0, math.max(0, tooltipOverlay.AbsoluteSize.Y - vector2.Y))
		)
		self._popup.Visible = true
	end)
end
function TooltipController:Clear()
	self:Hide()
	for _, region in ipairs(self._regions) do
		for _, connection in ipairs(region.Connections) do
			connection:Disconnect()
		end
		region.Button:Destroy()
	end
	table.clear(self._regions)
end
function TooltipController:Build(parent, p, props)
	self._linePixels = props.LinePixels
	self:Clear()
	local v
	for _, placement in ipairs(p.Placements) do
		local item = placement.Item
		if not item.Tooltip or item.Newline or placement.Width == 0 then
			v = nil
		else
			if not v or v.TokenId ~= item.TokenId or v.Y ~= placement.Y then
				local tooltipTarget = Instance.new("TextButton")
				tooltipTarget.Name, tooltipTarget.Text, tooltipTarget.BackgroundTransparency = "TooltipTarget", "", 1
				tooltipTarget.AutoButtonColor = false
				tooltipTarget.Selectable = props.GamepadTooltips
				tooltipTarget.Active = true
				tooltipTarget.Position = UDim2.fromOffset(placement.X, placement.Y)
				tooltipTarget.ZIndex = props.ZIndex + 1
				tooltipTarget.Parent = parent
				v = {
					Button = tooltipTarget,
					TokenId = item.TokenId,
					Tooltip = item.Tooltip,
					Title = item.TooltipTitle,
					Image = item.Image,
					Color = item.Color,
					Y = placement.Y,
					Parts = {},
					Connections = {},
				}
				local region = v
				table.insert(self._regions, region)
				table.insert(
					region.Connections,
					tooltipTarget.MouseEnter:Connect(function()
						self:Show(region)
					end)
				)

				table.insert(
					region.Connections,
					tooltipTarget.MouseLeave:Connect(function()
						if self._active == region and not self._pinned then
							self:Hide()
						end
					end)
				)

				if props.GamepadTooltips then
					table.insert(
						region.Connections,
						tooltipTarget.SelectionGained:Connect(function()
							self:Show(region)
						end)
					)

					table.insert(
						region.Connections,
						tooltipTarget.SelectionLost:Connect(function()
							if self._active == region and not self._pinned then
								self:Hide()
							end
						end)
					)
				end

				table.insert(
					region.Connections,
					tooltipTarget.InputBegan:Connect(function(input)
						region.LastInput = input
					end)
				)

				table.insert(
					region.Connections,
					tooltipTarget.Activated:Connect(function(inputObject)
						if
							inputObject
							and (
								inputObject.UserInputType == Enum.UserInputType.MouseButton1
								or props.TouchTooltips and inputObject.UserInputType == Enum.UserInputType.Touch
							)
						then
							self:Show(region, true)
						end
					end)
				)
			end

			table.insert(v.Parts, { Id = item.Id, Width = placement.Width })
		end
	end
end
function TooltipController:Reveal(p)
	for _, region in ipairs(self._regions) do
		local width = 0
		for _, part in ipairs(region.Parts) do
			if p == -1 or part.Id <= p then
				width += part.Width
			end
		end
		if self._active == region and width ~= region.Width then
			self:Hide()
		end
		region.Width = width
		region.Button.Visible = width > 0
		region.Button.Size = UDim2.fromOffset(width, self._linePixels or self._options.LinePixels)
	end
end
function TooltipController:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self:Clear()
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	for _, ancestorConnection in ipairs(self._ancestorConnections) do
		ancestorConnection:Disconnect()
	end
	self._popup:Destroy()
end
return TooltipController