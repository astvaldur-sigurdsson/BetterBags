--[[
Based on the Scrap addon by João Cardoso
Modified for BetterBags integration
--]]

local Tests = WoWUnit and WoWUnit('BetterBags - Extended')
if not Tests then return end

local Replace, IsFalse, IsTrue, Equals = WoWUnit.Replace, WoWUnit.IsFalse, WoWUnit.IsTrue, WoWUnit.Equals

---Helper to setup clean test environment
local function SetupTestEnvironment()
	Replace(BetterBags, 'junk', BetterBags.BaseList.__index)
	Replace(BetterBags, 'charsets', {
		consumable = true,
		equip = true,
		equipLvl = 0.15,
		consumableLvl = 0.15,
		auto = {},
		unusable = false,
		uncollected = false
	})
	Replace(BetterBags, 'sets', {
		learn = false
	})
end

--[[ Filter Tests ]]--

function Tests:FilterPoorQualityGear()
	SetupTestEnvironment()
	-- Test that poor quality gear is correctly identified
	local result = BetterBags:IsJunk(1769) -- Gray quality shoulders
	IsFalse(result, "Gray shoulders should not be junk below level threshold")
end

function Tests:FilterChefHat()
	SetupTestEnvironment()
	-- Chef's hat should not be junked (special usable item)
	IsFalse(BetterBags:IsJunk(46349))
end

function Tests:FilterFishingPoles()
	SetupTestEnvironment()
	-- Fishing poles should never be junked
	IsFalse(BetterBags:IsJunk(33820))
	IsFalse(BetterBags:IsJunk(19969))
end

function Tests:FilterVanityItems()
	SetupTestEnvironment()
	-- Vanity items that are usable shouldn't be junked
	IsFalse(BetterBags:IsJunk(50471))
end

function Tests:FilterBoundCollectibles()
	SetupTestEnvironment()
	-- Already owned mounts/pets should be identified as junk
	-- This would require mocking the collection API
end

function Tests:FilterLowLevelConsumables()
	SetupTestEnvironment()
	Replace(UnitLevel, function() return 60 end)
	
	-- Low level consumables should be junk if setting enabled
	BetterBags.charsets.consumable = true
	-- Would need actual item ID of low level consumable
end

function Tests:FilterEquipmentBelowItemLevel()
	SetupTestEnvironment()
	BetterBags.charsets.equip = true
	
	-- Test that equipment below current equipped item level is junked
	-- Would need to mock equipped item levels and test items
end

--[[ API Tests ]]--

function Tests:APIIsJunk()
	SetupTestEnvironment()
	
	-- Test basic junk detection
	BetterBags.junk[12345] = true
	IsTrue(BetterBags.API:IsJunk(12345), "Manually marked item should be junk")
	
	BetterBags.junk[12346] = false
	IsFalse(BetterBags.API:IsJunk(12346), "Manually unmarked item should not be junk")
end

function Tests:APIMarkAsJunk()
	SetupTestEnvironment()
	
	local testItemID = 99999
	BetterBags.API:MarkAsJunk(testItemID)
	IsTrue(BetterBags.junk[testItemID], "Item should be marked as junk")
end

function Tests:APIUnmarkAsJunk()
	SetupTestEnvironment()
	
	local testItemID = 99999
	BetterBags.junk[testItemID] = true
	BetterBags.API:UnmarkAsJunk(testItemID)
	IsFalse(BetterBags.junk[testItemID], "Item should be unmarked as junk")
end

function Tests:APIToggleJunk()
	SetupTestEnvironment()
	
	local testItemID = 99999
	BetterBags.junk[testItemID] = false
	
	local result = BetterBags.API:ToggleJunk(testItemID)
	IsTrue(result, "Toggling should mark as junk")
	
	result = BetterBags.API:ToggleJunk(testItemID)
	IsFalse(result, "Toggling again should unmark as junk")
end

function Tests:APIGetJunkValue()
	SetupTestEnvironment()
	
	-- Would need to mock bag contents and item prices
	local value = BetterBags.API:GetJunkValue()
	IsTrue(type(value) == 'number', "Should return a number")
end

function Tests:APIGetSettings()
	SetupTestEnvironment()
	
	local global, char = BetterBags.API:GetSettings()
	IsTrue(type(global) == 'table', "Should return global settings")
	IsTrue(type(char) == 'table', "Should return character settings")
end

--[[ Settings Migration Tests ]]--

