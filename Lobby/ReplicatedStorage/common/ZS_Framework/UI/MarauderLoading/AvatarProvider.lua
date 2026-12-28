local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")

local AvatarProvider = {}

local function fallbackHeadshot(userId: number): string -- 2 equivalent calls inferred from this helper
	if userId <= 0 then
		return "rbxasset://textures/ui/GuiImagePlaceholder.png"
	end
	return string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", userId)
end

local cachedAvatars = {}
local bindableEvents = {}
local byUserId = {}
local bindableEventsByUserId = {}
local fallbackAvatar

local function sanitizeModel(model)
	for _, descendant in ipairs(model:GetDescendants()) do
		if
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("Tool")
			or descendant:IsA("Sound")
			or descendant:IsA("ParticleEmitter")
			or descendant:IsA("Trail")
			or descendant:IsA("Beam")
			or descendant:IsA("Smoke")
			or descendant:IsA("Fire")
			or descendant:IsA("Sparkles")
		then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.Massless = true
		end
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.AutoRotate = false
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.NameDisplayDistance = 0
	end

	local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		model.PrimaryPart = humanoidRootPart
	end

	model.Archivable = true
	return model
end

local function createModel(key: number)
	local success, result = pcall(function()
		return Players:GetHumanoidDescriptionFromUserIdAsync(key)
	end)
	if not success or not result then
		return nil
	end

	local success2, result2 = pcall(function()
		return Players:CreateHumanoidModelFromDescriptionAsync(result, Enum.HumanoidRigType.R6)
	end)
	if not success2 or not result2 or not result2:IsA("Model") then
		return nil
	end

	return sanitizeModel(result2)
end

local function getCachedClone(key: number) -- 3 equivalent calls inferred from this helper
	local cachedAvatar = cachedAvatars[key]
	return cachedAvatar and cachedAvatar:Clone() or nil
end

function AvatarProvider.GetR6Clone(key: number)
	if key <= 0 then
		return AvatarProvider.GetFallbackR6Clone()
	end
	local cachedClone = getCachedClone(key) -- inferred equivalent call
	if cachedClone then
		return cachedClone
	end

	local bindableEvent = bindableEvents[key]
	if bindableEvent then
		bindableEvent.Event:Wait()
		return getCachedClone(key) -- inferred equivalent call
	end

	local bindableEvent2 = Instance.new("BindableEvent")
	bindableEvents[key] = bindableEvent2

	local cachedAvatar = createModel(key)
	if cachedAvatar then
		cachedAvatar.Name = "CachedAvatar"
		cachedAvatar.Parent = nil
		cachedAvatars[key] = cachedAvatar
	end

	bindableEvents[key] = nil
	bindableEvent2:Fire()
	task.defer(function()
		bindableEvent2:Destroy()
	end)

	return getCachedClone(key) -- inferred equivalent call
end

function AvatarProvider.GetFallbackR6Clone()
	if fallbackAvatar then
		return fallbackAvatar:Clone()
	end

	local humanoidDescription = Instance.new("HumanoidDescription")
	local success, result = pcall(function()
		return Players:CreateHumanoidModelFromDescriptionAsync(humanoidDescription, Enum.HumanoidRigType.R6)
	end)
	humanoidDescription:Destroy()
	if not success or not result or not result:IsA("Model") then
		return nil
	end

	fallbackAvatar = sanitizeModel(result)
	fallbackAvatar.Name = "FallbackAvatar"
	fallbackAvatar.Parent = nil
	return fallbackAvatar:Clone()
end

function AvatarProvider.GetHeadshot(userId: number)
	if userId <= 0 then
		return "rbxasset://textures/ui/GuiImagePlaceholder.png"
	end
	if byUserId[userId] then
		return byUserId[userId]
	end

	local bindableEvent = bindableEventsByUserId[userId]
	if bindableEvent then
		bindableEvent.Event:Wait()
		return byUserId[userId] or fallbackHeadshot(userId) -- inferred equivalent call
	end

	local bindableEvent2 = Instance.new("BindableEvent")
	bindableEventsByUserId[userId] = bindableEvent2
	local success, result = pcall(function()
		local userThumbnailAsync = Players:GetUserThumbnailAsync(
			userId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size150x150
		)
		return userThumbnailAsync
	end)
	if success and type(result) == "string" then
		pcall(function()
			ContentProvider:PreloadAsync({ result })
		end)
		byUserId[userId] = result
	end

	bindableEventsByUserId[userId] = nil
	bindableEvent2:Fire()
	task.defer(function()
		bindableEvent2:Destroy()
	end)
	return byUserId[userId] or fallbackHeadshot(userId) -- inferred equivalent call
end

return AvatarProvider