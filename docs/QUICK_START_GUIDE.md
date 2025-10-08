# Quick Start Guide - SwiftUI Migration

## For Developers Starting the Migration

This guide will help you get started quickly with the SwiftUI migration of DailyTravel.

---

## Prerequisites

- ✅ macOS Ventura or later
- ✅ Xcode 15.0 or later
- ✅ Git installed
- ✅ GitHub account
- ✅ CocoaPods or Swift Package Manager knowledge
- ✅ Basic SwiftUI knowledge

---

## Quick Setup (30 minutes)

### 1. Create GitHub Repository (5 min)

```bash
# Option A: Using GitHub CLI
gh repo create AI-TravelAgent --public --gitignore Swift --license mit
gh repo clone AI-TravelAgent
cd AI-TravelAgent

# Option B: Create via GitHub.com, then clone
git clone https://github.com/YOUR_USERNAME/AI-TravelAgent.git
cd AI-TravelAgent
```

### 2. Copy Documentation (2 min)

```bash
# Copy these files to your new repo
cp SWIFTUI_MIGRATION_PLAN.md AI-TravelAgent/
cp GITHUB_SETUP_GUIDE.md AI-TravelAgent/
cp INITIAL_PROJECT_SETUP.md AI-TravelAgent/
cp QUICK_START_GUIDE.md AI-TravelAgent/

# Create docs folder
mkdir -p AI-TravelAgent/docs
mv AI-TravelAgent/*.md AI-TravelAgent/docs/
```

### 3. Create Xcode Project (10 min)

1. Open Xcode
2. File → New → Project
3. iOS → App
4. Configure:
   - Name: **AITravelAgent**
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **Core Data** ✓
   - Include Tests: ✓
5. Save in your repository folder

### 4. Install Dependencies (10 min)

#### Using Swift Package Manager:

```
File → Add Packages → Add these URLs:

1. Firebase iOS SDK
   https://github.com/firebase/firebase-ios-sdk
   Select: Auth, Database, Crashlytics, Analytics

2. (Optional) Kingfisher for image caching
   https://github.com/onevcat/Kingfisher
```

#### Or using CocoaPods:

```bash
# Create Podfile
cat > Podfile << 'EOF'
platform :ios, '16.0'
use_frameworks!

target 'AITravelAgent' do
  pod 'Firebase/Auth'
  pod 'Firebase/Database'
  pod 'Firebase/Crashlytics'
  pod 'Kingfisher'
end
EOF

# Install
pod install

# Open workspace (not project!)
open AITravelAgent.xcworkspace
```

### 5. Initial Commit (3 min)

```bash
git add .
git commit -m "Initial SwiftUI project setup with dependencies"
git push origin main

# Create develop branch
git checkout -b develop
git push -u origin develop
```

---

## Day 1: Foundation Setup

### Morning (2-3 hours): Design System

Create these files in order:

#### 1. `Shared/DesignSystem/Colors.swift`

```swift
import SwiftUI

extension Color {
    // Primary Colors
    static let primaryBlue = Color(red: 133/255, green: 150/255, blue: 255/255)
    static let primaryDark = Color(red: 51/255, green: 51/255, blue: 51/255)
    
    // Background Colors
    static let backgroundPrimary = Color(.systemBackground)
    static let backgroundSecondary = Color(.secondarySystemBackground)
    
    // Text Colors
    static let textPrimary = Color(.label)
    static let textSecondary = Color(.secondaryLabel)
    
    // Accent Colors
    static let accentGreen = Color.green
    static let accentRed = Color.red
}
```

#### 2. `Shared/DesignSystem/Typography.swift`

```swift
import SwiftUI

enum AppFont {
    case bold(CGFloat)
    case regular(CGFloat)
    case light(CGFloat)
    
    var font: Font {
        switch self {
        case .bold(let size):
            return .custom("NotoSansCJKkr-Bold", size: size)
        case .regular(let size):
            return .custom("NotoSansCJKkr-Regular", size: size)
        case .light(let size):
            return .custom("NotoSansCJKkr-Light", size: size)
        }
    }
}

extension View {
    func appFont(_ font: AppFont) -> some View {
        self.font(font.font)
    }
}
```

#### 3. `Shared/DesignSystem/Shadows.swift`

```swift
import SwiftUI

struct ShadowModifier: ViewModifier {
    var radius: CGFloat = 4
    var opacity: Double = 0.1
    
    func body(content: Content) -> some View {
        content
            .shadow(color: .black.opacity(opacity), radius: radius, x: 0, y: 2)
    }
}

extension View {
    func cardShadow() -> some View {
        modifier(ShadowModifier())
    }
    
    func buttonShadow() -> some View {
        modifier(ShadowModifier(radius: 2, opacity: 0.15))
    }
}
```

### Afternoon (2-3 hours): Core Data Setup

#### 4. `Core/Data/CoreData/CoreDataStack.swift`

```swift
import CoreData
import SwiftUI

class CoreDataStack: ObservableObject {
    static let shared = CoreDataStack()
    
    let container: NSPersistentContainer
    
    var viewContext: NSManagedObjectContext {
        container.viewContext
    }
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "AITravelAgent")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    func save() {
        let context = container.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Failed to save context: \(error)")
            }
        }
    }
}
```

#### 5. Update `AITravelAgentApp.swift`

