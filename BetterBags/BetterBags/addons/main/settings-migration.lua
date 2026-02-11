--[[
Based on the Scrap addon by João Cardoso
Modified for BetterBags integration
--]]

local Constants = BetterBags.Constants

---@class SettingsMigration
local Migration = {}

-- Migration functions for each schema version
local migrations = {}

---Migrate settings from version 0 (pre-versioning) to version 1
---@param sets table Global settings
---@param charsets table Character settings
migrations[1] = function(sets, charsets)
    -- Add schema version
    sets.schemaVersion = 1
    charsets.schemaVersion = 1
    
    -- Ensure all default fields exist
    if sets.sell == nil then sets.sell = true end
    if sets.repair == nil then sets.repair = true end
    if sets.safe == nil then sets.safe = true end
    if sets.destroy == nil then sets.destroy = true end
    if sets.glow == nil then sets.glow = true end
    if sets.icons == nil then sets.icons = true end
    if sets.prices == nil then sets.prices = true end
    
    if charsets.equipLvl == nil then charsets.equipLvl = Constants.Thresholds.EQUIP_LEVEL end
    if charsets.consumableLvl == nil then charsets.consumableLvl = Constants.Thresholds.CONSUMABLE_LEVEL end
    
    return sets, charsets
end

---Validate settings structure
---@param sets table Settings to validate
---@param schema table Expected schema
---@return boolean valid, string? error
local function ValidateSettings(sets, schema)
    for key, expectedType in pairs(schema) do
        local value = sets[key]
        if value ~= nil and type(value) ~= expectedType and expectedType ~= 'any' then
            return false, string.format("Invalid type for '%s': expected %s, got %s", 
                key, expectedType, type(value))
        end
    end
    return true, nil
end

---Global settings schema
local GlobalSchema = {
    schemaVersion = 'number',
    sell = 'boolean',
    repair = 'boolean',
    guild = 'boolean',
    safe = 'boolean',
    destroy = 'boolean',
    icons = 'boolean',
    glow = 'boolean',
    prices = 'boolean',
    learn = 'boolean',
    tutorial = 'number',
    list = 'table',
}

---Character settings schema
local CharSchema = {
    schemaVersion = 'number',
    equipLvl = 'number',
    consumableLvl = 'number',
    equip = 'boolean',
    consumable = 'boolean',
    unusable = 'boolean',
    uncollected = 'boolean',
    share = 'boolean',
    list = 'table',
    auto = 'table',
}

---Migrate settings to current version
---@param sets table Global settings
---@param charsets table Character settings
---@return table sets, table charsets Migrated settings
function Migration:Migrate(sets, charsets)
    local currentVersion = sets.schemaVersion or 0
    local targetVersion = Constants.SCHEMA_VERSION
    
    -- Apply migrations sequentially
    for version = currentVersion + 1, targetVersion do
        if migrations[version] then
            sets, charsets = migrations[version](sets, charsets)
            print(string.format("|cff00ff00BetterBags: Migrated settings to version %d|r", version))
        end
    end
    
    return sets, charsets
end

---Validate and sanitize settings
---@param sets table Global settings
---@param charsets table Character settings
---@return boolean success, string? error
function Migration:Validate(sets, charsets)
    local valid, err = ValidateSettings(sets, GlobalSchema)
    if not valid then
        return false, "Global settings: " .. err
    end
    
    valid, err = ValidateSettings(charsets, CharSchema)
    if not valid then
        return false, "Character settings: " .. err
    end
    
    return true, nil
end

---Create a deep copy of settings
---@param original table Original settings
---@return table copy Deep copy
function Migration:DeepCopy(original)
    local copy = {}
    for k, v in pairs(original) do
        if type(v) == 'table' then
            copy[k] = self:DeepCopy(v)
        else
            copy[k] = v
        end
    end
    return copy
end

---Merge default values into settings (non-destructive)
---@param settings table Current settings
---@param defaults table Default values
---@return table merged Merged settings
function Migration:MergeDefaults(settings, defaults)
    for key, defaultValue in pairs(defaults) do
        if settings[key] == nil then
            if type(defaultValue) == 'table' then
                settings[key] = self:DeepCopy(defaultValue)
            else
                settings[key] = defaultValue
            end
        elseif type(defaultValue) == 'table' and type(settings[key]) == 'table' then
            settings[key] = self:MergeDefaults(settings[key], defaultValue)
        end
    end
    return settings
end

---Reset settings to defaults
---@param isGlobal boolean Whether to reset global or character settings
---@return table defaults Default settings
function Migration:ResetToDefaults(isGlobal)
    if isGlobal then
        return self:DeepCopy(BetterBags.Defaults)
    else
        return self:DeepCopy(BetterBags.CharDefaults)
    end
end

---Export settings to string (for sharing)
---@param sets table Settings to export
---@return string serialized Serialized settings
function Migration:Export(sets)
    -- Simple serialization (in a real addon, use a proper serialization library)
    local lines = {"return {"}
    for k, v in pairs(sets) do
        if type(v) ~= 'table' then
            table.insert(lines, string.format("  [%q] = %s,", k, type(v) == 'string' and string.format("%q", v) or tostring(v)))
        end
    end
    table.insert(lines, "}")
    return table.concat(lines, "\n")
end

-- Register with BetterBags
BetterBags = BetterBags or {}
BetterBags.Migration = Migration

return Migration
