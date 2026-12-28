local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)
local LobbyUISpring = require(ReplicatedStorage.common.LobbyUISpring)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

local Children = Fusion.Children
local OnEvent = Fusion.OnEvent

local list = {
	[0] = Theme.Colors.Rarity.Stock,
	[1] = Theme.Colors.Rarity.Typical,
	[2] = Theme.Colors.Rarity.Unique,
	[3] = Theme.Colors.Rarity.Rare,
	[4] = Theme.Colors.Rarity.Mythical,
}

local colors = {
	[0] = Color3.fromRGB(76, 76, 76),
	[1] = Color3.fromRGB(41, 86, 44),
	[2] = Color3.fromRGB(23, 59, 102),
	[3] = Color3.fromRGB(102, 61, 20),
	[4] = Color3.fromRGB(58, 19, 102),
}

local Text = Theme.Menu.Text
local Border = Theme.Menu.Border

local function maxTextSize(p: number, p2: number, p3: number): number -- 2 equivalent calls inferred from this helper
	return math.floor(p * p2 / p3 * 0.97)
end

return function(billboardGui)
	local scope = billboardGui.scope
	local v = billboardGui.Adornee.Size.Z * 50
	local maxTextSize2 = maxTextSize(v, 0.22, 2) -- inferred equivalent call
	local rounded = math.floor(maxTextSize2 * 0.75)
	local maxTextSize3 = maxTextSize(v, 0.34, 4) -- inferred equivalent call
	local text = scope:Computed(function(use): string
		local currentRank = use(billboardGui.CurrentRank)
		local maxRank = use(billboardGui.MaxRank)
		return `{currentRank}/{maxRank}`
	end)

	local visible = scope:Computed(function(use)
		local showDescription = billboardGui.ShowDescription
		if showDescription == nil then
			return false
		end
		return use(showDescription)
	end)

	local scopeVisible = scope:Computed(function(use)
		return not use(visible)
	end)

	local visible2 = scope:Computed(function(use): boolean
		local isPurchasable = billboardGui.IsPurchasable
		if isPurchasable == nil then
			return false
		end
		return not use(isPurchasable)
	end)

	local computed = scope:Computed(function(use)
		return use(billboardGui.CurrentRank) >= 1
	end)

	local scopeComputed = scope:Computed(function(use)
		local isSelected = billboardGui.IsSelected
		if isSelected == nil then
			return false
		end
		return use(isSelected)
	end)

	local computed2 = scope:Computed(function(use)
		local isHovered = billboardGui.IsHovered
		if isHovered == nil then
			return false
		end
		return use(isHovered)
	end)

	local backgroundColor = scope:Computed(function(use)
		local tier = billboardGui.Tier and use(billboardGui.Tier) or 0
		if use(computed) then
			return list[tier] or list[0]
		end
		return colors[tier] or colors[0]
	end)

	local color = scope:Computed(function(use)
		if use(scopeComputed) then
			return Text
		end
		if use(computed) then
			local tier = billboardGui.Tier and use(billboardGui.Tier) or 0
			return list[tier] or Border
		end
		return Border
	end)

	local computed3 = scope:Computed(function(use): number
		if use(scopeComputed) or use(computed2) then
			return 100
		elseif use(computed) then
			return 50
		end
		return 0
	end)

	local thickness = LobbyUISpring(scope, computed3, 25, 0.8)

	local brightness = scope:Value(1)
	local currentRank = Fusion.peek(billboardGui.CurrentRank)

	scope:Observer(billboardGui.CurrentRank):onBind(function()
		local currentRank2 = Fusion.peek(billboardGui.CurrentRank)

		if currentRank2 > currentRank then
			task.spawn(function()
				local elapsed = 0
				while elapsed < 0.5 do
					local dt = task.wait()
					elapsed += dt
					local progress = math.min(elapsed / 0.5, 1)

					local cos = math.cos(progress * math.pi / 2)
					brightness:set(cos * 1 + 1)
				end
				brightness:set(1)
			end)
		end

		currentRank = currentRank2
	end)

	local function createUIGradient() -- 2 equivalent calls inferred from this helper
		return scope:New("UIGradient")({
			Name = "UIGradient",
			Color = Theme.Menu.Shade,
			Rotation = Theme.Menu.ShadeRotation,
		})
	end

	local sound = scope:New("Sound")({
		Name = "RBLX UI Swipe (SFX)",
		SoundId = "rbxassetid://10128766965",
	})

	local sound2 = scope:New("Sound")({
		Name = "RBLX UI Back (SFX)",
		SoundId = "rbxassetid://10066914500",
	})

	local flag = false

	scope:Observer(visible):onBind(function()
		local currentVisible = Fusion.peek(visible)

		if not flag then
			flag = true
			return
		end

		if currentVisible then
			sound:Play()
		else
			sound2:Play()
		end
	end)

	return scope:New("SurfaceGui")({
		Name = "SkillGui",
		Face = Enum.NormalId.Top,
		ClipsDescendants = false,
		LightInfluence = 0,
		Brightness = brightness,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = 50,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Adornee = billboardGui.Adornee,
		ResetOnSpawn = false,

		[Children] = {
			scope:New("TextButton")({
				Name = "ClickDetector",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Text = "",
				ZIndex = 10,

				[OnEvent("Activated")] = function()
					if billboardGui.OnClick then
						billboardGui.OnClick()
					end
				end,

				[OnEvent("MouseEnter")] = function()
					if billboardGui.OnHoverEnter then
						billboardGui.OnHoverEnter()
					end
				end,

				[OnEvent("MouseLeave")] = function()
					if billboardGui.OnHoverLeave then
						billboardGui.OnHoverLeave()
					end
				end,
			}),

			scope:New("Frame")({
				Name = "Frame",
				BackgroundColor3 = backgroundColor,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Visible = scopeVisible,
				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					createUIGradient(), -- inferred equivalent call
					sound2,
					scope:New("ImageLabel")({
						Name = "ImageLabel",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Position = UDim2.fromScale(0.5, 0.31),
						Size = UDim2.fromScale(0.52, 0.52),
						ScaleType = Enum.ScaleType.Fit,
						Image = billboardGui.Icon or "rbxassetid://3187426822",
					}),

					scope:New("TextLabel")({
						Name = "SkillName",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Position = UDim2.fromScale(0.5, 0.69),
						Size = UDim2.fromScale(0.9, 0.22),
						Font = Theme.Menu.Fonts.Header,
						Text = billboardGui.SkillName,
						TextColor3 = Theme.Menu.Text,
						TextSize = maxTextSize2,
						TextScaled = true,
						TextWrapped = true,
						RichText = true,
						ZIndex = 2,
						[Children] = {
							scope:New("UITextSizeConstraint")({ MaxTextSize = maxTextSize2 }),
						},
					}),

					scope:New("TextLabel")({
						Name = "UpgradeLevel",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Position = UDim2.fromScale(0.5, 0.9),
						Size = UDim2.fromScale(0.78, 0.12),
						Font = Theme.Menu.Fonts.Header,
						Text = text,
						TextColor3 = Theme.Menu.Text,
						TextSize = rounded,
						TextScaled = true,
						TextWrapped = true,
						RichText = true,
						ZIndex = 2,
						[Children] = {
							scope:New("UITextSizeConstraint")({ MaxTextSize = rounded }),
						},
					}),

					scope:New("Frame")({
						Name = "Locked",
						BackgroundColor3 = Color3.fromRGB(0, 0, 0),
						BackgroundTransparency = 0.2,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Size = UDim2.fromScale(1, 1),
						Visible = visible2,
						ZIndex = 1,
					}),
				},
			}),

			scope:New("Frame")({
				Name = "DescFrame",
				BackgroundColor3 = backgroundColor,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Visible = visible,
				[Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
					createUIGradient(), -- inferred equivalent call
					sound,
					scope:New("ImageLabel")({
						Name = "ImageLabel",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Image = billboardGui.Icon or "rbxassetid://3187426822",
						ImageColor3 = Theme.Menu.Text,
						ImageTransparency = 0.1,
						Position = UDim2.fromScale(0.5, 0.13),
						ScaleType = Enum.ScaleType.Fit,
						Size = UDim2.fromScale(0.2, 0.2),
					}),

					scope:New("TextLabel")({
						Name = "SkillName",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Font = Theme.Menu.Fonts.Header,
						Position = UDim2.fromScale(0.5, 0.36),
						RichText = true,
						Size = UDim2.fromScale(0.88, 0.22),
						Text = billboardGui.SkillName,
						TextColor3 = Theme.Menu.Text,
						TextSize = maxTextSize2,
						TextScaled = true,
						TextWrapped = true,
						ZIndex = 2,
						[Children] = {
							scope:New("UITextSizeConstraint")({ MaxTextSize = maxTextSize2 }),
						},
					}),

					scope:New("TextLabel")({
						Name = "UpgradeLevel",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Font = Theme.Menu.Fonts.Header,
						Position = UDim2.fromScale(0.5, 0.535),
						RichText = true,
						Size = UDim2.fromScale(0.55, 0.11),
						Text = text,
						TextColor3 = Theme.Menu.Text,
						TextSize = rounded,
						TextScaled = true,
						TextWrapped = true,
						ZIndex = 2,
						[Children] = {
							scope:New("UITextSizeConstraint")({ MaxTextSize = rounded }),
						},
					}),

					scope:New("TextLabel")({
						Name = "Description",
						AnchorPoint = Vector2.new(0.5, 0),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Font = Theme.Menu.Fonts.Body,
						Position = UDim2.fromScale(0.5, 0.6),
						RichText = false,
						Size = UDim2.fromScale(1, 0.34),
						Text = billboardGui.Description or "",
						TextColor3 = Theme.Menu.Text,
						TextSize = maxTextSize3,
						TextScaled = true,
						TextWrapped = true,
						ZIndex = 2,
						[Children] = {
							scope:New("UITextSizeConstraint")({ MaxTextSize = maxTextSize3 }),
						},
					}),

					scope:New("UIPadding")({
						Name = "UIPadding",
						PaddingLeft = UDim.new(0.03, 0),
						PaddingRight = UDim.new(0.03, 0),
					}),
				},
			}),

			scope:New("Frame")({
				Name = "Outline",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 6,

				[Children] = {
					scope:New("UIStroke")({
						Name = "UIStroke",
						Color = color,
						LineJoinMode = Enum.LineJoinMode.Bevel,
						Thickness = thickness,
					}),
				},
			}),
		},
	})
end