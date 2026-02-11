--[[
Based on the Scrap addon by João Cardoso
Modified for BetterBags integration
--]]

---@class BetterBagsAPI
---Public API for BetterBags addon
local API = {}

local L = LibStub('AceLocale-3.0'):GetLocale('Scrap')
local C = LibStub('C_Everywhere')

---Check if an item is marked as junk
---@param itemID number|string Item ID or item link
---@return boolean isJunk Whether the item is considered junk
function API:IsJunk(itemID)
    if type(itemID) == 'string' then
        itemID = tonumber(itemID:match('item:(%d+)'))
    end
    
    if not itemID or not BetterBags.junk then
        return false
    end
    
    return BetterBags:IsJunk(itemID)
end

---Manually mark an item as junk
---@param itemID number Item ID
---@return boolean success Whether the operation succeeded
function API:MarkAsJunk(itemID)
    if not itemID then
        return false
    end
    
    if not BetterBags:IsJunk(itemID) then
        BetterBags:ToggleJunk(itemID)
    end
    return true
end

---Manually unmark an item as junk
---@param itemID number Item ID
---@return boolean success Whether the operation succeeded
function API:UnmarkAsJunk(itemID)
    if not itemID then
        return false
    end
    
    if BetterBags:IsJunk(itemID) then
        BetterBags:ToggleJunk(itemID)
    end
    return true
end

---Toggle junk status of an item
---@param itemID number Item ID
---@return boolean isJunk New junk status
function API:ToggleJunk(itemID)
    if not itemID then
        return false
    end
    
    BetterBags:ToggleJunk(itemID)
    return BetterBags:IsJunk(itemID)
end

---Get total value of all junk items in bags
---@return number totalValue Total vendor value in copper
function API:GetJunkValue()
    local total = 0
    
    for bag, slot, itemID in BetterBags:IterateJunk() do
        local itemInfo = C.Container.GetContainerItemInfo(bag, slot)
        if itemInfo then
            local _, _, _, _, _, _, _, _, _, _, vendorPrice = C.Item.GetItemInfo(itemID)
            if vendorPrice then
                total = total + (vendorPrice * itemInfo.stackCount)
            end
        end
    end
    
    return total
end

---Get count of junk items in bags
---@return number count Number of junk items
function API:GetJunkCount()
    local count = 0
    
    for _ in BetterBags:IterateJunk() do
        count = count + 1
    end
    
    return count
end

---Get list of all junk items in bags
---@return table items Array of {bag, slot, itemID, value, count}
function API:GetJunkItems()
    local items = {}
    
    for bag, slot, itemID in BetterBags:IterateJunk() do
        local itemInfo = C.Container.GetContainerItemInfo(bag, slot)
        if itemInfo then
            local _, _, _, _, _, _, _, _, _, _, vendorPrice = C.Item.GetItemInfo(itemID)
            table.insert(items, {
                bag = bag,
                slot = slot,
                itemID = itemID,
                value = vendorPrice or 0,
                count = itemInfo.stackCount,
                link = itemInfo.hyperlink,
            })
        end
    end
    
    return items
end

---Destroy the cheapest junk item
---@return boolean success Whether an item was destroyed
function API:DestroyCheapest()
    BetterBags:DestroyCheapest()
    return true
end

---Destroy all junk items (with confirmation)
function API:DestroyAll()
    BetterBags:DestroyJunk()
end

---Sell all junk at merchant (must be at merchant)
---@return boolean success Whether sell was initiated
function API:SellJunk()
    if not MerchantFrame or not MerchantFrame:IsShown() then
        return false
    end
    
    if BetterBags.Merchant then
        BetterBags.Merchant:Sell()
        return true
    end
    
    return false
end

---Get current settings
---@return table global, table character Global and character settings
function API:GetSettings()
    return BetterBags.sets, BetterBags.charsets
end

---Update a setting
---@param setting string Setting name
---@param value any New value
---@param isCharacterSetting boolean? Whether this is a character setting
---@return boolean success Whether setting was updated
function API:SetSetting(setting, value, isCharacterSetting)
    local settings = isCharacterSetting and BetterBags.charsets or BetterBags.sets
    
    if settings[setting] == nil then
        return false
    end
    
    settings[setting] = value
    BetterBags:SendSignal('SETS_CHANGED')
    return true
end

---Register a callback for addon events
---@param event string Event name (LIST_CHANGED, SETS_CHANGED, MERCHANT_SHOW)
---@param callback function Callback function
---@return boolean success Whether callback was registered
function API:RegisterCallback(event, callback)
    if type(callback) ~= 'function' then
        return false
    end
    
    BetterBags:RegisterSignal(event, callback)
    return true
end

---Unregister a callback
---@param callback function Callback function to unregister
function API:UnregisterCallback(callback)
    -- WildAddon doesn't have direct unregister, but we can track registered callbacks
    -- This would need to be implemented in the core addon
end

---Open settings panel
function API:OpenSettings()
    if C.AddOns.LoadAddOn('BetterBags_Config') then
        if BetterBags.Options then
            BetterBags.Options:Open()
        end
    end
end

---Get addon version
---@return string version Version string
function API:GetVersion()
    return GetAddOnMetadata('BetterBags', 'Version') or 'Unknown'
end

---Check if learning mode is enabled
---@return boolean enabled
function API:IsLearningEnabled()
    return BetterBags.sets.learn == true
end

---Get auto-learned confidence for an item
---@param itemID number Item ID
---@return number confidence Confidence value (0-1)
function API:GetLearnedConfidence(itemID)
    return BetterBags.charsets.auto[itemID] or 0
end

---Reset learning data
function API:ResetLearning()
    wipe(BetterBags.charsets.auto)
    BetterBags:SendSignal('LIST_CHANGED')
end

---Export junk list
---@return table list Copy of junk list
function API:ExportJunkList()
    local export = {}
    for itemID, isJunk in pairs(BetterBags.junk) do
        export[itemID] = isJunk
    end
    return export
end

---Import junk list (merge with existing)
---@param list table Junk list to import
---@param replace boolean? Whether to replace existing list
function API:ImportJunkList(list, replace)
    if replace then
        wipe(BetterBags.junk)
    end
    
    for itemID, isJunk in pairs(list) do
        BetterBags.junk[itemID] = isJunk
    end
    
    BetterBags:SendSignal('LIST_CHANGED')
end

-- Register with BetterBags
BetterBags = BetterBags or {}
BetterBags.API = API
BETTERBAGS_API = API  -- Global public API

return API
