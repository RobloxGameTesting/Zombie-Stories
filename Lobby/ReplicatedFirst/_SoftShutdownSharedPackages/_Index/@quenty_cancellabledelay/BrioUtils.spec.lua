local loaded = require(game:GetService("ServerScriptService"):FindFirstChild("LoaderUtils", true).Parent).load(script)

local BrioUtils = loaded("BrioUtils")
local Brio = loaded("Brio")

return function()
	describe("BrioUtils.flatten({})", function()
		local flattened = BrioUtils.flatten({})

		describe("should return a brio that", function()
			it("is a brio", function()
				expect(flattened).to.be.a("table")
				expect(Brio.isBrio(flattened)).to.equal(true)
			end)

			it("is alive", function()
				expect(not flattened:IsDead()).to.equal(true)
			end)

			it("contains a table", function()
				expect(flattened:GetValue()).to.be.a("table")
			end)

			it("contains a table with nothing in it", function()
				expect(next(flattened:GetValue())).to.equal(nil)
			end)
		end)
	end)

	describe("BrioUtils.flatten with out a brio in it", function()
		local flattened = BrioUtils.flatten({ value = 5 })

		describe("should return a brio that", function()
			it("is a brio", function()
				expect(flattened).to.be.a("table")
				expect(Brio.isBrio(flattened)).to.equal(true)
			end)

			it("is alive", function()
				expect(not flattened:IsDead()).to.equal(true)
			end)

			it("contains a table", function()
				expect(flattened:GetValue()).to.be.a("table")
			end)

			it("contains a table with value", function()
				expect(flattened:GetValue().value).to.equal(5)
			end)
		end)
	end)

	describe("BrioUtils.flatten a dead brio in it", function()
		local flattened = BrioUtils.flatten({ value = Brio.DEAD })

		describe("should return a brio that", function()
			it("is a brio", function()
				expect(flattened).to.be.a("table")
				expect(Brio.isBrio(flattened)).to.equal(true)
			end)

			it("is dead", function()
				expect(flattened:IsDead()).to.equal(true)
			end)
		end)
	end)
end