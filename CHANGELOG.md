# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.3.0] - 2025-10-18

### Added
- Mouseover submenu functionality for each service item
- Start/Stop and Enable/Disable options in submenus
- Dynamic submenu label updates based on service state
- Detailed instructions for creating forgeui.service and comfyui.service files in README

### Changed
- Refactored menu structure for better submenu integration
- Optimized GTK menu configuration for compact display
- Enhanced state checking without redundant systemctl calls
- Improved performance by eliminating unnecessary menu rebuilds
- Updated README with comprehensive systemd service creation guides

### Fixed
- NameError: refresh_services function not defined (function ordering issue)
- Submenu labels not updating when service states change
- Inefficient menu rebuilding on every update
- Sudoers file incompatibility (using tuples instead of service names)
- Icon staying red due to unnecessary refresh_services calls

## [1.2.0] - 2025-10-12

### Added
- Virtual environment isolation for dependency management
- Wrapper script for proper venv activation
- Enhanced uninstallation scripts for complete cleanup
- Python dependency installation within venv

### Changed
- Updated installation script to create and use virtual environment
- Modified system command to use wrapper script
- Improved dependency isolation and management

## [1.1.0] - 2025-10-12

### Added
- Port display for each service in the main menu
- Right-click submenu functionality for services
- Service enable/disable functionality
- System-wide PATH integration (`service-tray` command)
- Enhanced sudoers permissions for enable/disable commands
- Updated removal script to clean PATH entries

### Changed
- Updated menu structure to show port information
- Enhanced service menu items with submenus
- Improved autostart desktop file to use system command
- Updated installation script with PATH integration

### Fixed
- GTK dependency installation in install script
- Import error handling for missing dependencies

## [1.0.0] - 2025-10-12

### Added
- Initial release
- Basic service monitoring and control
- Tray icon with status indication
- Autostart functionality
- Configuration file support
- Service toggle functionality
- Periodic status updates