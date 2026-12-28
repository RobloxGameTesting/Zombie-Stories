return function()
	local parentModule = require(script.Parent)

	describe("Trove", function()
		local maid

		beforeEach(function()
			maid = parentModule.new()
		end)

		afterEach(function()
			if maid then
				maid:Destroy()
				maid = nil
			end
		end)

		it("should add and clean up roblox instance", function()
			local part = Instance.new("Part")
			part.Parent = workspace
			maid:Add(part)
			maid:Destroy()
			expect(part.Parent).to.equal(nil)
		end)

		it("should add and clean up roblox connection", function()
			local changedConnection = workspace.Changed:Connect(function() end)
			maid:Add(changedConnection)
			maid:Destroy()
			expect(changedConnection.Connected).to.equal(false)
		end)

		it("should add and clean up a table with a destroy method", function()
			local v = { Destroyed = false }
			function v:Destroy()
				self.Destroyed = true
			end
			maid:Add(v)
			maid:Destroy()
			expect(v.Destroyed).to.equal(true)
		end)

		it("should add and clean up a table with a disconnect method", function()
			local item = { Connected = true }
			function item:Disconnect()
				self.Connected = false
			end
			maid:Add(item)
			maid:Destroy()
			expect(item.Connected).to.equal(false)
		end)

		it("should add and clean up a function", function()
			local flag = false
			maid:Add(function()
				flag = true
			end)
			maid:Destroy()
			expect(flag).to.equal(true)
		end)

		it("should allow a custom cleanup method", function()
			local v = { Cleaned = false }
			function v:Cleanup()
				self.Cleaned = true
			end
			maid:Add(v, "Cleanup")
			maid:Destroy()
			expect(v.Cleaned).to.equal(true)
		end)

		it("should return the object passed to add", function()
			local part = Instance.new("Part")
			local result = maid:Add(part)
			expect(part).to.equal(result)
			maid:Destroy()
		end)

		it("should fail to add object without proper cleanup method", function()
			local v = {}
			expect(function()
				maid:Add(v)
			end).to.throw()
		end)

		it("should construct an object and add it", function()
			local class = {}
			class.__index = class
			function class.new(msg)
				local self = setmetatable({}, class)
				self._msg = msg
				self._destroyed = false
				return self
			end
			function class:Destroy()
				self._destroyed = true
			end

			local result = maid:Construct(class, "abc")
			expect(typeof(result)).to.equal("table")
			expect(getmetatable(result)).to.equal(class)
			expect(result._msg).to.equal("abc")
			expect(result._destroyed).to.equal(false)
			maid:Destroy()
			expect(result._destroyed).to.equal(true)
		end)

		it("should connect to a signal", function()
			local connection = maid:Connect(workspace.Changed, function() end)
			expect(typeof(connection)).to.equal("RBXScriptConnection")
			expect(connection.Connected).to.equal(true)
			maid:Destroy()
			expect(connection.Connected).to.equal(false)
		end)

		it("should remove an object", function()
			local connection = maid:Connect(workspace.Changed, function() end)
			expect(maid:Remove(connection)).to.equal(true)
			expect(connection.Connected).to.equal(false)
		end)

		it("should not remove an object not in the trove", function()
			local changedConnection = workspace.Changed:Connect(function() end)
			expect(maid:Remove(changedConnection)).to.equal(false)
			expect(changedConnection.Connected).to.equal(true)
			changedConnection:Disconnect()
		end)

		it("should attach to instance", function()
			local part = Instance.new("Part")
			part.Parent = workspace
			local item = maid:AttachToInstance(part)
			expect(item.Connected).to.equal(true)
			part:Destroy()
			expect(item.Connected).to.equal(false)
		end)

		it("should fail to attach to instance not in hierarchy", function()
			local part = Instance.new("Part")
			expect(function()
				maid:AttachToInstance(part)
			end).to.throw()
		end)

		it("should extend itself", function()
			local maid2 = maid:Extend()
			local flag = false
			maid2:Add(function()
				flag = true
			end)
			expect(maid2).to.be.a("table")
			expect(getmetatable(maid2)).to.equal(parentModule)
			maid:Clean()
			expect(flag).to.equal(true)
		end)

		it("should clone an instance", function()
			local troveCloneTest = maid:Construct(Instance.new, "Part")
			troveCloneTest.Name = "TroveCloneTest"
			local troveCloneTestClone = maid:Clone(troveCloneTest)
			expect(typeof(troveCloneTestClone)).to.equal("Instance")
			expect(troveCloneTestClone).to.never.equal(troveCloneTest)
			expect(troveCloneTestClone.Name).to.equal("TroveCloneTest")
			expect(troveCloneTest.Name).to.equal(troveCloneTestClone.Name)
		end)

		it("should clean up a thread", function()
			local thread = coroutine.create(function() end)
			maid:Add(thread)
			expect(coroutine.status(thread)).to.equal("suspended")
			maid:Clean()
			expect(coroutine.status(thread)).to.equal("dead")
		end)
	end)
end