local Parser = require(script.Parent.Parser)
local View = require(script.Parent.View)
local safeArea

local function getOverlay()
	if safeArea and safeArea.Parent then
		return safeArea
	end
	local attachmentStatusTooltips = Instance.new("ScreenGui")
	attachmentStatusTooltips.Name, attachmentStatusTooltips.ResetOnSpawn, attachmentStatusTooltips.DisplayOrder = "AttachmentStatusTooltips", false, 60
	attachmentStatusTooltips.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	attachmentStatusTooltips.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	safeArea = Instance.new("Frame")
	safeArea.Name, safeArea.BackgroundTransparency, safeArea.BorderSizePixel = "SafeArea", 1, 0
	safeArea.Position, safeArea.Size = UDim2.fromOffset(8, 8), UDim2.new(1, -16, 1, -16)
	local currentSafeArea, currentSafeArea2, currentSafeArea3 = safeArea, safeArea, safeArea
	currentSafeArea.Active = false
	currentSafeArea2.ZIndex = 1000
	currentSafeArea3.Parent = attachmentStatusTooltips
	return safeArea
end

return function(parent, p, text, stats)
	local parsed = Parser.Parse(p)
	local tooltipsEnabled = false
	for _, token in ipairs(parsed.Tokens) do
		if token.Kind ~= "Text" and token.Kind ~= "Stat" or token.Tooltip and token.Tooltip:match("%S") then
			tooltipsEnabled = true
			break
		end
	end
	local lineHeight = math.max(1.2, parent.LineHeight)
	local yOffset = math.max(parent.TextSize + 4, math.ceil(parent.TextSize * lineHeight))
	parent.Text = text
	parent.TextScaled, parent.TextWrapped = false, false
	parent.TextXAlignment, parent.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	parent.AutomaticSize = Enum.AutomaticSize.None
	parent.Size = UDim2.new(parent.Size.X.Scale, parent.Size.X.Offset, 0, yOffset)
	local attachmentRichText = Instance.new("Frame")
	attachmentRichText.Name, attachmentRichText.BackgroundTransparency, attachmentRichText.BorderSizePixel = "AttachmentRichText", 1, 0
	attachmentRichText.Position, attachmentRichText.Size = UDim2.fromOffset(16, 0), UDim2.new(1, -16, 1, 0)

	attachmentRichText.ZIndex = parent.ZIndex + 1
	attachmentRichText.Parent = parent
	local view = View.new(attachmentRichText, {
		Font = parent.FontFace,
		TextSize = parent.TextSize,
		TextScaled = false,
		TextColor3 = parent.TextColor3,
		TextTransparency = parent.TextTransparency,
		StrokeColor3 = parent.TextStrokeColor3,
		StrokeTransparency = parent.TextStrokeTransparency,
		LineHeight = lineHeight,
		YAlignment = "Top",
		TooltipsEnabled = tooltipsEnabled,
		TooltipOverlay = if tooltipsEnabled then getOverlay() else nil,
		TooltipZIndex = 1001,
		TouchTooltips = true,
		GamepadTooltips = true,
		Stats = stats,
	})
	view.LayoutChanged:Connect(function(p)
		local yOffset2 = math.max(yOffset, math.ceil(p.Y))
		if parent.Size.Y.Scale ~= 0 or parent.Size.Y.Offset ~= yOffset2 then
			parent.Size = UDim2.new(parent.Size.X.Scale, parent.Size.X.Offset, 0, yOffset2)
		end
	end)
	view:SetDocument(parsed)

	return view
end