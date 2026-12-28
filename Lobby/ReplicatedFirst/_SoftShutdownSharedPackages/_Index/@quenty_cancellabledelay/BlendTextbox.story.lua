local loaded = require(game:GetService("ServerScriptService"):FindFirstChild("LoaderUtils", true).Parent).load(script)

local Blend = loaded("Blend")
local Maid = loaded("Maid")

return function(parent)
	local maid = Maid.new()

	local text = Blend.State("hi")

	maid:GiveTask(Blend.New("Frame")({
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Parent = parent,
		[Blend.Children] = {
			Blend.New("TextBox")({
				Size = UDim2.new(0, 200, 0, 50),
				Text = text,
				[Blend.OnChange("Text")] = text,
				[Blend.OnEvent("Focused")] = function()
					print("Focused")
				end,

				[function(p) return p.Focused end] = function()
					print("Focused (via func)")
				end,

				[function(instance): RBXScriptSignal
					return instance:GetPropertyChangedSignal("Text")
				end] = function()
					print("Property changed from :GetPropertyChangedSignal()")
				end,
			}),

			Blend.New("TextBox")({
				Size = UDim2.new(0, 200, 0, 50),
				[Blend.OnChange("Text")] = text,
				Text = text,
			}),

			Blend.New("UIListLayout")({ Padding = UDim.new(0, 10) }),
		},
	}):Subscribe())

	return function()
		maid:DoCleaning()
	end
end