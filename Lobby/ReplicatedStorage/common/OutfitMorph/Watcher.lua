local AccessoryParts = require(script.Parent.AccessoryParts)

local Watcher = {}

local object = setmetatable({}, { __mode = "k" })

local function disconnect(p) -- 4 equivalent calls inferred from this helper
	if p.Connection then
		p.Connection:Disconnect()
		p.Connection = nil
	end
end

local function isAppearanceItem(instance)
	return AccessoryParts.IsAccessory(instance)
		or instance.ClassName == "Hat"
		or instance:IsA("Shirt")
		or instance:IsA("Pants")
		or instance:IsA("ShirtGraphic")
		or instance:IsA("CharacterMesh")
end

local function shouldBlock(player, instance)
	if player.Allowed[instance] then
		return false
	end

	if player.Mode == "Strict" then
		return isAppearanceItem(instance)
	elseif player.Mode == "ClothingOnly" then
		return instance:IsA("Shirt")
			or instance:IsA("Pants")
			or instance:IsA("ShirtGraphic")
			or instance:IsA("CharacterMesh")
	end

	return false
end

local function connect(player)
	disconnect(player) -- inferred equivalent call
	if player.Mode == "Off" or player.Cancelled or object[player.Character] ~= player then
		return
	end

	player.Connection = player.Character.ChildAdded:Connect(function(child)
		task.delay(0.1, function()
			if player.Cancelled or object[player.Character] ~= player or child.Parent ~= player.Character then
				return
			end
			if shouldBlock(player, child) then
				child:Destroy()
			end
		end)
	end)
end

function Watcher.Begin(character)
	local entry = object[character]
	if entry then
		entry.Cancelled = true
		disconnect(entry) -- inferred equivalent call
	end

	local v = {
		Character = character,
		Cancelled = false,
		Connection = nil,
		Mode = "Off",
		Allowed = setmetatable({}, { __mode = "k" }),
	}
	object[character] = v
	return v
end

function Watcher.IsCurrent(player): boolean
	return player ~= nil and not player.Cancelled and object[player.Character] == player
end

function Watcher.Allow(player, key)
	if Watcher.IsCurrent(player) and key then
		player.Allowed[key] = true
	end
end

function Watcher.AllowCurrent(key, p)
	Watcher.Allow(object[key], p)
end

function Watcher.Arm(self, mode)
	assert(mode == "Off" or mode == "Strict" or mode == "ClothingOnly", "Invalid outfit watcher mode")
	if not Watcher.IsCurrent(self) then
		return
	end

	self.Mode = mode
	connect(self)
end

function Watcher.Suspend(player)
	if Watcher.IsCurrent(player) then
		disconnect(player) -- inferred equivalent call
	end
end

function Watcher.Resume(player)
	if Watcher.IsCurrent(player) then
		connect(player)
	end
end

function Watcher.Finish(player)
	if not player then
		return
	end
	disconnect(player) -- inferred equivalent call

	if object[player.Character] == player then
		object[player.Character] = nil
	end
	player.Cancelled = true
end

function Watcher.FinishAfter(player, duration)
	task.delay(duration, function()
		if Watcher.IsCurrent(player) then
			Watcher.Finish(player)
		end
	end)
end

function Watcher.Cancel(key)
	local player = object[key]
	if player then
		Watcher.Finish(player)
	end
end

return Watcher