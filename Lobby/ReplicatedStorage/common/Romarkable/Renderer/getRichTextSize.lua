local richTextSizing = Instance.new("ScreenGui")
richTextSizing.Enabled = false
richTextSizing.Name = "RichText_Sizing"

local textLabel = Instance.new("TextLabel")
textLabel.TextWrapped = true
textLabel.RichText = true
textLabel.Parent = richTextSizing

richTextSizing.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

return function(text, textSize, font, vector)
	if type(text) ~= "string" then
		return Vector2.new(0, 0)
	end
	textLabel.Text = text
	textLabel.TextSize = textSize
	textLabel.Font = font
	textLabel.Size = UDim2.new(0, vector.X, 0, vector.Y)

	return textLabel.TextBounds
end