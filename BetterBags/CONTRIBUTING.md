# Contributing to Scrap

Thank you for your interest in contributing to Scrap! This document provides guidelines and information for contributors.

## Code of Conduct

Be respectful, constructive, and professional in all interactions.

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in [Issues](https://github.com/jaliborc/scrap/issues)
2. Create a new issue with:
   - Clear, descriptive title
   - Steps to reproduce
   - Expected vs actual behavior
   - WoW version and addon version
   - Error messages (if any)
   - Other installed addons

### Suggesting Features

1. Check existing issues and discussions
2. Create a feature request with:
   - Clear description of the feature
   - Use cases and benefits
   - Possible implementation ideas
   - Any related addons that have similar features

### Code Contributions

1. **Fork and Clone**
   ```bash
   git clone https://github.com/yourusername/scrap.git
   cd scrap
   ```

2. **Create a Branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make Changes**
   - Follow the code style guide (see below)
   - Add tests for new functionality
   - Update documentation as needed
   - Run luacheck before committing

4. **Test Your Changes**
   - Test in-game thoroughly
   - Run unit tests (`/wowunit` in-game)
   - Test with other popular addons

5. **Commit**
   ```bash
   git add .
   git commit -m "feat: add your feature description"
   ```
   
   Use conventional commits:
   - `feat:` new feature
   - `fix:` bug fix
   - `docs:` documentation changes
   - `refactor:` code refactoring
   - `test:` adding tests
   - `chore:` maintenance tasks

6. **Push and Create Pull Request**
   ```bash
   git push origin feature/your-feature-name
   ```
   
   Then create a PR on GitHub with:
   - Clear description of changes
   - Link to related issues
   - Screenshots/videos if UI changes
   - Testing notes

## Code Style Guide

### Lua Style

- **Indentation**: Use tabs (4 spaces width)
- **Naming**:
  - `PascalCase` for classes/modules
  - `camelCase` for functions and variables
  - `UPPER_SNAKE_CASE` for constants
- **Comments**: Use JSDoc-style annotations for functions
- **Line Length**: Max 150 characters
- **Locals**: Prefer local variables over globals

### Example

```lua
---Check if an item is junk
---@param itemID number Item ID to check
---@return boolean isJunk Whether item is junk
local function IsItemJunk(itemID)
	local Constants = Scrap.Constants
	
	if not itemID then
		return false
	end
	
	-- Check manual list first
	if Scrap.junk[itemID] ~= nil then
		return Scrap.junk[itemID]
	end
	
	-- Apply filters
	return Scrap.Filters:IsFiltered(itemID)
end
```

### Documentation

- Add JSDoc annotations to all public functions
- Include parameter types and descriptions
- Document return values
- Add examples for complex functions
- Update README.md for new features
- Update API.md for API changes

### Testing

- Write tests for new features
- Test edge cases
- Ensure backwards compatibility
- Test with minimal addons and full addon suites

## Architecture

### Module Structure

```
Scrap/
├── addons/
│   ├── main/          # Core functionality
│   ├── config/        # Configuration UI
│   └── merchant/      # Merchant interaction
├── libs/              # Third-party libraries
└── localization/      # Translations
```

### Adding a New Module

1. Create module file in appropriate directory
2. Use this template:

```lua
--[[
Copyright 2008-2026 João Cardoso
All Rights Reserved
--]]

---@class ModuleName
local Module = {}

-- Module code here

-- Register with Scrap
Scrap = Scrap or {}
Scrap.ModuleName = Module

return Module
```

3. Add to main.xml:
```xml
<Script file="module-name.lua"/>
```

4. Document in README.md

### Adding to Public API

1. Add method to `api.lua`
2. Add JSDoc annotations
3. Document in API.md with examples
4. Add tests
5. Update CHANGELOG.md

## Development Setup

### Prerequisites

- World of Warcraft (Retail or Classic)
- Text editor with Lua support (VSCode recommended)
- Git

### Recommended VSCode Extensions

- Lua (sumneko.lua)
- EditorConfig for VS Code
- WoW Bundle (adds WoW API support)

### Testing Setup

1. Install WoWUnit addon
2. Symlink Scrap to WoW addons directory
3. Load game and run `/wowunit`

### Linting

Install luacheck:
```bash
luarocks install luacheck
```

Run checks:
```bash
luacheck Scrap/
```

## Localization

### Adding Translations

1. Edit appropriate file in `localization/`
2. Use existing keys as reference
3. Test in-game with that locale
4. Submit PR with translation

### Translation Guidelines

- Keep strings concise for UI space
- Maintain tone consistent with WoW
- Test with special characters
- Include context comments for translators

## Release Process

(For maintainers)

1. Update version in TOC files
2. Update CHANGELOG.md
3. Create git tag
4. Push to GitHub
5. CurseForge auto-packages release
6. Announce on Discord

## Getting Help

- **Discord**: [Join Community](https://bit.ly/discord-jaliborc)
- **Issues**: For bugs and features
- **Discussions**: For questions and ideas

## License

By contributing, you agree that your contributions will be licensed under the same license as the project (All Rights Reserved).

---

Thank you for contributing to Scrap! 🎉
