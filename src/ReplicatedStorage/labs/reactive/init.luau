--!nocheck
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local utils = require("@self/valuesUtils")
local easing = require(ReplicatedStorage.labs.easing.easing)
local types = require(script.Parent.types)

local ValueProto = {} :: any
ValueProto.__index = ValueProto
ValueProto.__tostring = function()
    return "Value"
end

function ValueProto:get()
	utils.ensureAlive(self)
	return self._value
end

function ValueProto:onChange(fn: any, fireImmediately: boolean?): types.Unsubscribe
	utils.ensureAlive(self)

	if type(fn) ~= "function" then
		utils.throw("invalid argument to onChange(): expected function", 2)
	end

	local listeners = self._listeners
	if not listeners then
		listeners = {}
		self._listeners = listeners
	end

	table.insert(listeners, fn)
	local alive = true
	local index = #listeners

	if fireImmediately then
		fn(self._value, nil)
	end

	return function()
		if not alive then
			return
		end
		alive = false
		if self._listeners then
			self._listeners[index] = nil
		end
	end
end

function ValueProto:set(newValue: any)
	utils.ensureAlive(self)

	if self.readonly then
		utils.throw("attempt to set() a readonly value()", 2)
	end

	if self.acceptOnlySameType and not utils.isSameType(self, newValue) then
		utils.throw(("invalid argument to set(): expected %s, got %s"):format(self._valueType, typeof(newValue)), 2)
	end

	utils.setInternal(self, newValue)
end

function ValueProto:useProperty(from: Instance, name: string): types.Value<any>
	utils.ensureAlive(self)

	if typeof(from) ~= "Instance" then
		utils.throw("invalid argument to useProperty(): expected Instance", 2)
	end
	if type(name) ~= "string" or name == "" then
		utils.throw("invalid argument to useProperty(): expected non-empty string", 2)
	end

	if self._propConn then
		self._propConn:Disconnect()
		self._propConn = nil
	end

	self.readonly = true
	self._source = from
	self._propName = name

	local initial = (from :: any)[name]
	self._value = initial
	self._valueType = typeof(initial)

	self._propConn = from:GetPropertyChangedSignal(name):Connect(function()
		if not self._alive then
			return
		end

		local v = (from :: any)[name]

		if self.acceptOnlySameType and typeof(v) ~= self._valueType then
			utils.throw(("useProperty type changed: expected %s, got %s"):format(self._valueType, typeof(v)), 3)
		end

		utils.setInternal(self, v)
	end)

	return self :: any
end

function ValueProto:useEasing(easingData: {mode: types.EasingMode,dumping: number, duration: number}?): types.Value
    easingData = easingData or {
        easingData = "inOutBack",
        dumping = 0,
        duration = 1
    }

    local this = self :: types.Value<any> & {component: types.Component}
    this.easing = true
	
	this._changeUnsub = this:onChange(function(newValue, oldValue)		
        this._refreshingConnection = this.cache:Add(RunService.RenderStepped:Connect(function(dt: number) 
            local value, _, done = easing.calculatePoint(oldValue, newValue, dt, easingData.mode, easingData.duration)
            this.component.object[this.propertyKey] = value
            
            if done then
                this._refreshingConnection:Disconnect()
            end
        end))
    end)
    
    return this
end

function ValueProto:clean()
	if not self._alive then
		return
	end

	self._alive = false

	local conn: RBXScriptConnection? = self._propConn
	if conn then
		self._propConn = nil
		conn:Disconnect()
	end

	local cleanup = self._onCleanup

	self._listeners = nil
	self._source = nil
	self._propName = nil
	self._value = nil
	self._valueType = nil
	self._onCleanup = nil

	if cleanup then
		task.spawn(cleanup)
	end
end

local function createValue<T>(baseValue: T, readonly: boolean?): types.Value<T>
	local self = setmetatable({}, ValueProto) :: any

	self.acceptOnlySameType = true
	self.readonly = (readonly == true)

	self._alive = true
	self._value = baseValue
	self._valueType = typeof(baseValue)
    self._originalValue = baseValue

	self._listeners = nil
	self._propConn = nil

	self._source = nil
	self._propName = nil

	self._onCleanup = nil

	return self :: types.Value<T>
end

local value = {}

function value.new<T>(baseValue: T, readonly: boolean?): types.Value<T>
	return createValue(baseValue, readonly)
end

setmetatable(value, {
	__call = function(_: any, baseValue: any, readonly: boolean?)
		return createValue(baseValue, readonly)
	end,
})

return value
