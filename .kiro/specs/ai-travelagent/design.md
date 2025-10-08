# AI-TravelAgent - Design Document

## Overview

AI-TravelAgent is built on a modern SwiftUI architecture with a flexible AI integration layer. The design emphasizes modularity, testability, and extensibility to support future AI features and third-party integrations.

### Design Principles

1. **Modularity**: Features are isolated in modules with clear boundaries
2. **Testability**: Business logic is separated from UI for easy testing
3. **Extensibility**: Plugin architecture allows adding features without core changes
4. **Performance**: Lazy loading, caching, and async operations throughout
5. **Privacy**: AI processing can be done on-device or with user consent
6. **Accessibility**: All features are accessible by default

---

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        SwiftUI Views                         │
│  (TravelListView, DetailView, CreateView, AIAssistantView)  │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│                       ViewModels (MVVM)                      │
│   (TravelListVM, TravelDetailVM, AIAssistantVM, etc.)      │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│                     Service Layer                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Data Service │  │  AI Service  │  │ Sync Service │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│                   Data Layer                                 │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │  Core Data   │  │   Firebase   │  │ File Storage │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
```

### Module Structure

```
AITravelAgent/
├── App/
│   ├── AITravelAgentApp.swift          # App entry point
│   └── AppConfiguration.swift          # Configuration
│
├── Core/
│   ├── Data/
│   │   ├── CoreData/                   # Core Data stack
│   │   ├── Models/                     # Data models
│   │   ├── Repositories/               # Data access layer
│   │   └── Cache/                      # Caching layer
│   │
│   ├── AI/
│   │   ├── AIService.swift             # Main AI service
│   │   ├── Providers/                  # AI provider implementations
│   │   │   ├── OpenAIProvider.swift
│   │   │   ├── AnthropicProvider.swift
│   │   │   └── LocalMLProvider.swift
│   │   ├── Models/                     # AI request/response models
│   │   └── Processors/                 # AI processing logic
│   │       ├── TripPlanningProcessor.swift
│   │       ├── PhotoAnalysisProcessor.swift
│   │       └── ExpenseInsightsProcessor.swift
│   │
│   ├── Network/
│   │   ├── FirebaseManager.swift       # Firebase integration
│   │   ├── NetworkClient.swift         # HTTP client
│   │   └── SyncEngine.swift            # Data synchronization
│   │
│   └── Utilities/
│       ├── ImageController.swift       # Image management
│       ├── LocationManager.swift       # Location services
│       ├── Logger.swift                # Logging
│       └── Analytics.swift             # Analytics tracking
│
├── Features/
│   ├── TravelList/
│   │   ├── Views/
│   │   ├── ViewModels/
│   │   └── Components/
│   │
│   ├── TravelDetail/
│   │   ├── Views/
│   │   ├── ViewModels/
│   │   └── Components/
│   │
│   ├── CreateTravel/
│   │   ├── Views/
│   │   ├── ViewModels/
│   │   └── Components/
│   │
│   ├── AIAssistant/                    # NEW: AI Chat Assistant
│   │   ├── Views/
│   │   │   ├── AIAssistantView.swift
│   │   │   ├── ChatBubbleView.swift
│   │   │   └── SuggestionChipView.swift
│   │   ├── ViewModels/
│   │   │   └── AIAssistantViewModel.swift
│   │   └── Components/
│   │
│   ├── TripPlanning/                   # NEW: AI Trip Planning
│   │   ├── Views/
│   │   │   ├── TripPlanningView.swift
│   │   │   ├── DestinationSuggestionView.swift
│   │   │   └── ItineraryView.swift
│   │   └── ViewModels/
│   │       └── TripPlanningViewModel.swift
│   │
│   ├── SmartInsights/                  # NEW: AI Insights
│   │   ├── Views/
│   │   │   ├── InsightsDashboardView.swift
│   │   │   ├── ExpenseInsightsView.swift
│   │   │   └── TravelHighlightsView.swift
│   │   └── ViewModels/
│   │       └── InsightsViewModel.swift
│   │
│   └── Settings/
│       ├── Views/
│       ├── ViewModels/
│       └── Components/
│
├── Shared/
│   ├── Components/                     # Reusable UI components
│   ├── Extensions/                     # Swift extensions
│   ├── DesignSystem/                   # Design tokens
│   ├── Wrappers/                       # UIKit wrappers
│   └── Protocols/                      # Shared protocols
│
└── Resources/
    ├── Assets.xcassets
    ├── Fonts/
    └── Localizations/
