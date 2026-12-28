local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local NumberFormatting = require(script.Parent.NumberFormatting)

local OnEvent = Fusion.OnEvent

local CrateCard = {}

local function imageId(imageId2): string -- 1 equivalent call inferred from this helper
	if imageId2 == nil then
		return ""
	end
	local text = tostring(imageId2)
	return if string.find(text, "^rbxassetid://") then text else "rbxassetid://" .. text
end

function CrateCard.Create(scope, props)
	local item = props.Item
	local isDisabled = item.IsDisabled == true
	local insufficientFlash = props.InsufficientFlash
	local insufficientAlpha = props.InsufficientAlpha

	local function flashTransparency(x) -- 3 equivalent calls inferred from this helper
		if insufficientFlash and insufficientAlpha then
			return (scope:Computed(function(use)
				local currentInsufficientAlpha
				if use(insufficientFlash) == tostring(item.CrateId) then
					currentInsufficientAlpha = use(insufficientAlpha)
				else
					currentInsufficientAlpha = 1
				end
				return x + (1 - x) * currentInsufficientAlpha
			end))
		end
		return 1
	end
	local function flashStroke(p) -- 2 equivalent calls inferred from this helper
		if insufficientFlash and insufficientAlpha then
			return (scope:Computed(function(use)
				local currentInsufficientAlpha
				if use(insufficientFlash) == tostring(item.CrateId) then
					currentInsufficientAlpha = use(insufficientAlpha)
				else
					currentInsufficientAlpha = 1
				end
				return p:Lerp(Theme.Colors.CloseButton, 1 - currentInsufficientAlpha)
			end))
		end
		return p
	end

	return UIKit.Card({
		scope = scope,
		Name = "Crate_" .. tostring(item.CrateId),
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		ClipsDescendants = true,
		StrokeColor3 = flashStroke(Theme.Menu.Border), -- inferred equivalent call
		StrokeHoverColor3 = flashStroke(Theme.Menu.AccentCyan), -- inferred equivalent call
		InteractionEnabled = props.InteractionEnabled,
		HoverScale = 1.035,
		OnClick = function()
			if not isDisabled then
				props.OnActivate(item)
			end
		end,
		Children = {
			scope:New("ImageLabel")({
				Name = "CrateArtwork",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Theme.Menu.PanelInset,
				BackgroundTransparency = 0.12,
				BorderSizePixel = 0,
				Image = imageId(item.ImageId), -- inferred equivalent call
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = Theme.ZIndex.Content + 1,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					scope:New("UIGradient")({
						Color = Theme.Menu.Shade,
						Rotation = Theme.Menu.ShadeRotation,
					}),
				},
			}),
			scope:New("Frame")({
				Name = "ReadabilityShade",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.66,
				BorderSizePixel = 0,
				ZIndex = Theme.ZIndex.Content + 2,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
				},
			}),
			scope:New("TextLabel")({
				Name = "CrateName",
				Position = UDim2.fromOffset(14, 12),
				Size = UDim2.new(1, -78, 0, 42),
				BackgroundTransparency = 1,
				Text = string.upper(tostring(item.Name or item.CrateId or "LOOT BOX")),
				Font = Theme.Menu.Fonts.Header,
				TextColor3 = if isDisabled then Theme.Menu.TextMuted else Theme.Menu.Text,
				TextSize = 22,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = Theme.ZIndex.Content + 3,
				[scope.Children] = {
					scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = 1 }),
				},
			}),
			UIKit.PriceTag({
				scope = scope,
				Name = "Price",
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -10, 1, -10),
				Size = UDim2.fromOffset(138, 34),
				Text = if isDisabled then "SOLD OUT"
					elseif item.Currency == "Robux"
					then props.PriceText or item.PriceText or "LOADING..."
					else NumberFormatting.NormalizeZBucksText(
						item.PriceText
							or item.ButtonText
							or item.Price and NumberFormatting.ZBucks(item.Price)
							or "OPEN"
					),

				BackgroundColor3 = if isDisabled then Theme.Menu.PanelInset else Theme.Menu.NavigationColors.Play.Fill,
				TextColor3 = if isDisabled then Theme.Menu.TextMuted
					elseif item.Currency == "Robux"
					then Theme.Colors.RobuxPrice
					else Theme.Menu.Text,
				StrokeColor3 = if isDisabled then Theme.Menu.Border
					elseif item.Currency == "Robux"
					then Theme.Colors.RobuxPrice
					else Theme.Colors.ZBucksGreen,
				ZIndex = Theme.ZIndex.Content + 3,
			}),
			scope:New("TextButton")({
				Name = "InspectContents",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -10, 0, 10),
				Size = UDim2.fromOffset(44, 44),
				AutoButtonColor = false,
				BackgroundColor3 = Theme.Menu.PanelInset,
				Text = "",
				ZIndex = Theme.ZIndex.Content + 7,
				[OnEvent("Activated")] = function()
					props.OnInspect(item)
				end,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 8) }),
					scope:New("UIStroke")({ Color = Theme.Menu.AccentCyan, Thickness = 2 }),
					scope:New("UIGradient")({ Color = Theme.Menu.ButtonGradient }),
					scope:New("ImageLabel")({
						Name = "MagnifyIcon",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(24, 24),
						BackgroundTransparency = 1,
						Image = "rbxassetid://73669796463597",
						ImageColor3 = Theme.Menu.AccentCyan,
						ScaleType = Enum.ScaleType.Fit,
						ZIndex = Theme.ZIndex.Content + 8,
					}),
				},
			}),
			scope:New("Frame")({
				Name = "Insufficient",
				Size = UDim2.fromScale(1, 1),
				Active = false,
				BackgroundColor3 = Theme.Colors.CloseButton,
				BackgroundTransparency = flashTransparency(0.4), -- inferred equivalent call
				BorderSizePixel = 0,
				ZIndex = Theme.ZIndex.Content + 9,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					scope:New("TextLabel")({
						Name = "Label",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.new(1, -24, 0, 36),
						BackgroundTransparency = 1,
						Text = "NOT ENOUGH ZBUCKS",
						Font = Theme.Menu.Fonts.Header,
						TextColor3 = Theme.Menu.Text,
						TextSize = 24,
						TextTransparency = flashTransparency(0), -- inferred equivalent call
						ZIndex = Theme.ZIndex.Content + 10,
						[scope.Children] = {
							scope:New("UIStroke")({
								Color = Theme.Menu.HeaderStroke,
								Thickness = 1,
								Transparency = flashTransparency(0), -- inferred equivalent call
							}),
						},
					}),
				},
			}),
		},
	})
end

return CrateCard