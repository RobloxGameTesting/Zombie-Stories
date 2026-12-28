local loaded = require(script.Parent.loader).load(script)

local Promise = loaded("Promise")
local Signal = loaded("Signal")

local CancelToken = {}
CancelToken.ClassName = "CancelToken"
CancelToken.__index = CancelToken

function CancelToken.new(executor)
	local self = setmetatable({}, CancelToken)

	assert(type(executor) == "function", "Bad executor")

	self.PromiseCancelled = Promise.new()

	self.Cancelled = Signal.new()

	self.PromiseCancelled:Then(function()
		self.Cancelled:Fire()
		self.Cancelled:Destroy()
	end)

	executor(function()
		self:_cancel()
	end)

	return self
end

local function fn() end

function CancelToken:fromMaid()
	local cancelToken = CancelToken.new(fn)

	local key = self:GiveTask(function()
		cancelToken:_cancel()
	end)

	cancelToken.PromiseCancelled:Then(function()
		self[key] = nil
	end)

	return cancelToken
end

function CancelToken:ErrorIfCancelled()
	if not self.PromiseCancelled:IsPending() then
		error("[CancelToken.ErrorIfCancelled] - Cancelled")
	end
end

function CancelToken:IsCancelled()
	return self.PromiseCancelled:IsFulfilled()
end

function CancelToken:_cancel()
	self.PromiseCancelled:Resolve()
end

return CancelToken