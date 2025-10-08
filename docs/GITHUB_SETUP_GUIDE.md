# GitHub Repository Setup Guide

## Creating the New Repository

### Option 1: Using GitHub Web Interface

1. **Go to GitHub**: https://github.com/new

2. **Repository Settings**:
   - **Repository name**: `AI-TravelAgent`
   - **Description**: `AI-powered travel planning and diary app for iOS`
   - **Visibility**: Choose Public or Private
   - **Initialize**: 
     - ✅ Add a README file
     - ✅ Add .gitignore (choose Swift template)
     - ✅ Choose a license (MIT recommended)

3. **Click "Create repository"**

### Option 2: Using GitHub CLI (gh)

```bash
# Install GitHub CLI if you haven't
# macOS: brew install gh

# Authenticate
gh auth login

# Create repository
gh repo create AI-TravelAgent \
  --public \
  --description "AI-powered travel planning and diary app for iOS" \
  --gitignore Swift \
  --license mit

# Clone the repository
gh repo clone AI-TravelAgent
cd AI-TravelAgent
```

### Option 3: Using Git Command Line

```bash
# Create a new directory
mkdir AI-TravelAgent
cd AI-TravelAgent

# Initialize git
git init

# Create initial files
touch README.md
touch .gitignore

# Add content to .gitignore (see below)

# Make initial commit
git add .
git commit -m "Initial commit"

# Create repository on GitHub (via web), then:
git remote add origin https://github.com/YOUR_USERNAME/AI-TravelAgent.git
git branch -M main
git push -u origin main
```

---

## Recommended .gitignore for Swift/iOS

```gitignore
# Xcode
#
# gitignore contributors: remember to update Global/Xcode.gitignore, Objective-C.gitignore & Swift.gitignore

## User settings
xcuserdata/

## compatibility with Xcode 8 and earlier (ignoring not required starting Xcode 9)
*.xcscmblueprint
*.xccheckout

## compatibility with Xcode 3 and earlier (ignoring not required starting Xcode 4)
build/
DerivedData/
*.moved-aside
*.pbxuser
!default.pbxuser
*.mode1v3
!default.mode1v3
*.mode2v3
!default.mode2v3
*.perspectivev3
!default.perspectivev3

## Obj-C/Swift specific
*.hmap

## App packaging
*.ipa
*.dSYM.zip
*.dSYM

## Playgrounds
timeline.xctimeline
playground.xcworkspace

# Swift Package Manager
#
# Add this line if you want to avoid checking in source code from Swift Package Manager dependencies.
Packages/
Package.pins
Package.resolved
*.xcodeproj
#
# Xcode automatically generates this directory with a .xcworkspacedata file and xcuserdata
# hence it is not needed unless you have added a package configuration file to your project
.swiftpm

.build/

# CocoaPods
#
# We recommend against adding the Pods directory to your .gitignore. However
# you should judge for yourself, the pros and cons are mentioned at:
# https://guides.cocoapods.org/using/using-cocoapods.html#should-i-check-the-pods-directory-into-source-control
#
Pods/
#
# Add this line if you want to avoid checking in source code from the Xcode workspace
*.xcworkspace

# Carthage
#
# Add this line if you want to avoid checking in source code from Carthage dependencies.
Carthage/Checkouts
Carthage/Build/

# Accio dependency management
Dependencies/
.accio/

# fastlane
#
# It is recommended to not store the screenshots in the git repo.
# Instead, use fastlane to re-generate the screenshots whenever they are needed.
# For more information about the recommended setup visit:
# https://docs.fastlane.tools/best-practices/source-control/#source-control

fastlane/report.xml
fastlane/Preview.html
fastlane/screenshots/**/*.png
fastlane/test_output

# Code Injection
#
# After new code Injection tools there's a generated folder /iOSInjectionProject
# https://github.com/johnno1962/injectionforxcode

iOSInjectionProject/

# macOS
.DS_Store

# API Keys (IMPORTANT!)
**/GoogleService-Info.plist
**/Config.plist
**/*-Info.plist
*.xcconfig

# Backup files
*.backup
*.bak
*~

# Temporary files
*.tmp
*.temp
```

---

## Initial Repository Structure

After creating the repository, set up this structure:

