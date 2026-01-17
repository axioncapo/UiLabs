local utils = {}

local function elegible(a, b)
    return a[b]
end

function utils.IsA(match, as)
    return tostring(match) == as
end

function utils.IsValidToCreate(selector: string)
    return selector == "Frame" or selector == "CanvasGroup" or selector == "TextButton" or selector == "ScreenGui" or selector == "TextLabel" or selector == "ImageLabel" or selector == "ImageButton"
end

function utils.propertyExistOn(a, b)
    return pcall(elegible, a, b)
end

return utils