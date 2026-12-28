local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local Parser = require(script.Parent.Parser)
local Fit = require(script.Parent.Fit)
local TextPlusAdapter = require(script.Parent.TextPlusAdapter)
local View = {}
View.__index = View

local function number(value, p, minTextSize, p2) -- 10 equivalent calls inferred from this helper
	if value == nil then value = p end
	assert(
		type(value) == "number" and value == value and value >= minTextSize and value <= p2,
		"Invalid RichText numeric option"
	)

	return value
end
local function normalize(options, ancestor)
	local clone = table.clone(options or {})
	clone.Font = clone.Font or Font.new("rbxasset://fonts/families/SourceSansPro.json")
	if typeof(clone.Font) == "EnumItem" then
		clone.Font = Font.fromEnum(clone.Font)
	end
	assert(typeof(clone.Font) == "Font", "RichText.Font must be Font or Enum.Font")
	clone.TextSize = number(clone.TextSize, 24, 1, 100) -- inferred equivalent call
	clone.TextScaled = clone.TextScaled == true
	clone.MinTextSize = number(clone.MinTextSize, 1, 1, 100) -- inferred equivalent call
	clone.MaxTextSize = number(clone.MaxTextSize, clone.TextSize, clone.MinTextSize, 100) -- inferred equivalent call
	clone.LineHeight = number(clone.LineHeight, 1.25, 1, 4) -- inferred equivalent call
	clone.IconScale = number(clone.IconScale, 1, 0.1, 4) -- inferred equivalent call
	clone.IconOffsetY = number(clone.IconOffsetY, 0, -100, 100) -- inferred equivalent call
	clone.LinePixels = math.max(clone.TextSize * clone.LineHeight, clone.TextSize + 3)
	clone.TextColor3 = clone.TextColor3 or Color3.new(1, 1, 1)
	clone.StrokeColor3 = clone.StrokeColor3 or Color3.new(0, 0, 0)
	clone.StrokeTransparency = number(clone.StrokeTransparency, 1, 0, 1) -- inferred equivalent call
	clone.TextTransparency = number(clone.TextTransparency, 0, 0, 1) -- inferred equivalent call
	clone.ZIndex = number(clone.ZIndex, ancestor.ZIndex, 1, 10000) -- inferred equivalent call
	clone.TooltipZIndex = number(clone.TooltipZIndex, clone.ZIndex + 10, 1, 10000) -- inferred equivalent call
	clone.XAlignment, clone.YAlignment = clone.XAlignment or "Left", clone.YAlignment or "Top"
	assert(({ Left = true, Center = true, Right = true })[clone.XAlignment], "Invalid XAlignment")
	assert(({ Top = true, Center = true, Bottom = true })[clone.YAlignment], "Invalid YAlignment")
	clone.TooltipsEnabled = clone.TooltipsEnabled == true
	clone.TouchTooltips, clone.GamepadTooltips = clone.TouchTooltips == true, clone.GamepadTooltips == true
	if clone.TooltipsEnabled then
		assert(
			typeof(clone.TooltipOverlay) == "Instance" and clone.TooltipOverlay:IsA("GuiObject"),
			"Tooltips require a safe-area TooltipOverlay GuiObject"
		)

		assert(
			clone.TooltipOverlay ~= ancestor and not clone.TooltipOverlay:IsDescendantOf(ancestor),
			"TooltipOverlay must be outside the text container"
		)
	end

	return clone
