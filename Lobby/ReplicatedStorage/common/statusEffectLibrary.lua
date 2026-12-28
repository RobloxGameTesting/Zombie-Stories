local StatusEffectLibrary = {
	Downed = {
		Icon = "rbxassetid://2706886795",
		Description = "Incapacitated and awaiting revival. The bleed-out countdown pauses while you are being revived.",
		Color = Color3.fromRGB(255, 73, 73),
	},
	RetiredVengeance = {
		Name = "Retired Vengeance",
		Icon = "",
		Description = "Reduces TTI TR-1 Recoil by 90% and increases reload speed by 25%.",
		Color = Color3.fromRGB(225, 30, 40),
	},
	Fortified = {
		Name = "Fortified",
		Icon = "rbxassetid://9021480848",
		Description = "Takes less damage while its clones are alive.",
		Color = Color3.fromRGB(143, 231, 255),
	},
	TurkeySlow = {
		Icon = "",
		Description = "Reduces movement speed while the Turkey Hunt slow is active.",
		Color = Color3.fromRGB(180, 150, 255),
	},
	TurkeyHuntSpeedBoost = {
		Icon = "",
		Description = "Increases movement speed during Turkey Hunt until the boost expires or is removed.",
		Color = Color3.fromRGB(117, 255, 170),
	},
}

local function collect(effects)
	for _, moduleScript in effects:GetChildren() do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end
		local success, result = pcall(require, moduleScript)
		if not success then
			warn(("[statusEffectLibrary] failed to load effect %q: %s"):format(moduleScript.Name, tostring(result)))
		elseif type(result) == "table" and type(result.extend) == "function" and result.ClassName ~= nil then
			StatusEffectLibrary[moduleScript.Name] = {
				Name = result.DisplayName,
				Icon = result.Icon or "",
				Description = result.Description,
				Color = result.Color,
				Stages = result.Stages,
			}
			collect(moduleScript)
		end
	end
end

local StatusCore = script.Parent:FindFirstChild("StatusCore")
local effects = StatusCore and StatusCore:FindFirstChild("Effects")
if effects then
	collect(effects)
end

for _, v in pairs(StatusEffectLibrary) do
	table.freeze(v)
end
return table.freeze(StatusEffectLibrary)