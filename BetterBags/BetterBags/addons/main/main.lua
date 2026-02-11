--[[
Based on the Scrap addon by João Cardoso
Modified for BetterBags integration
--]]

---@class BetterBags : WildAddon
---@field sets table Global settings
---@field charsets table Character settings
---@field junk table Junk item list
---@field Defaults table Default global settings
---@field CharDefaults table Default character settings
---@field BaseList table Base junk list
---@field Constants table Addon constants
---@field ErrorHandler table Error handling utilities
---@field Filters table Item filtering logic
---@field BagIterator table Bag iteration utilities
---@field Migration table Settings migration
---@field API table Public API

local ADDON, Addon = ...
local BetterBags = LibStub('WildAddon-1.1'):NewAddon(ADDON, Addon, 'StaleCheck-1.0')

-- Libraries
local Search = LibStub('ItemSearch-1.3')
local L = LibStub('AceLocale-3.0'):GetLocale('Scrap')
local C = LibStub('C_Everywhere')

-- Load modules
BetterBags.Constants = BetterBags.Constants or {}
BetterBags.ErrorHandler = BetterBags.ErrorHandler or {}
BetterBags.Filters = BetterBags.Filters or {}
BetterBags.BagIterator = BetterBags.BagIterator or {}
BetterBags.Migration = BetterBags.Migration or {}
BetterBags.API = BetterBags.API or {}

-- Expose public API globally for other addons
BETTERBAGS_API = BetterBags.API

-- Setup key bindings
BINDING_NAME_SCRAP_TOGGLE = L.ToggleMousehover
BINDING_NAME_SCRAP_DESTROY_ONE = L.DestroyCheapest
BINDING_NAME_SCRAP_DESTROY_ALL = L.DestroyJunk
BINDING_NAME_SCRAP_SELL = L.SellJunk
SCRAP = 'Scrap'


--[[ Startup ]]--

---Initialize addon on load
function BetterBags:OnLoad()
	self:OnSettings()
	self:CheckForUpdates(ADDON, self.sets, 'interface/addons/BetterBags/art/BetterBags-big')
	self:RegisterSignal('SETS_CHANGED', 'OnSettings')
	self:RegisterEvent('MERCHANT_SHOW', function()
		C.AddOns.LoadAddOn('BetterBags_Merchant')
		RunNextFrame(function()
			self:SendSignal('MERCHANT_SHOW')
		end)
	end)
	
	-- Clear bag cache on bag updates
	self:RegisterEvent('BAG_UPDATE', function()
		if self.BagIterator and self.BagIterator.ClearCache then
			self.BagIterator:ClearCache()
		end
	end)

	-- Expose settings globally for backwards compatibility
	Scrap_Sets, Scrap_CharSets = self.sets, self.charsets
	
	if (Scrap_Sets.tutorial or 0) > 0 then
		SettingsPanel.CategoryList:HookScript('OnShow', function() C.AddOns.LoadAddOn('BetterBags_Config') end)
	else
		C.AddOns.LoadAddOn('BetterBags_Config')
	end

	if AddonCompartmentFrame then
		AddonCompartmentFrame:RegisterAddon {
			text = 'BetterBags', keepShownOnClick = true, notCheckable = true,
			icon = 'interface/addons/BetterBags/art/BetterBags-small',
			func = function()
				if C.AddOns.LoadAddOn('BetterBags_Config') then
					self.Options:Open()
				end
			end
		}
	end
end

---Handle settings updates with migration
function BetterBags:OnSettings()
	-- Load and migrate settings
	local sets = Scrap_Sets or {}
	local charsets = Scrap_CharSets or {}
	
	-- Apply migrations if needed
	if self.Migration and self.Migration.Migrate then
		sets, charsets = self.Migration:Migrate(sets, charsets)
	end
	
	-- Apply defaults
	self.sets = self:SetDefaults(sets, self.Defaults)
	self.charsets = self:SetDefaults(charsets, self.CharDefaults)
	
	-- Setup junk list (character or shared)
	self.junk = self:SetDefaults(
		self.charsets.share and self.sets.list or self.charsets.list,
		self.BaseList
	)
	
	self:SendSignal('LIST_CHANGED')
