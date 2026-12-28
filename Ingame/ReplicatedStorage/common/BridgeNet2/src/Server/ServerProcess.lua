local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local fn = require("./HandleInvalidPlayer")
local Output = require("../Utilities/Output")
local TableKit = require("../../TableKit")
local Types = require("../Types")
local RecycledSpawn = require("../Utilities/RecycledSpawn")

local dict = {}
local byPlayer = {}
local byPlayer2 = {}

local list = {}
local valuesByKey = {}

local dict2 = {}

local function playerAdded(player)
	dict[player] = true

	byPlayer[player] = 0

	byPlayer2[player] = {}

	valuesByKey[player] = {}
end

local ServerProcess = {}

function ServerProcess.start()
	task.spawn(function()
		debug.setmemorycategory("BridgeNet2")

		local metaRemoteEvent = Instance.new("RemoteEvent")
		local dataRemoteEvent = Instance.new("RemoteEvent")

		metaRemoteEvent.Name = "metaRemoteEvent"
		dataRemoteEvent.Name = "dataRemoteEvent"

		metaRemoteEvent.Parent = ReplicatedStorage
		dataRemoteEvent.Parent = ReplicatedStorage

		Players.PlayerAdded:Connect(playerAdded)

		Players.PlayerRemoving:Connect(function(player)
			dict[player] = nil
			byPlayer[player] = nil
			byPlayer2[player] = nil
			valuesByKey[player] = nil
		end)

		metaRemoteEvent.OnServerEvent:Connect(function(player, kind)
			if kind == "1" then
				byPlayer[player] = nil
				dataRemoteEvent:FireClient(player, byPlayer2[player])
				byPlayer2[player] = nil
			end
		end)

		dataRemoteEvent.OnServerEvent:Connect(function(player, p)
			if typeof(p) ~= "table" then
				fn(player)
				return
			end

			table.insert(valuesByKey[player], p)
		end)

		local valuesByKey2 = {}

		local function addContentToQueue(key, id, content)
			local value = valuesByKey2[key]

			if not value then
				valuesByKey2[key] = { [id] = { content } }
			elseif value[id] then
				table.insert(value[id], content)
			else
				value[id] = { content }
			end
		end

		RunService.PostSimulation:Connect(function()
			debug.profilebegin("BridgeNet2")

			debug.profilebegin("BridgeNet2:Send")

			for _, item in list do
				local kind = item.playerContainer.kind

				local value = item.playerContainer.value

				local id = item.id
				local content = item.content

				if kind == "single" then
					addContentToQueue(value, id, content)
				elseif kind == "all" then
					for k in dict do
						addContentToQueue(k, id, content)
					end
				elseif kind == "except" then
					for _, key in value do
						dict[key] = false
					end

					for k, v in dict do
						if v then
							addContentToQueue(k, id, content)
						else
							dict[k] = true
						end
					end
				elseif kind == "set" then
					for _, v in value do
						addContentToQueue(v, id, content)
					end
				end
			end

			for player, value in valuesByKey2 do
				if byPlayer[player] then
					if byPlayer2[player] then
						for k, v in value do
							if byPlayer2[player][k] then
								byPlayer2[player][k] = TableKit.MergeArrays(byPlayer2[player][k], v)
							else
								byPlayer2[player][k] = v
							end
						end
					else
						byPlayer2[player] = value
					end
				else
					dataRemoteEvent:FireClient(player, value)
				end

				valuesByKey2[player] = nil
			end

			table.clear(list)

			debug.profileend()

			debug.profilebegin("BridgeNet2:Receive")

			for k, value in valuesByKey do
				for _, v in value do
					for i = 1, #v, 2 do
						local entry, entry2 = v[i], v[i + 1]

						if typeof(entry2) ~= "string" then
							fn(k)
							break
						end

						local entry3 = dict2[entry2]
						if not entry3 then
							continue
						end

						for _, v2 in entry3 do
							RecycledSpawn(v2, k, entry)
						end
					end
				end

				table.clear(valuesByKey[k])
			end

			debug.profileend()

			debug.profileend()
		end)
	end)
end

function ServerProcess.addToQueue(playerContainer, id, content)
	table.insert(list, {
		playerContainer = playerContainer,
		id = id,
		content = content,
	})
end

function ServerProcess.setInvalidPlayerFunction(invalidPlayerFunction)
	fn = invalidPlayerFunction
end

function ServerProcess.registerBridge(key: string)
	if not dict2[key] then
		dict2[key] = {}
	end
end

function ServerProcess.connect(key: string, callback)
	table.insert(dict2[key], callback)

	return function()
		local index = table.find(dict2[key], callback)
		table.remove(dict2[key], index)
	end
end

return ServerProcess