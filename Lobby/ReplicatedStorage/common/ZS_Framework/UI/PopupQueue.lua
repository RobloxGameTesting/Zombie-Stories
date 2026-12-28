local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MarauderLoading = require(ReplicatedStorage.common.ZS_Framework.UI.MarauderLoading)

local PopupQueue = {}

PopupQueue.Priority = {
	Cutscene = 0,
	Notify = 1,
	DailyReward = 2,
	LiveEventInvite = 3,
}

local flag = false
local debounce = false
local list = {}
local ticket = 0

local function waitForLoading()
	if workspace:GetAttribute("PlaceType") ~= "Lobby" then
		return
	end
	local endTime = os.clock() + 30
	while MarauderLoading.GetDismissState("Lobby") == nil and os.clock() < endTime do
		task.wait(0.1)
	end
	MarauderLoading.WaitUntilDismissed("Lobby")
end

local function takeNext()
	local index
	for k, item in list do
		local item2 = list[index]
		if
			not item2
			or item.priority < item2.priority
			or item.priority == item2.priority and item.ticket < item2.ticket
		then
			index = k
		end
	end
	return if index then table.remove(list, index) else nil
end

local function dispatch() -- 1 equivalent call inferred from this helper
	if flag or debounce or #list == 0 then
		return
	end
	debounce = true
	task.defer(function()
		waitForLoading()
		debounce = false
		local v = if flag then nil else takeNext()
		if v then
			flag = true
			task.spawn(v.thread)
		end
	end)
end

function PopupQueue.Enter(priority: number)
	ticket += 1
	table.insert(list, { priority = priority, ticket = ticket, thread = coroutine.running() })
	dispatch() -- inferred equivalent call
	coroutine.yield()
end

function PopupQueue.Leave()
	flag = false
	task.delay(0.35, dispatch)
end

return PopupQueue