local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

local Children = Fusion.Children

return function(billboardGui)
	local scope = billboardGui.scope
	local cornerRadius = billboardGui.CornerRadius or 128
	local strokeThickness = billboardGui.StrokeThickness or 50
	local lockImage = billboardGui.LockImage or "rbxassetid://6031082533"
	local v = billboardGui.ShowLockIcon == nil or billboardGui.ShowLockIcon
	local zOffset = billboardGui.ZOffset or 0
	local textMaxSize = billboardGui.TextMaxSize or Vector2.new(2000, 514)

	local visible = scope:Computed(function(use)
		local locked = billboardGui.Locked
		if locked == nil then
			return true
		end
		return use(locked)
	end)

	local text = scope:Computed(function(use)
		local requiresText = billboardGui.RequiresText
		if requiresText == nil then
			return ""
		end
		return use(requiresText)
	end)

	local alwaysOnTop = scope:Computed(function(use)
		if billboardGui.AlwaysOnTop ~= nil then
			return use(billboardGui.AlwaysOnTop)
		end
		return use(visible)
	end)

	local scopeVisible = scope:Computed(function(use)
		if not v then
			return false
		end
		return use(visible)
	end)

	local backgroundTransparency = scope:Computed(function(use)
		return if use(visible) then 0.3 else 0.7
	end)

	return scope:New("SurfaceGui")({
		Name = "LockOverlay",
		Face = Enum.NormalId.Top,
		ResetOnSpawn = false,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		AlwaysOnTop = alwaysOnTop,
		ZOffset = zOffset,
		Adornee = billboardGui.Adornee,

		[Children] = {
			scope:New("Frame")({
				Name = "Frame",
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = backgroundTransparency,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),

				[Children] = {
					scope:New("UICorner")({
						Name = "UICorner",
						CornerRadius = UDim.new(0, cornerRadius),
					}),

					scope:New("UIStroke")({
						Name = "UIStroke",
						Thickness = strokeThickness,
					}),

					scope:New("UIPadding")({
						Name = "UIPadding",
						PaddingLeft = UDim.new(0, 15),
						PaddingRight = UDim.new(0, 15),
					}),

					scope:New("UIListLayout")({
						Name = "UIListLayout",
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),

					scope:New("ImageLabel")({
						Name = "LockIcon",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Image = lockImage,
						LayoutOrder = 1,
						ScaleType = Enum.ScaleType.Fit,
						Size = UDim2.fromScale(1, 0.5),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						Visible = scopeVisible,
						[Children] = {
							scope:New("UISizeConstraint")({
								Name = "UISizeConstraint",
								MaxSize = Vector2.new(1500, 1280),
							}),
						},
					}),

					scope:New("TextLabel")({
						Name = "Requires",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Font = Theme.Menu.Fonts.Header,
						LayoutOrder = 2,
						Position = UDim2.fromScale(0.5, 0.7),
						RichText = true,
						Size = UDim2.fromScale(1, 0.2),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						Text = text,
						TextColor3 = Theme.Menu.Text,
						TextScaled = true,
						TextSize = 14,
						TextWrapped = true,
						Visible = visible,
						ZIndex = 2,

						[Children] = {
							scope:New("UIStroke")({
								Name = "UIStroke",
								Thickness = 0.06,
							}),

							scope:New("UISizeConstraint")({
								Name = "UISizeConstraint",
								MaxSize = textMaxSize,
							}),
						},
					}),
				},
			}),
		},
	})
end