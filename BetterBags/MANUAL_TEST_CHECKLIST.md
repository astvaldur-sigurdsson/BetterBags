# BetterBags Manual Test Checklist

## Pre-Test Setup
- [ ] Install WoWUnit addon (optional, for automated tests)
- [ ] Copy BetterBags folder to `World of Warcraft\_retail_\Interface\AddOns\`
- [ ] Copy BetterBags_Config folder to AddOns directory
- [ ] Copy BetterBags_Merchant folder to AddOns directory
- [ ] Start World of Warcraft

## Basic Functionality Tests

### 1. Addon Loading
- [ ] Verify BetterBags appears in AddOns list at character select
- [ ] Login to character successfully
- [ ] Check that no Lua errors appear (use `/console scriptErrors 1` first)
- [ ] Verify addon icon appears in minimap or system tray

### 2. Basic Junk Detection
- [ ] Add a gray quality item to bags
- [ ] Verify item is marked as junk (shows in visualizer if enabled)
- [ ] Visit a merchant
- [ ] Confirm gray items are sold automatically or marked for sale

### 3. Configuration Menu
- [ ] Type `/betterbags` or `/scrap` (if alias exists) to open config
- [ ] Alternatively, right-click minimap button to open config
- [ ] Verify config menu loads without errors
- [ ] Check that all settings panels are accessible

### 4. Merchant Module
- [ ] Visit any merchant NPC
- [ ] Verify merchant frame loads without errors
- [ ] Check that junk items are highlighted or marked
- [ ] Verify "Sell All Junk" button appears
- [ ] Test selling junk items

### 5. API Verification
- [ ] Open chat and type: `/run print(BETTERBAGS_API)`
- [ ] Verify output shows "table: 0x..." (confirms API global exists)
- [ ] Test API method: `/run print(BETTERBAGS_API:GetVersion())`
- [ ] Should print version number (e.g., "12.0.0")

### 6. Settings Persistence
- [ ] Change a setting in config menu
- [ ] Log out and back in
- [ ] Verify setting was saved

### 7. Filters Testing
- [ ] Test with equipment items
- [ ] Test with consumables
- [ ] Test with collectibles (mounts, pets, toys)
- [ ] Verify appropriate items are/aren't marked as junk

## Automated Tests (with WoWUnit)

### Running Tests
- [ ] Type `/wowunit` in game
- [ ] Verify test suite "BetterBags" appears
- [ ] Click "Run All Tests"
- [ ] Check results - all tests should pass

### Expected Tests
- [ ] GrayShoulders - Tests gray quality gear filtering
- [ ] ChefHat - Tests special usable items
- [ ] Fishing - Tests fishing pole filtering
- [ ] VanityUsable - Tests vanity items
- [ ] (Extended suite with 25+ additional tests if loaded)

## Edge Cases & Stress Tests

### 1. Full Bags
- [ ] Fill bags completely with items
- [ ] Visit merchant
- [ ] Verify performance is acceptable

### 2. Rapid Merchant Interactions
- [ ] Open/close merchant multiple times quickly
- [ ] Verify no errors or lag

### 3. Multiple Characters
- [ ] Test with different characters
- [ ] Verify settings are character-specific where appropriate
- [ ] Verify account-wide settings work correctly

### 4. Compatibility
- [ ] Test with Bagnon (if installed)
- [ ] Test with Bagnonium (if installed)
- [ ] Verify no conflicts

## Common Issues to Watch For

- [ ] No Lua errors in chat (enable with `/console scriptErrors 1`)
- [ ] No taint issues when using Blizzard UI
- [ ] No performance issues (FPS drops)
- [ ] No memory leaks (check with `/script UpdateAddOnMemoryUsage(); print(GetAddOnMemoryUsage("BetterBags"))`)
- [ ] Saved variables load correctly
- [ ] TOC file version matches game version

## Post-Test Verification

- [ ] Check `WTF\Account\<account>\SavedVariables\` for `BetterBags.lua`
- [ ] Verify saved variables file is not corrupted
- [ ] Check for any error logs in WoW error directory

## Success Criteria

All of the following must be true:
- ✅ Addon loads without Lua errors
- ✅ Basic junk detection works
- ✅ Configuration menu accessible and functional
- ✅ Merchant module works correctly
- ✅ API is accessible globally
- ✅ Settings persist across sessions
- ✅ No performance issues
- ✅ Automated tests pass (if WoWUnit installed)

## Notes
- The addon was rebranded from "Scrap" to "BetterBags"
- Saved variable names still use "Scrap_" prefix for backwards compatibility
- Locale GetLocale('Scrap') still used for localization compatibility
- Main namespace changed to BetterBags throughout codebase
- All file paths updated to use BetterBags directory structure
