local BounceTemplateUtils = require(script.Parent.BounceTemplateUtils)
local LoaderConstants = require(script.Parent.LoaderConstants)
local Queue = require(script.Parent.Queue)
local ScriptInfoUtils = require(script.Parent.ScriptInfoUtils)
local Utils = require(script.Parent.Utils)

local PackageInfoUtils = {}

function PackageInfoUtils.createPackageInfo(packageFolder, explicitDependencySet, scriptInfoLookup, fullName)
	assert(typeof(packageFolder) == "Instance", "Bad packageFolder")
	assert(type(explicitDependencySet) == "table", "Bad explicitDependencySet")
	assert(type(scriptInfoLookup) == "table", "Bad scriptInfoLookup")
	assert(type(fullName) == "string", "Bad fullName")

	return Utils.readonly({
		name = packageFolder.Name,
		fullName = fullName,
		instance = packageFolder,
		explicitDependencySet = explicitDependencySet,
		dependencySet = false,
		scriptInfoLookup = scriptInfoLookup,
	})
end

function PackageInfoUtils.createDependencyQueueInfo(packageInfo, implicitDependencySet)
	assert(type(packageInfo) == "table", "Bad packageInfo")
	assert(type(implicitDependencySet) == "table", "Bad implicitDependencySet")

	return Utils.readonly({
		packageInfo = packageInfo,
		implicitDependencySet = implicitDependencySet,
	})
end

function PackageInfoUtils.fillDependencySet(packageInfoList)
	assert(type(packageInfoList) == "table", "Bad packageInfoList")

	local queue = Queue.new()
	local set = {}

	local packageInfos = {}
	for _, packageInfo in pairs(packageInfoList) do
		if not set[packageInfo] then
			packageInfos[packageInfo] = packageInfo
			set[packageInfo] = true
			queue:PushRight(PackageInfoUtils.createDependencyQueueInfo(packageInfo, packageInfos))
		end
	end

	while not queue:IsEmpty() do
		local result = queue:PopLeft()
		assert(not result.packageInfo.dependencySet, "Already wrote dependencySet")

		local dependencySet = PackageInfoUtils.computePackageDependencySet(
			result.packageInfo,
			result.implicitDependencySet
		)
		result.packageInfo.dependencySet = dependencySet

		for k, _ in pairs(result.packageInfo.explicitDependencySet) do
			if not set[k] then
				set[k] = true
				queue:PushRight(PackageInfoUtils.createDependencyQueueInfo(k, dependencySet))
			end
		end
	end
end

function PackageInfoUtils.computePackageDependencySet(packageInfo, implicitDependencySet)
	assert(type(packageInfo) == "table", "Bad packageInfo")
	assert(type(implicitDependencySet) == "table", "Bad implicitDependencySet")

	local keys = {}

	if LoaderConstants.INCLUDE_IMPLICIT_DEPENDENCIES then
		for key, _ in pairs(implicitDependencySet) do
			keys[key.name] = key
		end
	end

	for key, _ in pairs(packageInfo.explicitDependencySet) do
		keys[key.name] = key
	end

	keys[packageInfo.name] = nil

	local packageDependencySet = {}
	for _, key in pairs(keys) do
		packageDependencySet[key] = true
	end

	return packageDependencySet
end

function PackageInfoUtils.getOrCreatePackageInfo(packageFolder, packageInfoMap, scope, defaultReplicationType)
	assert(typeof(packageFolder) == "Instance", "Bad packageFolder")
	assert(type(packageInfoMap) == "table", "Bad packageInfoMap")
	assert(type(scope) == "string", "Bad scope")
	assert(defaultReplicationType, "No defaultReplicationType")

	if packageInfoMap[packageFolder] then
		return packageInfoMap[packageFolder]
	end

	local scriptInfoLookup = ScriptInfoUtils.createScriptInfoLookup()
	ScriptInfoUtils.populateScriptInfoLookup(
		packageFolder,
		scriptInfoLookup,
		defaultReplicationType
	)
	local explicitDependencySet = {}

	local fullName = if scope == "" then packageFolder.Name else scope .. "/" .. packageFolder.Name

	local packageInfo = PackageInfoUtils.createPackageInfo(
		packageFolder,
		explicitDependencySet,
		scriptInfoLookup,
		fullName
	)
	packageInfoMap[packageFolder] = packageInfo

	PackageInfoUtils.fillExplicitPackageDependencySet(
		explicitDependencySet,
		packageFolder,
		packageInfoMap,
		defaultReplicationType
	)
	return packageInfo
