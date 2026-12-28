local parent = script.Parent
local BounceTemplateUtils = require(script.Parent.BounceTemplateUtils)
local GroupInfoUtils = require(script.Parent.GroupInfoUtils)
local PackageInfoUtils = require(script.Parent.PackageInfoUtils)
local ScriptInfoUtils = require(script.Parent.ScriptInfoUtils)
local Utils = require(script.Parent.Utils)

local LoaderUtils = {}
LoaderUtils.Utils = Utils

LoaderUtils.ContextTypes = Utils.readonly({
	CLIENT = "client",
	SERVER = "server",
})
LoaderUtils.IncludeBehavior = Utils.readonly({
	NO_INCLUDE = "noInclude",
	INCLUDE_ONLY = "includeOnly",
	INCLUDE_SHARED = "includeShared",
})

function LoaderUtils.toWallyFormat(instance, isPlugin)
	assert(typeof(instance) == "Instance", "Bad instance")
	assert(type(isPlugin) == "boolean", "Bad isPlugin")

	local v = {}
	LoaderUtils.discoverTopLevelPackages(v, instance)
	LoaderUtils.injectLoader(v)

	local packageInfos = {}
	local v2 = {}

	local v3 = isPlugin and ScriptInfoUtils.ModuleReplicationTypes.PLUGIN
		or ScriptInfoUtils.ModuleReplicationTypes.SHARED

	for _, v4 in pairs(v) do
		local packageInfo = PackageInfoUtils.getOrCreatePackageInfo(v4, v2, "", v3)
		table.insert(packageInfos, packageInfo)
	end

	PackageInfoUtils.fillDependencySet(packageInfos)

	if isPlugin then
		local groupInfoList = GroupInfoUtils.groupPackageInfos(
			packageInfos,
			ScriptInfoUtils.ModuleReplicationTypes.PLUGIN
		)

		local publishPackageInfoSet = LoaderUtils.getPublishPackageInfoSet(packageInfos)

		local pluginPackages = Instance.new("Folder")
		pluginPackages.Name = "PluginPackages"

		LoaderUtils.reifyGroupList(
			groupInfoList,
			publishPackageInfoSet,
			pluginPackages,
			ScriptInfoUtils.ModuleReplicationTypes.PLUGIN
		)

		return pluginPackages
	end
	local groupInfoList = GroupInfoUtils.groupPackageInfos(
		packageInfos,
		ScriptInfoUtils.ModuleReplicationTypes.CLIENT
	)
	local groupInfoList2 = GroupInfoUtils.groupPackageInfos(
		packageInfos,
		ScriptInfoUtils.ModuleReplicationTypes.SERVER
	)
	local groupInfoList3 = GroupInfoUtils.groupPackageInfos(
		packageInfos,
		ScriptInfoUtils.ModuleReplicationTypes.SHARED
	)

	local publishPackageInfoSet = LoaderUtils.getPublishPackageInfoSet(packageInfos)

	local packages = Instance.new("Folder")
	packages.Name = "Packages"

	local sharedPackages = Instance.new("Folder")
	sharedPackages.Name = "SharedPackages"

	local packages2 = Instance.new("Folder")
	packages2.Name = "Packages"

	LoaderUtils.reifyGroupList(
		groupInfoList,
		publishPackageInfoSet,
		packages,
		ScriptInfoUtils.ModuleReplicationTypes.CLIENT
	)
	LoaderUtils.reifyGroupList(
		groupInfoList2,
		publishPackageInfoSet,
		packages2,
		ScriptInfoUtils.ModuleReplicationTypes.SERVER
	)
	LoaderUtils.reifyGroupList(
		groupInfoList3,
		publishPackageInfoSet,
		sharedPackages,
		ScriptInfoUtils.ModuleReplicationTypes.SHARED
	)

	return packages, packages2, sharedPackages
end

function LoaderUtils.isPackage(instance): boolean
	assert(typeof(instance) == "Instance", "Bad instance")

	for _, folder in pairs(instance:GetChildren()) do
		if
			folder:IsA("Folder")
			and (
				folder.Name == "Server"
				or folder.Name == "Client"
				or folder.Name == "Shared"
				or folder.Name == ScriptInfoUtils.DEPENDENCY_FOLDER_NAME
			)
		then
			return true
		end
	end

	return false
end

