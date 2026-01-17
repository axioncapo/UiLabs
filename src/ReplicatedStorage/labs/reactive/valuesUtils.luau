--!strict

local utils = {}

export type Throw = (message: string, level: number?) -> ()
export type EnsureAlive = (self: any) -> ()
export type IsSameType = (self: any, v: any) -> boolean
export type Emit = (self: any, newValue: any, oldValue: any) -> ()
export type SetInternal = (self: any, newValue: any) -> ()

function utils.throw(message: string, level: number?)
	error(message, (level or 2))
end

function utils.ensureAlive(self: any)
	if not self._alive then
		utils.throw("attempt to use a cleaned value()", 3)
	end
end

function utils.isSameType(self: any, v: any): boolean
	return typeof(v) == self._valueType
end

function utils.emit(self: any, newValue: any, oldValue: any)
	local listeners = self._listeners
	if not listeners then
		return
	end

	for i = 1, #listeners do
		local fn = listeners[i]
		if fn ~= nil then
			local ok, err = pcall(fn, newValue, oldValue)
			if not ok then
				task.spawn(function()
					error(err)
				end)
			end
		end
	end
end

function utils.setInternal(self: any, newValue: any)
	local oldValue = self._value
	if oldValue == newValue then
		return
	end

	if self.acceptOnlySameType and typeof(newValue) ~= self._valueType then
		utils.throw(("invalid argument to set(): expected %s, got %s"):format(self._valueType, typeof(newValue)), 3)
	end

	self._value = newValue
	utils.emit(self, newValue, oldValue)
end

return utils