end


--[[ Public API ]]--

---Check if an item is considered junk
---@param id number Item ID
---@param ... any Additional parameters (bag, slot)
---@return boolean isJunk
function BetterBags:IsJunk(id, ...)
	if not id or not self.junk or self.junk[id] == false then
		return false
	end
	
	-- Check manual junk list
	if self.junk[id] then
		return true
	end
	
	-- Check learning system
	if self.sets.learn and (self.charsets.auto[id] or 0) > BetterBags.Constants.Thresholds.LEARN_CONFIDENCE then
		return true
	end
	
	-- Check filters
	return self:IsFiltered(id, ...)
end

---Toggle junk status of an item
---@param id number Item ID
function BetterBags:ToggleJunk(id)
	local junk = self:IsJunk(id)

	self.junk[id] = not junk
	self:Print(format(junk and L.Removed or L.Added, select(2, C.Item.GetItemInfo(id))), 'LOOT')
	self:SendSignal('LIST_CHANGED', id)
end

---Iterate through all junk items in bags
---@return function iterator Iterator function returning bag, slot, itemID
function BetterBags:IterateJunk()
	-- Use BagIterator if available, otherwise fallback to original implementation
	if self.BagIterator and self.BagIterator.IterateJunk then
		return self.BagIterator:IterateJunk(function(itemID, bag, slot)
			return self:IsJunk(itemID, bag, slot)
		end)
	end
	
	-- Fallback implementation
	local numSlots = C.Container.GetContainerNumSlots(BACKPACK_CONTAINER)
	local bag, slot = BACKPACK_CONTAINER, 0
	local NUM_BAGS = self.Constants.NUM_BAGS or (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS)

	return function()
		while true do
			if slot < numSlots then
				slot = slot + 1
			elseif bag < NUM_BAGS then
				bag, slot = bag + 1, 1
				numSlots = C.Container.GetContainerNumSlots(bag)
			else
				return
			end

			local id = C.Container.GetContainerItemID(bag, slot)
			if self:IsJunk(id, bag, slot) then
				return bag, slot, id
			end
		end
	end
end

---Destroy the cheapest junk item
function BetterBags:DestroyCheapest()
	local success, err = self.ErrorHandler:SafeCall(function()
		local best = {value = 2^128}

		for bag, slot in self:IterateJunk() do
			local _, family = C.Container.GetContainerNumFreeSlots(bag)
			if family == 0 then
				local item = C.Container.GetContainerItemInfo(bag, slot)
				local _,_,_,_,_,_,_, maxStack, _,_, price = C.Item.GetItemInfo(item.itemID) 

				local value = price * (item.stackCount + sqrt(maxStack - item.stackCount) * 0.5)
				if value < best.value then
					best.bag, best.slot, best.item, best.value = bag, slot, item, value
				end
			end
		end

		if best.item then
			C.Container.PickupContainerItem(best.bag, best.slot)
			DeleteCursorItem()
			self:Print(L.Destroyed:format(best.item.hyperlink, best.item.stackCount), 'LOOT')
		end
	end, "DestroyCheapest")
	
	if not success then
		self:Print("Failed to destroy item", 'LOOT')
	end
end

---Destroy all junk items (with confirmation)
function BetterBags:DestroyJunk()
	LibStub('Sushi-3.2').Popup {
		text = L.ConfirmDelete, showAlert = true, button1 = OKAY, button2 = CANCEL,
		OnAccept = function()
			local success, err = self.ErrorHandler:SafeCall(function()
				for bag, slot in self:IterateJunk() do
					C.Container.PickupContainerItem(bag, slot)
					DeleteCursorItem()
				end
			end, "DestroyJunk")
			
			if not success then
				self:Print("Failed to destroy all junk", 'LOOT')
			end
		end
	}
