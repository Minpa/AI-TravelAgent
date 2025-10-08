# Initial SwiftUI Project Setup

## Step 1: Create New Xcode Project

1. Open Xcode
2. File → New → Project
3. Choose **iOS** → **App**
4. Configure:
   - **Product Name**: AITravelAgent
   - **Team**: Your team
   - **Organization Identifier**: com.yourcompany
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Storage**: Core Data (check this box)
   - **Include Tests**: Yes

## Step 2: Project Structure Setup

Create the following folder structure in Xcode:

```
AITravelAgent/
├── App/
│   ├── AITravelAgentApp.swift (already created)
│   └── AppConfiguration.swift
├── Core/
│   ├── Data/
│   │   ├── CoreData/
│   │   │   ├── CoreDataStack.swift
│   │   │   ├── TravelItem+CoreDataClass.swift
│   │   │   ├── AlbumItem+CoreDataClass.swift
│   │   │   ├── PeopleItem+CoreDataClass.swift
│   │   │   └── ActivityItem+CoreDataClass.swift
│   │   ├── Models/
│   │   │   ├── TravelData.swift
│   │   │   ├── AlbumData.swift
│   │   │   ├── PeopleData.swift
│   │   │   └── ActivityData.swift
│   │   └── Repositories/
│   │       └── TravelRepository.swift
│   ├── Network/
│   │   ├── FirebaseManager.swift
│   │   └── NetworkError.swift
│   └── Utilities/
│       ├── ImageController.swift
│       ├── LocationManager.swift
│       └── Constants.swift
├── Features/
│   ├── TravelList/
│   │   ├── Views/
│   │   │   ├── TravelListView.swift
│   │   │   ├── TravelCardView.swift
│   │   │   └── TravelGridCell.swift
│   │   ├── ViewModels/
│   │   │   └── TravelListViewModel.swift
│   │   └── Models/
│   ├── TravelDetail/
│   │   ├── Views/
│   │   │   ├── TravelDetailView.swift
│   │   │   ├── PhotoAlbumView.swift
│   │   │   └── ExpenseListView.swift
│   │   └── ViewModels/
│   │       └── TravelDetailViewModel.swift
│   ├── CreateTravel/
│   │   ├── Views/
│   │   │   └── CreateTravelView.swift
│   │   └── ViewModels/
│   │       └── CreateTravelViewModel.swift
│   └── Settings/
│       ├── Views/
│       │   └── SettingsView.swift
│       └── ViewModels/
│           └── SettingsViewModel.swift
├── Shared/
│   ├── Components/
│   │   ├── Buttons/
│   │   ├── Cards/
│   │   ├── TextFields/
│   │   └── LoadingView.swift
│   ├── Extensions/
│   │   ├── Color+Extensions.swift
│   │   ├── View+Extensions.swift
│   │   └── Date+Extensions.swift
│   ├── DesignSystem/
│   │   ├── Colors.swift
│   │   ├── Typography.swift
│   │   ├── Spacing.swift
│   │   └── Shadows.swift
│   └── Wrappers/
│       ├── MapViewWrapper.swift
│       └── ImagePickerWrapper.swift
└── Resources/
    ├── Assets.xcassets
    ├── Fonts/
    │   ├── NotoSansCJKr-Bold.otf
    │   ├── NotoSansCJKr-Light.otf
    │   └── NotoSansCJKr-Regular.otf
    ├── Localizations/
    │   ├── en.lproj/
    │   └── ko.lproj/
    └── GoogleService-Info.plist
```

## Step 3: Configure Info.plist

Add these keys to your Info.plist:

```xml
<key>NSCameraUsageDescription</key>
<string>To capture travel photos</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>To access your photo library for travel memories</string>

<key>NSLocationWhenInUseUsageDescription</key>
<string>To tag your travel photos with location</string>

<key>UIAppFonts</key>
<array>
    <string>NotoSansCJKr-Bold.otf</string>
    <string>NotoSansCJKr-Light.otf</string>
    <string>NotoSansCJKr-Regular.otf</string>
</array>
```

## Step 4: Install Dependencies

### Using Swift Package Manager (Recommended)

1. File → Add Packages
2. Add these packages:

```
Firebase iOS SDK
https://github.com/firebase/firebase-ios-sdk
- FirebaseAuth
- FirebaseDatabase
- FirebaseCrashlytics
- FirebaseAnalytics

Google Maps SDK (if needed)
https://github.com/googlemaps/ios-maps-sdk
```

