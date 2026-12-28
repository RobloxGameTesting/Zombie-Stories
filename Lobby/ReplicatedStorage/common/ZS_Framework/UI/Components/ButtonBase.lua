local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Children, OnEvent, peek = Fusion.Children, Fusion.OnEvent, Fusion.peek

return function(props)
	local scope = props.scope

	local disabled = props.Disabled or scope:Value(false)
	local isHovering = props.isHovering or scope:Value(false)
	local isHeldDown = props.isHeldDown or scope:Value(false)

	return scope:New("TextButton")({
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),

		TextTransparency = 1,
		BackgroundTransparency = 1,

		[OnEvent("Activated")] = function()
			if props.OnClick ~= nil and not peek(disabled) then
				props.OnClick()
			end
		end,

		[OnEvent("MouseButton1Down")] = function()
			isHeldDown:set(true)
		end,
		[OnEvent("MouseButton1Up")] = function()
			isHeldDown:set(false)
		end,

		[OnEvent("MouseEnter")] = function()
			isHovering:set(true)
		end,
		[OnEvent("MouseLeave")] = function()
			isHeldDown:set(false)
			isHovering:set(false)
		end,

		[Children] = {},
	})
end