local loaded = require(game:GetService("ServerScriptService"):FindFirstChild("LoaderUtils", true).Parent).load(script)

local Rx = loaded("Rx")

return function()
	describe("Rx.combineLatest({})", function()
		local combinedLatest = Rx.combineLatest({})
		local v

		it("should execute immediately", function()
			local instance = combinedLatest:Subscribe(function(p)
				v = p
			end)

			expect(v).to.be.a("table")
			instance:Destroy()
		end)
	end)

	describe("Rx.combineLatest({ value = 5 })", function()
		local combinedLatest = Rx.combineLatest({ value = 5 })
		local v

		it("should execute immediately", function()
			local instance = combinedLatest:Subscribe(function(p)
				v = p
			end)

			expect(v).to.be.a("table")
			expect(v.value).to.equal(5)
			instance:Destroy()
		end)
	end)

	describe("Rx.combineLatest({ value = Rx.of(5) })", function()
		local combinedLatest = Rx.combineLatest({ value = Rx.of(5) })
		local v

		it("should execute immediately", function()
			local instance = combinedLatest:Subscribe(function(p)
				v = p
			end)

			expect(v).to.be.a("table")
			expect(v.value).to.equal(5)
			instance:Destroy()
		end)
	end)
end