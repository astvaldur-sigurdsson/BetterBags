# Scrap API Documentation

This document describes the public API exposed by Scrap for use by other addons.

## Accessing the API

The API is available globally as `SCRAP_API` after Scrap loads:

```lua
-- Wait for Scrap to load
if SCRAP_API then
    -- Use API
else
    -- Register for ADDON_LOADED if needed
end
```

## Methods

### Item Management

#### IsJunk(itemID)
Check if an item is considered junk.

**Parameters:**
- `itemID` (number|string): Item ID or item link

**Returns:**
- `boolean`: `true` if item is junk, `false` otherwise

**Example:**
```lua
local isJunk = SCRAP_API:IsJunk(12345)
if isJunk then
    print("Item is junk!")
end
```

#### MarkAsJunk(itemID)
Manually mark an item as junk.

**Parameters:**
- `itemID` (number): Item ID

**Returns:**
- `boolean`: `true` if successful

**Example:**
```lua
SCRAP_API:MarkAsJunk(12345)
```

#### UnmarkAsJunk(itemID)
Remove junk status from an item.

**Parameters:**
- `itemID` (number): Item ID

**Returns:**
- `boolean`: `true` if successful

**Example:**
```lua
SCRAP_API:UnmarkAsJunk(12345)
```

#### ToggleJunk(itemID)
Toggle junk status of an item.

**Parameters:**
- `itemID` (number): Item ID

**Returns:**
- `boolean`: New junk status

**Example:**
```lua
local nowJunk = SCRAP_API:ToggleJunk(12345)
print("Item is now:", nowJunk and "junk" or "not junk")
```

### Junk Information

#### GetJunkValue()
Get total vendor value of all junk in bags.

**Returns:**
- `number`: Total value in copper

**Example:**
```lua
local totalCopper = SCRAP_API:GetJunkValue()
local gold = floor(totalCopper / 10000)
print("Junk is worth", gold, "gold")
```

#### GetJunkCount()
Get count of junk items in bags.

**Returns:**
- `number`: Number of junk items

**Example:**
```lua
local count = SCRAP_API:GetJunkCount()
print("You have", count, "junk items")
```

#### GetJunkItems()
Get detailed list of all junk items.

**Returns:**
- `table`: Array of item data tables

Each item table contains:
- `bag` (number): Bag index
- `slot` (number): Slot index
- `itemID` (number): Item ID
- `value` (number): Vendor value in copper
- `count` (number): Stack count
- `link` (string): Item link

**Example:**
```lua
local items = SCRAP_API:GetJunkItems()
for _, item in ipairs(items) do
    print(item.link, "-", GetCoinTextureString(item.value * item.count))
end
```

### Actions

#### DestroyCheapest()
Destroy the least valuable junk item.

**Returns:**
- `boolean`: `true` if successful

**Example:**
```lua
SCRAP_API:DestroyCheapest()
```

#### DestroyAll()
Destroy all junk items (shows confirmation dialog).

**Example:**
```lua
SCRAP_API:DestroyAll()
```

#### SellJunk()
Sell all junk at merchant (must be at merchant).

**Returns:**
- `boolean`: `true` if sell was initiated

**Example:**
```lua
if SCRAP_API:SellJunk() then
    print("Selling junk...")
else
    print("Not at a merchant!")
end
```

### Settings

#### GetSettings()
Get current addon settings.

**Returns:**
- `table`: Global settings
- `table`: Character settings

**Example:**
```lua
local global, character = SCRAP_API:GetSettings()
print("Auto-sell enabled:", global.sell)
print("Equipment filter level:", character.equipLvl)
```

#### SetSetting(setting, value, isCharacterSetting)
Update a setting value.

**Parameters:**
- `setting` (string): Setting name
- `value` (any): New value
- `isCharacterSetting` (boolean, optional): Whether this is a character setting

**Returns:**
- `boolean`: `true` if successful

**Example:**
```lua
-- Enable auto-sell
SCRAP_API:SetSetting('sell', true, false)

-- Set equipment threshold to 20%
SCRAP_API:SetSetting('equipLvl', 0.20, true)
```

### Events

#### RegisterCallback(event, callback)
Register a callback for addon events.

**Parameters:**
- `event` (string): Event name
- `callback` (function): Callback function

**Returns:**
- `boolean`: `true` if successful

**Events:**
- `LIST_CHANGED`: Junk list was modified
- `SETS_CHANGED`: Settings were changed
- `MERCHANT_SHOW`: Merchant window opened

