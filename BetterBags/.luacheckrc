std = "lua51+wow"

-- Don't report unused self arguments of methods
self = false

-- Redefine std to add WoW API globals
globals = {
    -- WoW API Frames
    "UIParent",
    "GameFontNormal",
    "GameFontHighlight",
    "GameFontHighlightSmall",
    "GameFontHighlightLarge",
    "ChatFrame_MessageEventHandler",
    "AddonCompartmentFrame",
    "MerchantFrame",
    "MerchantBuyBackItem",
    "MerchantSellAllJunkButton",
    "SettingsPanel",
    "DevTools_Dump",
    "DEFAULT_CHAT_FRAME",
    
    -- WoW API Functions
    "C_AddOns",
    "C_Container",
    "C_Item",
    "C_MountJournal",
    "C_PetJournal",
    "C_ToyBox",
    "GetAddOnMetadata",
    "GetTime",
    "GetMoneyString",
    "GetCoinTextureString",
    "CreateFrame",
    "CreateAtlasMarkup",
    "ItemLocation",
    "UnitLevel",
    "RunNextFrame",
    "PlayerHasToy",
    "DeleteCursorItem",
    "SecureCapsuleGet",
    
    -- WoW Constants
    "NUM_BAG_SLOTS",
    "NUM_TOTAL_EQUIPPED_BAG_SLOTS",
    "BACKPACK_CONTAINER",
    "LE_EXPANSION_LEVEL_CURRENT",
    "LE_EXPANSION_CLASSIC",
    "Enum",
    "OKAY",
    "CANCEL",
    "SETTINGS_KEYBINDINGS_LABEL",
    "HELP_LABEL",
    "CALENDAR_FILTERS",
    
    -- Addon globals
    "Scrap",
    "Scrap_Sets",
    "Scrap_CharSets",
    "SCRAP",
    "SCRAP_API",
    "BINDING_NAME_SCRAP_TOGGLE",
    "BINDING_NAME_SCRAP_DESTROY_ONE",
    "BINDING_NAME_SCRAP_DESTROY_ALL",
    "BINDING_NAME_SCRAP_SELL",
    
    -- Libraries
    "LibStub",
    "WoWUnit",
    
    -- Math
    "sqrt",
    "floor",
    "nop",
}

-- Ignore some pedantic warnings
ignore = {
    "211", -- Unused local variable
    "212", -- Unused argument
    "213", -- Unused loop variable
    "311", -- Value assigned to a local variable is unused
    "312", -- Value of an argument is unused
    "542", -- Empty if branch
}

-- Exclude third-party libraries
exclude_files = {
    "Scrap/libs/**/*.lua",
    "**/Tests.lua",
    "**/tests.lua",
}

-- File-specific ignores
files["Scrap/addons/main/main.lua"] = {
    ignore = {"631"}, -- Line is too long (allow long lines in main file)
}

files["Scrap/addons/**/tests*.lua"] = {
    ignore = {"111", "112", "113"}, -- Allow using undefined globals in tests
}

-- Maximum line length
max_line_length = 150

-- Maximum code complexity
max_cyclomatic_complexity = 20
