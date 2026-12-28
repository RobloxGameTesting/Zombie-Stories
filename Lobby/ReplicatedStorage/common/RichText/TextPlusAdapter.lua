local Positioned = require(script.Parent.Parent.Text.Positioned)
local TextPlusAdapter = {}
local color = Color3.fromRGB(255, 191, 0)
local function tooltip(unit, p) -- 1 equivalent call inferred from this helper
	local tooltip2 = if unit.Tooltip ~= nil then unit.Tooltip else p.Tooltip
	return if type(tooltip2) == "string" and tooltip2:match("%S") then tooltip2 else nil
end

local function formatStat(stat)
	if type(stat) == "number" and stat == stat then
		return if stat % 1 == 0 then tostring(stat) else string.format("%.2f", stat):gsub("%.?0+$", "")
	elseif type(stat) == "string" and stat ~= "" then
		return stat
	end
	return "?"
end

function TextPlusAdapter.Measure(p, data, byImage, callback)
	local states = {}
	local dict = {}
	local font = data.Font
	local font2 = Font.new(font.Family, Enum.FontWeight.Bold, font.Style)
	for _, unit in ipairs(p.Units) do
		if not callback() then
			return nil
		end
		local v = {}
		if unit.Kind ~= "Text" then
			local text = unit.Kind .. ":" .. unit.Text
			v = dict[text]
			if not v then
				if unit.Kind == "Status" then
					local entry = require(script.Parent.Parent.statusEffectLibrary)[unit.Text]
					v = {
						Label = entry and entry.Name or unit.Text,
						Image = entry and entry.Icon,
						Tooltip = entry and entry.Description,
						Color = entry and entry.Color,
					}
				elseif unit.Kind == "Stat" then
					local stats = data.Stats
					v = {
						Label = formatStat(if type(stats) == "table" then stats[unit.Text] else nil),
						Color = color,
					}
				end
				local v2 = if unit.Kind == "Control" then data.ControlProvider else data.IconRegistry
				if v2 and (unit.Kind == "Control" or unit.Kind == "Icon") then
					local success, result = pcall(v2.Resolve, v2, unit.Text)
					if success and type(result) == "table" then
						v = table.clone(result)
					end
				end
				v = v or { Label = "[" .. unit.Text .. "]" }
				dict[text] = v
			end
		end
		local tooltip2 = tooltip(unit, v) -- inferred equivalent call
		local text = if unit.Kind == "Text" then unit.Text else v.Label or "[" .. unit.Text .. "]"
		if type(text) ~= "string" or text == "" then
			text = "[" .. unit.Text .. "]"
		end
		local image = v.Image
		local requestedImage = if type(image) == "string" and image ~= "" then image else nil
		if type(image) ~= "string" or image == "" or byImage[image] then
			image = nil
		end
		local aspectRatio = v.AspectRatio
		if type(aspectRatio) ~= "number" or aspectRatio ~= aspectRatio or aspectRatio <= 0 or aspectRatio > 16 then
			aspectRatio = 1
		end
		local state = {
			Id = unit.Id,
			TokenId = unit.TokenId,
			Text = text,
			Tooltip = tooltip2,
			TooltipTitle = if unit.Kind == "Status" then text else nil,
			Color = v.Color,
			LabelWithImage = unit.Kind == "Status",
			Font = if tooltip2 or unit.Kind == "Stat" then font2 else font,
			Atomic = unit.Kind ~= "Text",
			Newline = unit.Kind == "Text" and text == "\n",
			Whitespace = unit.Kind == "Text" and (text == " " or text == "\t"),
			Image = image,
			RequestedImage = requestedImage,
			Width = 0,
			Height = data.LinePixels,
		}
		if image then
			state.Width, state.Height = data.TextSize * data.IconScale * aspectRatio, data.TextSize * data.IconScale
			state.ImageWidth, state.ImageHeight = state.Width, state.Height
		end
		if (not image or state.LabelWithImage) and not state.Newline then
			local measured = Positioned.Measure(text == "\t" and "    " or text, state.Font, data.TextSize)
			if not callback() then
				return nil
			end
			state.TextOffset = if image then state.Width + math.max(2, data.TextSize * 0.2) else 0
			state.Width, state.Height = state.TextOffset + measured.X, math.max(state.Height, measured.Y)
		end
		table.insert(states, state)
	end
	return states
end

function TextPlusAdapter.Render(parent, p, props)
	local positioned = Positioned.CreatePositioned(parent, p.Placements, props)
	local imageSet = {}
	for _, placement in ipairs(p.Placements) do
		local item = placement.Item
		positioned[item.Id] = positioned[item.Id] or {}
		if item.Image then
			local inlineIcon = Instance.new("ImageLabel")
			inlineIcon.Name, inlineIcon.BackgroundTransparency, inlineIcon.BorderSizePixel = "InlineIcon", 1, 0
			inlineIcon.Image, inlineIcon.ScaleType = item.Image, Enum.ScaleType.Fit
			inlineIcon.Active, inlineIcon.Selectable = false, false
			inlineIcon.Size = UDim2.fromOffset(item.ImageWidth, item.ImageHeight)
			inlineIcon.Position = UDim2.fromOffset(
				placement.X,
				placement.Y + (props.LinePixels - item.ImageHeight) / 2 + props.IconOffsetY
			)
			inlineIcon.ZIndex = props.ZIndex
			inlineIcon.Parent = parent
			table.insert(positioned[item.Id], inlineIcon)
			imageSet[item.Image] = true
		end
		if (not item.Image or item.LabelWithImage) and item.Tooltip and not item.Newline and placement.Width > 0 then
			local underline = Instance.new("Frame")
			underline.Name, underline.BorderSizePixel = "Underline", 0

			local color = item.Color or props.TextColor3
			local textTransparency = props.TextTransparency
			underline.BackgroundColor3 = color
			underline.BackgroundTransparency = textTransparency

			underline.Size = UDim2.fromOffset(
				placement.Width - (item.TextOffset or 0),
				math.max(1, math.floor(props.TextSize / 16))
			)
			underline.Position = UDim2.fromOffset(
				placement.X + (item.TextOffset or 0),
				placement.Y + props.TextSize + 1
			)
			underline.ZIndex = props.ZIndex
			underline.Parent = parent
			table.insert(positioned[item.Id], underline)
		end
	end
	return positioned, imageSet
end
function TextPlusAdapter.Reveal(items, p)
	for i, list in pairs(items) do
		for _, guiObject in ipairs(list) do
			guiObject.Visible = p == -1 or i <= p
		end
	end
end
return table.freeze(TextPlusAdapter)