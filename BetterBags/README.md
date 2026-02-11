# Scrap

**Scrap** is a World of Warcraft addon that automatically identifies and sells junk items at merchants, helping you keep your bags organized and maximize vendor profits.

![Version](https://img.shields.io/badge/version-12.0.0-blue.svg)
![WoW](https://img.shields.io/badge/wow-retail%20%7C%20classic-orange.svg)
![License](https://img.shields.io/badge/license-All%20Rights%20Reserved-red.svg)

## ✨ Features

### Core Functionality
- **Automatic Junk Detection**: Intelligently identifies worthless items using configurable filters
- **Auto-Sell**: Automatically sells all junk items when visiting a merchant
- **Auto-Repair**: Repairs your gear automatically (with guild bank support)
- **Learning System**: Learns from your behavior to improve junk detection over time
- **Safe Mode**: Prevents accidental selling of potentially valuable items

### Smart Filters
- **Quality-based filtering**: Automatically mark poor (gray) quality items as junk
- **Equipment filtering**: Junk items below your currently equipped item level
- **Consumables filtering**: Mark outdated consumables as junk
- **Collectibles**: Automatically detect already-owned mounts, pets, and toys
- **Unusable items**: Flag items your character cannot use

### User Interface
- **Visual indicators**: Glow effect and icons on junk items in your bags
- **Merchant button**: Quick access to sell all junk at merchants
- **Keybindings**: Customizable hotkeys for common actions
- **Manual control**: Easily mark/unmark items as junk with mouse hover

## 📦 Installation

### Automatic (Recommended)
1. Install via your favorite addon manager:
   - [CurseForge](https://www.curseforge.com/wow/addons/scrap)
   - WoWUp
   - Overwolf

### Manual
1. Download the latest release
2. Extract the `Scrap` folder to your `World of Warcraft\_retail_\Interface\AddOns\` directory
3. Restart WoW or reload your UI (`/reload`)

## 🚀 Quick Start

1. **First Time Setup**: Run `/scrap` or open the settings panel
2. **Mark Items**: 
   - Hold `Alt` and click an item to toggle its junk status
   - Or use `/scrap toggle` while hovering over an item
3. **Visit a Merchant**: Scrap will automatically sell your junk
4. **Customize**: Adjust filters and settings to match your playstyle

## 🎮 Usage

### Commands
```
/scrap - Open settings panel
/scrap toggle - Toggle junk status of hovered item
/scrap sell - Sell all junk (at merchant)
/scrap destroy - Destroy the cheapest junk item
/scrap destroyall - Destroy all junk items (confirmation required)
```

### Keybindings
Configure in Interface > Keybindings > Scrap:
- **Toggle Mousehover**: Mark/unmark item under cursor as junk
- **Destroy Cheapest**: Destroy the lowest value junk item
- **Destroy All Junk**: Destroy all junk items
- **Sell Junk**: Sell all junk at merchant

### Settings

#### Behavior
- **Auto-Sell**: Automatically sell junk at merchants
- **Auto-Repair**: Automatically repair gear at merchants
  - **Guild Repair**: Use guild bank funds when available
- **Safe Mode**: Prevents selling of bind-on-equip items
- **Destroy Worthless**: Allow destroying items with no vendor value

#### Visuals
- **Icons**: Show special icon on junk items
- **Glow**: Glow effect on junk items in bags
- **Sell Prices**: Display vendor prices on items (Classic)

#### Filters
- **Character Specific Lists**: Maintain separate junk lists per character
- **Learning**: Learn from your selling patterns to improve detection
- **Unusable**: Auto-junk items your character cannot use
- **Low Equipment**: Junk equipment below X% of equipped item level
- **Low Consumables**: Junk consumables below X% of your level

## 🔌 API for Developers

Scrap provides a public API for other addons to integrate with:

```lua
-- Check if an item is junk
local isJunk = SCRAP_API:IsJunk(itemID)

-- Mark an item as junk
SCRAP_API:MarkAsJunk(itemID)

-- Unmark an item
SCRAP_API:UnmarkAsJunk(itemID)

-- Get total junk value
local copperValue = SCRAP_API:GetJunkValue()

-- Get list of junk items
local items = SCRAP_API:GetJunkItems()
-- Returns: {{bag=0, slot=1, itemID=12345, value=50, count=1, link="..."}, ...}

-- Register for events
SCRAP_API:RegisterCallback('LIST_CHANGED', function()
    print("Junk list updated!")
end)

-- Export/Import junk lists
local list = SCRAP_API:ExportJunkList()
SCRAP_API:ImportJunkList(list, false) -- false = merge, true = replace
```

See [API.md](API.md) for complete documentation.

## 🏗️ Architecture

### Modular Structure
```
Scrap/
├── addons/
│   ├── main/
│   │   ├── main.lua          # Core addon logic
│   │   ├── constants.lua     # Configuration constants
│   │   ├── api.lua           # Public API
│   │   ├── filters.lua       # Item filtering logic
│   │   ├── bag-iterator.lua  # Bag iteration utilities
│   │   ├── error-handler.lua # Error handling
│   │   └── settings-migration.lua # Settings versioning
│   ├── config/              # Configuration UI
│   └── merchant/            # Merchant interaction
├── libs/                    # Third-party libraries
└── localization/           # Translations
```

### Key Components

- **Constants**: Centralized configuration and magic numbers
- **Filters**: Modular filtering system for extensibility
- **BagIterator**: Optimized bag scanning with caching
- **ErrorHandler**: Robust error handling with logging
- **SettingsMigration**: Version migration for settings
- **API**: Clean public interface for other addons

## 🧪 Testing

Tests are included using WoWUnit framework. To run tests:

1. Install WoWUnit addon
2. Load Scrap
3. Run `/wowunit` to execute tests

## 🔧 Development

### Setup
```bash
# Clone repository
git clone https://github.com/jaliborc/scrap.git

# Symlink to WoW addons directory
mklink /D "C:\World of Warcraft\_retail_\Interface\AddOns\Scrap" ".\Scrap"
```

### Code Quality
- **Luacheck**: Linting for Lua code
- **EditorConfig**: Consistent code formatting
- **Type Annotations**: LuaLS annotations for better IDE support

### Contributing
1. Fork the repository
2. Create a feature branch
3. Make your changes with tests
4. Submit a pull request

## 📝 Changelog

See [CHANGELOG.md](CHANGELOG.md) for version history.

## 🤝 Support

- **Discord**: [Join Community](https://bit.ly/discord-jaliborc)
- **Issues**: [GitHub Issues](https://github.com/jaliborc/scrap/issues)
- **Patreon**: [Support Development](https://patreon.com/jaliborc)

## 👥 Credits

**Author**: Jaliborc (João Cardoso)
**License**: All Rights Reserved

### Special Thanks
- Jenkins tier patrons: Gnare, Johnny Rabbit, Debora S Ogormanw
- Ambassador tier patrons: Julia F, Lolari, Ptsdthegamer, and many more
- All contributors and users who provided feedback

## 📜 License

Copyright 2008-2026 João Cardoso. All Rights Reserved.

This addon is proprietary software. You may use it as-is but may not redistribute modified versions without permission.

---

Made with ❤️ for the WoW community
