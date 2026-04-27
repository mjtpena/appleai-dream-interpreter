# DreamLens AI

> AI dream journal and interpreter — built for iOS with SwiftUI

## Features

- Record dreams with voice-to-text or typed entries
- GPT-4o-mini dream interpretation with psychological and symbolic analysis
- Dream pattern tracking: recurring themes, symbols, emotions
- Dream library with search and tagging
- Sleep quality correlation insights
- Full dark UI with immersive, dreamlike design
- Core Data persistence for complete dream history

## Tech Stack

| Layer | Technology |
|-------|-----------|
| **Language** | Swift 6 / SwiftUI |
| **Persistence** | Core Data |
| **AI** | OpenAI GPT-4o-mini (interpretation, pattern analysis) |
| **Subscriptions** | RevenueCat SDK 5.x |
| **Build** | xcodegen 2.44.1 |
| **CI/CD** | fastlane (beta + release lanes) |

## Setup

1. Clone the repo
2. Run `xcodegen generate --spec project.yml`
3. Open `DreamLensAI.xcodeproj` in Xcode
4. Replace `appl_placeholder_revenuecat_key` in `DreamLensAIApp.swift` with your RevenueCat API key
5. Add your OpenAI API key in the Settings tab at runtime

## Publishing

```bash
fastlane beta    # Upload to TestFlight
fastlane release # Submit to App Store
```

## Bundle ID

`com.appleai.dreamlens`

## Requirements

- iOS 17.0+
- Xcode 15+
- xcodegen (`brew install xcodegen`)
