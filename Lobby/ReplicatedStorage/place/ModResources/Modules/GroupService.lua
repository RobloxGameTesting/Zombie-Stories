local GroupService = {}
local GroupService2 = game:GetService("GroupService")

local function PagesToArray(async)
	local list = {}
	while true do
		for _, item in next, async:GetCurrentPage() do
			list[#list + 1] = item
		end
		if async.IsFinished then
			break
		end
		pcall(async.AdvanceToNextPageAsync, async)
	end
end

function GroupService:GetRankInGroupAsync(p, id)
	local groupsAsync = GroupService:GetGroupsAsync(p)
	for i = 1, #groupsAsync do
		local entry = groupsAsync[i]
		if entry.Id == id then
			return entry.Rank
		end
	end
	return 0
end

function GroupService:GetRoleInGroupAsync(p, id)
	local groupsAsync = GroupService:GetGroupsAsync(p)
	for i = 1, #groupsAsync do
		local entry = groupsAsync[i]
		if entry.Id == id then
			return entry.Role
		end
	end
	return "Guest"
end

function GroupService:GetPrimaryGroupAsync(p)
	local groupsAsync = GroupService:GetGroupsAsync(p)
	for i = 1, #groupsAsync do
		local entry = groupsAsync[i]
		if entry.IsPrimary then
			return entry
		end
	end
	return nil
end

function GroupService:IsInGroupAsync(p, id): boolean
	local groupsAsync = GroupService:GetGroupsAsync(p)
	for i = 1, #groupsAsync do
		if groupsAsync[i].Id == id then
			return true
		end
	end
	return false
end

function GroupService:IsPrimaryGroupAsync(p): boolean
	local groupsAsync = GroupService:GetGroupsAsync(p)
	for i = 1, #groupsAsync do
		if groupsAsync[i].IsPrimary then
			return true
		end
	end
	return false
end

function GroupService:IsGroupAlly(p, id): boolean
	local groupAlliesAsync = GroupService:GetGroupAlliesAsync(p)
	for i = 1, #groupAlliesAsync do
		if groupAlliesAsync[i].Id == id then
			return true
		end
	end
	return false
end

function GroupService:IsGroupEnemy(p, id): boolean
	local groupEnemiesAsync = GroupService:GetGroupEnemiesAsync(p)
	for i = 1, #groupEnemiesAsync do
		if groupEnemiesAsync[i].Id == id then
			return true
		end
	end
	return false
end

function GroupService:GetGroupAlliesAsync(p)
	local success, alliesAsync = pcall(GroupService2.GetAlliesAsync, GroupService2, p)
	return success and alliesAsync and PagesToArray(alliesAsync)
end

function GroupService:GetEnemiesAsync(p)
	local success, enemiesAsync = pcall(GroupService2.GetEnemiesAsync, GroupService2, p)
	return success and enemiesAsync and PagesToArray(enemiesAsync)
end

function GroupService:GetGroupsAsync(player)
	local success, groupsAsync = pcall(GroupService2.GetGroupsAsync, GroupService2, player.UserId)
	return success and groupsAsync or {}
end

function GroupService:GetGroupInfoAsync(p)
	local success, groupInfoAsync = pcall(GroupService2.GetGroupInfoAsync, GroupService2, p)
	return success and groupInfoAsync or {}
end

return GroupService