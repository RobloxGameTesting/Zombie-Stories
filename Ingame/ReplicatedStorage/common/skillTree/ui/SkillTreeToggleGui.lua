local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)

local Children = Fusion.Children
local OnEvent = Fusion.OnEvent

return function(data)
	local scope = data.scope

	local visible = scope:Computed(function(use): boolean
		local isOpen = data.IsOpen
		if isOpen == nil then
			return true
		end
		return not use(isOpen)
	end)

	local screenGui = scope:New("ScreenGui")({
		Name = "SkillTreeToggleGui",
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false,

		[Children] = {
			scope:New("TextButton")({
				Name = "TextButton",
				BackgroundColor3 = Color3.fromRGB(49, 183, 255),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/TitilliumWeb.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.0121, 0.468),
				Size = UDim2.fromOffset(200, 50),
				Text = "Open Skill Tree",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				Visible = visible,
				[OnEvent("Activated")] = function()
					if data.OnOpen then
						data.OnOpen()
					end
				end,

				[Children] = {
					scope:New("UICorner")({ Name = "UICorner" }),

					scope:New("UIPadding")({
						Name = "UIPadding",
						PaddingBottom = UDim.new(0.1, 0),
						PaddingLeft = UDim.new(0.1, 0),
						PaddingRight = UDim.new(0.1, 0),
					}),

					scope:New("UIStroke")({
						Name = "UIStroke",
						Thickness = 1.5,
					}),

					scope:New("UIStroke")({
						Name = "UIStroke2",
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Thickness = 1.5,
						Transparency = 0.5,
					}),
				},
			}),
		},
	})

	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return screenGui
end