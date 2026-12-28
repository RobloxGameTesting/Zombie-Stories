local TweenService = game:GetService("TweenService")

local tweenInfo = TweenInfo.new(0)

local GuiTransparency = { Cache = {} }

local keys = {
	"BackgroundTransparency",
	"ImageTransparency",
	"TextTransparency",
	"TextStrokeTransparency",
}

local function CreateCache(dict, byDict)
	local dict2 = {}

	for _, key in next, keys do
		if pcall(function() return dict[key] end) then
			dict2[key] = dict[key]
		end
	end

	byDict[dict] = dict2
end

local function Set(items, value, value2: TweenInfo?)
	for instance, item in next, items do
		local goal = {}
		for k, v in next, item do
			goal[k] = v + (1 - v) * value
		end

		local tween = TweenService:Create(instance, value2 or tweenInfo, goal)
		tween:Play()
		tween.Completed:Connect(function()
			tween:Destroy()
		end)
	end
end

function GuiTransparency:Revert(key, p)
	local items = self.Cache[key]
	if items then
		Set(items, 0, p)
	end
end

function GuiTransparency:SetTransparency(instance, p, value)
	local v = self.Cache[instance]

	if not v then
		v = {}

		CreateCache(instance, v)
		for _, descendant in next, instance:GetDescendants() do
			CreateCache(descendant, v)
		end

		self.Cache[instance] = v
	end

	Set(v, p, value)
end

return GuiTransparency