function LoaderUtils.injectLoader(ancestors)
	for _, ancestor in pairs(ancestors) do
		if ancestor == parent or parent:IsDescendantOf(ancestor) then
			return
		end
	end

	table.insert(ancestors, parent)
end

function LoaderUtils.discoverTopLevelPackages(packages, objectValue)
	assert(type(packages) == "table", "Bad packages")
	assert(typeof(objectValue) == "Instance", "Bad instance")

	if LoaderUtils.isPackage(objectValue) then
		table.insert(packages, objectValue)
	elseif objectValue:IsA("ObjectValue") then
		local value = objectValue.Value
		if value and LoaderUtils.isPackage(value) then
			table.insert(packages, value)
		end
	else
		for _, child in pairs(objectValue:GetChildren()) do
			if child:IsA("Folder") then
				LoaderUtils.discoverTopLevelPackages(packages, child)
			elseif child:IsA("ObjectValue") then
				local value = child.Value
				if value and LoaderUtils.isPackage(value) then
					table.insert(packages, value)
				end
			elseif child:IsA("ModuleScript") then
				table.insert(packages, child)
			end
		end
	end
end

function LoaderUtils.reifyGroupList(groupInfoList, publishSet, parent, replicationMode)
	assert(type(groupInfoList) == "table", "Bad groupInfoList")
	assert(type(publishSet) == "table", "Bad publishSet")
	assert(typeof(parent) == "Instance", "Bad parent")
	assert(type(replicationMode) == "string", "Bad replicationMode")

	local index = Instance.new("Folder")
	index.Name = "_Index"

	for _, groupInfo in pairs(groupInfoList) do
		if LoaderUtils.needToReify(groupInfo, replicationMode) then
			LoaderUtils.reifyGroup(groupInfo, index, replicationMode)
		end
	end

	for k, _ in pairs(publishSet) do
		for k2, v in pairs(k.scriptInfoLookup[replicationMode]) do
			local result = BounceTemplateUtils.create(v.instance, k2)
			result.Parent = parent
		end
	end

	index.Parent = parent
end

function LoaderUtils.getPublishPackageInfoSet(packageInfos)
	local publishPackageInfoSet = {}
	for _, packageInfo in pairs(packageInfos) do
		publishPackageInfoSet[packageInfo] = true

		for k, _ in pairs(packageInfo.explicitDependencySet) do
			publishPackageInfoSet[k] = true
		end
	end
	return publishPackageInfoSet
end

function LoaderUtils.needToReify(groupInfo, replicationMode): boolean
	for _, packageScriptInfo in pairs(groupInfo.packageScriptInfoMap) do
		if packageScriptInfo.replicationMode == replicationMode then
			return true
		end
	end

	return false
end

function LoaderUtils.reifyGroup(groupInfo, parent2, replicationMode)
	assert(type(groupInfo) == "table", "Bad groupInfo")
	assert(typeof(parent2) == "Instance", "Bad parent")
	assert(type(replicationMode) == "string", "Bad replicationMode")

	local folder = Instance.new("Folder")
	folder.Name = assert(next(groupInfo.packageSet).fullName, "Bad package fullName")

	for name, packageScriptInfo in pairs(groupInfo.packageScriptInfoMap) do
		assert(packageScriptInfo.name == name, "Bad scriptInfo.name")

		if packageScriptInfo.replicationMode == replicationMode then
			if packageScriptInfo.instance == parent and parent.Parent == game:GetService("ReplicatedStorage") then
				local result = BounceTemplateUtils.create(packageScriptInfo.instance, name)
				result.Parent = folder
			else
				packageScriptInfo.instance.Name = name
				packageScriptInfo.instance.Parent = folder
			end
		elseif packageScriptInfo.instance == parent then
			local result = BounceTemplateUtils.create(packageScriptInfo.instance, name)
			result.Parent = folder
		else
			local link = BounceTemplateUtils.createLink(packageScriptInfo.instance, name)
			link.Parent = folder
		end
	end

	for name, scriptInfo in pairs(groupInfo.scriptInfoMap) do
		assert(scriptInfo.name == name, "Bad scriptInfo.name")

		if not groupInfo.packageScriptInfoMap[name] then
			if scriptInfo.instance == parent then
				local result = BounceTemplateUtils.create(scriptInfo.instance, name)
				result.Parent = folder
			else
				local link = BounceTemplateUtils.createLink(scriptInfo.instance, name)
				link.Parent = folder
			end
		end
	end

	folder.Parent = parent2
end

return LoaderUtils