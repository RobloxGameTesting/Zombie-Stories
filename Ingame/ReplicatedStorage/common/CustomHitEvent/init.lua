local common = game.ReplicatedStorage.common
local redEvents = game.ReplicatedStorage.common.RedEvents

local CustomHit = require(redEvents.Framework.FrameworkEvents).CustomHit
local isServer = game:GetService("RunService"):IsServer()
local isStudio = game:GetService("RunService"):IsStudio()
local modulesByName = {}
local pool = {}
local list = {}
local Weapon, Melee

local function debugLog(value: string?, ...)
	if not isStudio then
		return
	end

	local v = value or "General"

	if not value then
		return
	elseif value ~= "TurkeyTarget" then
		return
	end

	print("[CustomHitDebug]", v, ...)
end

local function resolveHitEvent(instance) -- 1 equivalent call inferred from this helper
	local v = instance
	while v do
		local hitEvent = pool[v]
		if hitEvent then
			return hitEvent
		end
		v = v.Parent
	end
end

if not isServer then
	local ZS_Framework = game:GetService("ReplicatedStorage").common.ZS_Framework
	Weapon = require(ZS_Framework.Modules.Classes.Weapon)
	Melee = require(ZS_Framework.Modules.Controllers.WeaponController.WeaponControllerUtils.Melee)
end

local CustomHitEvent = {}

function CustomHitEvent:RegisterModel(hitName: string, model)
	local module = modulesByName[hitName]
	if not module then
		debugLog(hitName, "RegisterModel:missingEventModule", model and model:GetFullName())
		return
	end

	local event = if module.new then module.new() else setmetatable({}, module)
	local model2 = model or event.Model
	debugLog(
		hitName,
		"RegisterModel",
		model2 and model2:GetFullName(),
		"override",
		model ~= nil,
		isServer and "server" or "client"
	)

	if model2 then
		pool[model2] = { Event = event, db = {}, EventName = hitName, Model = model2 }
		debugLog(hitName, "RegisterModel:registered", model2:GetFullName())
		return model2, event
	end

	if isServer then
		local v = {
			Type = "RegisterModel",
			Model = model,
			HitName = hitName,
		}
		table.insert(list, v)
		debugLog(hitName, "RegisterModel:queuedPacket", model and model:GetFullName())
		CustomHit:FireAllClients(v)
	end
end

function CustomHitEvent:GetPool()
	return pool
end

function CustomHitEvent:Verify(p, position: Vector3, instance, weaponID)
	if not instance then
		debugLog(nil, "Verify:missingHitPart", p and p.Name)
		return
	end

	local hitEvent = resolveHitEvent(instance) -- inferred equivalent call

	if hitEvent then
		debugLog(hitEvent.EventName, "Verify:resolved", p and p.Name, instance:GetFullName(), weaponID)
		local result = hitEvent.Event:OnHit(p, position, instance, weaponID)
		return true, result
	end

	debugLog(nil, "Verify:noEvent", p and p.Name, instance:GetFullName())
end

function setupHitModule(instance)
	modulesByName[instance.Name] = require(instance)
	local module = modulesByName[instance.Name]
	module.Model = instance:FindFirstChildWhichIsA("Model")
	debugLog(instance.Name, "setupHitModule", instance:GetFullName(), module.Model and module.Model:GetFullName())
end
for _, moduleScript in script:GetChildren() do
	if moduleScript:IsA("ModuleScript") then
		setupHitModule(moduleScript)
	end
end
function setupCustomModulesFolder(customHitModules)
	for _, child in customHitModules:GetChildren() do
		setupHitModule(child)
	end
end

for _, folder in game.ReplicatedStorage:GetChildren() do
	if folder:IsA("Folder") then
		local customHitModules = folder:FindFirstChild("CustomHitModules")
		if customHitModules then
			setupCustomModulesFolder(customHitModules)
		end
	end
end

game.ReplicatedStorage.ChildAdded:Connect(function(folder)
	task.wait(1)
	if folder:IsA("Folder") then
		local customHitModules = folder:FindFirstChild("CustomHitModules")
		if customHitModules then
			setupCustomModulesFolder(customHitModules)
		end
	end
end)

if isServer then
	CustomHit:SetServerListener(function(p, data)
		if data then
			if type(data) == "table" and data.Type == "Hit" then
				local hitResult = data.HitResult
				if
					type(hitResult) ~= "table"
					or typeof(hitResult.Instance) ~= "Instance"
					or not hitResult.Instance:IsA("BasePart")
					or typeof(hitResult.Position) ~= "Vector3"
				then
					return
				end
				debugLog(
					nil,
					"ServerListener:HitPacket",
					p and p.Name,
					data.WeaponID,
					hitResult and hitResult.Instance and hitResult.Instance:GetFullName()
				)
				CustomHitEvent:Verify(p, hitResult.Position, hitResult.Instance, data.WeaponID)
			end
		else
			debugLog(nil, "ServerListener:syncRequest", p and p.Name, #list)
			for _, item in list do
				CustomHit:FireAllClients(item)
			end
		end
	end)
else
	CustomHit:SetClientListener(function(data)
		if data and data.Type == "RegisterModel" then
			debugLog(nil, "ClientListener:RegisterPacket", data.HitName, data.Model and data.Model:GetFullName())
			CustomHitEvent:RegisterModel(data.HitName, data.Model)
		end
	end)
	function onHit(raycastResult: RaycastResult, weaponID: string)
		local success, result = CustomHitEvent:Verify(
			game.Players.LocalPlayer,
			raycastResult.Position,
			raycastResult.Instance,
			weaponID
		)
		if success then
			debugLog(
				nil,
				"Client:onHitValid",
				weaponID,
				raycastResult.Instance and raycastResult.Instance:GetFullName()
			)
			if Weapon and Weapon.HitEntity and result ~= false then
				local v = "Flesh"
				local data

				if typeof(result) == "string" then
					v = result
				elseif typeof(result) == "table" then
					v = result.hitType or v
					data = result.data or result
				elseif result then
					v = tostring(result)
				end

				Weapon.HitEntity:Fire(v, data)
			end

			CustomHit:FireServer({
				Type = "Hit",
				WeaponID = weaponID,
				HitResult = {
					Distance = raycastResult.Distance,
					Instance = raycastResult.Instance,
					Material = raycastResult.Material,
					Position = raycastResult.Position,
					Normal = raycastResult.Normal,
				},
			})
		end
	end
	Weapon.Hit:Connect(onHit)
	Melee.Hit:Connect(onHit)

	CustomHit:FireServer()
end

return CustomHitEvent