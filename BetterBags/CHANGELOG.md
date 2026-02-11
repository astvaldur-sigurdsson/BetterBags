# Changelog

All notable changes to Scrap will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [12.0.0] - 2026-02-11

### Added
- **Modular Architecture**: Complete refactoring into focused modules
  - `constants.lua`: Centralized configuration constants
  - `filters.lua`: Modular item filtering system
  - `bag-iterator.lua`: Optimized bag scanning with caching
  - `error-handler.lua`: Robust error handling with logging and throttling
  - `settings-migration.lua`: Settings versioning and migration system
  - `api.lua`: Clean public API for other addons
- **Public API**: Comprehensive API for third-party addon integration (SCRAP_API global)
- **Type Annotations**: LuaLS type annotations for better IDE support
- **Extensive Documentation**:
  - Complete README.md with feature overview and usage guide
  - API.md with detailed API documentation and examples
  - CHANGELOG.md for version tracking
- **Code Quality Tools**:
  - .luacheckrc for Lua linting configuration
  - .editorconfig for consistent code formatting
- **Enhanced Testing**: Extended test suite covering all major components
- **Error Recovery**: Safe error handling prevents addon from breaking on errors
- **Performance Optimizations**:
  - Bag size caching reduces API calls
  - Optimized iteration patterns
  - Lazy loading of heavy modules
- **Settings Migration**: Automatic migration system for future setting changes

### Changed
- **Refactored Core**: main.lua now uses modular components instead of monolithic code
- **Improved Filter Logic**: Cleaner separation of concerns in filtering system
- **Better Constants Management**: Magic numbers extracted to constants module
- **Enhanced Documentation**: All public methods now have JSDoc-style comments

### Fixed
- Potential errors in DestroyCheapest and DestroyJunk now handled gracefully
- Bag cache now properly clears on bag updates

### Developer
- Modular architecture makes code easier to maintain and extend
- Public API allows other addons to integrate with Scrap
- Type annotations improve development experience
- Comprehensive tests ensure stability
- Code quality tools enforce consistency

## [11.x.x] - Previous Versions

See git history for changes in previous versions.

---

## Migration Guide (for Developers)

### From 11.x to 12.0.0

**Breaking Changes:**
- Internal structure completely refactored (shouldn't affect normal users)
- If your addon accessed internal Scrap functions, use the new public API instead

**New Features to Use:**
```lua
-- Old way (internal access - no longer recommended)
local isJunk = Scrap:IsJunk(itemID)

-- New way (public API - stable and supported)
local isJunk = SCRAP_API:IsJunk(itemID)
```

**Settings Migration:**
- Settings are automatically migrated to new schema version
- No action required from users

**For Addon Developers:**
- Review API.md for complete API documentation
- Use SCRAP_API instead of accessing Scrap internals
- Register callbacks for events instead of hooking functions
- Test your integration with the new version

### Compatibility

- **Backwards Compatible**: Settings from 11.x are automatically migrated
- **API Stable**: Public API will maintain backwards compatibility
- **Internal Changes**: Internal implementation may change without notice - use public API only

---

## Future Roadmap

### Planned for 12.1.0
- UI improvements for bulk junk list management
- Undo functionality for accidental marks
- Preview mode before selling/destroying
- Enhanced learning system with more granular controls

### Planned for 12.2.0
- Cloud sync for junk lists (optional)
- Profile system for different characters/playstyles
- Advanced filtering with custom rules
- Integration with popular bag addons

### Long-term Goals
- Machine learning improvements for better auto-detection
- Community-shared filter profiles
- Extended API for deeper integration
- Mobile companion app (WoW Remote compatible)

---

## Support

- Report bugs: [GitHub Issues](https://github.com/jaliborc/scrap/issues)
- Get help: [Discord Community](https://bit.ly/discord-jaliborc)
- Support development: [Patreon](https://patreon.com/jaliborc)