```swift
import SwiftUI
import FirebaseCore

@main
struct AITravelAgentApp: App {
    @StateObject private var coreDataStack = CoreDataStack.shared
    
    init() {
        FirebaseApp.configure()
        setupAppearance()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, coreDataStack.viewContext)
                .environmentObject(coreDataStack)
        }
    }
    
    private func setupAppearance() {
        // Configure navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
}
```

---

## Day 2: First Feature - Travel List

### Create Basic Travel List View

#### `Features/TravelList/Views/TravelListView.swift`

```swift
import SwiftUI
import CoreData

struct TravelListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \TravelItem.endDate, ascending: false)],
        animation: .default)
    private var travels: FetchedResults<TravelItem>
    
    @State private var showingCreateTravel = false
    @State private var listType: ListType = .list
    
    enum ListType {
        case list, grid
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if travels.isEmpty {
                    EmptyStateView()
                } else {
                    travelListContent
                }
            }
            .navigationTitle("Travels")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        listType = listType == .list ? .grid : .list
                    } label: {
                        Image(systemName: listType == .list ? "square.grid.2x2" : "list.bullet")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingCreateTravel = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateTravel) {
                Text("Create Travel View - Coming Soon")
            }
        }
    }
    
    @ViewBuilder
    private var travelListContent: some View {
        if listType == .list {
            List {
                ForEach(travels) { travel in
                    NavigationLink {
                        Text("Detail View - Coming Soon")
                    } label: {
                        TravelCardView(travel: travel)
                    }
                }
            }
            .listStyle(.plain)
        } else {
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(travels) { travel in
                        NavigationLink {
                            Text("Detail View - Coming Soon")
                        } label: {
                            TravelGridCell(travel: travel)
                        }
                    }
                }
                .padding()
            }
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "airplane.departure")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No travels yet")
                .appFont(.bold(24))
            
            Text("Start documenting your adventures")
                .appFont(.regular(16))
                .foregroundColor(.textSecondary)
        }
    }
}
```

#### `Features/TravelList/Views/TravelCardView.swift`

```swift
import SwiftUI

struct TravelCardView: View {
    let travel: TravelItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Thumbnail image
            if let imageUrl = travel.albumItem?.first?.imageurl {
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 200)
                .clipped()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(travel.title ?? "Untitled")
                    .appFont(.bold(18))
                    .lineLimit(1)
                
                HStack {
                    Image(systemName: "location.fill")
                        .font(.caption)
                    Text("\(travel.city ?? ""), \(travel.country ?? "")")
                        .appFont(.regular(14))
                        .foregroundColor(.textSecondary)
                }
                
                if let startDate = travel.startDate, let endDate = travel.endDate {
                    Text(dateRangeString(start: startDate, end: endDate))
                        .appFont(.light(12))
                        .foregroundColor(.textSecondary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
        .background(Color.backgroundSecondary)
        .cornerRadius(12)
        .cardShadow()
    }
    
    private func dateRangeString(start: Date, end: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd/yy"
        
        if Calendar.current.isDate(start, inSameDayAs: end) {
            return formatter.string(from: start)
        } else {
            return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
        }
    }
}
```

#### `Features/TravelList/Views/TravelGridCell.swift`

```swift
import SwiftUI

struct TravelGridCell: View {
    let travel: TravelItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Thumbnail
            if let imageUrl = travel.albumItem?.first?.imageurl {
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 150)
                .clipped()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(travel.title ?? "Untitled")
                    .appFont(.bold(14))
                    .lineLimit(1)
                
                Text(travel.city ?? "")
                    .appFont(.regular(12))
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)
            }
            .padding(8)
        }
        .background(Color.backgroundSecondary)
        .cornerRadius(8)
        .cardShadow()
    }
}
```

---

## Testing Your Setup

### Update ContentView.swift

```swift
import SwiftUI

struct ContentView: View {
    var body: some View {
        TravelListView()
    }
}
```

### Build and Run

1. Cmd+B to build
2. Cmd+R to run
3. You should see an empty state view

---

## Daily Workflow

### Starting Work

```bash
# Pull latest changes
git checkout develop
git pull origin develop

# Create feature branch
git checkout -b feature/your-feature-name

# Start coding!
```

### Ending Work

```bash
# Stage changes
git add .

# Commit with descriptive message
git commit -m "feat: add travel list view with grid/list toggle"

# Push to remote
git push origin feature/your-feature-name

# Create PR on GitHub
gh pr create --base develop --title "Add travel list view"
```

---

## Next Steps

1. ✅ Complete Day 1 & 2 tasks above
2. 📖 Read the full [MIGRATION_PLAN.md](MIGRATION_PLAN.md)
3. 🎯 Start Phase 1 tasks from the migration plan
4. 💬 Set up team communication (Slack, Discord, etc.)
5. 📅 Schedule daily standups or check-ins

---

## Resources

- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [Core Data with SwiftUI](https://developer.apple.com/documentation/coredata/loading_and_displaying_a_large_data_feed)
- [Firebase iOS Setup](https://firebase.google.com/docs/ios/setup)
- [MVVM in SwiftUI](https://www.hackingwithswift.com/books/ios-swiftui/introducing-mvvm-into-your-swiftui-project)

---

**Questions?** Create an issue in the repository or reach out to the team!

Happy coding! 🚀