end
function View.new(guiObject, options)
	assert(RunService:IsClient(), "RichText.new is client-only; Parse is server-safe")
	assert(typeof(guiObject) == "Instance" and guiObject:IsA("GuiObject"), "Expected GuiObject container")
	local self = setmetatable({
		_container = guiObject,
		_options = normalize(options, guiObject),
		_connections = {},
		_document = Parser.Parse(""),
		_visible = -1,
		_generation = 0,
		_handles = {},
		_failedImages = {},
		_preloadedImages = {},
		_pendingImages = {},
		_assetEpoch = 0,
		_bounds = Vector2.zero,
		_reported = {},
		_reportedOrder = {},
	}, View)
	local success, result = pcall(function()
		self._layoutEvent = Instance.new("BindableEvent")
		self.LayoutChanged = self._layoutEvent.Event
		if self._options.TooltipsEnabled then
			self._tooltip = require(script.Parent.TooltipController).new(guiObject, self._options)
		end
		table.insert(
			self._connections,
			guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				self:Refresh()
			end)
		)

		table.insert(
			self._connections,
			guiObject.Destroying:Connect(function()
				self:Destroy()
			end)
		)

		local controlProvider = self._options.ControlProvider
		if controlProvider and controlProvider.Subscribe then
			self._unsubscribe = controlProvider:Subscribe(function()
				self:Refresh()
			end)
			assert(type(self._unsubscribe) == "function", "Provider.Subscribe must return a disconnect function")
		end
		self:Refresh()
	end)
	if not success then
		self:Destroy()
		error(result, 2)
	end
	return self
end
function View:_schedule()
	if self._destroyed or self._scheduled or self._rendering then
		return
	end
	self._scheduled = true
	task.defer(function()
		self._scheduled = false
		if self._destroyed then
			return
		end
		local generation = self._generation
		local absoluteSize = self._container.AbsoluteSize
		if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
			return
		end
		self._rendering = true
		local richTextContent
		local function current(): boolean -- 2 equivalent calls inferred from this helper
			return not self._destroyed and generation == self._generation
		end
		local success, result = pcall(function()
			local computed = Fit.Compute(self._document, self._options, absoluteSize, self._failedImages, current)
			if not computed or not current() then -- inferred equivalent call
				return
			end
			local items, layout, style = computed.Items, computed.Layout, computed.Style
			richTextContent = Instance.new("Frame")
			richTextContent.Name, richTextContent.BackgroundTransparency, richTextContent.BorderSizePixel = "RichTextContent", 1, 0
			richTextContent.Size, richTextContent.Active, richTextContent.Selectable = UDim2.fromScale(1, 1), false, false
			richTextContent.ZIndex = self._options.ZIndex
			local handles, items2 = TextPlusAdapter.Render(richTextContent, layout, style)
			if not current() then -- inferred equivalent call
				return
			end
			TextPlusAdapter.Reveal(handles, self._visible)
			if self._tooltip then
				self._tooltip:Build(richTextContent, layout, style)
				self._tooltip:Reveal(self._visible)
			end
			local content = self._content
			self._content = richTextContent
			self._handles = handles
			richTextContent.Parent = self._container
			richTextContent = nil
			if content then
				content:Destroy()
			end
			self._bounds = Vector2.new(layout.Width, layout.Height)
			self._layoutEvent:Fire(self._bounds)
			local requestedImageSet = {}
			for _, item in ipairs(items) do
				if item.RequestedImage then
					requestedImageSet[item.RequestedImage] = true
				end
			end
			for k in pairs(self._preloadedImages) do
				if not requestedImageSet[k] then
					self._preloadedImages[k] = nil
				end
			end
			for k in pairs(self._failedImages) do
				if not requestedImageSet[k] then
					self._failedImages[k] = nil
				end
			end
			self:_preload(items2)
		end)
		if richTextContent then
			richTextContent:Destroy()
		end
		self._rendering = false
		if not self._destroyed then
			if not success then
				if self._options.OnError then
					task.defer(self._options.OnError, tostring(result))
				else
					warn("[RichText] " .. tostring(result))
				end
			end
			if generation ~= self._generation then
				self:_schedule()
			end
		end
	end)
