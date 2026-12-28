local TweenService = game:GetService("TweenService")
local CardConfig = require(script.Parent.CardConfig)

local CardBuilder = {}
local dict = {}

function CardBuilder.Build()
	local zsTeleportCard = Instance.new("ScreenGui")
	zsTeleportCard.Name = "ZSTeleportCard"
	zsTeleportCard.DisplayOrder = 10004
	zsTeleportCard.IgnoreGuiInset = true
	zsTeleportCard.ResetOnSpawn = false
	zsTeleportCard.ScreenInsets = Enum.ScreenInsets.None
	zsTeleportCard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	zsTeleportCard:SetAttribute("IsArrivingTeleportCard", false)

	zsTeleportCard.Enabled = false

	local card = Instance.new("CanvasGroup")
	card.Name = "Card"
	card.BackgroundColor3 = Color3.new(0, 0, 0)
	card.BorderSizePixel = 0
	card.Size = UDim2.fromScale(1, 1)
	card.GroupTransparency = 0
	card.Parent = zsTeleportCard

	local backdrop = Instance.new("ImageLabel")
	backdrop.Name = "Backdrop"
	backdrop.BackgroundColor3 = Color3.new(0, 0, 0)
	backdrop.BackgroundTransparency = 0
	backdrop.BorderSizePixel = 0
	backdrop.Size = UDim2.fromScale(1, 1)

	backdrop.ScaleType = Enum.ScaleType.Crop
	backdrop.Image = ""
	backdrop.Parent = card

	local destinationText = Instance.new("TextLabel")
	destinationText.Name = "DestinationText"
	destinationText.AnchorPoint = Vector2.new(0.5, 0.5)
	destinationText.BackgroundTransparency = 1
	destinationText.Position = UDim2.fromScale(0.5, 0.5)
	destinationText.Size = UDim2.fromScale(0.8, 0.14)
	destinationText.Font = Enum.Font.GothamMedium
	destinationText.Text = ""
	destinationText.TextColor3 = Color3.new(1, 1, 1)
	destinationText.TextScaled = true
	destinationText.TextStrokeColor3 = Color3.new(0, 0, 0)
	destinationText.TextStrokeTransparency = 0.3
	destinationText.TextWrapped = false
	destinationText.TextXAlignment = Enum.TextXAlignment.Center
	destinationText.TextYAlignment = Enum.TextYAlignment.Center
	destinationText.RichText = true
	destinationText.ZIndex = 2
	destinationText.Parent = card

	local destinationGradient = Instance.new("UIGradient")
	destinationGradient.Name = "DestinationGradient"
	destinationGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(102, 216, 111)),
		ColorSequenceKeypoint.new(0.34, Color3.fromRGB(152, 255, 161)),
		ColorSequenceKeypoint.new(0.44, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.56, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.66, Color3.fromRGB(152, 255, 161)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(102, 216, 111)),
	})
	destinationGradient.Offset = Vector2.new(-1, 0)
	destinationGradient.Parent = destinationText

	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MinTextSize = 18
	uiTextSizeConstraint.MaxTextSize = 256
	uiTextSizeConstraint.Parent = destinationText

	return zsTeleportCard
end

function CardBuilder.StopAccentAnimation(key)
	local entry = dict[key]
	if not entry then
		return
	end
	dict[key] = nil
	if entry.connection then
		entry.connection:Disconnect()
	end
	if entry.sweep then
		entry.sweep:Cancel()
	end
end

function CardBuilder.StartAccentAnimation(instance): boolean
	CardBuilder.StopAccentAnimation(instance)

	local card = instance:FindFirstChild("Card")
	local destinationText = card and card:FindFirstChild("DestinationText")
	local destinationGradient = destinationText and destinationText:FindFirstChild("DestinationGradient")
	if
		not (
			destinationText
			and destinationText:IsA("TextLabel")
			and destinationGradient
			and destinationGradient:IsA("UIGradient")
		)
	then
		return false
	end

	local v = { sweep = nil }
	v.connection = instance.AncestryChanged:Connect(function(_, parent)
		if not parent then
			CardBuilder.StopAccentAnimation(instance)
		end
	end)
	dict[instance] = v
	task.spawn(function()
		while dict[instance] == v and instance.Parent do
			destinationGradient.Offset = Vector2.new(-1, 0)
			local tween = TweenService:Create(
				destinationGradient,
				TweenInfo.new(
					tonumber(CardConfig.AccentSweepSeconds) or 2.25,
					Enum.EasingStyle.Sine,
					Enum.EasingDirection.InOut
				),
				{ Offset = Vector2.new(1, 0) }
			)
			v.sweep = tween
			tween:Play()
			local playbackState = tween.Completed:Wait()
			v.sweep = nil
			if playbackState ~= Enum.PlaybackState.Completed then
				return
			end
			task.wait(tonumber(CardConfig.AccentPauseSeconds) or 0.7)
		end
	end)
	return true
end

local function resolveImage(p) -- 1 equivalent call inferred from this helper
	if type(p.image) == "string" and p.image ~= "" then
		return p.image
	end
	return CardConfig.Images[p.destMode] or CardConfig.Images.Generic or ""
end

local function escapeRichText(destination): (string, number)
	return tostring(destination):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;")
end

local function resolveDestination(p) -- 2 equivalent calls inferred from this helper
	if type(p.destinationName) == "string" and p.destinationName ~= "" then
		return p.destinationName
	end
	return CardConfig.Destinations[p.destMode] or CardConfig.Destinations.Generic or "your destination"
end

local function buildDestinationText(p): string -- 1 equivalent call inferred from this helper
	return string.format("Traveling to <b>%s</b>", escapeRichText(resolveDestination(p))) -- inferred equivalent call
end

function CardBuilder.Update(instance, p)
	if type(p) ~= "table" then p = {} end

	local card = instance:FindFirstChild("Card")
	local backdrop = card and card:FindFirstChild("Backdrop")
	if backdrop and backdrop:IsA("ImageLabel") then
		backdrop.Image = resolveImage(p) -- inferred equivalent call
	end

	local destinationText = card and card:FindFirstChild("DestinationText")
	if destinationText and destinationText:IsA("TextLabel") then
		destinationText.RichText = true
		destinationText.Text = buildDestinationText(p) -- inferred equivalent call
	end

	instance:SetAttribute("Context", tostring(p.context or instance:GetAttribute("Context") or "Generic"))
	instance:SetAttribute("DestMode", tostring(p.destMode or instance:GetAttribute("DestMode") or "Generic"))
	instance:SetAttribute("DestinationName", resolveDestination(p)) -- inferred equivalent call
end

return CardBuilder