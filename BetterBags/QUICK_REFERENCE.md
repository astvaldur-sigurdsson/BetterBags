# Scrap Quick Reference

Quick reference guide for common tasks and API usage.

## User Commands

```
/scrap                  - Open settings panel
/scrap toggle          - Toggle junk status of hovered item  
/scrap sell            - Sell all junk (at merchant)
/scrap destroy         - Destroy cheapest junk item
/scrap destroyall      - Destroy all junk (with confirmation)
```

## API Quick Reference

### Basic Junk Management
```lua
-- Check if item is junk
if SCRAP_API:IsJunk(itemID) then
    print("Item is junk!")
end

-- Mark/unmark items
SCRAP_API:MarkAsJunk(itemID)
SCRAP_API:UnmarkAsJunk(itemID)
SCRAP_API:ToggleJunk(itemID)
```

### Get Junk Information
```lua
-- Get total value
local copper = SCRAP_API:GetJunkValue()
local gold = floor(copper / 10000)

-- Get count
local count = SCRAP_API:GetJunkCount()

-- Get detailed list
local items = SCRAP_API:GetJunkItems()
for _, item in ipairs(items) do
    print(item.link, item.value, item.count)
end
```

### Actions
```lua
-- Sell at merchant
if SCRAP_API:SellJunk() then
    print("Selling...")
end

-- Destroy items
SCRAP_API:DestroyCheapest()  -- One item
SCRAP_API:DestroyAll()        -- All with confirmation
```

### Settings
```lua
-- Get settings
local global, char = SCRAP_API:GetSettings()
print("Auto-sell:", global.sell)

-- Change settings
SCRAP_API:SetSetting('sell', true, false)  -- Enable auto-sell
SCRAP_API:SetSetting('equipLvl', 0.20, true)  -- Set threshold to 20%
```

### Events
```lua
-- Listen for junk list changes
SCRAP_API:RegisterCallback('LIST_CHANGED', function(itemID)
    print("Junk list changed!")
end)

-- Listen for merchant
SCRAP_API:RegisterCallback('MERCHANT_SHOW', function()
    print("At merchant!")
end)
```

## Module Quick Reference

### Constants
```lua
local c = Scrap.Constants

-- Item qualities
c.Quality.POOR        -- 0 (gray)
c.Quality.COMMON      -- 1 (white)
c.Quality.UNCOMMON    -- 2 (green)
c.Quality.RARE        -- 3 (blue)
c.Quality.EPIC        -- 4 (purple)

-- Thresholds
c.Thresholds.EQUIP_LEVEL         -- 0.15 (15%)
c.Thresholds.CONSUMABLE_LEVEL    -- 0.15 (15%)
c.Thresholds.LEARN_CONFIDENCE    -- 0.5 (50%)

-- Bags
c.NUM_BAGS               -- Number of bags
c.BACKPACK_CONTAINER     -- Backpack ID
```

### Filters
```lua
local filters = Scrap.Filters

-- Check if item matches filters
local isFiltered = filters:IsFiltered(itemID, location, charsets)

-- Check specific filter types
filters:IsCollectible(id, class, subclass, bound)
filters:IsEquipmentJunk(id, link, quality, level, ...)
filters:IsConsumableJunk(quality, level, charsets)
filters:IsLowEquipLevel(slot, level, charsets)
```

### Bag Iterator
```lua
local iterator = Scrap.BagIterator

-- Iterate all items
for bag, slot, itemID in iterator:IterateItems() do
    print(bag, slot, itemID)
end

-- Find specific item
local bag, slot = iterator:FindItem(itemID)

-- Get bag info
local totalSlots = iterator:GetTotalSlots()
local freeSlots = iterator:GetFreeSlots(0)  -- 0 = regular bags
```

### Error Handler
```lua
local handler = Scrap.ErrorHandler

-- Safe call
local success, result = handler:SafeCall(function()
    return someFunction()
end, "Context description")

-- Wrap function
local safeFunc = handler:Wrap(dangerousFunc, "Context")
safeFunc()  -- Won't error

-- Get errors for debugging
local errors = handler:GetErrors()
handler:ClearErrors()
```