end

function PackageInfoUtils.getPackageInfoListFromDependencyFolder(folder, packageInfoMap, defaultReplicationType)
	assert(typeof(folder) == "Instance" and folder:IsA("Folder"), "Bad folder")
	assert(type(packageInfoMap) == "table", "Bad packageInfoMap")
	assert(defaultReplicationType, "No defaultReplicationType")

	local packageInfoList = {}

	for _, folder2 in pairs(folder:GetChildren()) do
		if folder2:IsA("Folder") then
			if folder2.Name:sub(1, 1) == "@" then
				local name = folder2.Name
				for _, child in pairs(folder2:GetChildren()) do
					PackageInfoUtils.tryLoadPackageFromInstance(
						packageInfoList,
						packageInfoMap,
						child,
						name,
						defaultReplicationType
					)
				end
			else
				PackageInfoUtils.tryLoadPackageFromInstance(
					packageInfoList,
					packageInfoMap,
					folder2,
					"",
					defaultReplicationType
				)
			end
		else
			warn(("Unknown instance in dependencyFolder - %q"):format(folder2:GetFullName()))
		end
	end

	return packageInfoList
end

function PackageInfoUtils.tryLoadPackageFromInstance(
	packageInfoList,
	packageInfoMap,
	instance,
	scope,
	defaultReplicationType
)
	assert(type(packageInfoList) == "table", "Bad packageInfoList")
	assert(type(packageInfoMap) == "table", "Bad packageInfoMap")
	assert(typeof(instance) == "Instance", "Bad instance")
	assert(type(scope) == "string", "Bad scope")
	assert(defaultReplicationType, "No defaultReplicationType")

	if BounceTemplateUtils.isBounceTemplate(instance) then
		return
	end

	if instance:IsA("Folder") or instance:IsA("ModuleScript") then
		table.insert(packageInfoList, PackageInfoUtils.getOrCreatePackageInfo(
			instance,
			packageInfoMap,
			scope,
			defaultReplicationType
		))
	elseif instance:IsA("ObjectValue") then
		local value = instance.Value
		if value and (value:IsA("Folder") or value:IsA("ModuleScript")) then
			table.insert(packageInfoList, PackageInfoUtils.getOrCreatePackageInfo(
				value,
				packageInfoMap,
				scope,
				defaultReplicationType
			))
		else
			error(("Invalid %q ObjectValue in package linking to nothing cannot be resolved into package dependency\n\t-> %s"):format(
				instance.Name,
				instance:GetFullName()
			))
		end
	end
end

function PackageInfoUtils.fillExplicitPackageDependencySet(
	explicitDependencySet,
	packageFolder,
	packageInfoMap,
	defaultReplicationType
)
	assert(type(explicitDependencySet) == "table", "Bad explicitDependencySet")
	assert(typeof(packageFolder) == "Instance", "Bad packageFolder")
	assert(type(packageInfoMap) == "table", "Bad packageInfoMap")
	assert(defaultReplicationType, "No defaultReplicationType")

	for _, folder in pairs(packageFolder:GetChildren()) do
		if folder:IsA("Folder") and folder.Name == ScriptInfoUtils.DEPENDENCY_FOLDER_NAME then
			local packageInfoList = PackageInfoUtils.getPackageInfoListFromDependencyFolder(
				folder,
				packageInfoMap,
				defaultReplicationType
			)
			for _, packageInfo in pairs(packageInfoList) do
				explicitDependencySet[packageInfo] = true
			end
		end
	end
end

return PackageInfoUtils