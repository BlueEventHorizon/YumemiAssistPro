# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

YumemiAssistPro = current Xcode project target name

## Project Overview

YumemiAssistPro - iOS SwiftUI voice-controlled AI assistant app using Anthropic Claude API with MCP server integration. Built with Clean Architecture and Actor-based concurrency, targeting iPhone only (portrait mode). Core functionality includes speech recognition/synthesis for AI conversations and configurable MCP server connections.

## Technology Stack

- **iOS**: 17.6+ (defined in Common.xcconfig)
- **Swift**: 6.1 (defined in Common.xcconfig)
- **UI**: SwiftUI with Observation framework
- **Architecture**: Clean Architecture with Actor-based services
- **Speech**: Speech Framework + AVSpeechSynthesizer
- **External APIs**: Anthropic Claude API with MCP Connector
- **Testing**: Swift Testing framework

## Critical Documentation Structure

```text
project/
├── spec/           # 要件定義書
├── design/         # 設計書 (*_design.md)
├── plan/           # 開発計画 (main_plan.md)
├── reflection/     # 振り返り記録
└── releases/       # リリース関連文書

docs/
├── rules/          # アーキテクチャ・コーディング規約
└── workflow/       # フェーズ別実装ワークフロー
```

## Claude Custom Commands

Custom commands in `.claude/commands/`:

- **/start-development** - Streamlined development workflow with subagent priority
- **/review-rules** - iOS/SwiftUI specific architecture review
- **/review** - General code quality review
- **/review-spec** - Review code against specifications
- **/fix_review-rules** - Auto-fix iOS/SwiftUI violations with user confirmation
- **/fix_review** - Auto-fix general violations with controlled scope
- **/create-library** - Simplified library creation with duplicate detection
- **/create-pr** - Generate commits and PR descriptions
- **/update-readme** - Update README.md using marker comments

## AI Agent System

エージェントはコマンドが自動選択します。手動起動不要。

## Build Commands

```bash
# Full build check for AI
./BuildTools/scripts_for_AI/buildForAI.sh

# Format and lint combined
./BuildTools/Package/scripts_for_AI/execFormatAndLintForAI.sh

# Test all
xcodebuild test -scheme YumemiAssistPro -destination 'platform=iOS Simulator,name=iPhone 15'
```

## Important Constraints

- **NEVER modify Xcode project files** (`*.xcodeproj/`) without explicit permission
- **Japanese comments required** in source code
- **Use existing utilities** before creating new ones (Tools/, Library/)
- **Always update documentation** when making specification changes
- Environment configurations use XCConfig files in `Resources/XCConfig/`

## Multi-Environment Support

Three environments with separate schemes:
- **Development (Dev)**: `YumemiAssistPro` scheme
- **Staging (Stg)**: `YumemiAssistPro-Stg` scheme  
- **Production (Prod)**: `YumemiAssistPro-Prod` scheme

## Development Commands (Human Setup)

```bash
# Install AI development tools
make install_ai

# Setup project configuration
make setup_project

# Generate schemes
make generate_schemes
```

## App-Specific Architecture

### Clean Architecture Layers
```text
App/                     # UI Layer (Views, ViewModels, Components)
├── BaseView/           # Application state views (splash, signup, etc.)
├── View/               # Feature-specific views  
├── ViewModel/          # ViewModels (@MainActor @Observable)
├── State/              # App-wide state management
├── DesignTokens/       # Design system tokens
└── Theme/              # App theming

Domain/                 # Business Logic Layer
├── Service/            # Actor-based business services
├── DataStore/          # Data access protocols  
├── Entity/             # Business entities
├── Enums/              # Domain enumerations
└── Factory/            # Dependency injection factories

Infrastructure/         # External Dependencies Layer
├── DataStore/          # Concrete DataStore implementations
└── Repository/         # External service implementations

DI/                     # Dependency Injection
├── ServiceFactoryImpl.swift
├── DataStoreFactoryImpl.swift  
└── RepositoryFactoryImpl.swift

Tools/                  # Shared Utilities (framework-agnostic)
├── Core/               # Core utilities
├── Extensions/         # Swift extensions
├── Enums/              # Common enumerations
└── Constants/          # App constants
```

### Key Patterns
- **Services**: All services must be `public actor` for concurrency safety
- **ViewModels**: Must be `@MainActor @Observable class`
- **Speech Recognition**: Uses `#if targetEnvironment(simulator)` guards for simulator compatibility
- **API Integration**: Anthropic Claude API with MCP Connector for tool integration
- **Data Persistence**: UserDefaults for MCP settings, Keychain for API keys

## important-instruction-reminders
Do what has been asked; nothing more, nothing less.
NEVER create files unless they're absolutely necessary for achieving your goal.
ALWAYS prefer editing an existing file to creating a new one.
NEVER proactively create documentation files (*.md) or README files. Only create documentation files if explicitly requested by the User.