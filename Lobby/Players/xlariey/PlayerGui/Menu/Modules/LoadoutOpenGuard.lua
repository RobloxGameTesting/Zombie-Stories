local LoadoutOpenGuard = {}
LoadoutOpenGuard.__index = LoadoutOpenGuard

local function stopThread(thread) -- 3 equivalent calls inferred from this helper
	if thread and thread ~= coroutine.running() and coroutine.status(thread) ~= "dead" then
		task.cancel(thread)
	end
end

function LoadoutOpenGuard.new(onFailure, onCancel)
	return setmetatable({ onFailure = onFailure, onCancel = onCancel }, LoadoutOpenGuard)
end

function LoadoutOpenGuard:IsCurrent(current): boolean
	return current ~= nil and self.current == current
end

function LoadoutOpenGuard:Cancel()
	local current = self.current
	self.current = nil
	if current then
		stopThread(current.timer) -- inferred equivalent call
		self.onCancel()
		stopThread(current.worker) -- inferred equivalent call
	end
end

function LoadoutOpenGuard:Fail(current, p)
	if not self:IsCurrent(current) or not current.opening then
		return
	end
	self:Cancel()
	self.onFailure(p)
end

function LoadoutOpenGuard:Start(callback): boolean
	if self.current then
		return false
	end
	local current = { opening = true }
	self.current = current
	current.timer = task.delay(10, function()
		self:Fail(current, "Opening timed out after 10 seconds")
	end)
	current.worker = coroutine.create(function()
		local success, result = xpcall(function()
			callback(current)
		end, debug.traceback)
		if not success then
			self:Fail(current, result)
		elseif self:IsCurrent(current) then
			current.opening = false
			stopThread(current.timer) -- inferred equivalent call
			current.timer = nil
		end
	end)
	task.spawn(current.worker)
	return true
end

return LoadoutOpenGuard