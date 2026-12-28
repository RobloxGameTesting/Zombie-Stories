local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)

local Children = Fusion.Children

return function(p)
	local scope = p.scope

	local state = scope:Value(1)
	local count = 0

	local screenGui = scope:New("ScreenGui")({
		Name = "FadeFrame",
		DisplayOrder = 100,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

		[Children] = {
			scope:New("Frame")({
				Name = "Overlay",
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = state,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
			}),
		},
	})

	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	return {
		gui = screenGui,
		transparency = state,
		fadeIn = function(_, value: number?, callback)
			count += 1
			local thisCount = count
			local v = value or 0.4
			local currentState = Fusion.peek(state)

			local elapsed = 0

			task.spawn(function()
				while elapsed < v do
					local dt = task.wait()
					if thisCount ~= count then
						return
					end
					elapsed += dt
					local progress = math.min(elapsed / v, 1)

					local remaining = 1 - (1 - progress) ^ 2
					state:set(currentState + (0 - currentState) * remaining)
				end
				if thisCount ~= count then
					return
				end
				state:set(0)

				if callback then
					callback()
				end
			end)
		end,

		fadeOut = function(_, value: number?, callback)
			count += 1
			local thisCount = count
			local v = value or 0.4
			local currentState = Fusion.peek(state)

			local elapsed = 0

			task.spawn(function()
				while elapsed < v do
					local dt = task.wait()
					if thisCount ~= count then
						return
					end
					elapsed += dt
					local progress = math.min(elapsed / v, 1)

					local remaining = 1 - (1 - progress) ^ 2
					state:set(currentState + (1 - currentState) * remaining)
				end
				if thisCount ~= count then
					return
				end
				state:set(1)

				if callback then
					callback()
				end
			end)
		end,

		setTransparency = function(_, transparency: number)
			count += 1
			state:set(transparency)
		end,
	}
end