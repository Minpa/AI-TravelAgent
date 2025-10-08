#!/bin/bash

# AI-TravelAgent Migration - Repository Setup Script
# This script helps you create and set up the new GitHub repository

set -e  # Exit on error

echo "🚀 AI-TravelAgent Migration - Repository Setup"
echo "=================================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if GitHub CLI is installed
if ! command -v gh &> /dev/null; then
    echo -e "${YELLOW}⚠️  GitHub CLI (gh) is not installed.${NC}"
    echo "   Install it with: brew install gh"
    echo "   Or create the repository manually at: https://github.com/new"
    echo ""
    read -p "Press Enter to continue with manual setup instructions..."
    
    echo ""
    echo "📝 Manual Setup Instructions:"
    echo "1. Go to https://github.com/new"
    echo "2. Repository name: AI-TravelAgent"
    echo "3. Description: AI-powered travel planning and diary app for iOS"
    echo "4. Choose Public or Private"
    echo "5. ✓ Add a README file"
    echo "6. ✓ Add .gitignore: Swift"
    echo "7. ✓ Choose a license: MIT"
    echo "8. Click 'Create repository'"
    echo ""
    
    read -p "Enter your GitHub username: " GITHUB_USERNAME
    REPO_URL="https://github.com/$GITHUB_USERNAME/AI-TravelAgent.git"
    
    echo ""
    echo "After creating the repository, run these commands:"
    echo ""
    echo "git clone $REPO_URL"
    echo "cd AI-TravelAgent"
    echo ""
    
    exit 0
fi

# GitHub CLI is installed
echo "✅ GitHub CLI detected"
echo ""

# Check if user is authenticated
if ! gh auth status &> /dev/null; then
    echo -e "${YELLOW}⚠️  Not authenticated with GitHub${NC}"
    echo "   Authenticating now..."
    gh auth login
fi

echo "✅ Authenticated with GitHub"
echo ""

# Get repository details
read -p "Repository name [AI-TravelAgent]: " REPO_NAME
REPO_NAME=${REPO_NAME:-AI-TravelAgent}

read -p "Description [AI-powered travel planning and diary app]: " REPO_DESC
REPO_DESC=${REPO_DESC:-"AI-powered travel planning and diary app for iOS"}

echo ""
echo "Choose repository visibility:"
echo "1) Public"
echo "2) Private"
read -p "Enter choice [1]: " VISIBILITY_CHOICE
VISIBILITY_CHOICE=${VISIBILITY_CHOICE:-1}

if [ "$VISIBILITY_CHOICE" = "1" ]; then
    VISIBILITY="--public"
else
    VISIBILITY="--private"
fi

echo ""
echo "📦 Creating repository with these settings:"
echo "   Name: $REPO_NAME"
echo "   Description: $REPO_DESC"
echo "   Visibility: $([ "$VISIBILITY" = "--public" ] && echo "Public" || echo "Private")"
echo ""

read -p "Proceed? (y/n) [y]: " CONFIRM
CONFIRM=${CONFIRM:-y}

if [ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ]; then
    echo "❌ Cancelled"
    exit 0
fi

echo ""
echo "🔨 Creating repository..."

# Create repository
gh repo create "$REPO_NAME" \
    $VISIBILITY \
    --description "$REPO_DESC" \
    --gitignore Swift \
    --license mit \
    --clone

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Repository created successfully!${NC}"
    echo ""
    
    # Navigate to repository
    cd "$REPO_NAME"
    
    echo "📁 Setting up project structure..."
    
    # Create directory structure
    mkdir -p docs
    mkdir -p .github/workflows
    
    # Copy documentation files if they exist
    if [ -f "../SWIFTUI_MIGRATION_PLAN.md" ]; then
        cp ../SWIFTUI_MIGRATION_PLAN.md docs/
        cp ../GITHUB_SETUP_GUIDE.md docs/
        cp ../INITIAL_PROJECT_SETUP.md docs/
        cp ../QUICK_START_GUIDE.md docs/
        echo "✅ Documentation files copied"
    fi
    
    # Create initial README
    cat > README.md << 'EOF'
# AI-TravelAgent

An AI-powered travel planning and diary app for iOS built with SwiftUI.

## 🚀 Project Status

This is a SwiftUI rewrite of the original UIKit-based DailyTravel app. The migration is currently in progress.

## 📋 Features

- 📸 Photo-based travel journaling
- 🗺️ Location tracking and mapping
- 👥 Companion management
- 💰 Expense tracking with categories
- 🔍 Search and filtering
- ☁️ Cloud backup with Firebase
- 🌍 Multi-language support (English, Korean)

