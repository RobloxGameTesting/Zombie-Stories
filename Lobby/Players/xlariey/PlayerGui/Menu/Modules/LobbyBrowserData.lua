local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)

return function(scope, instance)
	local queues = scope:Value({})
	local friends = scope:Value({})
	local portraits = scope:Value({})
	local byQueueUid = {}
	local connections = {}
	local userIdSet = {}
	local flag = true
	local attributeChanged = false
	local count = 0
	local fn
	local function lookup(userId) -- 2 equivalent calls inferred from this helper
		if userId <= 0 or userIdSet[userId] then
			return
		end
		userIdSet[userId] = true
		task.spawn(function()
			local success, result = pcall(function()
				return Players.LocalPlayer:IsFriendsWith(userId)
			end)
			if not flag then
				return
			end
			local clone = table.clone(Fusion.peek(friends))
			clone[userId] = success and result == true
			friends:set(clone)
			if not success then
				task.delay(30, function()
					if flag then
						userIdSet[userId] = nil
						lookup(userId)
					end
				end)
			end
			local success2, result2 = pcall(function()
				return Players:GetUserThumbnailAsync(
					userId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				)
			end)
			if flag and success2 then
				local clone2 = table.clone(Fusion.peek(portraits))
				clone2[userId] = result2
				portraits:set(clone2)
			end
		end)
	end
	local function changed() -- 2 equivalent calls inferred from this helper
		if attributeChanged or not flag then
			return
		end
		attributeChanged = true
		task.defer(function()
			attributeChanged = false
			if flag then
				fn()
			end
		end)
	end
	local function watch(valueBase) -- 3 equivalent calls inferred from this helper
		if connections[valueBase] then
			return
		end
		connections[valueBase] = if valueBase:IsA("ValueBase")
			then valueBase.Changed:Connect(changed)
			else valueBase.AttributeChanged:Connect(changed)
	end
	fn = function()
		local byQueueUid2 = {}
		for _, child in ipairs(instance:GetChildren()) do
			local queueUid = child:GetAttribute("QueueUid")

			local story = child:FindFirstChild("Story")
			local chapter = child:FindFirstChild("Chapter")
			local difficulty = child:FindFirstChild("Difficulty")
			local players = child:FindFirstChild("Players")
			if type(queueUid) == "string" and story and chapter and difficulty and players then
				local members = {}
				for _, child2 in ipairs(players:GetChildren()) do
					local userId = child2:FindFirstChild("UserId")
					if userId then
						table.insert(members, { userId = userId.Value, name = child2.Name })
						lookup(userId.Value) -- inferred equivalent call
					end
				end
				local hostUserId = child:GetAttribute("HostUserId") or 0
				table.sort(members, function(a, b): boolean
					if (a.userId == hostUserId) ~= (b.userId == hostUserId) then
						return a.userId == hostUserId
					end
					return a.userId < b.userId
				end)
				lookup(hostUserId) -- inferred equivalent call

				local modifiers = {}
				local childModifiers = child:FindFirstChild("Modifiers")
				if childModifiers then
					for modifier in string.gmatch(childModifiers.Value, "[^_]+") do
						table.insert(modifiers, modifier)
					end
				end
				table.sort(modifiers)
				local entry = byQueueUid[queueUid]
				local order = entry and entry.order
				if not order then
					count += 1
					order = count
				end
				local status = child:FindFirstChild("Status")
				local v = {
					uid = queueUid,
					story = story.Value,
					chapter = chapter.Value,
					difficulty = difficulty.Value,
					members = members,
					modifiers = modifiers,
					hostUserId = hostUserId,
					friendsOnly = child:GetAttribute("FriendsOnly") == true,
					capacity = child:GetAttribute("Capacity") or 6,
					accepting = child:GetAttribute("AcceptingJoins") == true,
					status = status and status.Value or "Waiting for players",
					order = order,
				}
				byQueueUid2[queueUid] = v
			end
		end
		byQueueUid = byQueueUid2
		queues:set(table.clone(byQueueUid))
	end
	watch(instance) -- inferred equivalent call
	for _, descendant in ipairs(instance:GetDescendants()) do
		watch(descendant) -- inferred equivalent call
	end

	table.insert(
		scope,
		instance.DescendantAdded:Connect(function(descendant)
			watch(descendant) -- inferred equivalent call
			changed() -- inferred equivalent call
		end)
	)

	table.insert(
		scope,
		instance.DescendantRemoving:Connect(function(descendant)
			if connections[descendant] then
				connections[descendant]:Disconnect()
				connections[descendant] = nil
			end
			changed() -- inferred equivalent call
		end)
	)

	table.insert(scope, function()
		flag = false
		for _, connection in pairs(connections) do
			connection:Disconnect()
		end
	end)
	fn()
	return { Queues = queues, Friends = friends, Portraits = portraits }
end