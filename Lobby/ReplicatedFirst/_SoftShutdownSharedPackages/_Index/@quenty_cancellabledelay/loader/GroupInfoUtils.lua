local Utils = require(script.Parent.Utils)
local Queue = require(script.Parent.Queue)
local LoaderConstants = require(script.Parent.LoaderConstants)

local GroupInfoUtils = {}

function GroupInfoUtils.createGroupInfo()
	return Utils.readonly({
		scriptInfoMap = {},
		packageScriptInfoMap = {},
		packageSet = {},
	})
end

function GroupInfoUtils.groupPackageInfos(packageInfoList, replicationMode)
	assert(type(packageInfoList) == "table", "Bad packageInfoList")
	assert(type(replicationMode) == "string", "Bad replicationMode")

	local queue = Queue.new()
	local set = {}

	for _, packageInfo in pairs(packageInfoList) do
		if not set[packageInfo] then
			set[packageInfo] = true
			queue:PushRight(packageInfo)
		end
	end

	local groupInfos = {}
	local groupInfo = GroupInfoUtils.createGroupInfo()
	while not queue:IsEmpty() do
		local packageInfo = queue:PopLeft()
		if GroupInfoUtils.hasAnythingToReplicate(packageInfo, replicationMode) then
			if GroupInfoUtils.canAddPackageInfoToGroup(groupInfo, packageInfo, replicationMode) then
				GroupInfoUtils.addPackageInfoToGroup(groupInfo, packageInfo, replicationMode)

				if LoaderConstants.GROUP_EACH_PACKAGE_INDIVIDUALLY then
					table.insert(groupInfos, groupInfo)
					groupInfo = GroupInfoUtils.createGroupInfo()
				end
			elseif LoaderConstants.ALLOW_MULTIPLE_GROUPS then
				table.insert(groupInfos, groupInfo)
				groupInfo = GroupInfoUtils.createGroupInfo()
				GroupInfoUtils.addPackageInfoToGroup(groupInfo, packageInfo, replicationMode)
			else
				GroupInfoUtils.addPackageInfoToGroup(groupInfo, packageInfo, replicationMode)

				error("Cannot add package to group")
			end
		end

		for k, _ in pairs(packageInfo.dependencySet) do
			if not set[k] then
				set[k] = true
				queue:PushRight(k)
			end
		end
	end

	if next(groupInfo.packageSet) then
		table.insert(groupInfos, groupInfo)
	end

	return groupInfos
end

function GroupInfoUtils.hasAnythingToReplicate(packageInfo, replicationMode): boolean
	return next(packageInfo.scriptInfoLookup[replicationMode]) ~= nil
end

function GroupInfoUtils.canAddScriptInfoToGroup(groupInfo, scriptInfo, scriptName, tempScriptInfoMap): boolean
	assert(type(groupInfo) == "table", "Bad groupInfo")
	assert(type(scriptInfo) == "table", "Bad scriptInfo")
	assert(type(scriptName) == "string", "Bad scriptName")
	assert(type(tempScriptInfoMap) == "table", "Bad tempScriptInfoMap")

	local tempScriptInfo = tempScriptInfoMap[scriptName]
	if tempScriptInfo and tempScriptInfo ~= scriptInfo then
		return false
	end

	local scriptInfo2 = groupInfo.scriptInfoMap[scriptName]
	if scriptInfo2 and scriptInfo2 ~= scriptInfo then
		return false
	end

	return true
end

function GroupInfoUtils.canAddPackageInfoToGroup(groupInfo, packageInfo, replicationMode): boolean
	assert(type(groupInfo) == "table", "Bad groupInfo")
	assert(type(packageInfo) == "table", "Bad packageInfo")
	assert(type(replicationMode) == "string", "Bad replicationMode")

	local scriptInfos = {}

	for k, scriptInfo in pairs(packageInfo.scriptInfoLookup[replicationMode]) do
		if GroupInfoUtils.canAddScriptInfoToGroup(groupInfo, scriptInfo, k, scriptInfos) then
			scriptInfos[k] = scriptInfo
		else
			return false
		end
	end

	for k, _ in pairs(packageInfo.dependencySet) do
		if groupInfo.packageSet[k] then
			continue
		end
		for k2, scriptInfo in pairs(k.scriptInfoLookup[replicationMode]) do
			if GroupInfoUtils.canAddScriptInfoToGroup(groupInfo, scriptInfo, k2, scriptInfos) then
				scriptInfos[k2] = scriptInfo
			else
				return false
			end
		end
	end

	return true
end

function GroupInfoUtils.addScriptToGroup(groupInfo, scriptName, scriptInfo)
	assert(type(groupInfo) == "table", "Bad groupInfo")
	assert(type(scriptInfo) == "table", "Bad scriptInfo")
	assert(type(scriptName) == "string", "Bad scriptName")

	local scriptInfo2 = groupInfo.scriptInfoMap[scriptName]
	if scriptInfo2 and scriptInfo2 ~= scriptInfo then
		error(("Cannot add to package group, conflicting scriptInfo for %q already there"):format(scriptName))
	end

	groupInfo.scriptInfoMap[scriptName] = scriptInfo
end

function GroupInfoUtils.addPackageInfoToGroup(groupInfo, packageInfo, replicationMode)
	groupInfo.packageSet[packageInfo] = true

	for k, scriptInfo in pairs(packageInfo.scriptInfoLookup[replicationMode]) do
		GroupInfoUtils.addScriptToGroup(groupInfo, k, scriptInfo)
		groupInfo.packageScriptInfoMap[k] = scriptInfo
	end

	for k, _ in pairs(packageInfo.dependencySet) do
		if groupInfo.packageSet[k] then
			continue
		end
		for k2, scriptInfo in pairs(k.scriptInfoLookup[replicationMode]) do
			GroupInfoUtils.addScriptToGroup(groupInfo, k2, scriptInfo)
		end
	end
end

return GroupInfoUtils