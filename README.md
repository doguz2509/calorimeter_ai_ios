# Calorimeter AI - iOS App

Native iOS application for meal tracking and calorie monitoring, built with SwiftUI.

## 🚀 Features

- **Multi-Input Meal Tracking**
  - Text input with natural language parsing
  - Voice recording with automatic transcription
  - Photo capture with OCR receipt scanning
  
- **Smart Nutrition Analysis**
  - Automatic calorie calculation
  - Protein, fat, and carbohydrate tracking
  - Meal item breakdown with confidence scores

- **Profile & Goals**
  - BMR/TDEE calculator (Mifflin-St Jeor equation)
  - Personalized calorie targets
  - Activity level and goal tracking

- **Daily Reporting**
  - Today's meals overview
  - Historical meal browsing
  - Date range filtering
  - Running totals for macros

- **Multi-language Support**
  - English, Russian, Ukrainian, Hebrew, Spanish
  - Localized UI and meal parsing

## 📋 Requirements

- iOS 15.0+
- Xcode 15.0+
- Swift 5.9+

## 🏗️ Architecture

```
CalorimeterAI/
├── Models/              # Data models matching backend API
├── Services/            # API client, authentication, storage
├── ViewModels/          # MVVM view models with @Published state
├── Views/               # SwiftUI views organized by feature
│   ├── Onboarding/     # Welcome and setup screens
│   ├── MealInput/      # Text/voice/photo input screens
│   ├── Profile/        # Profile editor and calculator
│   └── Reports/        # Daily reports and history
├── Utils/              # Helpers, extensions, constants
└── Resources/          # Assets, localization files
```

## 🔧 Setup

### 1. Configure Backend URL

Edit `CalorimeterAI/Utils/Config.swift` and set your backend URL:

```swift
static let baseURL = "https://your-backend-url.com"
```

### 2. Set API Key

The app uses API key authentication. Options:

**Option A: Shared API Key (Recommended for MVP)**
```swift
// In Config.swift
static let apiKey = "your-api-key-here"
```

**Option B: User Registration (Future)**
- Implement `/auth/register` endpoint in backend
- Store user-specific API keys in Keychain

### 3. Open in Xcode

```bash
cd calorimeter_ai_ios
open CalorimeterAI.xcodeproj
```

### 4. Build and Run

- Select target device/simulator
- Press `Cmd + R` to build and run

## 🔐 Security

- API keys stored in iOS Keychain
- HTTPS required for production
- Certificate pinning recommended for production

## 🌐 Backend Integration

This app integrates with the [Calorimeter AI Backend](https://github.com/doguz2509/calorimeter_ai).

### Key Endpoints Used

- `POST /meal/parse` - Parse text meal descriptions
- `POST /speech/analyze` - Transcribe and parse voice
- `POST /receipt/analyze` - OCR and parse photos
- `POST /meal/save` - Save meals to database
- `GET /meal/user/{user_id}` - Fetch user meals
- `GET /profile/{user_id}` - Get user profile
- `POST /profile/save` - Update profile

## 📱 Screens

1. **Welcome/Onboarding** - First-time setup
2. **Main Dashboard** - Quick access to meal input modes
3. **Text Input** - Type meal description
4. **Voice Input** - Record meal description
5. **Photo Input** - Scan receipts or food photos
6. **Meal Confirmation** - Preview and edit before saving
7. **Daily Report** - Today's meals and totals
8. **History** - Browse past meals by date
9. **Profile** - Edit personal information
10. **Calculator** - Multi-step calorie calculator wizard
11. **Settings** - Language, timezone, preferences

## 🧪 Testing

```bash
# Run unit tests
xcodebuild test -scheme CalorimeterAI -destination 'platform=iOS Simulator,name=iPhone 15'

# Run UI tests
xcodebuild test -scheme CalorimeterAIUITests
```

## 📦 Dependencies

- Swift Package Manager (built-in, no CocoaPods)
- Foundation, SwiftUI, Combine (Apple frameworks)
- AVFoundation (voice recording)
- Vision (OCR capabilities)

## 🚢 Deployment

### TestFlight Beta

1. Archive app in Xcode
2. Upload to App Store Connect
3. Submit for TestFlight review
4. Share beta link with testers

### App Store Release

1. Configure app metadata in App Store Connect
2. Upload screenshots and description
3. Submit for App Store review
4. Release after approval

## 📄 License

MIT License - see [LICENSE](LICENSE) file

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📧 Contact

- **Backend Repository**: [doguz2509/calorimeter_ai](https://github.com/doguz2509/calorimeter_ai)
- **Android App**: [doguz2509/calorimeter_ai_android](https://github.com/doguz2509/calorimeter_ai_android)

## 🗺️ Roadmap

- [ ] Offline mode with local storage
- [ ] HealthKit integration
- [ ] Apple Watch companion app
- [ ] Siri Shortcuts support
- [ ] Widget for quick meal logging
- [ ] Dark mode refinements
- [ ] iPad optimization
