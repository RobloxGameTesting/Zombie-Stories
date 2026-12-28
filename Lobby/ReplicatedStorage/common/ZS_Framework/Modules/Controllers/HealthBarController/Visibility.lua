local Visibility = {}
local valuesByKey = {}
local dict = {}

function Visibility.SetEnabled(instance, enabled: boolean)
	if valuesByKey[instance] == nil then
		instance.Destroying:Once(function()
			valuesByKey[instance] = nil
		end)
	end
	valuesByKey[instance] = enabled
	instance.Enabled = enabled and next(dict) == nil
end

function Visibility.SetCutscene(key: string, cutscene: boolean)
	local hasKey = next(dict) ~= nil
	dict[key] = if cutscene then true else nil
	local hasKey2 = next(dict) ~= nil
	if hasKey2 == hasKey then
		return
	end
	for k, value in valuesByKey do
		k.Enabled = value and not hasKey2
	end
end

return Visibility