end


--[[ Filters ]]--

---Check if item matches junk filters
---@param id number Item ID
---@param ... any Additional parameters (bag, slot)
---@return boolean isFiltered
function BetterBags:IsFiltered(id, ...)
	-- Use new Filters module if available
	if self.Filters and self.Filters.IsFiltered then
		local location = self:GuessLocation(id, ...)
		return self.Filters:IsFiltered(id, location, self.charsets)
	end
	
	-- Fallback to original implementation for compatibility
	return self:IsFilteredLegacy(id, ...)
end

---Legacy filter implementation (for backwards compatibility)
---@param id number Item ID
---@param ... any Additional parameters
---@return boolean isFiltered
function BetterBags:IsFilteredLegacy(id, ...)
	local MISC = BetterBags.Constants.ItemClass.MISC or Enum.ItemClass.Miscellaneous
	local ARMOR = BetterBags.Constants.ItemClass.ARMOR or Enum.ItemClass.Armor
	local WEAPON = BetterBags.Constants.ItemClass.WEAPON or Enum.ItemClass.Weapon
	local CONSUMABLES = BetterBags.Constants.ItemClass.CONSUMABLES or Enum.ItemClass.Consumable
	local MOUNT = BetterBags.Constants.ItemSubclass.MOUNT or Enum.ItemMiscellaneousSubclass.Mount
	local COMPANION = BetterBags.Constants.ItemSubclass.COMPANION or Enum.ItemMiscellaneousSubclass.CompanionPet
	local FISHING_POLE = BetterBags.Constants.ItemSubclass.FISHING_POLE or Enum.ItemWeaponSubclass.Fishingpole
	local BIND_EQUIP = BetterBags.Constants.ItemBind.BIND_EQUIP or Enum.ItemBind.OnEquip
	local POOR = BetterBags.Constants.Quality.POOR or 0
	local UNCOMMON = BetterBags.Constants.Quality.UNCOMMON or 2
	local RARE = BetterBags.Constants.Quality.RARE or 3
	local EPIC = BetterBags.Constants.Quality.EPIC or 4
	local INTRO_BREAKPOINT = BetterBags.Constants.Breakpoints.INTRO or 5
	local SHOULDER_BREAKPOINT = BetterBags.Constants.Breakpoints.SHOULDER or 15
	
	local location = self:GuessLocation(id, ...)
	local _, link, quality, level,_,_,_,_, slot, _, value, class, subclass, bind = C.Item.GetItemInfo(id)
	local level = location and C.Item.GetCurrentItemLevel(location) or level or 0
	local bound = location and C.Item.IsBound(location)

	if class == MISC and bound then
		if subclass == MOUNT then
			return self:IsOwnedMount(id)
		elseif subclass == COMPANION then
			return self:IsOwnedCompanion(id)
		elseif (C.ToyBox.GetToyInfo or function() end)(id) then
			return PlayerHasToy(id)
		end
	end

	if not value or value == 0 then
		return false

	elseif class == ARMOR or class == WEAPON then
		if value and slot ~= 'INVTYPE_TABARD' and slot ~= 'INVTYPE_BODY' and subclass ~= FISHING_POLE then
			if self.charsets.uncollected or link and not Search:IsUncollected(id, link) then
				if quality == POOR then
					return bind ~= BIND_EQUIP and ((slot ~= 'INVTYPE_SHOULDER' and level > INTRO_BREAKPOINT) or level > SHOULDER_BREAKPOINT)
				elseif quality >= UNCOMMON and quality <= EPIC and bound then
					if C.Item.IsEquippableItem(id) and not Search:BelongsToSet(id) then
						return self:IsLowEquip(slot, level) or self.charsets.unusable and Search:IsUnusable(id)
					end
				end
			end
		end

	elseif quality == POOR then
		return bind ~= BIND_EQUIP
	elseif class == CONSUMABLES then
		return self.charsets.consumable and quality < RARE and self:IsLowConsumable(level)
	end
	
	return false
