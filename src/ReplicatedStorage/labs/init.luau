--!nocheck
local Players = game:GetService("Players")

local cache = require(script.core.cache)
local labsProto = require(script.labsProto)
local reactive = require(script.reactive)
local types = require(script.types)
local utils = require(script.utils)

local labs = {}
local tag = `[{script.Name}]:`

local rom = Instance.new("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"))
rom.IgnoreGuiInset = true

function labs.create(selector: string & types.CreateComponentSelector, schema: types.Style, cacheReff)
    assert(utils.IsValidToCreate(selector), `{tag} Selector is not valid to create a GuiObject, {selector}`)
    
    local child = Instance.new(selector)
    cacheReff = cacheReff or cache.new()

    if utils.propertyExistOn(child, "BackgroundColor3") then
        child.BackgroundColor3 = Color3.fromRGB(255,255,255)
    end

    for key: string, value in schema do
        assert(type(key) == "string", `Expected a string as key for schema, got {typeof(key)}`)
        
        if key == "Style" then
            continue
        end
        
        assert(utils.propertyExistOn(child, key), `Property named {key}, dont exist on {selector}`)
        
        if utils.IsA(value, "Value") then
            value.component = {
                object = child
            }
            
            value.propertyKey = key
            value.cache = cacheReff

            child[key] = value:get()
            
            if value.easing then
                continue
            end
            
            value:onChange(function(new)
                child[key] = value:get()
            end)
                
            continue
        end

        child[key] = value
    end

    child.Parent = rom

    return setmetatable({
        GuiObject = child
    }, {__index = labsProto, __call = function(self, descendants)
        
        return self
    end}) :: Component
end

labs.reactive = reactive

export type Component = (descendants: {any})->(Component) & {
    GuiObject: GuiObject
} & typeof(labsProto)

return labs :: {
    create: (selector: string & types.CreateComponentSelector, schema: types.Style) -> Component
}