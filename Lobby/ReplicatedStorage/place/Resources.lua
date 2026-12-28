local RunService = game:GetService("RunService")

local class = {}
local Resources = setmetatable({}, class)
local dict = {}

local newInstance, type, require = Instance.new, type, require
local instance

local isServer = RunService:IsServer()
local object = setmetatable(
	{
		Folder = false,
		RemoteEvent = false,
		BindableEvent = false,
		RemoteFunction = false,
		BindableFunction = false,
		Library = true,
	},
	{
		__index = function(self, key)
			local success, result = pcall(newInstance, key)

			local v

			if success and result then
				result:Destroy()
				v = false
			else
				v = true
			end

			self[key] = v
			return v
		end,
	}
)

function Resources:GetLocalTable(key)
	key = self ~= Resources and self or key
	local localTable = dict[key]

	if not localTable then
		localTable = {}
		dict[key] = localTable
	end

	return localTable
end

local function GetFirstChild(parent, name, className)
	local instance = parent:FindFirstChild(name)

	if not instance then
		if object[className] then
			error(
				"[Resources] " .. className .. ' "' .. name .. '" is not installed within ' .. parent:GetFullName()
					.. ".",
				2
			)
		end
		instance = newInstance(className)
		instance.Name = name
		instance.Parent = parent
	end

	return instance
end

function class:__index(key)
	if type(key) ~= "string" then
		error("[Resources] Attempt to index Resources with invalid key: string expected, got " .. typeof(key), 2)
	end
	if key:sub(1, 3) ~= "Get" then error('[Resources] Methods should begin with "Get"', 2) end
	local text = key:sub(4)

	local v, v2 = text:byte(-2, -1)
	local text2 = v2 == 121 and v ~= 97 and v ~= 101 and v ~= 105 and v ~= 111 and v ~= 117 and text:sub(1, -2) .. "ies"
		or text .. "s"
	local isLocal = text:sub(1, 5) == "Local"
	local v3, instance2
	local fn

	if isLocal then
		text = text:sub(6)

		if text == "Folder" then
			fn = function() return GetFirstChild(instance, "Resources", "Folder") end
		else
			fn = Resources.GetLocalFolder
		end
	elseif text == "Folder" then
		fn = function() return script end
	else
		fn = Resources.GetFolder
	end

	local function GetFunction(p, childName)
		childName = p ~= self and p or childName
		if type(childName) ~= "string" then
			error("[Resources] " .. key .. " expected a string parameter, got " .. typeof(childName), 2)
		end

		if not instance2 then
			v3 = dict[text2]
			instance2 = fn(isLocal and text2:sub(6) or text2)

			if not v3 then
				v3 = instance2:GetChildren()
				dict[text2] = v3

				for i = 1, #v3 do
					local entry = v3[i]
					v3[entry.Name] = entry
					v3[i] = nil
				end
			end
		end

		local v = v3[childName]

		if not v then
			if isServer or isLocal then
				v = GetFirstChild(instance2, childName, text)
			else
				v = instance2:WaitForChild(childName, 5)

				if not v then
					local Script = getfenv(0).script

					if Script and Script.Parent and Script.Parent.Parent == script then
						warn(
							'[Resources] Make sure a Script in ServerScriptService calls `Resources:LoadLibrary("'
								.. Script.Name .. '")`'
						)
					elseif text == "Library" then
						warn("[Resources] Did you forget to install " .. childName .. "?")
					elseif text == "Folder" then
						warn('[Resources] Make sure a Script in ServerScriptService calls `require(ReplicatedStorage:WaitForChild("Resources"))`')
					end

					v = instance2:WaitForChild(childName)
				end
			end

			v3[childName] = v
		end

		return v
	end

	Resources[key] = GetFunction
	return GetFunction
end

if not isServer then
	local localPlayer
	repeat
		localPlayer = game:GetService("Players").LocalPlayer
	until localPlayer or not wait()
	repeat
		instance = localPlayer:FindFirstChildOfClass("PlayerScripts")
	until instance or not wait()
else
	instance = game:GetService("ServerStorage")
	local repository = instance:FindFirstChild("Repository")
		or game:GetService("ServerScriptService"):FindFirstChild("Repository")

	local function CacheLibrary(libraries, library, p)
		if libraries[library.Name] then
			error(
				"[Resources] Duplicate " .. p .. " Found:\n\t" .. libraries[library.Name]:GetFullName()
					.. " and \n\t" .. library:GetFullName()
					.. "\nOvershadowing is only permitted when a server-only library overshadows a replicated library",
				0
			)
		else
			libraries[library.Name] = library
		end
	end

	if repository then
		local libraries = {}
		local resourcesLibraries = Resources:GetLocalTable("Libraries")
		local dict2 = {}
		local instances = repository:GetChildren()
		local value = false

		while instances do
			dict2[instances] = nil

			for i = 1, #instances do
				local instance2 = instances[i]
				local className = instance2.ClassName
				local v = value or (if instance2.Name:find("Server", 1, true) then true else false)

				if className == "ModuleScript" then
					if v then
						instance2.Parent = Resources:GetLocalFolder("Libraries")
						CacheLibrary(libraries, instance2, "ServerLibraries")
					else
						local descendants = instance2:GetDescendants()
						local clone

						for j = 1, #descendants do
							local descendant = descendants[j]

							if descendant.Name:find("Server", 1, true) then
								if not clone then
									clone = instance2:Clone()
								end

								descendant:Destroy()
							end
						end

						if clone then
							clone.Parent = Resources:GetLocalFolder("Libraries")
							CacheLibrary(libraries, clone, "ServerLibraries")
						end

						instance2.Parent = Resources:GetFolder("Libraries")
						CacheLibrary(resourcesLibraries, instance2, "ReplicatedLibraries")
					end
				elseif className == "Folder" then
					dict2[instance2:GetChildren()] = v
				else
					error(
						"[Resources] Instances within your Repository must be either a ModuleScript or a Folder, found: "
							.. className .. " " .. instance2:GetFullName(),
						0
					)
				end
			end
			instances, value = next(dict2)
		end

		for k, library in next, libraries, nil do
			resourcesLibraries[k] = library
		end

		repository:Destroy()
	end
end

local loadedLibraries = Resources:GetLocalTable("LoadedLibraries")
local librariesByScript = {}

function Resources.LoadLibrary(p, key)
	key = p ~= Resources and p or key
	local library = loadedLibraries[key]

	if library == nil then
		local Script = getfenv(0).script or { Name = "Command bar" }
		local resourcesLibrary = Resources:GetLibrary(key)

		librariesByScript[Script] = resourcesLibrary

		local library2 = resourcesLibrary
		local count = 0

		while library2 do
			count += 1
			library2 = librariesByScript[library2]

			if library2 == resourcesLibrary then
				local name = library2.Name

				for _ = 1, count do
					library2 = librariesByScript[library2]
					name ..= " -> " .. library2.Name
				end

				error("[Resources] Circular dependency chain detected: " .. name)
			end
		end

		library = require(resourcesLibrary)

		if librariesByScript[Script] == resourcesLibrary then
			librariesByScript[Script] = nil
		end

		if library == nil then
			error("[Resources] " .. key .. " must return a non-nil value. Return false instead.")
		end

		loadedLibraries[key] = library
	end

	return library
end

class.__call = Resources.LoadLibrary
return Resources