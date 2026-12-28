local Screen = {}

local functions = {
	Standard = function(_) end,
	Organization = function(p)
		local name = p.outside.name
		name.Size = UDim2.fromOffset(550, 66)
		name.TextSize = 33
		name.TextYAlignment = Enum.TextYAlignment.Top
	end,
	Personnel = function(p)
		p.contents.squareImage.Position = UDim2.fromOffset(0, 0)
		p.contents.portraitImage.Position = UDim2.fromOffset(310, 0)
		p.contents.portraitImage.Size = UDim2.fromOffset(320, 170)
	end,
}

function Screen.Unwrap(text: string): string
	local list = {}
	for text2 in string.gmatch(text, "[^\n]+") do
		local result = string.match(text2, "^%s*(.-)%s*$")
		if result ~= "" then
			table.insert(list, result)
		end
	end
	return table.concat(list, " ")
end

function Screen.ComposeBody(data): string
	local list = {}
	if data.details then
		local texts = {}
		for _, detail in ipairs(data.details) do
			table.insert(texts, detail[1] .. ": " .. detail[2])
		end
		table.insert(list, table.concat(texts, "\n"))
	end
	for _, text in ipairs(data.body) do
		table.insert(list, Screen.Unwrap(text))
	end
	return table.concat(list, "\n\n") .. "\n"
end

local function setOptionalText(guiObject, text: string?) -- 3 equivalent calls inferred from this helper
	guiObject.Visible = text ~= nil
	guiObject.Text = text or ""
end

local function setImage(image, image2: string?) -- 3 equivalent calls inferred from this helper
	image.Visible = image2 ~= nil
	image.Image = image2 or ""
end

function Screen.Build(instance, data)
	local surfaceGui = instance:Clone()
	surfaceGui.Name = "SurfaceGui"
	local outside = surfaceGui.outside
	local contents = surfaceGui.contents

	local fn = functions[data.layout]
	assert(fn, "unknown document layout " .. tostring(data.layout))
	fn(surfaceGui)

	outside.name.Text = data.name
	setOptionalText(outside.name2, data.subtitle) -- inferred equivalent call
	setOptionalText(outside.role, data.role) -- inferred equivalent call

	local header = data.header or {}
	if header.status then
		outside.label.Text = header.status
	end
	if header.statusColor then
		outside.label.TextColor3 = header.statusColor
	end
	if header.logo then
		outside.logo.Image = header.logo
	end
	if header.warning then
		outside.warningParagraph.Text = Screen.Unwrap(header.warning)
	end

	setOptionalText(contents.smallParagraph, data.summary) -- inferred equivalent call
	if data.summaryColor then
		contents.smallParagraph.TextColor3 = data.summaryColor
	end

	local images = data.images or {}
	setImage(contents.squareImage, images.square) -- inferred equivalent call
	setImage(contents.portraitImage, images.portrait) -- inferred equivalent call
	setImage(contents.portraitImage2, images.portrait2) -- inferred equivalent call
	if data.squareBackground then
		contents.squareImage.BackgroundColor3 = data.squareBackground
		contents.squareImage.BackgroundTransparency = 0
	end

	contents.CanvasSize = UDim2.fromScale(0, data.scrollHeight)
	contents.mainParagraph.Size = UDim2.fromOffset(630, data.bodyHeight)
	contents.mainParagraph.Text = Screen.ComposeBody(data)

	return surfaceGui
end

return table.freeze(Screen)