```
AI-TravelAgent/
├── .github/
│   ├── workflows/          # CI/CD workflows
│   └── ISSUE_TEMPLATE/     # Issue templates
├── docs/
│   ├── MIGRATION_PLAN.md
│   ├── ARCHITECTURE.md
│   └── API_DOCUMENTATION.md
├── AITravelAgent/     # Main app target
│   ├── App/
│   │   ├── AITravelAgentApp.swift
│   │   └── AppDelegate.swift (if needed)
│   ├── Core/
│   │   ├── Data/
│   │   ├── Network/
│   │   └── Utilities/
│   ├── Features/
│   │   ├── TravelList/
│   │   ├── TravelDetail/
│   │   ├── CreateTravel/
│   │   └── Settings/
│   ├── Shared/
│   │   ├── Components/
│   │   ├── Extensions/
│   │   └── DesignSystem/
│   └── Resources/
│       ├── Assets.xcassets
│       ├── Fonts/
│       └── Localizations/
├── AITravelAgentTests/
├── AITravelAgentUITests/
├── .gitignore
├── README.md
├── LICENSE
└── Package.swift (if using SPM)
```

---

## Branch Strategy

### Recommended Branches

1. **main** - Production-ready code
2. **develop** - Integration branch for features
3. **feature/** - Feature branches (e.g., `feature/travel-list-view`)
4. **bugfix/** - Bug fix branches
5. **release/** - Release preparation branches

### Workflow

```bash
# Create develop branch
git checkout -b develop
git push -u origin develop

# For each feature
git checkout develop
git checkout -b feature/travel-list-view
# ... work on feature ...
git push -u origin feature/travel-list-view
# Create PR to develop

# For releases
git checkout develop
git checkout -b release/v2.0.0
# ... prepare release ...
git checkout main
git merge release/v2.0.0
git tag v2.0.0
git push origin main --tags
```

---

## GitHub Actions CI/CD (Optional)

Create `.github/workflows/ios.yml`:

```yaml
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
      run: |
        xcodebuild clean build \
          -scheme AITravelAgent \
          -destination 'platform=iOS Simulator,name=iPhone 15 Pro' \
          CODE_SIGN_IDENTITY="" \
          CODE_SIGNING_REQUIRED=NO
    
    - name: Run tests
      run: |
        xcodebuild test \
          -scheme AITravelAgent \
          -destination 'platform=iOS Simulator,name=iPhone 15 Pro' \
          CODE_SIGN_IDENTITY="" \
          CODE_SIGNING_REQUIRED=NO
```

---

## README Template

```markdown
# AI-TravelAgent

An AI-powered travel planning and diary app for iOS built with SwiftUI.

## Features

- 📸 Photo-based travel journaling
- 🗺️ Location tracking and mapping
- 👥 Companion management
- 💰 Expense tracking
- 🔍 Search and filtering
- ☁️ Cloud backup with Firebase

## Requirements

- iOS 16.0+
- Xcode 15.0+
- Swift 5.9+

## Installation

1. Clone the repository
2. Open `AITravelAgent.xcodeproj`
3. Add your Firebase configuration file
4. Add your Google Maps API key
5. Build and run

## Architecture

This app uses:
- SwiftUI for UI
- MVVM architecture
- Core Data for local persistence
- Firebase for cloud sync
- Combine for reactive programming

## Migration Status

This is a SwiftUI rewrite of the original UIKit app. See [MIGRATION_PLAN.md](docs/MIGRATION_PLAN.md) for details.

## Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details on our code of conduct and the process for submitting pull requests.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
```

---

## Next Steps After Repository Creation

1. **Clone the repository locally**
2. **Copy the migration plan** to the docs folder
3. **Set up Xcode project** (see INITIAL_PROJECT_SETUP.md)
4. **Configure Firebase** and Google Maps
5. **Start Phase 1** of the migration plan

---

## Useful Git Commands

```bash
# Check status
git status

# Create and switch to new branch
git checkout -b feature/new-feature

# Stage changes
git add .

# Commit changes
git commit -m "Add new feature"

# Push to remote
git push origin feature/new-feature

# Pull latest changes
git pull origin develop

# Merge develop into your branch
git merge develop

# View commit history
git log --oneline --graph

# Undo last commit (keep changes)
git reset --soft HEAD~1

# Undo last commit (discard changes)
git reset --hard HEAD~1
```

---

**Ready to start?** Follow the steps above to create your repository!
