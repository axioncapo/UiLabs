--!strict

local easing = {}

easing.dumpingRate = 1 / 30
easing.defaultMode = "linear"
easing.defaultStamp = 1

type Thrower = { throw: (self: Thrower, message: string) -> () }
type ModeFn = <v>(t: v) -> v

local modes: { [string]: ModeFn } = {}

local function clamp01(x: number): number
	if x < 0 then return 0 end
	if x > 1 then return 1 end
	return x
end

local function resolveMode(mode: any): ModeFn
	if type(mode) == "function" then
		return mode :: any
	end
	if type(mode) == "string" then
		local fn = modes[mode]
		if fn then return fn end
	end
	return modes.linear
end

function easing.registerMode(name: string, fn: ModeFn)
	modes[name] = fn
end

function easing.hasMode(name: string): boolean
	return modes[name] ~= nil
end

function easing.evaluate(mode: any, t: number): number
	local fn = resolveMode(mode)
	local out = fn(t)
	return (out :: any) :: number
end

function easing.calculateAlpha(elapsed: number, stamp: number?): number
	local d = (stamp ~= nil) and stamp or easing.defaultStamp
	if d <= 0 then
		return 1
	end
	return clamp01(elapsed / d)
end

local function lerpNumber(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function lerpAny(fromValue: any, toValue: any, t: number): any
	if fromValue == nil or toValue == nil then
		error("easing: cannot lerp nil values", 2)
	end

	local ta = typeof(fromValue)
	local tb = typeof(toValue)
	if ta ~= tb then
		error(("easing: type mismatch (%s -> %s)"):format(ta, tb), 2)
	end

	if ta == "number" then
		return lerpNumber(fromValue :: number, toValue :: number, t)
	end

	if ta == "Vector2" then
		local a = fromValue :: Vector2
		local b = toValue :: Vector2
		return Vector2.new(lerpNumber(a.X, b.X, t), lerpNumber(a.Y, b.Y, t))
	end

	if ta == "Vector3" then
		local a = fromValue :: Vector3
		local b = toValue :: Vector3
		return Vector3.new(lerpNumber(a.X, b.X, t), lerpNumber(a.Y, b.Y, t), lerpNumber(a.Z, b.Z, t))
	end

	if ta == "UDim" then
		local a = fromValue :: UDim
		local b = toValue :: UDim
		return UDim.new(lerpNumber(a.Scale, b.Scale, t), lerpNumber(a.Offset, b.Offset, t))
	end

	if ta == "UDim2" then
		local a = fromValue :: UDim2
		local b = toValue :: UDim2
		local x = UDim.new(lerpNumber(a.X.Scale, b.X.Scale, t), lerpNumber(a.X.Offset, b.X.Offset, t))
		local y = UDim.new(lerpNumber(a.Y.Scale, b.Y.Scale, t), lerpNumber(a.Y.Offset, b.Y.Offset, t))
		return UDim2.new(x, y)
	end

	if ta == "Color3" then
		local a = fromValue :: Color3
		local b = toValue :: Color3
		return Color3.new(lerpNumber(a.R, b.R, t), lerpNumber(a.G, b.G, t), lerpNumber(a.B, b.B, t))
	end

	if ta == "Rect" then
		local a = fromValue :: Rect
		local b = toValue :: Rect
		local minA, maxA = a.Min, a.Max
		local minB, maxB = b.Min, b.Max
		local minV = Vector2.new(lerpNumber(minA.X, minB.X, t), lerpNumber(minA.Y, minB.Y, t))
		local maxV = Vector2.new(lerpNumber(maxA.X, maxB.X, t), lerpNumber(maxA.Y, maxB.Y, t))
		return Rect.new(minV, maxV)
	end

	if ta == "NumberRange" then
		local a = fromValue :: NumberRange
		local b = toValue :: NumberRange
		return NumberRange.new(lerpNumber(a.Min, b.Min, t), lerpNumber(a.Max, b.Max, t))
	end

	-- fallback: types que suportam :Lerp (CFrame, ColorSequenceKeypoint?, etc.)
	local ok, out = pcall(function()
		return (fromValue :: any):Lerp(toValue, t)
	end)
	if ok then
		return out
	end

	error(("easing: unsupported type for lerp (%s)"):format(ta), 2)
end

function easing.calculatePoint(fromValue: any, toValue: any, elapsed: number, mode: any?, stamp: number?): (any, number, boolean)
	local a = easing.calculateAlpha(elapsed, stamp)
	local e = easing.evaluate(mode or easing.defaultMode, a)
	local v = lerpAny(fromValue, toValue, e)
	return v, a, (a >= 1)
end

function easing.step(currentValue: any, targetValue: any, dt: number, speed: number, mode: any?): any
	if dt <= 0 then
		return currentValue
	end

	local stepDt = dt
	local rate = easing.dumpingRate
	if rate and rate > 0 and stepDt > rate then
		stepDt = rate
	end
	
	local alpha = 1 - math.exp(-math.max(0, speed) * stepDt)
	alpha = easing.evaluate(mode or easing.defaultMode, clamp01(alpha))
	return lerpAny(currentValue, targetValue, alpha)
end

@native function modes.linear<v>(t: v): v
	return t
end

@native function modes.inQuad<v>(t: v): v
	local x = ((t :: any) :: number)
	return (((x * x) :: any) :: v)
end

@native function modes.outQuad<v>(t: v): v
	local x = ((t :: any) :: number)
	local u = 1 - x
	return (((1 - (u * u)) :: any) :: v)
end

@native function modes.inOutQuad<v>(t: v): v
	local x = ((t :: any) :: number)
	if x < 0.5 then
		return (((2 * x * x) :: any) :: v)
	end
	local u = 1 - x
	return (((1 - 2 * u * u) :: any) :: v)
end

@native function modes.inCubic<v>(t: v): v
	local x = ((t :: any) :: number)
	return (((x * x * x) :: any) :: v)
end

@native function modes.outCubic<v>(t: v): v
	local x = ((t :: any) :: number)
	local u = 1 - x
	return (((1 - (u * u * u)) :: any) :: v)
end

@native function modes.inOutCubic<v>(t: v): v
	local x = ((t :: any) :: number)
	if x < 0.5 then
		return (((4 * x * x * x) :: any) :: v)
	end
	local u = 1 - x
	return (((1 - 4 * u * u * u) :: any) :: v)
end

@native function modes.inQuart<v>(t: v): v
	local x = ((t :: any) :: number)
	return ((((x ^ 4)) :: any) :: v)
end

@native function modes.outQuart<v>(t: v): v
	local x = ((t :: any) :: number)
	return (((1 - (1 - x) ^ 4) :: any) :: v)
end

@native function modes.inOutQuart<v>(t: v): v
	local x = ((t :: any) :: number)
	if x < 0.5 then
		return (((8 * (x ^ 4)) :: any) :: v)
	end
	return (((1 - 8 * ((1 - x) ^ 4)) :: any) :: v)
end

@native function modes.inQuint<v>(t: v): v
	local x = ((t :: any) :: number)
	return ((((x ^ 5)) :: any) :: v)
end

@native function modes.outQuint<v>(t: v): v
	local x = ((t :: any) :: number)
	return (((1 - (1 - x) ^ 5) :: any) :: v)
end

@native function modes.inOutQuint<v>(t: v): v
	local x = ((t :: any) :: number)
	if x < 0.5 then
		return (((16 * (x ^ 5)) :: any) :: v)
	end
	return (((1 - 16 * ((1 - x) ^ 5)) :: any) :: v)
end

@native function modes.inSine<v>(t: v): v
	local x = ((t :: any) :: number)
	return (((1 - math.cos((x * math.pi) * 0.5)) :: any) :: v)
end

@native function modes.outSine<v>(t: v): v
	local x = ((t :: any) :: number)
	return (((math.sin((x * math.pi) * 0.5)) :: any) :: v)
end

@native function modes.inOutSine<v>(t: v): v
	local x = ((t :: any) :: number)
	return (((0.5 * (1 - math.cos(x * math.pi))) :: any) :: v)
end

@native function modes.inExpo<v>(t: v): v
	local x = ((t :: any) :: number)
	if x == 0 then
		return (((0) :: any) :: v)
	end
	return (((2 ^ (10 * (x - 1))) :: any) :: v)
end

@native function modes.outExpo<v>(t: v): v
	local x = ((t :: any) :: number)
	if x == 1 then
		return (((1) :: any) :: v)
	end
	return (((1 - (2 ^ (-10 * x))) :: any) :: v)
end

@native function modes.inOutExpo<v>(t: v): v
	local x = ((t :: any) :: number)
	if x == 0 then
		return (((0) :: any) :: v)
	end
	if x == 1 then
		return (((1) :: any) :: v)
	end
	if x < 0.5 then
		return (((0.5 * (2 ^ (20 * x - 10))) :: any) :: v)
	end
	return (((1 - 0.5 * (2 ^ (-20 * x + 10))) :: any) :: v)
end

@native function modes.inCirc<v>(t: v): v
	local x = ((t :: any) :: number)
	return (((1 - math.sqrt(1 - x * x)) :: any) :: v)
end

@native function modes.outCirc<v>(t: v): v
	local x = ((t :: any) :: number)
	local u = x - 1
	return (((math.sqrt(1 - u * u)) :: any) :: v)
end

@native function modes.inOutCirc<v>(t: v): v
	local x = ((t :: any) :: number)
	if x < 0.5 then
		local u = 2 * x
		return (((0.5 * (1 - math.sqrt(1 - u * u))) :: any) :: v)
	end
	local u = 2 * x - 2
	return (((0.5 * (math.sqrt(1 - u * u) + 1)) :: any) :: v)
end

@native function modes.inBack<v>(t: v): v
	local x = ((t :: any) :: number)
	local c1 = 1.70158
	local c3 = c1 + 1
	return ((((c3 * x * x * x) - (c1 * x * x)) :: any) :: v)
end

@native function modes.outBack<v>(t: v): v
	local x = ((t :: any) :: number)
	local c1 = 1.70158
	local c3 = c1 + 1
	local u = x - 1
	return (((1 + c3 * u * u * u + c1 * u * u) :: any) :: v)
end

@native function modes.inOutBack<v>(t: v): v
	local x = ((t :: any) :: number)
	local c1 = 1.70158
	local c2 = c1 * 1.525
	if x < 0.5 then
		local u = 2 * x
		return (((0.5 * (u * u * ((c2 + 1) * u - c2))) :: any) :: v)
	end
	local u = 2 * x - 2
	return (((0.5 * (u * u * ((c2 + 1) * u + c2) + 2)) :: any) :: v)
end

@native function modes.outBounce<v>(t: v): v
	local x = ((t :: any) :: number)

	local n1 = 7.5625
	local d1 = 2.75
	
	local r: number
	if x < 1 / d1 then
		r = n1 * x * x
	elseif x < 2 / d1 then
		x -= 1.5 / d1
		r = n1 * x * x + 0.75
	elseif x < 2.5 / d1 then
		x -= 2.25 / d1
		r = n1 * x * x + 0.9375
	else
		x -= 2.625 / d1
		r = n1 * x * x + 0.984375
	end

	return (((r) :: any) :: v)
end

@native function modes.inBounce<v>(t: v): v
	local x = ((t :: any) :: number)
	return (((1 - ((modes.outBounce(1 - x) :: any) :: number)) :: any) :: v)
end

@native function modes.inOutBounce<v>(t: v): v
	local x = ((t :: any) :: number)
	if x < 0.5 then
		local r = (1 - ((modes.outBounce(1 - 2 * x) :: any) :: number)) * 0.5
		return (((r) :: any) :: v)
	end
	local r = (((modes.outBounce(2 * x - 1) :: any) :: number) * 0.5) + 0.5
	return (((r) :: any) :: v)
end

return easing