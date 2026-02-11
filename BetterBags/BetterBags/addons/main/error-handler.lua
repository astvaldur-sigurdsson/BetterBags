--[[
Based on the Scrap addon by João Cardoso
Modified for BetterBags integration
--]]

---@class ErrorHandler
local ErrorHandler = {}
local errors = {}

-- Configuration
local MAX_ERROR_LOG = 50
local ERROR_COOLDOWN = 5 -- Don't spam same error within 5 seconds

---Safely execute a function with error handling
---@param func function The function to execute
---@param context string Context description for debugging
---@param ... any Arguments to pass to function
---@return boolean success, any result
function ErrorHandler:SafeCall(func, context, ...)
    local success, result = pcall(func, ...)
    
    if not success then
        self:LogError(context, result)
        return false, nil
    end
    
    return true, result
end

---Log an error with throttling to prevent spam
---@param context string Error context
---@param message string Error message
---@param ... any Additional debug info
function ErrorHandler:LogError(context, message, ...)
    local errorKey = context .. ":" .. tostring(message)
    local now = GetTime()
    local lastError = errors[errorKey]
    
    -- Throttle duplicate errors
    if lastError and (now - lastError.time) < ERROR_COOLDOWN then
        lastError.count = lastError.count + 1
        return
    end
    
    -- Store error info
    errors[errorKey] = {
        time = now,
        count = lastError and (lastError.count + 1) or 1,
        context = context,
        message = message,
        details = {...}
    }
    
    -- Trim old errors
    self:TrimErrorLog()
    
    -- Print to debug console if available
    if DevTools_Dump then
        DEFAULT_CHAT_FRAME:AddMessage("|cffff0000[BetterBags Error]|r " .. context .. ": " .. tostring(message), 1, 0.5, 0.5)
    end
end

---Clear old error entries
function ErrorHandler:TrimErrorLog()
    local count = 0
    for _ in pairs(errors) do
        count = count + 1
    end
    
    if count > MAX_ERROR_LOG then
        -- Clear oldest entries (simple approach - clear half)
        local cleared = 0
        for key, error in pairs(errors) do
            if cleared >= MAX_ERROR_LOG / 2 then
                break
            end
            errors[key] = nil
            cleared = cleared + 1
        end
    end
end

---Get recent errors for debugging
---@return table errors Recent error log
function ErrorHandler:GetErrors()
    return errors
end

---Clear all errors
function ErrorHandler:ClearErrors()
    wipe(errors)
end

---Wrap a function to automatically handle errors
---@param func function Function to wrap
---@param context string Context for errors
---@return function wrappedFunc Wrapped function
function ErrorHandler:Wrap(func, context)
    return function(...)
        local success, result = self:SafeCall(func, context, ...)
        return result
    end
end

-- Register with BetterBags
BetterBags = BetterBags or {}
BetterBags.ErrorHandler = ErrorHandler

return ErrorHandler
