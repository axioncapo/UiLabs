--!strict

local easing = require("./easing")

local EPS = 1e-6

local modeNames = {
	"linear",
	"inQuad", "outQuad", "inOutQuad",
	"inCubic", "outCubic", "inOutCubic",
	"inQuart", "outQuart", "inOutQuart",
	"inQuint", "outQuint", "inOutQuint",
	"inSine", "outSine", "inOutSine",
	"inExpo", "outExpo", "inOutExpo",
	"inCirc", "outCirc", "inOutCirc",
	"inBack", "outBack", "inOutBack",
	"inBounce", "outBounce", "inOutBounce",
}

return function()
	describe("easing.modes", function()
		for _, name in ipairs(modeNames) do
			describe(name, function()
				it("endpoints", function()
					expect(easing.evaluate(name, 0)).to.be.near(0, EPS)
					expect(easing.evaluate(name, 1)).to.be.near(1, EPS)
				end)

				it("returns number and not NaN", function()
					local sample = { 0, 0.1, 0.25, 0.5, 0.75, 0.9, 1 }
					for _, t in ipairs(sample) do
						local v = easing.evaluate(name, t)
						expect(v).a("number")
						expect(v == v).equal(true)
					end
				end)

				it("throws on invalid t", function()
					expect(function()
						(easing.evaluate :: any)(name, "nope")
					end).throw("invalid")

					expect(function()
						(easing.evaluate :: any)(name, nil)
					end).throw("invalid")
				end)
			end)
		end

		it("unknown mode falls back to linear", function()
			expect(easing.evaluate("__noSuchMode__", 0.37)).near(0.37, EPS)
		end)

		it("nil mode falls back to linear", function()
			expect(easing.evaluate(nil, 0.37)).near(0.37, EPS)
		end)

		it("accepts mode as function", function()
			local fn = function(t: number): number
				return 1 - t
			end
			expect(easing.evaluate(fn, 0.25)).near(0.75, EPS)
		end)
	end)

	describe("easing.calculatePoint", function()
		it("number endpoints + alpha + done", function()
			local v0, a0, d0 = easing.calculatePoint(0, 10, 0, "linear", 1)
			expect(v0).equal(0)
			expect(a0).near(0, EPS)
			expect(d0).equal(false)

			local v1, a1, d1 = easing.calculatePoint(0, 10, 1, "linear", 1)
			expect(v1).equal(10)
			expect(a1).near(1, EPS)
			expect(d1).equal(true)
		end)

		it("uses defaultMode when mode is nil", function()
			local old = easing.defaultMode
			easing.defaultMode = "linear"
			local v = select(1, easing.calculatePoint(0, 10, 0.5, nil, 1))
			expect(v).equal(5)
			easing.defaultMode = old
		end)

		it("works for every mode (numbers)", function()
			for _, name in ipairs(modeNames) do
				local v0, a0, d0 = easing.calculatePoint(0, 1, 0, name, 1)
				expect(v0).equal(0)
				expect(a0).near(0, EPS)
				expect(d0).equal(false)

				local v1, a1, d1 = easing.calculatePoint(0, 1, 1, name, 1)
				expect(v1).equal(1)
				expect(a1).near(1, EPS)
				expect(d1).equal(true)

				local vm = select(1, easing.calculatePoint(0, 1, 0.5, name, 1))
				expect(vm).a("number")
				expect((vm :: number) == (vm :: number)).equal(true)
			end
		end)

		it("accepts mode as function", function()
			local fn = function(t: number): number
				return t * t
			end
			local v = select(1, easing.calculatePoint(0, 10, 0.5, fn, 1))
			expect(v).near(2.5, EPS)
		end)

		it("Vector2", function()
			local v = select(1, easing.calculatePoint(Vector2.new(0, 0), Vector2.new(10, 20), 0.5, "linear", 1))
			expect((v :: Vector2).X).near(5, EPS)
			expect((v :: Vector2).Y).near(10, EPS)
		end)

		it("Vector3", function()
			local v = select(1, easing.calculatePoint(Vector3.new(0, 0, 0), Vector3.new(10, 20, 30), 0.5, "linear", 1))
			expect((v :: Vector3).X).near(5, EPS)
			expect((v :: Vector3).Y).near(10, EPS)
			expect((v :: Vector3).Z).near(15, EPS)
		end)

		it("UDim", function()
			local v = select(1, easing.calculatePoint(UDim.new(0, 0), UDim.new(1, 10), 0.5, "linear", 1))
			expect((v :: UDim).Scale).near(0.5, EPS)
			expect((v :: UDim).Offset).near(5, EPS)
		end)

		it("UDim2", function()
			local v = select(1, easing.calculatePoint(UDim2.new(0, 0, 0, 0), UDim2.new(1, 10, 1, 20), 0.5, "linear", 1))
			expect((v :: UDim2).X.Scale).near(0.5, EPS)
			expect((v :: UDim2).X.Offset).near(5, EPS)
			expect((v :: UDim2).Y.Scale).near(0.5, EPS)
			expect((v :: UDim2).Y.Offset).near(10, EPS)
		end)

		it("Color3", function()
			local v = select(1, easing.calculatePoint(Color3.new(0, 0, 0), Color3.new(1, 0.5, 0.25), 0.5, "linear", 1))
			expect((v :: Color3).R).near(0.5, EPS)
			expect((v :: Color3).G).near(0.25, EPS)
			expect((v :: Color3).B).near(0.125, EPS)
		end)

		it("Rect", function()
			local a = Rect.new(Vector2.new(0, 0), Vector2.new(10, 20))
			local b = Rect.new(Vector2.new(10, 20), Vector2.new(30, 60))
			local v = select(1, easing.calculatePoint(a, b, 0.5, "linear", 1))
			expect((v :: Rect).Min.X).near(5, EPS)
			expect((v :: Rect).Min.Y).near(10, EPS)
			expect((v :: Rect).Max.X).near(20, EPS)
			expect((v :: Rect).Max.Y).near(40, EPS)
		end)

		it("NumberRange", function()
			local v = select(1, easing.calculatePoint(NumberRange.new(0, 10), NumberRange.new(10, 30), 0.5, "linear", 1))
			expect((v :: NumberRange).Min).near(5, EPS)
			expect((v :: NumberRange).Max).near(20, EPS)
		end)

		it("CFrame", function()
			local v = select(1, easing.calculatePoint(CFrame.new(0, 0, 0), CFrame.new(10, 0, 0), 0.5, "linear", 1))
			expect((v :: CFrame).Position.X).near(5, EPS)
			expect((v :: CFrame).Position.Y).near(0, EPS)
			expect((v :: CFrame).Position.Z).near(0, EPS)
		end)

		it("throws on mismatched types", function()
			expect(function()
				easing.calculatePoint(0, Vector2.new(1, 1), 0.5, "linear", 1)
			end).throw("type")
		end)
	end)

	describe("easing.mode shape", function()
		it("non-back modes stay within [0,1] for samples", function()
			local sample = { 0, 0.1, 0.25, 0.5, 0.75, 0.9, 1 }
			for _, name in ipairs(modeNames) do
				local isBack = (name == "inBack") or (name == "outBack") or (name == "inOutBack")
				if not isBack then
					for _, t in ipairs(sample) do
						local v = easing.evaluate(name, t)
						expect(v >= -EPS).equal(true)
						expect(v <= (1 + EPS)).equal(true)
					end
				end
			end
		end)
		
		it("back modes overshoot", function()
			expect(easing.evaluate("inBack", 0.2) < 0).equal(true)
			expect(easing.evaluate("outBack", 0.8) > 1).equal(true)
			expect(easing.evaluate("inOutBack", 0.5)).near(0.5, EPS)
		end)
	end)
end
