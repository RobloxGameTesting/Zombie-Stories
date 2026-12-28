local newVector2 = Vector2.new
local next = next
local newproxy = newproxy
local getmetatable = getmetatable

local SpriteClip = {}

local functions = {}

local entries = {}
local running = false

local count = 0
local elapsed = 0

game:GetService("RunService").Heartbeat:Connect(function(dt)
	elapsed += dt
	while elapsed >= 1 / 60 do
		elapsed -= 1 / 60
		count += 1
		if entries[1] then
			for i = 1, #entries do
				local entry = entries[i]
				if entry.State then
					local frameTime = entry.FrameTime
					if count % frameTime == 0 then
						entry:Advance(1)
					end
				end
			end
		end
	end
end)

function functions:Play(): boolean
	if not self.State then
		if not self.Adornee then
			error("SpriteClip: No Instance assigned to this SpriteClip.")
			return false
		end
		self.CurrentFrame = 0
		self.State = true
		return true
	end
	self.CurrentFrame = 0
	return false
end
function functions:Pause(): boolean
	if self.State then
		self.State = false
	end
	return false
end
function functions:Stop(): boolean
	self:Pause()
	self.CurrentFrame = 0
	return true
end
function functions:Advance(value: number?)
	local currentFrame = self.CurrentFrame + (value or 1)
	if currentFrame > self.SpriteCount - 1 then
		if self.Looped then
			currentFrame = 0
		else
			self:Stop()
			return
		end
	end
	self.CurrentFrame = currentFrame
	local spriteSizePixel = self.SpriteSizePixel
	local x, y = spriteSizePixel.X, spriteSizePixel.Y
	local spriteOffsetPixel = self.SpriteOffsetPixel
	local x2, y2 = spriteOffsetPixel.X, spriteOffsetPixel.Y
	local edgeOffsetPixel = self.EdgeOffsetPixel
	local spriteCountX = self.SpriteCountX
	local _spriteCount = self.SpriteCount
	local x3 = currentFrame % spriteCountX
	local y3 = (currentFrame - x3) / spriteCountX
	x3 = edgeOffsetPixel.X + x3 * (x + x2)
	y3 = edgeOffsetPixel.Y + y3 * (y + y2)
	local adornee = self.Adornee
	adornee.ImageRectOffset = newVector2(x3, y3)
end

function SpriteClip.new()
	local entry = {
		Adornee = nil,
		SpriteSheet = nil,
		InheritSpriteSheet = true,
		CurrentFrame = 0,
		SpriteSizePixel = newVector2(100, 100),
		EdgeOffsetPixel = newVector2(0, 0),
		SpriteOffsetPixel = newVector2(0, 0),
		SpriteCount = 25,
		SpriteCountX = 5,
		FrameRate = 15,
		FrameTime = 4,
		Looped = true,
		State = false,
		Sorted = true,
	}
	for k, v in next, functions do
		entry[k] = v
	end
	local proxy = newproxy(true)
	local metatable = getmetatable(proxy)
	metatable.__index = entry
	function metatable:__newindex(key, value)
		entry[key] = value
		if key == "Adornee" or key == "SpriteSizePixel" then
			local adornee = entry.Adornee
			local spriteSizePixel = entry.SpriteSizePixel
			if adornee then
				adornee.ImageRectSize = spriteSizePixel
			end
			if key == "Adornee" then
				if entry.InheritSpriteSheet then
					entry.SpriteSheet = adornee.Image
				else
					adornee.Image = entry.SpriteSheet
				end
			end
		elseif key == "SpriteSheet" then
			if entry.Adornee then
				entry.Adornee.Image = value
			end
		elseif key == "FrameRate" then
			entry.FrameTime = 60 / value
		end
	end
	metatable.__metatable = "The metatable is locked"

	function entry.Destroy(object)
		object:Pause()
		while running do
			wait()
		end
		running = true
		for i = 1, #entries do
			if entries[i] == entry then
				entries[i], entries[#entries] = entries[#entries], nil
			end
		end
		running = false
		for k in next, metatable do
			metatable[k] = nil
		end
	end
	function entry.Clone(_)
		local spriteClip = SpriteClip.new()
		for k, v in next, entry do
			if v ~= "Adornee" then
				spriteClip[k] = v
			end
		end
		return spriteClip
	end

	entries[#entries + 1] = entry
	return proxy
end

return SpriteClip