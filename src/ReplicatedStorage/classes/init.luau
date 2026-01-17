local classes = {}
local prototype = {}

local function IsClass(object): boolean
    return tostring(object) == "Class"
end

function classes.class<v>(schema: v & ClassesSchema<v>)
    
end

function classes:create()
    return {}
end

type Class<T> = {} & T & typeof(prototype)

type ClassesSchema<T> = {
    constructor: ()->Class<T>
}

return classes :: {}