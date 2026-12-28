local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Types = require("../Types")
local Output = require("../Utilities/Output")
local RecycledSpawn = require("../Utilities/RecycledSpawn")

local list = {}
local last = 0
local list2 = {}
local dict = {}

local ClientProcess = {}

function ClientProcess.start()
	debug.setmemorycategory("BridgeNet2")

	local dataRemoteEvent = ReplicatedStorage:WaitForChild("dataRemoteEvent")
	local metaRemoteEvent = ReplicatedStorage:WaitForChild("metaRemoteEvent")

	dataRemoteEvent.OnClientEvent:Connect(function(p)
		table.insert(list2, p)
	end)

	RunService.PostSimulation:Connect(function()
		debug.profilebegin("BridgeNet2")

		if last > 0 then
			dataRemoteEvent:FireServer({ table.unpack(list, 1, last) })
			last = 0
			table.clear(list)
		end

		debug.profilebegin("BridgeNet2:Receive")
		for _, item in list2 do
			for k, v in item do
				local entry = dict[k]

				if not entry then
					continue
				end

				if #entry == 1 then
					local entry2 = entry[1]
					for _, v2 in v do
						RecycledSpawn(entry2, v2)
					end
				else
					for _, v2 in v do
						for _, v3 in entry do
							RecycledSpawn(v3, v2)
						end
					end
				end
			end
		end

		table.clear(list2)
		debug.profileend()
	end)

	task.spawn(function()
		for _ = 1, 15 do
			task.wait()
		end
		metaRemoteEvent:FireServer("1")
	end)
end

function ClientProcess.registerBridge(key)
	dict[key] = {}
end

function ClientProcess.addToQueue(a, b)
	list[last + 1] = b
	list[last + 2] = a
	last += 2
end

function ClientProcess.connect(key, callback)
	table.insert(dict[key], callback)

	return function()
		local index = table.find(dict[key], callback)
		table.remove(dict[key], index)
	end
end

return ClientProcess