local redEvents = game.ReplicatedStorage.common.RedEvents
local PlayerHandler
local ChangeStateEvent = require(redEvents.Framework.ChangeStateEvent)

local set = {
	Sprinting = true,
	Crouching = true,
	Proning = true,
	Sliding = true,
	Jogging = true,
	Diving = true,
	Aiming = true,

	Blocking = true,
	Charging = true,
	EquippedGun = true,
	QuickSwapActive = true,
	DualWieldActive = true,
}

local set2 = { EquippedGun = true }

local PlayerStateUtil = {}

function PlayerStateUtil.Init(_)
	PlayerHandler = require(game:GetService("ReplicatedStorage").common:WaitForChild("PlayerHandler"))
	for k, _ in set do
		set[k] = not set2[k] and k or true
	end
end

function PlayerStateUtil.new()
	return setmetatable({
		_sprinting = false,
		_crouching = false,
		_proning = false,
		_sliding = false,
		_jogging = false,
		_diving = false,
		_aiming = false,
		_blocking = false,
		_charging = false,
		_equippedgun = false,
		_quickswapactive = false,
		_dualwieldactive = false,
	}, PlayerStateUtil)
end

function PlayerStateUtil:__index(key)
	if PlayerStateUtil[key] or PlayerStateUtil["_" .. string.lower(key)] then
		return PlayerStateUtil[key]
	elseif set[key] then
		return self["_" .. string.lower(key)]
	end
	error(("%q is not a valid member of playerState"):format(tostring(key)), 2)
end

function PlayerStateUtil:__newindex(key, value)
	local entry
	if set[key] then
		entry = self[key]
		self["_" .. string.lower(key)] = value
	else
		error(("%q is not a valid member of playerState"):format(tostring(key)), 2)
	end
	if entry ~= nil and entry ~= value then
		PlayerHandler:SetState(game.Players.LocalPlayer, key, value)
		if not set2[key] then
			ChangeStateEvent:FireServer({ set[key], value })
		end
	end
end

return PlayerStateUtil