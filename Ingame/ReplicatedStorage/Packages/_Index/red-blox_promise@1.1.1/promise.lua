local Spawn = require(script.Parent.Spawn)

local Promise = {}
Promise.__index = Promise

function Promise.new(fn)
	local self = setmetatable({}, Promise)

	self.Status = "Pending"
	self.OnResolve = {}
	self.OnReject = {}

	self.Value = {}

	self.Thread = coroutine.create(xpcall)

	task.spawn(self.Thread, fn, function(p)
		self:_Reject(p)
	end, function(...)
		self:_Resolve(...)
	end, function(...)
		self:_Reject(...)
	end)

	return self
end

function Promise.Resolve(...)
	local self = setmetatable({}, Promise)

	self.Status = "Resolved"
	self.OnResolve = {}
	self.OnReject = {}
	self.Value = { ... }
	self.Thread = nil

	return self
end

function Promise.Reject(...)
	local self = setmetatable({}, Promise)

	self.Status = "Rejected"
	self.OnResolve = {}
	self.OnReject = {}
	self.Value = { ... }
	self.Thread = nil

	return self
end

function Promise.All(list)
	if #list == 0 then
		return Promise.Resolve({})
	end

	return Promise.new(function(resolve, reject)
		local flag = false

		local count = 0
		local dict = {}

		for k, item in list do
			if item.Status == "Resolved" then
				count += 1
				dict[k] = item.Value[1]
			elseif item.Status == "Rejected" then
				reject(item.Value[1])
				flag = true
				break
			else
				table.insert(item.OnResolve, function(p)
					if flag then
						return
					end

					count += 1
					dict[k] = p

					if count == #list then
						resolve(dict)
						flag = true
					end
				end)

				table.insert(item.OnReject, function(err)
					if flag then
						return
					end

					reject(err)
					flag = true
				end)
			end
		end

		if count == #list then
			resolve(dict)
			flag = true
		end
	end)
end

function Promise.AllSettled(list)
	if #list == 0 then
		return Promise.Resolve({})
	end

	return Promise.new(function(resolve, _)
		local flag = false

		local count = 0
		local dict = {}

		for k, item in list do
			if item.Status == "Resolved" then
				count += 1
				dict[k] = "Resolved"
			elseif item.Status == "Rejected" then
				count += 1
				dict[k] = "Rejected"
			else
				table.insert(item.OnResolve, function(_)
					if flag then
						return
					end

					count += 1
					dict[k] = "Resolved"

					if count == #list then
						resolve(dict)
						flag = true
					end
				end)

				table.insert(item.OnReject, function(_)
					if flag then
						return
					end

					count += 1
					dict[k] = "Rejected"

					if count == #list then
						resolve(dict)
						flag = true
					end
				end)
			end
		end

		if count == #list then
			resolve(dict)
			flag = true
		end
	end)
end

function Promise.Any(list)
	if #list == 0 then
		return Promise.Reject({})
	end

	return Promise.new(function(resolve, reject)
		local flag = false

		local count = 0
		local dict = {}

		for k, item in list do
			if item.Status == "Resolved" then
				resolve(item.Value[1])
				flag = true
				break
			elseif item.Status == "Rejected" then
				count += 1
				dict[k] = item.Value[1]
			else
				table.insert(item.OnResolve, function(p)
					if flag then
						return
					end

					resolve(p)
					flag = true
				end)

				table.insert(item.OnReject, function(p)
					if flag then
						return
					end

					count += 1
					dict[k] = p

					if count == #list then
						reject(dict)
						flag = true
					end
				end)
			end
		end

		if count == #list then
			reject(dict)
			flag = true
		end
	end)
end

function Promise.Race(list)
	if #list == 0 then
		return Promise.Reject("No promises to resolve.")
	end

	return Promise.new(function(resolve, reject)
		local flag = false

		for _, item in list do
			if item.Status == "Resolved" then
				resolve(unpack(item.Value))
				flag = true
				break
			elseif item.Status == "Rejected" then
				reject(unpack(item.Value))
				flag = true
				break
			end
			table.insert(item.OnResolve, function(p)
				if flag then
					return
				end

				resolve(p)
				flag = true
			end)

			table.insert(item.OnReject, function(err)
				if flag then
					return
				end

				reject(err)
				flag = true
			end)
		end
	end)
