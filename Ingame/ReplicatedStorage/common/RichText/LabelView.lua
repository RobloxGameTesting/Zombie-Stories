local Parser = require(script.Parent.Parser)
local LabelDocument = require(script.Parent.LabelDocument)
local LabelView = {}
LabelView.__index = LabelView

function LabelView.new(label, options)
	assert(label:IsA("TextLabel"), "fromTextLabel expects a TextLabel")
	options = options or {}
	assert(not options.TooltipsEnabled, "fromTextLabel is display-only; use RichText.new for interactive tooltips")
	local self = setmetatable({
		_label = label,
		_options = table.clone(options),
		_document = Parser.Parse(""),
		_visible = -1,
		_original = { Text = label.Text, RichText = label.RichText, MaxVisibleGraphemes = label.MaxVisibleGraphemes },
	}, LabelView)
	self._destroyConnection = label.Destroying:Connect(function()
		self._labelDestroying = true
		self:Destroy()
	end)
	return self
end
function LabelView:_mixedOptions()
	local label = self._label
	local uiTextSizeConstraint = label:FindFirstChildOfClass("UITextSizeConstraint")
	local clone = table.clone(self._options)
	clone.Font, clone.TextSize = label.FontFace, label.TextSize
	clone.TextScaled = label.TextScaled
	clone.MinTextSize = if uiTextSizeConstraint then uiTextSizeConstraint.MinTextSize else 1
	clone.MaxTextSize = if uiTextSizeConstraint then uiTextSizeConstraint.MaxTextSize else 100
	clone.TextColor3, clone.TextTransparency = label.TextColor3, label.TextTransparency
	clone.StrokeColor3, clone.StrokeTransparency = label.TextStrokeColor3, label.TextStrokeTransparency
	clone.XAlignment, clone.YAlignment = label.TextXAlignment.Name, label.TextYAlignment.Name
	clone.LineHeight, clone.ZIndex = label.LineHeight, label.ZIndex
	clone.TooltipsEnabled = false
	return clone
end
function LabelView:SetText(text)
	self:SetDocument(Parser.Parse(text))
end
function LabelView:SetDocument(document)
	assert(not self._destroyed, "RichText label view is destroyed")
	self._document = document
	self._visible = -1
	local text, richText, v = LabelDocument.Compile(document)
	if v then
		if not self._mixed then
			self._mixed = require(script.Parent.View).new(self._label, self:_mixedOptions())
		end
		self._label.Text = ""
		self._label.RichText = false
		self._mixed:SetDocument(document)
	else
		if self._mixed then
			self._mixed:Destroy()
			self._mixed = nil
		end
		self._label.RichText = richText
		self._label.Text = text
	end
	self:SetVisibleUnits(-1)
end
function LabelView:SetVisibleUnits(value)
	assert(
		type(value) == "number" and value == value and value < math.huge and value % 1 == 0 and value >= -1,
		"Expected -1 or nonnegative integer"
	)

	if self._destroyed then
		return
	end
	self._visible = if value == -1 then -1 else math.min(value, self._document.UnitCount)
	if self._mixed then
		self._mixed:SetVisibleUnits(self._visible)
	else
		self._label.MaxVisibleGraphemes = self._visible
	end
end
function LabelView:GetDocument()
	return self._document
end
function LabelView:GetUnitCount()
	return self._document.UnitCount
end
function LabelView:GetVisibleUnits()
	return self._visible
end
function LabelView:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	if self._mixed then
		self._mixed:Destroy()
		self._mixed = nil
	end
	self._destroyConnection:Disconnect()
	if not self._labelDestroying then
		for k, v in pairs(self._original) do
			self._label[k] = v
		end
	end
end
return LabelView