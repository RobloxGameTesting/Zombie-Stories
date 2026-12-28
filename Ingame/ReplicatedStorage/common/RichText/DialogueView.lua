local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local Menu = require(script.Parent.Parent.ZS_Framework.UI.Theme).Menu
local Dialogue = require(script.Parent.Dialogue)
local DialogueView = {}
DialogueView.__index = DialogueView

local function font(p) -- 2 equivalent calls inferred from this helper
	return if p and p.Bold then Menu.Fonts.Header else Menu.Fonts.Body
end

local function measure(text, fontSize, p) -- 2 equivalent calls inferred from this helper
	return TextService:GetTextSize(text, fontSize, font(p), Vector2.new(100_000, 10000)).X -- inferred equivalent call
end

function DialogueView.new(parent)
	return setmetatable({ parent = parent, fragments = {}, pages = {} }, DialogueView)
end

function DialogueView:layout(doc, size, p, p2: number)
	self.doc = doc
	self.size = size
	self.page = nil
	local found = false
	for _, style in doc.Styles do
		if style.Bold then
			found = true
			break
		end
	end
	local v = if found then { Bold = true } else nil
	self.pages = Dialogue.pages(doc, math.max(1, p2 - 6), p, function(text)
		return measure(text, size, v) -- inferred equivalent call
	end)
end

function DialogueView:clear()
	for _, fragment in self.fragments do
		fragment.label:Destroy()
	end
	table.clear(self.fragments)
	self.page = nil
end

function DialogueView:mount(page)
	self:clear()
	self.page = page
	if not page then
		return
	end
	local doc, size = self.doc, self.size
	for i, row in page.Rows do
		local first, entry = row[1], row[2]
		local xOffset = 2
		while first <= entry do
			local style, last = doc.Styles[first], first
			while last < entry and doc.Styles[last + 1] == style do
				last += 1
			end
			local text = table.concat(doc.Units, "", first, last):gsub("\n", "")
			local phrase = Instance.new("TextLabel")
			phrase.Name = "Phrase"
			phrase.AutoLocalize = false
			phrase.BackgroundTransparency = 1
			phrase.Font = font(style) -- inferred equivalent call
			phrase.TextSize = size
			phrase.TextColor3 = if style and style.Color then Color3.fromHex(style.Color) else Menu.Text
			phrase.TextStrokeColor3 = Menu.HeaderStroke
			phrase.TextStrokeTransparency = 0.25
			phrase.TextXAlignment = Enum.TextXAlignment.Left
			phrase.Text = text
			phrase.MaxVisibleGraphemes = 0
			local x = measure(text, size, style) -- inferred equivalent call
			local yOffset = math.ceil(size * 1.22)
			local udim = UDim2.fromOffset(xOffset, (i - 1) * yOffset)
			phrase.Position = udim
			phrase.Size = UDim2.fromOffset(x + 4, yOffset)
			phrase.ZIndex = self.parent.ZIndex + 1
			phrase.Parent = self.parent
			local effect = style and style.Effect
			if effect == "Metal" then
				local uiGradient = Instance.new("UIGradient")
				uiGradient.Rotation = 90
				uiGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(149, 181, 215)),
					ColorSequenceKeypoint.new(0.42, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(0.51, Color3.fromRGB(157, 178, 201)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(237, 248, 255)),
				})
				uiGradient.Parent = phrase
			end
			table.insert(self.fragments, { label = phrase, at = udim, first = first, last = last, effect = effect })
			xOffset += x
			first = last + 1
		end
	end
end

function DialogueView:show(p, p2)
	if not self.page or p > self.page.Last or p < self.page.First then
		for _, page in self.pages do
			if p <= page.Last then
				if self.page == page then
					break
				end
				self:mount(page)
				break
			end
		end
	end

	for _, fragment in self.fragments do
		local count = math.clamp(p - fragment.first + 1, 0, fragment.last - fragment.first + 1)
		if count ~= fragment.count then
			fragment.count = count
			fragment.label.MaxVisibleGraphemes = count
		end
		if (fragment.effect == "Wave" or fragment.effect == "Shake") and count > 0 then
			local udim = UDim2.new()
			if not GuiService.ReducedMotionEnabled then
				if fragment.effect == "Shake" then
					udim = UDim2.fromOffset(math.sin(p2 * 59) * 1.5, math.cos(p2 * 73) * 1.8)
				elseif fragment.effect == "Wave" then
					udim = UDim2.fromOffset(0, math.sin(p2 * 6 + fragment.first) * 2)
				end
			end
			fragment.label.Position = fragment.at + udim
		end
	end
end
return DialogueView