**Example:**
```lua
SCRAP_API:RegisterCallback('LIST_CHANGED', function(itemID)
    print("Junk list changed for item:", itemID)
end)

SCRAP_API:RegisterCallback('MERCHANT_SHOW', function()
    print("At merchant!")
end)
```

### UI

#### OpenSettings()
Open the Scrap settings panel.

**Example:**
```lua
SCRAP_API:OpenSettings()
```

### Learning System

#### IsLearningEnabled()
Check if learning mode is enabled.

**Returns:**
- `boolean`: `true` if learning is enabled

**Example:**
```lua
if SCRAP_API:IsLearningEnabled() then
    print("Learning from your behavior")
end
```

#### GetLearnedConfidence(itemID)
Get learning confidence for an item.

**Parameters:**
- `itemID` (number): Item ID

**Returns:**
- `number`: Confidence value (0-1)

**Example:**
```lua
local confidence = SCRAP_API:GetLearnedConfidence(12345)
if confidence > 0.5 then
    print("Scrap learned this is likely junk")
end
```

#### ResetLearning()
Clear all learning data.

**Example:**
```lua
SCRAP_API:ResetLearning()
print("Learning data cleared")
```

### Import/Export

#### ExportJunkList()
Export current junk list.

**Returns:**
- `table`: Copy of junk list (itemID -> boolean)

**Example:**
```lua
local backup = SCRAP_API:ExportJunkList()
-- Save backup somewhere
```

#### ImportJunkList(list, replace)
Import a junk list.

**Parameters:**
- `list` (table): Junk list to import (itemID -> boolean)
- `replace` (boolean, optional): Replace existing list instead of merging

**Example:**
```lua
-- Merge with existing list
SCRAP_API:ImportJunkList(savedList, false)

-- Replace existing list
SCRAP_API:ImportJunkList(savedList, true)
```

### Utility

#### GetVersion()
Get addon version string.

**Returns:**
- `string`: Version string

**Example:**
```lua
local version = SCRAP_API:GetVersion()
print("Scrap version:", version)
```

## Complete Example

Here's a complete example of using the Scrap API:

```lua
local MyAddon = {}

function MyAddon:OnEnable()
    if not SCRAP_API then
        print("Scrap addon not found!")
        return
    end
    
    -- Register for junk list changes
    SCRAP_API:RegisterCallback('LIST_CHANGED', function(itemID)
        self:UpdateDisplay()
    end)
    
    -- Show junk summary
    local count = SCRAP_API:GetJunkCount()
    local value = SCRAP_API:GetJunkValue()
    local gold = floor(value / 10000)
    
    print(string.format("You have %d junk items worth %dg", count, gold))
    
    -- Mark specific items as junk
    SCRAP_API:MarkAsJunk(12345)
    SCRAP_API:MarkAsJunk(67890)
    
    -- Get detailed item list
    local items = SCRAP_API:GetJunkItems()
    for _, item in ipairs(items) do
        if item.value > 10000 then -- More than 1g
            print("Valuable junk:", item.link)
        end
    end
end

function MyAddon:OnMerchantShow()
    if SCRAP_API:GetJunkCount() > 10 then
        print("Lots of junk! Consider selling.")
    end
end
```

## Type Definitions

For addons using type checking:

```lua
---@class ScrapAPI
---@field IsJunk fun(itemID: number|string): boolean
---@field MarkAsJunk fun(itemID: number): boolean
---@field UnmarkAsJunk fun(itemID: number): boolean
---@field ToggleJunk fun(itemID: number): boolean
---@field GetJunkValue fun(): number
---@field GetJunkCount fun(): number
---@field GetJunkItems fun(): JunkItem[]
---@field SellJunk fun(): boolean
---@field OpenSettings fun()
---@field RegisterCallback fun(event: string, callback: function): boolean

---@class JunkItem
---@field bag number
---@field slot number
---@field itemID number
---@field value number
---@field count number
---@field link string

---@type ScrapAPI
SCRAP_API = SCRAP_API
```

## Best Practices

1. **Check for API availability**: Always check if `SCRAP_API` exists before using it
2. **Handle errors**: Wrap API calls in pcall() for production code
3. **Use callbacks**: Register for events instead of polling
4. **Respect user settings**: Don't override user-configured junk items without permission
5. **Test compatibility**: Ensure your addon works if Scrap is disabled

## Support

For API support or feature requests:
- Discord: [Join Community](https://bit.ly/discord-jaliborc)
- GitHub: [Open Issue](https://github.com/jaliborc/scrap/issues)