end

function BetterBags:IsLowEquip(slot, level)
	if self.charsets.equip and slot ~= ''  then
		local slot1 = slot:sub(9)
		local slot2, double

		if slot1 == 'WEAPON' or slot1 == '2HWEAPON' then
			if slot1 == '2HWEAPON' then
				double = true
			end

			slot1, slot2 = 'MAINHAND', 'OFFHAND'
		elseif slot1 == 'FINGER' then
			slot1, slot2 = 'FINGER1', 'FINGER2'
		elseif slot1 == 'TRINKET' then
			slot1, slot2 = 'TRINKET1', 'TRINKET2'
		else
			slot1 = ACTUAL_SLOTS[slot1] or slot1
		end

		return self:IsBelowEquipped(slot1, level) and (not slot2 or self:IsBelowEquipped(slot2, level, double))
	end
end

function BetterBags:IsBelowEquipped(slot, level, canEmpty)
	local item = ItemLocation:CreateFromEquipmentSlot(_G['INVSLOT_' .. slot])
	if C.Item.DoesItemExist(item) then
		return level < (C.Item.GetCurrentItemLevel(item) or 0) * self.charsets.equipLvl
	end
	return canEmpty
end

function BetterBags:IsLowConsumable(level)
	return level > 1 and level < UnitLevel('player')  * self.charsets.consumableLvl
end

function BetterBags:IsOwnedMount(id)
	local mount = (C.MountJournal.GetMountFromItem or nop)(id)
	return mount and select(11, C.MountJournal.GetMountInfoByID(mount))
end

function BetterBags:IsOwnedCompanion(id)
	local species = select(13, (C.PetJournal.GetPetInfoByItemID or nop)(id))
	if species then
		local numCollected, limit = C.PetJournal.GetNumCollectedInfo(species)
		return numCollected == limit
	end
end


--[[ Guessing ]]--

function BetterBags:GuessLocation(...)
	local bag, slot = self:GuessBagSlot(...)
	if bag and slot then
		local location = ItemLocation:CreateFromBagAndSlot(bag, slot)
		return C.Item.DoesItemExist(location) and location
	end
end

function BetterBags:GuessBagSlot(id, bag, slot)
	if bag and slot then
		return bag, slot
	elseif C.Item.GetItemCount(id) > 0 then
		for bag = BACKPACK_CONTAINER, NUM_BAGS do
		  	 for slot = 1, C.Container.GetContainerNumSlots(bag) do
		  	 	if id == C.Container.GetContainerItemID(bag, slot) then
		  	 		return bag, slot
		  	 	end
			end
		end
	end
end


--[[ Chat ]]--

function BetterBags:PrintMoney(pattern, value)
	self:Print(pattern:format(GetMoneyString(value, true)), 'MONEY')
end

function BetterBags:Print(text, channel)
	local i = 1
	local frame = _G['ChatFrame' .. i]
 	local channel = 'CHAT_MSG_' .. channel

	while frame do
		if frame:IsEventRegistered(channel) then
			if frame.MessageEventHandler then
				frame:MessageEventHandler(channel, text, '', nil, '')
			elseif ChatFrame_MessageEventHandler then
				ChatFrame_MessageEventHandler(frame, channel, text, '', nil, '')
			end
		end

		i = i + 1
		frame = _G['ChatFrame' .. i]
	end
end


--[[ Slash Commands ]]--

---Handle /bb slash command
local function HandleSlashCommand(msg)
	-- Load config addon and open settings
	if C.AddOns.LoadAddOn('BetterBags_Config') then
		BetterBags.Options:Open()
	else
		BetterBags:Print("Failed to load BetterBags configuration", 'LOOT')
	end
end

-- Register slash command
SLASH_BETTERBAGS1 = "/bb"
SLASH_BETTERBAGS2 = "/betterbags"
SlashCmdList["BETTERBAGS"] = HandleSlashCommand
