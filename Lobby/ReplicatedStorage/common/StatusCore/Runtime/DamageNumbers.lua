local RunService = game:GetService("RunService")

local StatusCoreEvent = require(game.ReplicatedStorage.common.RedEvents.Framework.StatusCoreEvent)

local DamageNumbers = {}

local isServer = RunService:IsServer()

local amounts = {}
local flag = false

local function flush()
	flag = false
	local damage = {}
	for id, amount in amounts do
		for name, amount2 in amount do
			table.insert(damage, { id = id, name = name, amount = amount2 })
		end
	end
	amounts = {}
	if #damage > 0 then
		StatusCoreEvent:FireAllClients({ damage = damage })
	end
end

function DamageNumbers.Report(key: number?, key2: string?, p: number)
	if not (isServer and key and key2 and p > 0) then
		return
	end
	local amount = amounts[key]
	if not amount then
		amount = {}
		amounts[key] = amount
	end
	amount[key2] = (amount[key2] or 0) + p

	if not flag then
		flag = true
		task.delay(0.2, flush)
	end
end

return DamageNumbers