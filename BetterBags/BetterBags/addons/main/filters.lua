--[[
Based on the Scrap addon by João Cardoso
Modified for BetterBags integration
--]]

local Constants = BetterBags.Constants
local C = LibStub('C_Everywhere')
local Search = LibStub('ItemSearch-1.3')

---@class ItemFilters
local Filters = {}

---Check if an item should be considered junk based on filters
---@param id number Item ID
---@param location ItemLocation? Optional item location
---@param charsets table Character settings
---@return boolean isJunk
function Filters:IsFiltered(id, location, charsets)
    local _, link, quality, level, _, _, _, _, slot, _, value, class, subclass, bind = C.Item.GetItemInfo(id)
    local itemLevel = location and C.Item.GetCurrentItemLevel(location) or level or 0
    local bound = location and C.Item.IsBound(location)
    
    -- Check collectibles (mounts, pets, toys)
    if self:IsCollectible(id, class, subclass, bound) then
        return true
    end
    
    -- Items with no value are not junk
    if not value or value == 0 then
        return false
    end
    
    -- Check equipment
    if class == Constants.ItemClass.ARMOR or class == Constants.ItemClass.WEAPON then
        return self:IsEquipmentJunk(id, link, quality, itemLevel, slot, subclass, bind, bound, charsets)
    end
    
    -- Check consumables
    if class == Constants.ItemClass.CONSUMABLES then
        return self:IsConsumableJunk(quality, itemLevel, charsets)
    end
    
    -- Poor quality items (grey items) are junk if not bind on equip
    if quality == Constants.Quality.POOR then
        return bind ~= Constants.ItemBind.BIND_EQUIP
    end
    
    return false
end

---Check if item is a collectible that's already owned
---@param id number Item ID
---@param class number Item class
---@param subclass number Item subclass
---@param bound boolean Whether item is bound
---@return boolean isOwned
function Filters:IsCollectible(id, class, subclass, bound)
    if class == Constants.ItemClass.MISC and bound then
        if subclass == Constants.ItemSubclass.MOUNT then
            return self:IsOwnedMount(id)
        elseif subclass == Constants.ItemSubclass.COMPANION then
            return self:IsOwnedCompanion(id)
        elseif (C.ToyBox.GetToyInfo or function() end)(id) then
            return PlayerHasToy(id)
        end
    end
    return false
end

---Check if equipment should be junked
---@param id number Item ID
---@param link string Item link
---@param quality number Item quality
---@param level number Item level
---@param slot string Item slot
---@param subclass number Item subclass
---@param bind number Bind type
---@param bound boolean Whether item is bound
---@param charsets table Character settings
---@return boolean isJunk
function Filters:IsEquipmentJunk(id, link, quality, level, slot, subclass, bind, bound, charsets)
    -- Ignore tabards, shirts, and fishing poles
    if slot == 'INVTYPE_TABARD' or slot == 'INVTYPE_BODY' or subclass == Constants.ItemSubclass.FISHING_POLE then
        return false
    end
    
    -- Don't junk uncollected appearances unless configured
    if not charsets.uncollected and link and Search:IsUncollected(id, link) then
        return false
    end
    
    -- Poor quality equipment
    if quality == Constants.Quality.POOR then
        if bind == Constants.ItemBind.BIND_EQUIP then
            return false
        end
        
        -- Check level breakpoints
        if slot ~= 'INVTYPE_SHOULDER' and level > Constants.Breakpoints.INTRO then
            return true
        end
        if level > Constants.Breakpoints.SHOULDER then
            return true
        end
    end
    
    -- Uncommon to Epic bound equipment
    if quality >= Constants.Quality.UNCOMMON and quality <= Constants.Quality.EPIC and bound then
        if C.Item.IsEquippableItem(id) and not Search:BelongsToSet(id) then
            return self:IsLowEquipLevel(slot, level, charsets) or 
                   (charsets.unusable and Search:IsUnusable(id))
        end
    end
    
    return false
end

---Check if consumable should be junked
---@param quality number Item quality
---@param level number Item level
---@param charsets table Character settings
---@return boolean isJunk
function Filters:IsConsumableJunk(quality, level, charsets)
    if charsets.consumable and quality < Constants.Quality.RARE then
        return level > 1 and level < UnitLevel('player') * Constants.Thresholds.CONSUMABLE_LEVEL
    end
    return false
end

---Check if equipment is below equipped level threshold
---@param slot string Item slot
---@param level number Item level
---@param charsets table Character settings
---@return boolean isBelowThreshold
function Filters:IsLowEquipLevel(slot, level, charsets)
    if not charsets.equip or slot == '' then
        return false
    end
    
    local slot1 = slot:sub(9)
    local slot2, canBeEmpty
    
    -- Handle special slot types
    if slot1 == 'WEAPON' or slot1 == '2HWEAPON' then
        canBeEmpty = slot1 == '2HWEAPON'
        slot1, slot2 = 'MAINHAND', 'OFFHAND'
    elseif slot1 == 'FINGER' then
        slot1, slot2 = 'FINGER1', 'FINGER2'
    elseif slot1 == 'TRINKET' then
        slot1, slot2 = 'TRINKET1', 'TRINKET2'
    else
        slot1 = Constants.ACTUAL_SLOTS[slot1] or slot1
    end
    
    -- Check both slots if applicable
    return self:IsBelowEquipped(slot1, level, charsets) and 
           (not slot2 or self:IsBelowEquipped(slot2, level, charsets, canBeEmpty))
end

---Check if item level is below equipped item level
---@param slot string Slot name
---@param level number Item level
---@param charsets table Character settings
---@param canBeEmpty boolean? Whether empty slot counts as below threshold
---@return boolean isBelow
function Filters:IsBelowEquipped(slot, level, charsets, canBeEmpty)
    local item = ItemLocation:CreateFromEquipmentSlot(_G['INVSLOT_' .. slot])
    
    if C.Item.DoesItemExist(item) then
        local equippedLevel = C.Item.GetCurrentItemLevel(item) or 0
        return level < (equippedLevel * charsets.equipLvl)
    end
    
    return canBeEmpty or false
end

---Check if mount is already owned
---@param id number Item ID
---@return boolean isOwned
function Filters:IsOwnedMount(id)
    local mount = (C.MountJournal.GetMountFromItem or function() end)(id)
    if mount then
        local _, _, _, _, _, _, _, _, _, _, isCollected = C.MountJournal.GetMountInfoByID(mount)
        return isCollected
    end
    return false
end

---Check if companion pet is already owned (at max collection)
---@param id number Item ID
---@return boolean isOwned
function Filters:IsOwnedCompanion(id)
    local species = select(13, (C.PetJournal.GetPetInfoByItemID or function() end)(id))
    if species then
        local numCollected, limit = C.PetJournal.GetNumCollectedInfo(species)
        return numCollected == limit
    end
    return false
end

-- Register with BetterBags
BetterBags = BetterBags or {}
BetterBags.Filters = Filters

return Filters
