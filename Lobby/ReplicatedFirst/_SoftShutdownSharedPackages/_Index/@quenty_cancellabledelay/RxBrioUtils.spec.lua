local loaded = require(game:GetService("ServerScriptService"):FindFirstChild("LoaderUtils", true).Parent).load(script)

local RxBrioUtils = loaded("RxBrioUtils")
local Brio = loaded("Brio")
local Observable = loaded("Observable")

return function()
	describe("RxBrioUtils.combineLatest({})", function()
		it("should execute immediately", function()
			local combinedLatest = RxBrioUtils.combineLatest({})
			local v
			local instance = combinedLatest:Subscribe(function(p)
				v = p
			end)
			expect(v).to.be.ok()
			expect(Brio.isBrio(v)).to.equal(true)
			expect(v:IsDead()).to.equal(true)

			instance:Destroy()
		end)
	end)

	describe("RxBrioUtils.combineLatest({ value = Observable(Brio(5)) })", function()
		it("should execute immediately", function()
			local combinedLatest = RxBrioUtils.combineLatest({
				value = Observable.new(function(resolve)
					resolve:Fire(Brio.new(5))
				end),
				otherValue = 25,
			})
			local v

			local instance = combinedLatest:Subscribe(function(p)
				v = p
			end)
			expect(v).to.be.ok()
			expect(Brio.isBrio(v)).to.equal(true)
			expect(not v:IsDead()).to.equal(true)
			expect(v:GetValue()).to.be.a("table")
			expect(v:GetValue().value).to.equal(5)

			instance:Destroy()
		end)
	end)

	describe("RxBrioUtils.flatCombineLatest", function()
		local fn
		local brio = Brio.new(5)
		local flatCombineLatest = RxBrioUtils.flatCombineLatest({
			value = Observable.new(function(resolve)
				resolve:Fire(brio)
				fn = function(...)
					resolve:Fire(...)
				end
			end),
			otherValue = 25,
		})

		local v
		local count = 0

		it("should execute immediately", function()
			local instance = flatCombineLatest:Subscribe(function(p)
				v = p
				count += 1
			end)
			expect(count).to.equal(1)
			expect(v).to.be.a("table")
			expect(Brio.isBrio(v)).to.equal(false)
			expect(v.value).to.equal(5)
			expect(v.otherValue).to.equal(25)

			instance:Destroy()
		end)

		it("should reset when the brio is killed", function()
			expect(count).to.equal(1)

			brio:Kill()

			expect(count).to.equal(2)
			expect(v).to.be.a("table")
			expect(Brio.isBrio(v)).to.equal(false)
			expect(v.value).to.equal(nil)
			expect(v.otherValue).to.equal(25)
		end)

		it("should allow a new value", function()
			expect(count).to.equal(2)

			fn(Brio.new(70))

			expect(count).to.equal(3)
			expect(v).to.be.a("table")
			expect(Brio.isBrio(v)).to.equal(false)
			expect(v.value).to.equal(70)
			expect(v.otherValue).to.equal(25)
		end)

		it("should only fire once if we replace the value", function()
			expect(count).to.equal(3)

			fn(Brio.new(75))

			expect(count).to.equal(4)
			expect(v).to.be.a("table")
			expect(Brio.isBrio(v)).to.equal(false)
			expect(v.value).to.equal(75)
			expect(v.otherValue).to.equal(25)
		end)
	end)
end