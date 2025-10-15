# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) and AI assistants when working with code in this repository.

## Project Overview

This is an open source Ruby gem that prints TODO items to ESC/POS thermal printers (receipt printers). It supports both manual todo creation and integration with Apple Reminders to print todos due today.

**Status**: Ready for public use. The project is published on GitHub and available for contributors.

**Repository**: https://github.com/lape/todo_printer

## Key Commands

### Setup and Dependencies
```bash
# Install dependencies (includes sqlite3 gem for Reminders access)
bundle install
```

### Running the Application
```bash
# List available printers
ruby bin/todo_printer --list-printers

# Print a single todo
ruby bin/todo_printer -t "Todo title" -d "Description" --priority "High"

# Print with specific printer
ruby bin/todo_printer -p /dev/cu.usbserial-12345 -t "Todo"

# Print all Apple Reminders due today (uses SQLite database)
ruby bin/todo_printer --reminders

# Interactive mode (prompts for todo details)
ruby bin/todo_printer

# After installing the gem locally
todo_printer -t "Todo title"
```

### Code Quality and Linting
```bash
# Run RuboCop for code linting
bundle exec rubocop

# Run RuboCop with auto-fix
bundle exec rubocop -a
```

### Testing
```bash
# Run Minitest tests (when tests are added)
bundle exec rake test
```

## Architecture

This project follows a standard Ruby gem structure:

### Directory Layout
```
todo_printer/
├── bin/                    # Executable files
│   └── todo_printer       # Main CLI executable
├── lib/                   # Library code
│   ├── todo_printer.rb    # Main module file
│   └── todo_printer/      # Module components
│       ├── version.rb     # Version constant
│       ├── printer.rb     # Core printer functionality
│       ├── apple_reminders.rb  # Reminders integration
│       ├── config.rb      # Configuration management
│       └── cli.rb         # Command-line interface
├── test/                  # Minitest test files
├── print_reminders_standalone.rb  # Standalone script for cron automation
├── shortcut.applescript   # macOS Quick Action/Shortcut integration
├── todo_printer.gemspec   # Gem specification
├── Gemfile               # Development dependencies
└── Rakefile              # Build tasks
```

### Core Components

1. **TodoPrinter::Printer** (`lib/todo_printer/printer.rb`): Core printer class handling:
   - Raw ESC/POS command generation (using ESC/GS control codes)
   - Printer communication (direct device write or via lpr)
   - Text wrapping and formatting for receipt width
   - Auto-detection of USB serial printers on macOS

2. **TodoPrinter::AppleReminders** (`lib/todo_printer/apple_reminders.rb`):
   - Direct SQLite database access for Apple Reminders
   - Filters incomplete reminders due today
   - Handles Apple Core Data timestamp conversion

3. **TodoPrinter::CLI** (`lib/todo_printer/cli.rb`):
   - Command-line argument parsing
   - Interactive mode support
   - Integration point for all functionality

4. **TodoPrinter::Config** (`lib/todo_printer/config.rb`):
   - Configuration file handling (YAML)
   - Default settings management
   - User preferences from `~/.config/todo_printer/config.yml`

5. **AppleScript Integration** (`shortcut.applescript`):
   - Provides macOS Shortcut/Quick Action functionality
   - Handles clipboard integration and user dialogs
   - Calls the gem executable
   - Note: Requires manual path configuration for user's system

### Key Technical Details

- **Default Printer**: Automatically uses `POS80_Series_POS80_Printer_USB` if available
- **Printer Detection**: Falls back to searching for USB serial devices at `/dev/cu.usbserial*` and `/dev/tty.usbserial*`
- **Character Encoding**: Uses UTF-8 encoding
- **Receipt Width**: Fixed at 32 characters for text wrapping
- **Apple Reminders Integration**: 
  - Reads directly from SQLite databases at `~/Library/Group Containers/group.com.apple.reminders/Container_v1/Stores/Data-*.sqlite`
  - Uses Apple Core Data timestamps (seconds since 2001-01-01)
  - Filters incomplete reminders due today
  - Much faster than AppleScript approach

### ESC/POS Commands
The application uses raw ESC/POS commands:
- Text formatting: `ESC E` for bold, `ESC !` for size
- Alignment: `ESC a` with parameters (0=left, 1=center)
- Paper cutting: `GS V` for partial cut
- Initialization: `ESC @`

### Database Schema
Key tables in Reminders SQLite:
- `ZREMCDREMINDER`: Contains reminder data (title, notes, due date, priority, completion status)
- `ZREMCDBASELIST`: Contains list information
- Priority values: 1=High, 5=Medium, 9=Low, 0/NULL=None

## Configuration

- Config file location: `~/.config/todo_printer/config.yml`
- Example config provided: `config.yml.example`

## Automation with Cron

Due to macOS Full Disk Access restrictions, the recommended approach for cron automation is:

1. **Use the standalone script**: `print_reminders_standalone.rb`
   - Self-contained Ruby script without gem dependencies
   - Can be directly added to Full Disk Access
   - Located at `/usr/local/bin/print_reminders_todo` after installation

2. **Installation steps**:
   ```bash
   sudo cp print_reminders_standalone.rb /usr/local/bin/print_reminders_todo
   sudo chmod +x /usr/local/bin/print_reminders_todo
   ```

3. **Grant Full Disk Access**:
   - System Settings → Privacy & Security → Full Disk Access
   - Use Cmd+Shift+G to navigate to `/usr/local/bin/print_reminders_todo`

4. **Cron entry**:
   ```bash
   0 8 * * * /usr/local/bin/print_reminders_todo >> /tmp/todo_printer.log 2>&1
   ```

### Files related to automation:
- `print_reminders_standalone.rb`: Standalone script for cron (no gem dependencies)

## Developer Guidelines

### Contributing to the Project

- **Before Committing**:
  - Run `bundle exec rubocop` to check code style (must pass with no violations)
  - Run `bundle exec rake test` to ensure all tests pass
  - Add tests for any new functionality
  - Update documentation in README.md if adding user-facing features

- **Code Style**:
  - Follow Ruby community conventions
  - RuboCop configuration is in `.rubocop.yml`
  - Use `bundle exec rubocop -a` for auto-fixable issues

- **Testing**:
  - Project uses Minitest framework
  - Tests are located in `test/` directory
  - Aim for good test coverage of new features
  - Mock printer communication for tests

- **Key Files**:
  - `README.md`: User-facing documentation (comprehensive setup and usage guide)
  - `CLAUDE.md`: This file - AI assistant guidance for working with the codebase
  - `.rubocop.yml`: Ruby style configuration
  - `config.yml.example`: Example configuration file template

### Common Development Tasks

```bash
# Install dependencies
bundle install

# Run the application locally (without installing gem)
ruby bin/todo_printer --help

# Install the gem locally for testing
rake install

# Run tests
bundle exec rake test

# Check code style
bundle exec rubocop

# Auto-fix code style issues
bundle exec rubocop -a
```