```

---

## Components and Interfaces

### 1. AI Service Layer

#### AIService Protocol

```swift
protocol AIService {
    func generateTripPlan(destination: String, preferences: TripPreferences) async throws -> TripPlan
    func analyzePhoto(image: UIImage) async throws -> PhotoAnalysis
    func generateExpenseInsights(expenses: [Expense]) async throws -> ExpenseInsights
    func chatWithAssistant(message: String, context: ChatContext) async throws -> ChatResponse
    func generateTravelSummary(travel: Travel) async throws -> TravelSummary
}
```

#### AI Provider Protocol

```swift
protocol AIProvider {
    var name: String { get }
    var capabilities: [AICapability] { get }
    var costPerRequest: Decimal { get }
    
    func sendRequest(_ request: AIRequest) async throws -> AIResponse
    func streamResponse(_ request: AIRequest) -> AsyncThrowingStream<String, Error>
    func cancelRequest(_ requestId: String)
}

enum AICapability {
    case textGeneration
    case imageAnalysis
    case conversational
    case localProcessing
}
```

#### AI Request/Response Models

```swift
struct AIRequest {
    let id: String
    let type: AIRequestType
    let prompt: String
    let context: [String: Any]?
    let maxTokens: Int?
    let temperature: Double?
}

enum AIRequestType {
    case tripPlanning
    case photoAnalysis
    case expenseInsights
    case chat
    case summary
}

struct AIResponse {
    let id: String
    let content: String
    let metadata: [String: Any]?
    let usage: TokenUsage?
}

struct TokenUsage {
    let promptTokens: Int
    let completionTokens: Int
    let totalTokens: Int
    let estimatedCost: Decimal
}
```

### 2. Trip Planning Components

#### TripPlanningViewModel

```swift
@MainActor
class TripPlanningViewModel: ObservableObject {
    @Published var destination: String = ""
    @Published var preferences: TripPreferences = .default
    @Published var suggestedPlan: TripPlan?
    @Published var isGenerating: Bool = false
    @Published var error: Error?
    
    private let aiService: AIService
    private let travelRepository: TravelRepository
    
    func generatePlan() async {
        isGenerating = true
        defer { isGenerating = false }
        
        do {
            suggestedPlan = try await aiService.generateTripPlan(
                destination: destination,
                preferences: preferences
            )
        } catch {
            self.error = error
        }
    }
    
    func acceptPlan() async {
        guard let plan = suggestedPlan else { return }
        
        let travel = Travel(from: plan)
        try? await travelRepository.save(travel)
    }
}
```

#### TripPlan Model

```swift
struct TripPlan: Codable {
    let destination: Destination
    let duration: DateInterval
    let estimatedBudget: Budget
    let itinerary: [ItineraryDay]
    let recommendations: Recommendations
    let aiConfidence: Double
}

struct ItineraryDay: Codable {
    let date: Date
    let activities: [Activity]
    let meals: [MealSuggestion]
    let accommodation: AccommodationSuggestion?
}

struct Activity: Codable {
    let name: String
    let description: String
    let location: Location
    let duration: TimeInterval
    let estimatedCost: Decimal
    let category: ActivityCategory
}
```

### 3. Smart Photo Analysis

#### PhotoAnalysisProcessor

```swift
class PhotoAnalysisProcessor {
    private let aiProvider: AIProvider
    private let visionService: VisionService
    
