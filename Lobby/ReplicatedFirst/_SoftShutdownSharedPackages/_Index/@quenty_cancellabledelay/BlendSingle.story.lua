local loaded = require(game:GetService("ServerScriptService"):FindFirstChild("LoaderUtils", true).Parent).load(script)

local Maid = loaded("Maid")
local Observable = loaded("Observable")
local Blend = loaded("Blend")

return function(parent)
	local maid = Maid.new()

	local state = Blend.State("a")

	local single = Blend.Single(Blend.Dynamic(state, function(text)
		return Blend.New("TextLabel")({
			Parent = parent,
			Text = text,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 0.5,
			[function()
				return Observable.new(function()
					local maid = Maid.new()

					print("Made for", text)
					maid:GiveTask(function()
						print("Cleaning up", text)
					end)

					return maid
				end)
			end] = true,
		})
	end))

	maid:GiveTask(single:Subscribe())

	state.Value = "b"

	return function()
		maid:DoCleaning()
	end
end