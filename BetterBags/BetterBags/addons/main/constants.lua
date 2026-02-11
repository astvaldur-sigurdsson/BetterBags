--[[
Based on the Scrap addon by João Cardoso
Modified for BetterBags integration
--]]

---@class BetterBagsConstants
local Constants = {}

-- Initialize BetterBags if not already defined
BetterBags = BetterBags or {}

-- Bag Configuration
Constants.NUM_BAGS = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS
Constants.BACKPACK_CONTAINER = BACKPACK_CONTAINER

-- Item Classes
Constants.ItemClass = {
    WEAPON = Enum.ItemClass.Weapon,
    ARMOR = Enum.ItemClass.Armor,
    CONSUMABLES = Enum.ItemClass.Consumable,
    MISC = Enum.ItemClass.Miscellaneous,
}

-- Item Subclasses
Constants.ItemSubclass = {
    COMPANION = Enum.ItemMiscellaneousSubclass.CompanionPet,
    MOUNT = Enum.ItemMiscellaneousSubclass.Mount,
    FISHING_POLE = Enum.ItemWeaponSubclass.Fishingpole,
}

-- Item Binding
Constants.ItemBind = {
    BIND_EQUIP = Enum.ItemBind.OnEquip,
}

-- Item Quality
Constants.Quality = {
    POOR = 0,
    COMMON = 1,
    UNCOMMON = 2,
    RARE = 3,
    EPIC = 4,
    LEGENDARY = 5,
}

-- Slot Mapping (from API names to actual slot names)
Constants.ACTUAL_SLOTS = {
    ROBE = 'CHEST',
    CLOAK = 'BACK',
    RANGEDRIGHT = 'RANGED',
    THROWN = 'RANGED',
    RELIC = 'RANGED',
    WEAPONMAINHAND = 'MAINHAND',
    WEAPONOFFHAND = 'OFFHAND',
    HOLDABLE = 'OFFHAND',
    SHIELD = 'OFFHAND',
}

-- Level Breakpoints (adjusted by expansion)
Constants.Breakpoints = {
    SHOULDER = LE_EXPANSION_LEVEL_CURRENT > 2 and 15 or 25,
    INTRO = LE_EXPANSION_LEVEL_CURRENT > 2 and 5 or 15,
}

-- Default Thresholds
Constants.Thresholds = {
    EQUIP_LEVEL = 0.15,          -- Equipment must be 15% of equipped level
    CONSUMABLE_LEVEL = 0.15,      -- Consumables must be 15% of player level
    LEARN_CONFIDENCE = 0.5,       -- Learning threshold for auto-detection
}

-- Slot Types for Equipment Checking
Constants.SlotTypes = {
    WEAPON = { 'MAINHAND', 'OFFHAND' },
    TWO_HAND_WEAPON = { 'MAINHAND', 'OFFHAND', twoHand = true },
    FINGER = { 'FINGER1', 'FINGER2' },
    TRINKET = { 'TRINKET1', 'TRINKET2' },
}

-- Ignored Slot Types (never scrap)
Constants.IGNORED_SLOTS = {
    'INVTYPE_TABARD',
    'INVTYPE_BODY',
}

-- Binding Names (for key bindings)
Constants.BindingNames = {
    TOGGLE = 'SCRAP_TOGGLE',
    DESTROY_ONE = 'SCRAP_DESTROY_ONE',
    DESTROY_ALL = 'SCRAP_DESTROY_ALL',
    SELL = 'SCRAP_SELL',
}

-- Event Names (custom addon signals)
Constants.Events = {
    SETS_CHANGED = 'SETS_CHANGED',
    LIST_CHANGED = 'LIST_CHANGED',
    MERCHANT_SHOW = 'MERCHANT_SHOW',
}

-- Chat Channels
Constants.ChatChannels = {
    LOOT = 'CHAT_MSG_LOOT',
    MONEY = 'CHAT_MSG_MONEY',
}

-- Schema Version for Settings Migration
Constants.SCHEMA_VERSION = 1

-- Register with BetterBags
BetterBags.Constants = Constants

return Constants
