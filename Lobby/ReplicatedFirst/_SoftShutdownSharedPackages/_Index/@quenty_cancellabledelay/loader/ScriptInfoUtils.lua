local CollectionService = game:GetService("CollectionService")

local parent = script.Parent
local Utils = require(script.Parent.Utils)
local BounceTemplateUtils = require(script.Parent.BounceTemplateUtils)

local ScriptInfoUtils = {}

ScriptInfoUtils.DEPENDENCY_FOLDER_NAME = "node_modules"
ScriptInfoUtils.ModuleReplicationTypes = Utils.readonly({
	CLIENT = "client",
	SERVER = "server",
	SHARED = "shared",
	IGNORE = "ignore",
	PLUGIN = "plugin",
})

function ScriptInfoUtils.createScriptInfo(instance, name, replicationMode)
	assert(typeof(instance) == "Instance", "Bad instance")
	assert(type(name) == "string", "Bad name")
	assert(type(replicationMode) == "string", "Bad replicationMode")

	return Utils.readonly({
		name = name,
		replicationMode = replicationMode,
		instance = instance,
	})
end

function ScriptInfoUtils.createScriptInfoLookup()
	return Utils.readonly({
		[ScriptInfoUtils.ModuleReplicationTypes.SERVER] = {},
		[ScriptInfoUtils.ModuleReplicationTypes.CLIENT] = {},
		[ScriptInfoUtils.ModuleReplicationTypes.SHARED] = {},
		[ScriptInfoUtils.ModuleReplicationTypes.PLUGIN] = {},
	})
end

function ScriptInfoUtils.getScriptInfoLookupForMode(scriptInfoLookup, replicationMode)
	assert(type(scriptInfoLookup) == "table", "Bad scriptInfoLookup")
	assert(type(replicationMode) == "string", "Bad replicationMode")

	return scriptInfoLookup[replicationMode]
end

function ScriptInfoUtils.populateScriptInfoLookup(instance, scriptInfoLookup, lastReplicationMode)
	assert(typeof(instance) == "Instance", "Bad instance")
	assert(type(scriptInfoLookup) == "table", "Bad scriptInfoLookup")
	assert(type(lastReplicationMode) == "string", "Bad lastReplicationMode")

	if instance:IsA("Folder") then
		local folderReplicationMode = ScriptInfoUtils.getFolderReplicationMode(instance.Name, lastReplicationMode)
		if folderReplicationMode ~= ScriptInfoUtils.ModuleReplicationTypes.IGNORE then
			for _, child in pairs(instance:GetChildren()) do
				if not BounceTemplateUtils.isBounceTemplate(child) then
					if child:IsA("Folder") then
						ScriptInfoUtils.populateScriptInfoLookup(child, scriptInfoLookup, folderReplicationMode)
					elseif child:IsA("ModuleScript") then
						ScriptInfoUtils.addToInfoMap(
							scriptInfoLookup,
							ScriptInfoUtils.createScriptInfo(child, child.Name, folderReplicationMode)
						)
					end
				end
			end
		end
	elseif instance:IsA("ModuleScript") then
		if not BounceTemplateUtils.isBounceTemplate(instance) then
			if instance == parent then
				ScriptInfoUtils.addToInfoMap(
					scriptInfoLookup,
					ScriptInfoUtils.createScriptInfo(instance, "loader", lastReplicationMode)
				)
			else
				ScriptInfoUtils.addToInfoMap(
					scriptInfoLookup,
					ScriptInfoUtils.createScriptInfo(instance, instance.Name, lastReplicationMode)
				)
			end
		end
	elseif instance:IsA("ObjectValue") then
		error("ObjectValue links are not supported at this time for retrieving inline module scripts")
	end
end

local nameSet = {
	HoldingBindersServer = true,
	HoldingBindersClient = true,
	IKService = true,
	IKServiceClient = true,
}

function ScriptInfoUtils.isAvailableInShared(scriptInfo)
	if CollectionService:HasTag(scriptInfo.instance, "LinkToShared") then
		return true
	end

	return nameSet[scriptInfo.name]
end

function ScriptInfoUtils.addToInfoMap(scriptInfoLookup, scriptInfo)
	assert(type(scriptInfoLookup) == "table", "Bad scriptInfoLookup")
	assert(type(scriptInfo) == "table", "Bad scriptInfo")

	local replicationMode = assert(scriptInfo.replicationMode, "Bad replicationMode")
	local scriptInfo2 = assert(scriptInfoLookup[replicationMode], "Bad replicationMode")

	ScriptInfoUtils.addToInfoMapForMode(scriptInfo2, scriptInfo)

	if replicationMode == ScriptInfoUtils.ModuleReplicationTypes.SHARED then
		ScriptInfoUtils.addToInfoMapForMode(
			scriptInfoLookup[ScriptInfoUtils.ModuleReplicationTypes.SERVER],
			scriptInfo
		)
		ScriptInfoUtils.addToInfoMapForMode(
			scriptInfoLookup[ScriptInfoUtils.ModuleReplicationTypes.CLIENT],
			scriptInfo
		)
	elseif ScriptInfoUtils.isAvailableInShared(scriptInfo) then
		ScriptInfoUtils.addToInfoMapForMode(
			scriptInfoLookup[ScriptInfoUtils.ModuleReplicationTypes.SHARED],
			scriptInfo
		)
	end
end

function ScriptInfoUtils.addToInfoMapForMode(scriptInfo, scriptInfo2)
	if scriptInfo[scriptInfo2.name] then
		warn(("Duplicate module %q in same package under same replication scope. Only using first one. \n- %q\n- %q"):format(
			scriptInfo2.name,
			scriptInfo2.instance:GetFullName(),
			scriptInfo[scriptInfo2.name].instance:GetFullName()
		))
		return
	end

	scriptInfo[scriptInfo2.name] = scriptInfo2
end

function ScriptInfoUtils.getFolderReplicationMode(folderName, lastReplicationMode)
	assert(type(folderName) == "string", "Bad folderName")
	assert(type(lastReplicationMode) == "string", "Bad lastReplicationMode")

	if folderName == ScriptInfoUtils.DEPENDENCY_FOLDER_NAME then
		return ScriptInfoUtils.ModuleReplicationTypes.IGNORE
	elseif lastReplicationMode == ScriptInfoUtils.ModuleReplicationTypes.PLUGIN then
		return lastReplicationMode
	elseif folderName == "Shared" then
		return ScriptInfoUtils.ModuleReplicationTypes.SHARED
	elseif folderName == "Client" then
		return ScriptInfoUtils.ModuleReplicationTypes.CLIENT
	elseif folderName == "Server" then
		return ScriptInfoUtils.ModuleReplicationTypes.SERVER
	end
	return lastReplicationMode
end

return ScriptInfoUtils