local utils = require(script.Parent.utils)
local proto = {}

function proto:roundify(radius: number)
    local object: GuiObject = self.GuiObject
    local corner = object:FindFirstChildOfClass("UICorner") or  Instance.new("UICorner", object)
    corner.CornerRadius = UDim.new(radius,0)

    return self
end

function proto:centralize()
    local object: GuiObject = self.GuiObject

    object.Position = UDim2.fromScale(.5,.5)
    object.AnchorPoint = Vector2.new(.5,.5)

    return self
end

--[[
    That is for normalize your text, turn the text size responsive to screen size
    If the screen size change after the call that dont change nothing
]]
--!strict

local TextService = game:GetService("TextService")

local function stripRichText(s: string): string
	-- remove tags like <b>...</b> / <font ...> etc (best-effort)
	return (string.gsub(s, "<[^>]->", ""))
end

function proto:normalizeText(targetSize: number)
	local guiObject = self.GuiObject :: any
	assert(utils.propertyExistOn(guiObject, "Text"), `Text is not a valid member of {guiObject.Name}`)
	assert(utils.propertyExistOn(guiObject, "TextSize"), `TextSize is not a valid member of {guiObject.Name}`)

	if targetSize <= 0 then
		targetSize = 1
	end

	if self._normalizeTextCleanup then
		(self._normalizeTextCleanup :: any)()
		self._normalizeTextCleanup = nil
	end

	local alive = true
	local conns: { RBXScriptConnection } = {}
	local queued = false

	local function getTextForMeasure(): string
		local text = tostring(guiObject.Text or "")
		if utils.propertyExistOn(guiObject, "RichText") and guiObject.RichText == true then
			text = stripRichText(text)
		end
		return text
	end

	local function getFontForMeasure(): Enum.Font
		if utils.propertyExistOn(guiObject, "Font") then
			return guiObject.Font :: Enum.Font
		end
		return Enum.Font.SourceSans
	end

	local function fits(size: number): boolean
		local abs: Vector2 = guiObject.AbsoluteSize
		if abs.X <= 0 or abs.Y <= 0 then
			return false
		end

		local text = getTextForMeasure()
		local font = getFontForMeasure()

		local wrap = (utils.propertyExistOn(guiObject, "TextWrapped") and guiObject.TextWrapped == true)
		local bounds = if wrap then abs else Vector2.new(1e9, abs.Y)

		local measured = TextService:GetTextSize(text, size, font, bounds)

		return (measured.X <= abs.X + 0.5) and (measured.Y <= abs.Y + 0.5)
	end

	local function recalc()
		if not alive then
			return
		end

		queued = false

		if utils.propertyExistOn(guiObject, "TextScaled") then
			guiObject.TextScaled = false
		end

		local lo = 1
		local hi = math.max(1, math.floor(targetSize))
		local best = 1

		while lo <= hi do
			local mid = math.floor((lo + hi) / 2)
			if fits(mid) then
				best = mid
				lo = mid + 1
			else
				hi = mid - 1
			end
		end

		guiObject.TextSize = best
	end

	local function schedule()
		if not alive or queued then
			return
		end

		queued = true
		task.defer(recalc)
	end

	table.insert(conns, guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(schedule))
	table.insert(conns, guiObject:GetPropertyChangedSignal("Text"):Connect(schedule))

	if utils.propertyExistOn(guiObject, "Font") then
		table.insert(conns, guiObject:GetPropertyChangedSignal("Font"):Connect(schedule))
	end

	if utils.propertyExistOn(guiObject, "RichText") then
		table.insert(conns, guiObject:GetPropertyChangedSignal("RichText"):Connect(schedule))
	end

	if utils.propertyExistOn(guiObject, "TextWrapped") then
		table.insert(conns, guiObject:GetPropertyChangedSignal("TextWrapped"):Connect(schedule))
	end

	self._normalizeTextCleanup = function()
		if not alive then
			return
		end

		alive = false
        
		for _, c in conns do
			c:Disconnect()
		end
		table.clear(conns)
	end

	schedule()

    return self
end

return proto