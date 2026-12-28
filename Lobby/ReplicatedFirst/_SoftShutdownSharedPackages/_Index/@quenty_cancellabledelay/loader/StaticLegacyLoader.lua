local parent = script.Parent
local ScriptInfoUtils = require(script.Parent.ScriptInfoUtils)
local LoaderUtils = require(script.Parent.LoaderUtils)
local BounceTemplateUtils = require(script.Parent.BounceTemplateUtils)

local StaticLegacyLoader = {}
StaticLegacyLoader.ClassName = "StaticLegacyLoader"
StaticLegacyLoader.__index = StaticLegacyLoader

function StaticLegacyLoader.new()
	return setmetatable({ _packageLookups = {} }, StaticLegacyLoader)
end

function StaticLegacyLoader:__call(root)
	return self:Require(root)
end

function StaticLegacyLoader:Lock()
	error("Cannot start loader while not running")
end

function StaticLegacyLoader:Require(root, value)
	if type(value) == "number" then
		return require(value)
	elseif type(value) == "string" then
		local module = self:_findModule(root, value)
		if module then
			self:_ensureFakeLoader(module)
			return require(module)
		end
		error("Error: Library '" .. tostring(value) .. "' does not exist.", 2)
	else
		if typeof(value) == "Instance" and value:IsA("ModuleScript") then
			return require(value)
		end
		error(("Error: module must be a string or ModuleScript, got '%s' for '%s'"):format(
			typeof(value),
			tostring(value)
		))
	end
end

function StaticLegacyLoader:_findModule(root, name)
	assert(typeof(root) == "Instance", "Bad root")
	assert(type(name) == "string", "Bad name")

	local packageRoot = self:_findPackageRoot(root)

	while packageRoot do
		local lookup = self:_getOrCreateLookup(packageRoot)
		if lookup[name] then
			return lookup[name]
		end

		local child = packageRoot:FindFirstChild(ScriptInfoUtils.DEPENDENCY_FOLDER_NAME)
		if child then
			for _, folder in pairs(child:GetChildren()) do
				if folder:IsA("Folder") and folder.Name:sub(1, 1) == "@" then
					for _, child2 in pairs(folder:GetChildren()) do
						local packageFolderLookup = self:_getPackageFolderLookup(child2)
						if packageFolderLookup[name] then
							return packageFolderLookup[name]
						end
					end
				else
					local packageFolderLookup = self:_getPackageFolderLookup(folder)
					if packageFolderLookup[name] then
						return packageFolderLookup[name]
					end
				end
			end
		end

		packageRoot = self:_findPackageRoot(packageRoot)
	end

	return nil
end

function StaticLegacyLoader:GetLoader(moduleScript)
	assert(typeof(moduleScript) == "Instance", "Bad moduleScript")

	return setmetatable({}, {
		__call = function(_, value)
			return self:Require(moduleScript, value)
		end,
		__index = function(_, key)
			return self:Require(moduleScript, key)
		end,
	})
end

function StaticLegacyLoader:_getPackageFolderLookup(instance)
	if instance:IsA("ObjectValue") then
		if instance.Value then
			return self:_getOrCreateLookup(instance.Value)
		end
		warn("[StaticLegacyLoader] - Bad link in packageFolder")
		return {}
	end
	if instance:IsA("Folder") then
		return self:_getOrCreateLookup(instance)
	elseif instance:IsA("ModuleScript") then
		return self:_getOrCreateLookup(instance)
	end
	warn(("Unknown instance %q (%s) in dependencyFolder - %q"):format(
		instance.Name,
		instance.ClassName,
		instance:GetFullName()
	))
	return {}
end

function StaticLegacyLoader:_getOrCreateLookup(packageFolderOrModuleScript)
	assert(typeof(packageFolderOrModuleScript) == "Instance", "Bad packageFolderOrModuleScript")

	if self._packageLookups[packageFolderOrModuleScript] then
		return self._packageLookups[packageFolderOrModuleScript]
	end

	local packageLookups = {}

	self:_buildLookup(packageLookups, packageFolderOrModuleScript)

	self._packageLookups[packageFolderOrModuleScript] = packageLookups
	return packageLookups
end

function StaticLegacyLoader:_buildLookup(packageLookups, instance)
	if instance:IsA("Folder") then
		if instance.Name ~= ScriptInfoUtils.DEPENDENCY_FOLDER_NAME then
			for _, child in pairs(instance:GetChildren()) do
				self:_buildLookup(packageLookups, child)
			end
		end
	elseif instance:IsA("ModuleScript") then
		packageLookups[instance.Name] = instance
	end
end

function StaticLegacyLoader:_findPackageRoot(instance)
	assert(typeof(instance) == "Instance", "Bad instance")

	local parent = instance.Parent

	while parent and parent ~= game do
		if LoaderUtils.isPackage(parent) then
			return parent
		end
		parent = parent.Parent
	end

	return nil
end

function StaticLegacyLoader:_ensureFakeLoader(module)
	assert(typeof(module) == "Instance", "Bad module")

	local moduleParent = module.Parent
	if not moduleParent then
		warn("[StaticLegacyLoader] - No parent")
		return
	end

	local archivable = if Load then true else false
	local loader = moduleParent:FindFirstChild("loader")
	if loader then
		if BounceTemplateUtils.isBounceTemplate(loader) then
			loader.Archivable = archivable
		end

		return
	end

	local result = BounceTemplateUtils.create(parent, "loader")
	result.Archivable = archivable
	result.Parent = moduleParent
end

return StaticLegacyLoader