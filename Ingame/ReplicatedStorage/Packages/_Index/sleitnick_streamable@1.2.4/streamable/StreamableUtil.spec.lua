return function()
	local Streamable = require(script.Parent.Streamable)
	local StreamableUtil = require(script.Parent.StreamableUtil)

	local knitTest

	local function CreateInstance(name) -- 2 equivalent calls inferred from this helper
		local folder = Instance.new("Folder")
		folder.Name = name
		folder.Archivable = false
		folder.Parent = knitTest
		return folder
	end

	beforeAll(function()
		knitTest = Instance.new("Folder")
		knitTest.Name = "KnitTest"
		knitTest.Archivable = false
		knitTest.Parent = workspace
	end)

	afterEach(function()
		knitTest:ClearAllChildren()
	end)

	afterAll(function()
		knitTest:Destroy()
	end)

	describe("Compound", function()
		it("should capture multiple streams", function()
			local streamable = Streamable.new(knitTest, "ABC")
			local streamable2 = Streamable.new(knitTest, "XYZ")
			local count = 0
			local count2 = 0
			StreamableUtil.Compound({ S1 = streamable, S2 = streamable2 }, function(_, maid)
				count += 1
				maid:Add(function()
					count2 += 1
				end)
			end)

			local instance = CreateInstance("ABC") -- inferred equivalent call
			local instance2 = CreateInstance("XYZ") -- inferred equivalent call
			task.wait()
			instance.Parent = nil
			task.wait()
			instance.Parent = knitTest
			task.wait()
			instance.Parent = nil
			instance2.Parent = nil
			task.wait()
			instance2.Parent = knitTest
			task.wait()
			expect(count).to.equal(2)
			expect(count2).to.equal(2)
			streamable:Destroy()
			streamable2:Destroy()
		end)
	end)
end