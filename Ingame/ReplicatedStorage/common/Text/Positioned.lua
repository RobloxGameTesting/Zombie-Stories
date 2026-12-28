local TextService = game:GetService("TextService")
local Positioned = {}
local textBoundsAsyncs = {}
local texts = {}
local sum = 0

function Positioned.Measure(text, font, size)
	local text2 = font.Family .. ":" .. font.Weight.Name .. ":" .. font.Style.Name .. ":" .. size .. ":" .. text
	if textBoundsAsyncs[text2] then
		return textBoundsAsyncs[text2]
	end

	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Font = font
	getTextBoundsParams.Size = size
	getTextBoundsParams.Text = text
	getTextBoundsParams.Width = 0
	getTextBoundsParams.RichText = false
	local success, textBoundsAsync = pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)
	getTextBoundsParams:Destroy()
	if not success then
		error("RichText font measurement failed: " .. tostring(textBoundsAsync), 2)
	end
	while #texts >= 2048 or sum + #text2 > 262144 do
		local v = table.remove(texts, 1)
		if not v then
			break
		end
		textBoundsAsyncs[v] = nil
		sum -= #v
	end

	if not textBoundsAsyncs[text2] then
		textBoundsAsyncs[text2] = textBoundsAsync
		table.insert(texts, text2)
		sum += #text2
	end
	return textBoundsAsync
end

function Positioned.CreatePositioned(parent, list, props)
	local positioned = {}
	for _, item in ipairs(list) do
		local item2 = item.Item
		if (not item2.Image or item2.LabelWithImage) and not item2.Newline and not item2.Whitespace then
			local textLabel = Instance.new("TextLabel")
			textLabel.Name = "Glyph_" .. item2.Id
			textLabel.BackgroundTransparency, textLabel.BorderSizePixel = 1, 0
			textLabel.RichText, textLabel.TextWrapped, textLabel.TextScaled = false, false, false
			textLabel.Active, textLabel.Selectable = false, false
			textLabel.FontFace, textLabel.TextSize, textLabel.Text = item2.Font, props.TextSize, item2.Text
			textLabel.TextColor3 = item2.Color or props.TextColor3
			textLabel.TextTransparency = props.TextTransparency
			textLabel.TextStrokeColor3 = props.StrokeColor3
			textLabel.TextStrokeTransparency = props.StrokeTransparency
			textLabel.TextXAlignment, textLabel.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
			textLabel.Size = UDim2.fromOffset(
				math.max(1, item2.Width - (item2.TextOffset or 0) + 1),
				math.max(props.LinePixels, item2.Height)
			)
			textLabel.Position = UDim2.fromOffset(item.X + (item2.TextOffset or 0), item.Y)
			textLabel.ZIndex = props.ZIndex
			textLabel.Parent = parent
			positioned[item2.Id] = { textLabel }
		end
	end
	return positioned
end
return table.freeze(Positioned)