## 🛠 Tech Stack

- **UI**: SwiftUI
- **Architecture**: MVVM
- **Data**: Core Data + Firebase
- **Minimum iOS**: 16.0
- **Language**: Swift 5.9+

## 📖 Documentation

- [Migration Plan](docs/SWIFTUI_MIGRATION_PLAN.md) - Detailed migration strategy
- [Setup Guide](docs/INITIAL_PROJECT_SETUP.md) - How to set up the project
- [Quick Start](docs/QUICK_START_GUIDE.md) - Get started quickly

## 🏗 Project Structure

```
AITravelAgent/
├── App/                    # App entry point
├── Core/                   # Core functionality
│   ├── Data/              # Data layer (Core Data, Models)
│   ├── Network/           # Firebase integration
│   └── Utilities/         # Helper classes
├── Features/              # Feature modules
│   ├── TravelList/       # Travel list view
│   ├── TravelDetail/     # Travel detail view
│   ├── CreateTravel/     # Create/edit travel
│   └── Settings/         # Settings view
├── Shared/               # Shared components
│   ├── Components/       # Reusable UI components
│   ├── Extensions/       # Swift extensions
│   └── DesignSystem/     # Design tokens
└── Resources/            # Assets, fonts, localizations
```

## 🚦 Getting Started

### Prerequisites

- macOS Ventura or later
- Xcode 15.0+
- CocoaPods or Swift Package Manager

### Installation

1. Clone the repository
```bash
git clone https://github.com/YOUR_USERNAME/AI-TravelAgent.git
cd AI-TravelAgent
```

2. Install dependencies
```bash
# Using CocoaPods
pod install
open AITravelAgent.xcworkspace

# Or using SPM (in Xcode)
# File → Add Packages → Add Firebase SDK
```

3. Configure Firebase
   - Add your `GoogleService-Info.plist`
   - Update Google Maps API key in `AppConfiguration.swift`

4. Build and run!

## 🤝 Contributing

We welcome contributions! Please read our [Contributing Guide](CONTRIBUTING.md) first.

### Development Workflow

1. Create a feature branch from `develop`
2. Make your changes
3. Write/update tests
4. Submit a pull request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Original UIKit version by the DailyTravel team
- Firebase for backend services
- All contributors and testers

---

**Status**: 🚧 In Development  
**Version**: 2.0.0-alpha  
**Last Updated**: 2025-10-08
EOF
    
    # Create CONTRIBUTING.md
    cat > CONTRIBUTING.md << 'EOF'
# Contributing to AI-TravelAgent

Thank you for your interest in contributing! 🎉

## How to Contribute

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Code Style

- Follow Swift API Design Guidelines
- Use SwiftLint for code formatting
- Write descriptive commit messages
- Add comments for complex logic

## Pull Request Process

1. Update documentation if needed
2. Add tests for new features
3. Ensure all tests pass
4. Request review from maintainers

## Questions?

Open an issue or reach out to the team!
EOF
    
    # Create basic .github/workflows/ios.yml
    cat > .github/workflows/ios.yml << 'EOF'
name: iOS CI

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

jobs:
  build:
    runs-on: macos-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up Xcode
      uses: maxim-lobanov/setup-xcode@v1
      with:
        xcode-version: latest-stable
    
    - name: Build
      run: echo "Build step - configure after Xcode project is created"
EOF
    
    # Commit initial files
    git add .
    git commit -m "docs: add initial documentation and project structure"
    git push origin main
    
    # Create develop branch
    git checkout -b develop
    git push -u origin develop
    
    echo ""
    echo -e "${GREEN}✅ Repository setup complete!${NC}"
    echo ""
    echo "📍 Repository location: $(pwd)"
    echo "🌐 GitHub URL: https://github.com/$(gh repo view --json owner --jq .owner.login)/$REPO_NAME"
    echo ""
    echo "🎯 Next steps:"
    echo "   1. Create Xcode project (see docs/INITIAL_PROJECT_SETUP.md)"
    echo "   2. Configure Firebase"
    echo "   3. Start Phase 1 of migration (see docs/SWIFTUI_MIGRATION_PLAN.md)"
    echo ""
    echo "💡 Quick start:"
    echo "   cd $REPO_NAME"
    echo "   open docs/QUICK_START_GUIDE.md"
    echo ""
    
else
    echo -e "${RED}❌ Failed to create repository${NC}"
    exit 1
fi
EOF
