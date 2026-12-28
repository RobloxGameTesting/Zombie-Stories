local loaded = require(game:GetService("ServerScriptService"):FindFirstChild("LoaderUtils", true).Parent).load(script)

local Blend = loaded("Blend")
local Maid = loaded("Maid")

return function(parent)
	local maid = Maid.new()

	local state = Blend.State({ "a", "b", "c" })
	maid:GiveTask(state)

	maid:GiveTask(Blend.New("TextLabel")({
		Parent = parent,
		[Blend.Children] = {
			Blend.New("TextButton")({
				Text = "Add",
				AutoButtonColor = true,
				Size = UDim2.new(0, 100, 0, 20),
				[Blend.OnEvent("Activated")] = function()
					local list = {}
					for _, v in pairs(state.Value) do
						table.insert(list, v)
					end
					table.insert(list, string.char(#list + 97))
					state.Value = list
				end,
			}),
			Blend.ComputedPairs(state, function(_, text)
				print("Compute", text)
				return Blend.New("TextLabel")({
					Text = tostring(text),
					Size = UDim2.new(0, 20, 0, 20),
				})
			end),

			Blend.New("UIListLayout")({ Padding = UDim.new(0, 5) }),
		},
	}):Subscribe())

	return function()
		maid:DoCleaning()
	end
end