--[[
Based on the Scrap addon by João Cardoso
Modified for BetterBags integration
--]]

local Constants = BetterBags.Constants
local C = LibStub('C_Everywhere')

---@class BagIterator
local BagIterator = {}

-- Cache for bag sizes to reduce API calls
local bagSizeCache = {}
local cacheTime = 0
local CACHE_DURATION = 1 -- Cache bag sizes for 1 second

---Update bag size cache
local function UpdateBagSizeCache()
    local now = GetTime()
    if now - cacheTime > CACHE_DURATION then
        wipe(bagSizeCache)
        for bag = Constants.BACKPACK_CONTAINER, Constants.NUM_BAGS do
            bagSizeCache[bag] = C.Container.GetContainerNumSlots(bag)
        end
        cacheTime = now
    end
end

---Get cached bag size
---@param bag number Bag ID
---@return number slots Number of slots in bag
local function GetBagSize(bag)
    UpdateBagSizeCache()
    return bagSizeCache[bag] or C.Container.GetContainerNumSlots(bag)
end

---Create an iterator for all items in bags
---@param itemChecker function Function to check if item should be included
---@return function iterator Iterator function
function BagIterator:IterateItems(itemChecker)
    local bag = Constants.BACKPACK_CONTAINER
    local slot = 0
    local numSlots = GetBagSize(bag)
    
    return function()
        while true do
            if slot < numSlots then
                slot = slot + 1
            elseif bag < Constants.NUM_BAGS then
                bag = bag + 1
                slot = 1
                numSlots = GetBagSize(bag)
            else
                return nil
            end
            
            local itemID = C.Container.GetContainerItemID(bag, slot)
            if itemID then
                if not itemChecker or itemChecker(itemID, bag, slot) then
                    return bag, slot, itemID
                end
            end
        end
    end
end

---Create an iterator specifically for junk items
---@param junkChecker function Function that returns true if item is junk
---@return function iterator Iterator function returning bag, slot, itemID
function BagIterator:IterateJunk(junkChecker)
    return self:IterateItems(junkChecker)
end

---Find first item matching criteria
---@param itemID number Item ID to find
---@return number? bag, number? slot Bag and slot if found
function BagIterator:FindItem(itemID)
    if C.Item.GetItemCount(itemID) == 0 then
        return nil, nil
    end
    
    for bag = Constants.BACKPACK_CONTAINER, Constants.NUM_BAGS do
        for slot = 1, GetBagSize(bag) do
            if itemID == C.Container.GetContainerItemID(bag, slot) then
                return bag, slot
            end
        end
    end
    
    return nil, nil
end

---Get total number of slots in all bags
---@return number totalSlots
function BagIterator:GetTotalSlots()
    UpdateBagSizeCache()
    local total = 0
    for bag = Constants.BACKPACK_CONTAINER, Constants.NUM_BAGS do
        total = total + (bagSizeCache[bag] or 0)
    end
    return total
end

---Get number of free slots in bags
---@param familyFilter number? Optional family filter (0 for regular bags)
---@return number freeSlots
function BagIterator:GetFreeSlots(familyFilter)
    local free = 0
    for bag = Constants.BACKPACK_CONTAINER, Constants.NUM_BAGS do
        if not familyFilter then
            free = free + C.Container.GetContainerNumFreeSlots(bag)
        else
            local freeSlots, family = C.Container.GetContainerNumFreeSlots(bag)
            if family == familyFilter then
                free = free + freeSlots
            end
        end
    end
    return free
end

---Clear cached data (call when bags change significantly)
function BagIterator:ClearCache()
    wipe(bagSizeCache)
    cacheTime = 0
end

---Create an ItemLocation from bag and slot
---@param bag number Bag ID
---@param slot number Slot number
---@return ItemLocation? location Item location if item exists
function BagIterator:GetItemLocation(bag, slot)
    local location = ItemLocation:CreateFromBagAndSlot(bag, slot)
    return C.Item.DoesItemExist(location) and location or nil
end

-- Register with BetterBags
BetterBags = BetterBags or {}
BetterBags.BagIterator = BagIterator

return BagIterator
