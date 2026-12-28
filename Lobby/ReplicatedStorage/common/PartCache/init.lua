local Table = require(script:WaitForChild("Table"))

local PartCache = {}
PartCache.__index = PartCache
PartCache.__type = "PartCache"

local cframe = CFrame.new(0, 1_000_000_000, 0)

local function assertwarn(flag: boolean, message: string) -- 2 equivalent calls inferred from this helper
	if flag == false then
		warn(message)
	end
end

local function MakeFromTemplate(template, parent) -- 3 equivalent calls inferred from this helper
	local clone = template:Clone()

	clone.CFrame = cframe
	clone.Anchored = true
	clone.Parent = parent
	return clone
end

function PartCache.new(template, value: number?, currentCacheParent)
	local count = value or 5

	assert(count > 0, "PrecreatedParts can not be negative!")
	assertwarn(count ~= 0, "PrecreatedParts is 0! This may have adverse effects when initially using the cache.") -- inferred equivalent call
	assertwarn( -- inferred equivalent call
		template.Archivable,
		"The template's Archivable property has been set to false, which prevents it from being cloned. It will temporarily be set to true."
	)

	local archivable = template.Archivable
	template.Archivable = true
	local clone = template:Clone()

	template.Archivable = archivable
	template = clone

	local self = {
		Open = {},
		InUse = {},
		CurrentCacheParent = currentCacheParent or workspace,
		Template = template,
		ExpansionSize = 10,
	}
	setmetatable(self, PartCache)

	for _ = 1, count do
		Table.insert(self.Open, MakeFromTemplate(template, self.CurrentCacheParent)) -- inferred equivalent call
	end
	self.Template.Parent = nil

	return self
end

function PartCache:GetPart()
	assert(
		getmetatable(self) == PartCache,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"GetPart",
			"PartCache.new"
		)
	)

	if #self.Open == 0 then
		for _ = 1, self.ExpansionSize do
			Table.insert(self.Open, MakeFromTemplate(self.Template, self.CurrentCacheParent)) -- inferred equivalent call
		end
	end
	local part = self.Open[#self.Open]
	self.Open[#self.Open] = nil
	Table.insert(self.InUse, part)
	return part
end

function PartCache:ReturnPart(part)
	assert(
		getmetatable(self) == PartCache,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"ReturnPart",
			"PartCache.new"
		)
	)

	local index = Table.indexOf(self.InUse, part)
	if index ~= nil then
		Table.remove(self.InUse, index)
		Table.insert(self.Open, part)
		part.CFrame = cframe
		part.Anchored = true
	else
		error(
			'Attempted to return part "' .. part.Name .. '" (' .. part:GetFullName()
				.. ") to the cache, but it's not in-use! Did you call this on the wrong part?"
		)
	end
end

function PartCache:SetCacheParent(currentCacheParent)
	assert(
		getmetatable(self) == PartCache,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"SetCacheParent",
			"PartCache.new"
		)
	)
	assert(
		currentCacheParent:IsDescendantOf(workspace) or currentCacheParent == workspace,
		"Cache parent is not a descendant of Workspace! Parts should be kept where they will remain in the visible world."
	)

	self.CurrentCacheParent = currentCacheParent
	for i = 1, #self.Open do
		self.Open[i].Parent = currentCacheParent
	end
	for i = 1, #self.InUse do
		self.InUse[i].Parent = currentCacheParent
	end
end

function PartCache:Expand(count: number)
	assert(
		getmetatable(self) == PartCache,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Expand",
			"PartCache.new"
		)
	)
	if count == nil then
		count = self.ExpansionSize
	end

	for _ = 1, count do
		Table.insert(self.Open, MakeFromTemplate(self.Template, self.CurrentCacheParent)) -- inferred equivalent call
	end
end

function PartCache:Dispose()
	assert(
		getmetatable(self) == PartCache,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Dispose",
			"PartCache.new"
		)
	)
	for i = 1, #self.Open do
		self.Open[i]:Destroy()
	end
	for i = 1, #self.InUse do
		self.InUse[i]:Destroy()
	end
	self.Template:Destroy()
	self.Open = {}
	self.InUse = {}
	self.CurrentCacheParent = nil

	self.GetPart = nil
	self.ReturnPart = nil
	self.SetCacheParent = nil
	self.Expand = nil
	self.Dispose = nil
end

return PartCache