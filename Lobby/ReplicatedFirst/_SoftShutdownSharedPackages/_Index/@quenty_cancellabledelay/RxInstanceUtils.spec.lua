local loaded = require(game:GetService("ServerScriptService"):FindFirstChild("LoaderUtils", true).Parent).load(script)

local RxInstanceUtils = loaded("RxInstanceUtils")

return function()
	describe("RxInstanceUtils.observeChildrenBrio", function()
		local part = Instance.new("Part")
		local result = RxInstanceUtils.observeChildrenBrio(part)
		local v

		it("should not emit anything", function()
			result:Subscribe(function(p)
				v = p
			end)

			expect(v).to.equal(nil)
		end)
	end)
end