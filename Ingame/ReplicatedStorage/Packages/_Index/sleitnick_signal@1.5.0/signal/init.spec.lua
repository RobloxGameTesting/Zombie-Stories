local function AwaitCondition(callback, duration)
	local startTime = os.clock()
	duration = duration or 10
	while true do
		if callback() then
			return true
		end
		if duration < os.clock() - startTime then
			return false
		end
		task.wait()
	end
end

return function()
	local parentModule = require(script.Parent)

	local event

	local function NumConns(object) -- 4 equivalent calls inferred from this helper
		object = object or event
		return #object:GetConnections()
	end

	beforeEach(function()
		event = parentModule.new()
	end)

	afterEach(function()
		event:Destroy()
	end)

	describe("Constructor", function()
		it("should create a new signal and fire it", function()
			expect(parentModule.Is(event)).to.equal(true)
			task.defer(function()
				event:Fire(10, 20)
			end)
			local v, v2 = event:Wait()
			expect(v).to.equal(10)
			expect(v2).to.equal(20)
		end)

		it("should create a proxy signal and connect to it", function()
			local wrapped = parentModule.Wrap(game:GetService("RunService").Heartbeat)
			expect(parentModule.Is(wrapped)).to.equal(true)
			local flag = false
			wrapped:Connect(function()
				flag = true
			end)
			expect(AwaitCondition(function()
				return flag
			end, 2)).to.equal(true)
			wrapped:Destroy()
		end)
	end)

	describe("FireDeferred", function()
		it("should be able to fire primitive argument", function()
			local v
			event:Connect(function(p)
				v = p
			end)
			event:FireDeferred(10)
			expect(AwaitCondition(function()
				return v == 10
			end, 1)).to.equal(true)
		end)

		it("should be able to fire a reference based argument", function()
			local list = { 10, 20 }
			local v
			event:Connect(function(p)
				v = p
			end)
			event:FireDeferred(list)
			expect(AwaitCondition(function()
				return list == v
			end, 1)).to.equal(true)
		end)
	end)

	describe("Fire", function()
		it("should be able to fire primitive argument", function()
			local v
			event:Connect(function(p)
				v = p
			end)
			event:Fire(10)
			expect(v).to.equal(10)
		end)

		it("should be able to fire a reference based argument", function()
			local list = { 10, 20 }
			local v
			event:Connect(function(p)
				v = p
			end)
			event:Fire(list)
			expect(v).to.equal(list)
		end)
	end)

	describe("ConnectOnce", function()
		it("should only capture first fire", function()
			local v
			local item = event:ConnectOnce(function(p)
				v = p
			end)
			expect(item.Connected).to.equal(true)
			event:Fire(10)
			expect(item.Connected).to.equal(false)
			event:Fire(20)
			expect(v).to.equal(10)
		end)
	end)

	describe("Wait", function()
		it("should be able to wait for a signal to fire", function()
			task.defer(function()
				event:Fire(10, 20, 30)
			end)
			local v, v2, v3 = event:Wait()
			expect(v).to.equal(10)
			expect(v2).to.equal(20)
			expect(v3).to.equal(30)
		end)
	end)

	describe("DisconnectAll", function()
		it("should disconnect all connections", function()
			event:Connect(function() end)
			event:Connect(function() end)
			expect(NumConns(nil)).to.equal(2) -- inferred equivalent call
			event:DisconnectAll()
			expect(NumConns(nil)).to.equal(0) -- inferred equivalent call
		end)
	end)

	describe("Disconnect", function()
		it("should disconnect connection", function()
			local connection = event:Connect(function() end)
			expect(NumConns(nil)).to.equal(1) -- inferred equivalent call
			connection:Disconnect()
			expect(NumConns(nil)).to.equal(0) -- inferred equivalent call
		end)

		it("should still work if connections disconnected while firing", function()
			local count = 0
			local connection
			event:Connect(function()
				count += 1
			end)
			connection = event:Connect(function()
				connection:Disconnect()
				count += 1
			end)
			event:Connect(function()
				count += 1
			end)
			event:Fire()
			expect(count).to.equal(3)
		end)

		it("should still work if connections disconnected while firing deferred", function()
			local count = 0
			local connection
			event:Connect(function()
				count += 1
			end)
			connection = event:Connect(function()
				connection:Disconnect()
				count += 1
			end)
			event:Connect(function()
				count += 1
			end)
			event:FireDeferred()
			expect(AwaitCondition(function()
				return count == 3
			end)).to.equal(true)
		end)
	end)
end