    func analyzePhoto(_ image: UIImage) async throws -> PhotoAnalysis {
        // Extract EXIF data
        let exifData = extractEXIF(from: image)
        
        // Detect landmarks using Vision framework
        let landmarks = try await visionService.detectLandmarks(in: image)
        
        // Use AI for detailed analysis
        let aiAnalysis = try await aiProvider.sendRequest(
            AIRequest(
                type: .photoAnalysis,
                prompt: "Analyze this travel photo and identify landmarks, activities, and mood",
                context: ["landmarks": landmarks]
            )
        )
        
        return PhotoAnalysis(
            landmarks: landmarks,
            tags: extractTags(from: aiAnalysis),
            description: aiAnalysis.content,
            mood: detectMood(from: aiAnalysis),
            exifData: exifData
        )
    }
}

struct PhotoAnalysis {
    let landmarks: [Landmark]
    let tags: [String]
    let description: String
    let mood: PhotoMood
    let exifData: EXIFData
}
```

### 4. Expense Insights

#### ExpenseInsightsProcessor

```swift
class ExpenseInsightsProcessor {
    private let aiService: AIService
    private let expenseRepository: ExpenseRepository
    
    func generateInsights(for travel: Travel) async throws -> ExpenseInsights {
        let expenses = try await expenseRepository.fetchExpenses(for: travel)
        
        // Calculate statistics
        let stats = calculateStatistics(expenses)
        
        // Get AI insights
        let aiInsights = try await aiService.generateExpenseInsights(expenses: expenses)
        
        return ExpenseInsights(
            totalSpent: stats.total,
            categoryBreakdown: stats.byCategory,
            comparisonToAverage: aiInsights.comparison,
            savingsSuggestions: aiInsights.suggestions,
            unusualExpenses: aiInsights.anomalies,
            budgetRecommendation: aiInsights.futureRecommendation
        )
    }
}

struct ExpenseInsights {
    let totalSpent: Decimal
    let categoryBreakdown: [ExpenseCategory: Decimal]
    let comparisonToAverage: ComparisonData
    let savingsSuggestions: [SavingSuggestion]
    let unusualExpenses: [Expense]
    let budgetRecommendation: BudgetRecommendation
}
```

### 5. AI Chat Assistant

#### AIAssistantViewModel

```swift
@MainActor
class AIAssistantViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var isTyping: Bool = false
    @Published var suggestedQuestions: [String] = []
    
    private let aiService: AIService
    private let travelRepository: TravelRepository
    private var chatContext: ChatContext
    
    func sendMessage(_ text: String) async {
        // Add user message
        let userMessage = ChatMessage(role: .user, content: text)
        messages.append(userMessage)
        
        isTyping = true
        defer { isTyping = false }
        
        do {
            // Build context from user's travels
            chatContext = try await buildContext()
            
            // Get AI response
            let response = try await aiService.chatWithAssistant(
                message: text,
                context: chatContext
            )
            
            // Add assistant message
            let assistantMessage = ChatMessage(
                role: .assistant,
                content: response.content,
                attachments: response.attachments
            )
            messages.append(assistantMessage)
            
            // Update suggested questions
            suggestedQuestions = response.suggestedFollowUps
            
        } catch {
            let errorMessage = ChatMessage(
                role: .system,
                content: "Sorry, I encountered an error: \(error.localizedDescription)"
            )
            messages.append(errorMessage)
        }
    }
    
    private func buildContext() async throws -> ChatContext {
        let recentTravels = try await travelRepository.fetchRecent(limit: 5)
        return ChatContext(
            recentTravels: recentTravels,
            userPreferences: UserPreferences.current,
            conversationHistory: messages
        )
    }
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let role: MessageRole
    let content: String
    let attachments: [ChatAttachment]?
    let timestamp: Date = Date()
}

enum MessageRole {
    case user
    case assistant
    case system
}
```

---

## Data Models

### Core Data Entities

#### TravelItem (Enhanced)

```swift
@objc(TravelItem)
class TravelItem: NSManagedObject {
    @NSManaged var travelID: Int16
    @NSManaged var title: String?
    @NSManaged var travelDetail: String?
    @NSManaged var city: String?
    @NSManaged var country: String?
    @NSManaged var countryCode: String?
    @NSManaged var startDate: Date?
    @NSManaged var endDate: Date?
    @NSManaged var lastUpdateDate: Date?
    @NSManaged var imageLatitude: Double
    @NSManaged var imageLongitude: Double
    @NSManaged var tempSave: Bool
    
