local UserInputService = game:GetService("UserInputService")

local class = {}
local v = { __index = class }

function class.new()
	local self = { connections = {} }
	return setmetatable(self, v)
end

function class.BindToInput(input, key, callback, ...)
	local args = { ... }
	input.connections[key] = {}

	for i = 1, #args do
		local arg = args[i]
		input.connections[key][arg] = {
			UserInputService.InputBegan:Connect(function(input, _)
				if input.KeyCode == arg then
					callback(key, input.UserInputState, input)
				end
			end),

			UserInputService.InputChanged:Connect(function(input, _)
				if input.KeyCode == arg then
					callback(key, input.UserInputState, input)
				end
			end),

			UserInputService.InputEnded:Connect(function(input, _)
				if input.KeyCode == arg then
					callback(key, input.UserInputState, input)
				end
			end),
		}
	end
end

function class.UnbindAction(p, key)
	for _, v in next, p.connections[key] do
		for i = 1, #v do
			v[i]:Disconnect()
		end
	end
	p.connections[key] = nil
end

return class.new()