end

function Promise.Retry(p: number, callback, ...)
	local args = { ... }

	return Promise.new(function(resolve, reject)
		local count = 0

		while count < p do
			count += 1

			local list = { pcall(callback, unpack(args)) }

			if table.remove(list, 1) then
				resolve(unpack(list))
				return
			elseif count == p then
				reject(unpack(list))
				return
			end
		end
	end)
end

function Promise.RetryWithDelay(p: number, duration: number, callback, ...)
	local args = { ... }

	return Promise.new(function(resolve, reject)
		local count = 0

		while count < p do
			count += 1

			local list = { pcall(callback, unpack(args)) }

			if table.remove(list, 1) then
				resolve(unpack(list))
				return
			elseif count == p then
				reject(unpack(list))
				return
			end
			task.wait(duration)
		end
	end)
end

function Promise:_Resolve(...)
	assert(self.Status == "Pending", "Cannot resolve a promise that is not pending.")

	self.Status = "Resolved"
	self.Value = table.pack(...)

	for _, v in self.OnResolve do
		Spawn(v, ...)
	end

	task.defer(task.cancel, self.Thread)
end

function Promise:_Reject(...)
	assert(self.Status == "Pending", "Cannot reject a promise that is not pending.")

	self.Status = "Rejected"
	self.Value = table.pack(...)

	for _, v in self.OnReject do
		Spawn(v, ...)
	end

	task.defer(task.cancel, self.Thread)
end

function Promise:Then(callback, callback2)
	return Promise.new(function(resolve, reject)
		local function PromiseResolutionProcedure(data, ...)
			if type(data) == "table" and getmetatable(data) == Promise then
				if data.Status == "Pending" then
					table.insert(data.OnResolve, resolve)
					table.insert(data.OnReject, reject)
				elseif data.Status == "Resolved" then
					resolve(unpack(data.Value))
				elseif data.Status == "Rejected" then
					reject(unpack(data.Value))
				end
			else
				resolve(data, ...)
			end
		end

		if self.Status == "Pending" then
			if callback then
				table.insert(self.OnResolve, function(...)
					PromiseResolutionProcedure(callback(...))
				end)
			else
				table.insert(self.OnResolve, PromiseResolutionProcedure)
			end

			if callback2 then
				table.insert(self.OnReject, function(...)
					PromiseResolutionProcedure(callback2(...))
				end)
			else
				table.insert(self.OnReject, reject)
			end
		elseif self.Status == "Resolved" then
			if callback then
				PromiseResolutionProcedure(callback(unpack(self.Value)))
			else
				resolve(unpack(self.Value))
			end
		elseif self.Status == "Rejected" then
			if callback2 then
				PromiseResolutionProcedure(callback2(unpack(self.Value)))
			else
				reject(unpack(self.Value))
			end
		end
	end)
end

function Promise:Catch(callback)
	return self:Then(nil, callback)
end

function Promise:Finally(callback)
	return self:Then(function(...)
		callback(self.Status)

		return self
	end, function(_)
		callback(self.Status)

		return self
	end)
end

function Promise:Await()
	if self.Status == "Resolved" then
		return unpack(self.Value)
	elseif self.Status == "Rejected" then
		return error(unpack(self.Value))
	end
	local thread = coroutine.running()

	local function Resume()
		task.spawn(thread)
	end

	table.insert(self.OnResolve, Resume)
	table.insert(self.OnReject, Resume)

	coroutine.yield()

	if self.Status == "Resolved" then
		return unpack(self.Value)
	end
	return error(unpack(self.Value))
end

function Promise:StatusAwait()
	if self.Status == "Resolved" then
		return self.Status, unpack(self.Value)
	elseif self.Status == "Rejected" then
		return self.Status, unpack(self.Value)
	end
	local thread = coroutine.running()

	local function Resume()
		coroutine.resume(thread)
	end

	table.insert(self.OnResolve, Resume)
	table.insert(self.OnReject, Resume)

	coroutine.yield()

	return self.Status, unpack(self.Value)
end

return Promise