### Settings Migration
```lua
local migration = Scrap.Migration

-- Migrate settings
local newSets, newChar = migration:Migrate(sets, charsets)

-- Validate settings
local valid, err = migration:Validate(sets, charsets)

-- Deep copy
local copy = migration:DeepCopy(original)

-- Merge defaults
local merged = migration:MergeDefaults(settings, defaults)
```

## Common Patterns

### Check if item in bags is junk
```lua
local itemID = C_Container.GetContainerItemID(bag, slot)
if itemID and SCRAP_API:IsJunk(itemID) then
    -- Do something with junk item
end
```

### Create junk value display
```lua
local function UpdateJunkDisplay()
    local count = SCRAP_API:GetJunkCount()
    local value = SCRAP_API:GetJunkValue()
    local gold = floor(value / 10000)
    local silver = floor((value % 10000) / 100)
    
    return string.format("%d items worth %dg %ds", count, gold, silver)
end
```

### Mark all items of type as junk
```lua
local function MarkAllOfType(itemType)
    for bag = 0, 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local itemID = C_Container.GetContainerItemID(bag, slot)
            if itemID then
                local _, _, _, _, _, _, _, _, _, _, _, class = C_Item.GetItemInfo(itemID)
                if class == itemType then
                    SCRAP_API:MarkAsJunk(itemID)
                end
            end
        end
    end
end
```

### Monitor junk value changes
```lua
local lastValue = 0

SCRAP_API:RegisterCallback('LIST_CHANGED', function()
    local currentValue = SCRAP_API:GetJunkValue()
    if currentValue ~= lastValue then
        print("Junk value changed:", GetMoneyString(currentValue))
        lastValue = currentValue
    end
end)
```

### Export junk list to string
```lua
local function ExportJunkList()
    local list = SCRAP_API:ExportJunkList()
    local lines = {}
    
    for itemID, isJunk in pairs(list) do
        if isJunk then
            local name = C_Item.GetItemInfo(itemID)
            table.insert(lines, string.format("%d -- %s", itemID, name or "Unknown"))
        end
    end
    
    return table.concat(lines, "\n")
end
```

## Testing Quick Reference

### Run tests
```
/wowunit              - Run all tests
/wowunit Scrap        - Run Scrap tests only
```

### Write new test
```lua
local Tests = WoWUnit('MyTests')

function Tests:TestName()
    -- Setup
    local result = someFunction()
    
    -- Assert
    WoWUnit.IsTrue(result, "Should return true")
    WoWUnit.Equals(result, expected, "Should equal expected")
end
```

## Debugging

### Enable debug output
```lua
-- Add to main.lua temporarily
Scrap.DEBUG = true

-- Then check error log
local errors = Scrap.ErrorHandler:GetErrors()
for key, error in pairs(errors) do
    print(key, error.context, error.message, error.count)
end
```

### Check module loading
```lua
-- Verify modules loaded
print("Constants:", Scrap.Constants and "✓" or "✗")
print("Filters:", Scrap.Filters and "✓" or "✗")
print("BagIterator:", Scrap.BagIterator and "✓" or "✗")
print("API:", SCRAP_API and "✓" or "✗")
```

### Inspect junk list
```lua
-- Print all manually marked items
for itemID, isJunk in pairs(Scrap.junk) do
    if type(isJunk) == "boolean" then
        local name = C_Item.GetItemInfo(itemID)
        print(itemID, name, isJunk and "JUNK" or "NOT JUNK")
    end
end
```

## Performance Tips

1. **Cache API results** if calling repeatedly
2. **Use callbacks** instead of polling
3. **Batch operations** instead of one-by-one
4. **Clear bag cache** after major changes: `Scrap.BagIterator:ClearCache()`

## Further Reading

- **Full API**: See API.md
- **Contributing**: See CONTRIBUTING.md
- **Changes**: See CHANGELOG.md
- **Architecture**: See IMPROVEMENTS.md

---

💡 **Tip**: Add this file to your bookmarks for quick reference while developing!