    // NEW: AI-related fields
    @NSManaged var aiGeneratedPlan: Data?        // Encoded TripPlan
    @NSManaged var aiSummary: String?            // AI-generated summary
    @NSManaged var aiHighlights: Data?           // Encoded highlights
    @NSManaged var aiTags: String?               // Comma-separated AI tags
    @NSManaged var aiConfidenceScore: Double     // 0.0 - 1.0
    
    // Relationships
    @NSManaged var albumItem: NSSet?
    @NSManaged var peopleItem: NSSet?
    @NSManaged var activityItem: NSSet?
    @NSManaged var journalEntries: NSSet?        // NEW
}
```

#### JournalEntry (NEW)

```swift
@objc(JournalEntry)
class JournalEntry: NSManagedObject {
    @NSManaged var entryID: UUID
    @NSManaged var content: String?
    @NSManaged var aiEnhancedContent: String?    // AI-improved version
    @NSManaged var createdDate: Date?
    @NSManaged var mood: String?                 // happy, excited, relaxed, etc.
    @NSManaged var voiceRecordingURL: String?
    @NSManaged var linkedPhotoIDs: String?       // Comma-separated IDs
    @NSManaged var linkedLocationIDs: String?
    
    @NSManaged var travel: TravelItem?
}
```

#### AIInteraction (NEW)

```swift
@objc(AIInteraction)
class AIInteraction: NSManagedObject {
    @NSManaged var interactionID: UUID
    @NSManaged var type: String                  // chat, planning, analysis, etc.
    @NSManaged var prompt: String?
    @NSManaged var response: String?
    @NSManaged var timestamp: Date?
    @NSManaged var tokensUsed: Int32
    @NSManaged var cost: Decimal
    @NSManaged var provider: String              // openai, anthropic, local
    @NSManaged var modelVersion: String
    
    @NSManaged var travel: TravelItem?
}
```

### Swift Models

#### TripPreferences

```swift
struct TripPreferences: Codable {
    var budget: BudgetRange
    var interests: [TravelInterest]
    var pace: TravelPace
    var accommodationType: AccommodationType
    var dietaryRestrictions: [DietaryRestriction]
    var travelStyle: TravelStyle
    
    static var `default`: TripPreferences {
        TripPreferences(
            budget: .moderate,
            interests: [],
            pace: .moderate,
            accommodationType: .hotel,
            dietaryRestrictions: [],
            travelStyle: .balanced
        )
    }
}

enum BudgetRange: String, Codable {
    case budget = "Budget"
    case moderate = "Moderate"
    case luxury = "Luxury"
}

enum TravelInterest: String, Codable, CaseIterable {
    case culture = "Culture & History"
    case food = "Food & Dining"
    case nature = "Nature & Outdoors"
    case adventure = "Adventure"
    case relaxation = "Relaxation"
    case shopping = "Shopping"
    case nightlife = "Nightlife"
    case photography = "Photography"
}
```

---

## Error Handling

### AI Error Types

```swift
enum AIError: LocalizedError {
    case providerUnavailable
    case rateLimitExceeded
    case invalidResponse
    case insufficientCredits
    case networkError(Error)
    case processingError(String)
    