function Tests:MigrationVersionUpgrade()
	if not BetterBags.Migration then return end
	
	local sets = { sell = true }
	local charsets = { equipLvl = 0.15 }
	
	local newSets, newCharsets = BetterBags.Migration:Migrate(sets, charsets)
	
	Equals(newSets.schemaVersion, 1, "Should migrate to version 1")
	IsTrue(newSets.repair ~= nil, "Should add missing defaults")
end

function Tests:MigrationDeepCopy()
	if not BetterBags.Migration then return end
	
	local original = {
		simple = "value",
		nested = {
			level1 = {
				level2 = "deep"
			}
		}
	}
	
	local copy = BetterBags.Migration:DeepCopy(original)
	copy.nested.level1.level2 = "modified"
	
	Equals(original.nested.level1.level2, "deep", "Original should not be modified")
	Equals(copy.nested.level1.level2, "modified", "Copy should be modified")
end

function Tests:MigrationMergeDefaults()
	if not BetterBags.Migration then return end
	
	local settings = { sell = false }
	local defaults = { sell = true, repair = true, safe = true }
	
	local merged = BetterBags.Migration:MergeDefaults(settings, defaults)
	
	IsFalse(merged.sell, "Existing values should not be overwritten")
	IsTrue(merged.repair, "Missing values should be added")
	IsTrue(merged.safe, "Missing values should be added")
end

--[[ Error Handler Tests ]]--

function Tests:ErrorHandlerSafeCall()
	if not BetterBags.ErrorHandler then return end
	
	-- Test successful call
	local success, result = BetterBags.ErrorHandler:SafeCall(function() return "success" end, "test")
	IsTrue(success, "Should return success for valid function")
	Equals(result, "success", "Should return function result")
	
	-- Test failed call
	success, result = BetterBags.ErrorHandler:SafeCall(function() error("test error") end, "test")
	IsFalse(success, "Should return false for erroring function")
end

function Tests:ErrorHandlerThrottling()
	if not BetterBags.ErrorHandler then return end
	
	-- Clear any existing errors
	BetterBags.ErrorHandler:ClearErrors()
	
	-- Log same error multiple times
	BetterBags.ErrorHandler:LogError("test", "message")
	BetterBags.ErrorHandler:LogError("test", "message")
	
	local errors = BetterBags.ErrorHandler:GetErrors()
	local errorCount = 0
	for _ in pairs(errors) do
		errorCount = errorCount + 1
	end
	
	Equals(errorCount, 1, "Should throttle duplicate errors")
end

--[[ Bag Iterator Tests ]]--

function Tests:BagIteratorCache()
	if not BetterBags.BagIterator then return end
	
	-- Test cache clearing
	BetterBags.BagIterator:ClearCache()
	-- Should not error
	
	-- Test getting total slots
	local totalSlots = BetterBags.BagIterator:GetTotalSlots()
	IsTrue(type(totalSlots) == 'number', "Should return number of slots")
	IsTrue(totalSlots >= 0, "Should return non-negative number")
end

function Tests:BagIteratorFindItem()
	if not BetterBags.BagIterator then return end
	
	-- Test finding an item that doesn't exist
	local bag, slot = BetterBags.BagIterator:FindItem(999999)
	Equals(bag, nil, "Should return nil for non-existent item")
	Equals(slot, nil, "Should return nil for non-existent item")
end

--[[ Constants Tests ]]--

function Tests:ConstantsExist()
	if not BetterBags.Constants then return end
	
	IsTrue(BetterBags.Constants.NUM_BAGS ~= nil, "NUM_BAGS should be defined")
	IsTrue(BetterBags.Constants.Quality.POOR == 0, "POOR quality should be 0")
	IsTrue(BetterBags.Constants.Quality.EPIC == 4, "EPIC quality should be 4")
	IsTrue(type(BetterBags.Constants.ACTUAL_SLOTS) == 'table', "ACTUAL_SLOTS should be a table")
end

function Tests:ConstantsThresholds()
	if not BetterBags.Constants then return end
	
	IsTrue(BetterBags.Constants.Thresholds.EQUIP_LEVEL == 0.15, "Equipment threshold should be 0.15")
	IsTrue(BetterBags.Constants.Thresholds.CONSUMABLE_LEVEL == 0.15, "Consumable threshold should be 0.15")
	IsTrue(BetterBags.Constants.Thresholds.LEARN_CONFIDENCE == 0.5, "Learn threshold should be 0.5")
end

print("|cff00ff00BetterBags: Extended tests loaded|r")
