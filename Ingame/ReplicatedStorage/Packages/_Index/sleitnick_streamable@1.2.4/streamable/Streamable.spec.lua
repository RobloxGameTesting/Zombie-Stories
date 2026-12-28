return function()
	local Streamable = require(script.Parent.Streamable)

	local knitTestFolder
	local knitTestModel

	local function CreateInstance(name) -- 2 equivalent calls inferred from this helper
		local folder = Instance.new("Folder")
		folder.Name = name
		folder.Archivable = false
		folder.Parent = knitTestFolder
		return folder
	end

	local function CreatePrimary() -- 2 equivalent calls inferred from this helper
		local part = Instance.new("Part")
		part.Anchored = true
		part.Parent = knitTestModel
		knitTestModel.PrimaryPart = part
		return part
	end

	beforeAll(function()
		knitTestFolder = Instance.new("Folder")
		knitTestFolder.Name = "KnitTestFolder"
		knitTestFolder.Archivable = false
		knitTestFolder.Parent = workspace
		knitTestModel = Instance.new("Model")
		knitTestModel.Name = "KnitTestModel"
		knitTestModel.Archivable = false
		knitTestModel.Parent = workspace
	end)

	afterEach(function()
		knitTestFolder:ClearAllChildren()
		knitTestModel:ClearAllChildren()
	end)

	afterAll(function()
		knitTestFolder:Destroy()
		knitTestModel:Destroy()
	end)

	describe("Streamable", function()
		it("should detect instance that is immediately available", function()
			local instance = CreateInstance("TestImmediate") -- inferred equivalent call
			local streamable = Streamable.new(knitTestFolder, "TestImmediate")
			local count = 0
			local count2 = 0
			streamable:Observe(function(_, maid)
				count += 1
				maid:Add(function()
					count2 += 1
				end)
			end)
			task.wait()
			instance.Parent = nil
			task.wait()
			instance.Parent = knitTestFolder
			task.wait()
			streamable:Destroy()
			task.wait()
			expect(count).to.equal(2)
			expect(count2).to.equal(2)
		end)

		it("should detect instance that is not immediately available", function()
			local streamable = Streamable.new(knitTestFolder, "TestImmediate")
			local count = 0
			local count2 = 0
			streamable:Observe(function(_, maid)
				count += 1
				maid:Add(function()
					count2 += 1
				end)
			end)
			task.wait(0.1)
			local instance = CreateInstance("TestImmediate") -- inferred equivalent call
			task.wait()
			instance.Parent = nil
			task.wait()
			instance.Parent = knitTestFolder
			task.wait()
			streamable:Destroy()
			task.wait()
			expect(count).to.equal(2)
			expect(count2).to.equal(2)
		end)

		it("should detect primary part that is immediately available", function()
			local primary = CreatePrimary() -- inferred equivalent call
			local instance = Streamable.primary(knitTestModel)
			local count = 0
			local count2 = 0
			instance:Observe(function(_, maid)
				count += 1
				maid:Add(function()
					count2 += 1
				end)
			end)
			task.wait()
			primary.Parent = nil
			task.wait()
			primary.Parent = knitTestModel
			knitTestModel.PrimaryPart = primary
			task.wait()
			instance:Destroy()
			task.wait()
			expect(count).to.equal(2)
			expect(count2).to.equal(2)
		end)

		it("should detect primary part that is not immediately available", function()
			local instance = Streamable.primary(knitTestModel)
			local count = 0
			local count2 = 0
			instance:Observe(function(_, maid)
				count += 1
				maid:Add(function()
					count2 += 1
				end)
			end)
			task.wait(0.1)
			local primary = CreatePrimary() -- inferred equivalent call
			task.wait()
			primary.Parent = nil
			task.wait()
			primary.Parent = knitTestModel
			knitTestModel.PrimaryPart = primary
			task.wait()
			instance:Destroy()
			task.wait()
			expect(count).to.equal(2)
			expect(count2).to.equal(2)
		end)
	end)
end