### Using CocoaPods (Alternative)

Create `Podfile`:

```ruby
platform :ios, '16.0'
use_frameworks!

target 'AITravelAgent' do
  # Firebase
  pod 'Firebase/Auth'
  pod 'Firebase/Database'
  pod 'Firebase/Crashlytics'
  pod 'Firebase/Analytics'
  
  # Google Maps (if needed)
  pod 'GoogleMaps'
  
  # Image Handling
  pod 'Kingfisher' # For async image loading
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
    end
  end
end
```

Then run:
```bash
pod install
```

## Step 5: Configure Build Settings

1. **Deployment Target**: iOS 16.0
2. **Swift Language Version**: Swift 5
3. **Enable Bitcode**: No
4. **Other Linker Flags**: -ObjC (for Firebase)

## Step 6: Add Configuration Files

### AppConfiguration.swift

```swift
import Foundation

enum AppConfiguration {
    static let googleMapsAPIKey = "YOUR_GOOGLE_MAPS_API_KEY"
    static let minimumIOSVersion = "16.0"
    static let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    static let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
}
```

### Constants.swift

```swift
import Foundation

enum Constants {
    enum Key {
        static let enableVideoTitlePrint = "enableVidoeTitlePrint"
        static let enableVideoDurationPrint = "enableVideoDurationPrint"
        static let enableVideoPeoplePrint = "enableVideoPeoplePrint"
        static let enableVideoTagPrint = "enableVideoTagPrint"
        static let enableImageTitlePrint = "enableImageTitlePrint"
        static let enableImageDurationPrint = "enableImageDurationPrint"
        static let enableImagePeoplePrint = "enableImagePeoplePrint"
        static let enableImageTagPrint = "enableImageTagPrint"
        static let setInitialValue = "setInitialValue"
    }
    
    enum Path {
        static let thumbnailImagePath = "thumb"
        static let companionImagePath = "comp"
        static let costImagePath = "cost"
    }
    
    enum DateFormat {
        static let standard = "yyyy/MM/dd"
        static let datetime = "yyyy/MM/dd HH:mm:ss"
        static let display = "MM/dd/yy"
    }
}
```

## Step 7: Set Up Core Data

The Core Data model should include these entities:

### TravelItem
- travelID: Int16
- title: String
- travelDetail: String
- city: String
- country: String
- countryCode: String
- startDate: Date
- endDate: Date
- lastUpdateDate: Date
- imageLatitude: Double
- imageLongitude: Double
- tempSave: Bool
- Relationships: albumItem, peopleItem, activityItem

### AlbumItem
- imageurl: String
- takenTime: Date
- latitude: Double
- longitude: Double
- countryCode: String
- country: String
- city: String
- locationName: String
- photoExif: String
- Relationship: travelItem

### PeopleItem
- name: String
- imageurl: String
- seperatedName: String
- Relationship: travelItem

### ActivityItem
- name: String
- type: String
- expense: Int32
- imageurl: String
- seperatedTitle: String
- Relationship: travelItem

## Step 8: Configure Firebase

1. Download `GoogleService-Info.plist` from Firebase Console
2. Add it to your project (make sure it's in the target)
3. Initialize Firebase in your app

## Step 9: Set Up Git

```bash
# Initialize git (if not already done)
git init

# Add remote
git remote add origin https://github.com/YOUR_USERNAME/AI-TravelAgent.git

# Create .gitignore (see GITHUB_SETUP_GUIDE.md)

# Initial commit
git add .
git commit -m "Initial SwiftUI project setup"
git push -u origin main
```

## Step 10: Verify Setup

Build and run the project to ensure:
- ✅ Project compiles without errors
- ✅ Firebase initializes correctly
- ✅ Core Data stack is working
- ✅ App launches successfully

## Next Steps

After completing this setup:
1. Start implementing Phase 1 of the migration plan
2. Create the design system components
3. Set up the Core Data stack
4. Begin building the TravelListView

---

**Troubleshooting**

### Common Issues

**Firebase not initializing:**
- Check GoogleService-Info.plist is in the project
- Verify it's included in the target
- Check bundle identifier matches

**Core Data errors:**
- Ensure .xcdatamodeld file is in the target
- Check entity names match exactly
- Verify relationships are properly configured

**Build errors:**
- Clean build folder (Cmd+Shift+K)
- Delete DerivedData
- Restart Xcode

---

**Ready to code!** 🚀