end
function View:_preload(items)
	local images = {}
	for image in pairs(items) do
		if not self._preloadedImages[image] and not self._failedImages[image] and not self._pendingImages[image] then
			self._pendingImages[image] = true
			table.insert(images, image)
		end
	end
	if #images == 0 then
		return
	end
	local assetEpoch = self._assetEpoch
	task.spawn(function()
		local flag = false
		for _, image in ipairs(images) do
			if self._destroyed or assetEpoch ~= self._assetEpoch then
				return
			end

			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Image = image
			local flag2 = false
			local flag3 = false
			pcall(function()
				ContentProvider:PreloadAsync({ imageLabel }, function(_, assetFetchStatus)
					if assetFetchStatus == Enum.AssetFetchStatus.Success then
						flag2 = true
					elseif assetFetchStatus == Enum.AssetFetchStatus.Failure then
						flag3 = true
					end
				end)
			end)
			local isLoaded = imageLabel.IsLoaded
			imageLabel:Destroy()
			if self._destroyed or assetEpoch ~= self._assetEpoch then
				return
			end
			self._pendingImages[image] = nil

			self._preloadedImages[image] = true
			if not flag3 or flag2 or isLoaded then
				continue
			end
			flag = true
			self._failedImages[image] = true
			if RunService:IsStudio() then
				warn("[RichText] Image failed to load; using text fallback: " .. image)
			end
		end

		if flag then
			self:Refresh()
		end
	end)
end
function View:Refresh()
	if self._destroyed then
		return
	end
	self._generation += 1
	if self._tooltip then
		self._tooltip:Hide()
	end
	self:_schedule()
end
function View:SetText(text)
	self:SetDocument(Parser.Parse(text))
end
function View:SetDocument(document)
	assert(not self._destroyed, "RichText view is destroyed")
	assert(
		type(document) == "table" and table.isfrozen(document) and type(document.Units) == "table",
		"Use a RichText.Parse document"
	)

	self._document = document
	self._visible = -1
	if self._tooltip then
		self._tooltip:Clear()
	end
	if self._content then
		self._content:Destroy()
		self._content = nil
	end
	self._handles, self._bounds = {}, Vector2.zero

	self._preloadedImages, self._failedImages, self._pendingImages = {}, {}, {}
	self._assetEpoch += 1
	if not self._reported[document.Source] and #document.Diagnostics > 0 then
		if #self._reportedOrder >= 16 then
			self._reported[table.remove(self._reportedOrder, 1)] = nil
		end
		self._reported[document.Source] = true
		table.insert(self._reportedOrder, document.Source)
		for _, diagnostic in ipairs(document.Diagnostics) do
			if self._options.OnDiagnostic then
				self._options.OnDiagnostic(diagnostic)
			elseif RunService:IsStudio() then
				warn("[RichText] " .. diagnostic.Message .. " at byte " .. diagnostic.Start)
			end
		end
	end
	self:Refresh()
end
function View:SetVisibleUnits(value)
	assert(
		type(value) == "number" and value == value and value < math.huge and value % 1 == 0 and value >= -1,
		"Expected -1 or nonnegative integer"
	)

	if self._destroyed then
		return
	end
	self._visible = if value == -1 then -1 else math.min(value, self._document.UnitCount)
	TextPlusAdapter.Reveal(self._handles, self._visible)
	if self._tooltip then
		self._tooltip:Reveal(self._visible)
	end
end
function View:GetDocument()
	return self._document
end
function View:GetUnitCount()
	return self._document.UnitCount
end
function View:GetVisibleUnits()
	return self._visible
end
function View:GetBounds()
	return self._bounds
end
function View:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._generation += 1
	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	if type(self._unsubscribe) == "function" then
		self._unsubscribe()
	end
	if self._tooltip then
		self._tooltip:Destroy()
	end
	if self._content then
		self._content:Destroy()
	end
	if self._layoutEvent then
		self._layoutEvent:Destroy()
	end
	self._handles, self._connections, self._content = {}, {}, nil
end
return View