    var errorDescription: String? {
        switch self {
        case .providerUnavailable:
            return "AI service is currently unavailable. Please try again later."
        case .rateLimitExceeded:
            return "You've reached the rate limit. Please wait a moment."
        case .invalidResponse:
            return "Received an invalid response from AI service."
        case .insufficientCredits:
            return "Insufficient AI credits. Please upgrade your plan."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .processingError(let message):
            return "Processing error: \(message)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .providerUnavailable:
            return "Check your internet connection and try again."
        case .rateLimitExceeded:
            return "Wait a few minutes before making another request."
        case .invalidResponse:
            return "Try rephrasing your request."
        case .insufficientCredits:
            return "Visit Settings to purchase more AI credits."
        case .networkError:
            return "Check your internet connection."
        case .processingError:
            return "Try again or contact support if the issue persists."
        }
    }
}
```

### Error Handling Strategy

1. **Graceful Degradation**: If AI features fail, fall back to manual entry
2. **User Feedback**: Show clear error messages with recovery suggestions
3. **Retry Logic**: Implement exponential backoff for transient errors
4. **Offline Support**: Cache AI responses for offline access
5. **Logging**: Log all errors for debugging and monitoring

---

## Testing Strategy

### Unit Tests

- ViewModel logic
- Data transformations
- AI request/response parsing
- Business logic in services

### Integration Tests

- Core Data operations
- Firebase sync
- AI provider integration
- Image processing pipeline

### UI Tests

- Critical user flows
- AI assistant interaction
- Trip planning workflow
- Photo upload and analysis

### Performance Tests

- App launch time
- List scrolling performance
- Image loading speed
- AI response time

### Accessibility Tests

- VoiceOver navigation
- Dynamic Type support
- Color contrast
- Keyboard navigation

---

## Security Considerations

### API Key Management

```swift
enum SecureStorage {
    static func storeAPIKey(_ key: String, for provider: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: provider,
            kSecValueData as String: key.data(using: .utf8)!
        ]
        SecItemAdd(query as CFDictionary, nil)
    }
    
    static func retrieveAPIKey(for provider: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: provider,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        
        guard let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
```

### Data Privacy

1. **Encryption**: Encrypt sensitive data at rest
2. **Anonymization**: Remove PII before sending to AI
3. **User Consent**: Request permission for AI features
4. **Data Retention**: Clear AI interaction history on user request
5. **Compliance**: Follow GDPR, CCPA guidelines

---

## Performance Optimization

### Image Optimization

```swift
class ImageOptimizer {
    func optimizeForStorage(_ image: UIImage) -> Data? {
        let maxDimension: CGFloat = 2048
        let resized = image.resized(maxDimension: maxDimension)
        return resized.jpegData(compressionQuality: 0.8)
    }
    
    func generateThumbnail(_ image: UIImage) -> UIImage? {
        let thumbnailSize = CGSize(width: 200, height: 200)
        return image.resized(to: thumbnailSize)
    }
}
```

### Caching Strategy

```swift
class CacheManager {
    private let imageCache = NSCache<NSString, UIImage>()
    private let aiResponseCache = NSCache<NSString, AIResponse>()
    
    func cacheImage(_ image: UIImage, forKey key: String) {
        imageCache.setObject(image, forKey: key as NSString)
    }
    
    func cachedImage(forKey key: String) -> UIImage? {
        return imageCache.object(forKey: key as NSString)
    }
    
    func cacheAIResponse(_ response: AIResponse, forKey key: String) {
        aiResponseCache.setObject(response, forKey: key as NSString)
    }
}
```

---

## Deployment Strategy

### Phased Rollout

1. **Phase 1**: Core migration (existing features in SwiftUI)
2. **Phase 2**: Basic AI features (chat assistant, photo analysis)
3. **Phase 3**: Advanced AI features (trip planning, insights)
4. **Phase 4**: Plugin system and third-party integrations

### Feature Flags

```swift
enum FeatureFlag: String {
    case aiAssistant = "ai_assistant_enabled"
    case tripPlanning = "trip_planning_enabled"
    case photoAnalysis = "photo_analysis_enabled"
    case expenseInsights = "expense_insights_enabled"
    case voiceJournal = "voice_journal_enabled"
    
    var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: rawValue)
    }
}
```

---

## Monitoring and Analytics

### Key Metrics

- AI feature usage rate
- AI response time
- AI error rate
- User satisfaction with AI features
- Token usage and costs
- Feature adoption rate

### Analytics Events

```swift
enum AnalyticsEvent {
    case aiFeatureUsed(feature: String)
    case aiResponseReceived(duration: TimeInterval)
    case aiErrorOccurred(error: AIError)
    case tripPlanGenerated(destination: String)
    case photoAnalyzed(landmarksFound: Int)
    case chatMessageSent
}
```

---

**Document Version**: 1.0  
**Last Updated**: 2025-10-08  
**Status**: Draft - Ready for Review
