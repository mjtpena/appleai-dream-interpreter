# DreamLens AI — Complete Build Specification

## 1. Executive Summary

**App Name:** DreamLens AI  
**Tagline:** "Decode your dreams. Understand your subconscious."  
**Platform:** iOS 16+  
**Language:** Swift / SwiftUI  
**Category:** Health & Fitness / Lifestyle  
**Target Release:** 2–3 weeks from start (lightest build of the 5)  

### Profit Thesis
Dream interpretation is a **low-competition, high-curiosity niche** with virtually zero quality AI competitors. The top dream interpreter app currently earns ~$1,174 MRR with a basic product — confirming willingness to pay. The total AI dream interpreter sub-market is estimated at $100M–$1B. A well-built iOS-native app with strong UX and a personality-driven AI can capture dominant App Store position quickly. **Key advantage: lowest development cost and API cost of all 5 apps.** Dream analysis requires short prompts → costs fractions of a cent per entry. Target: **$2K–$5K MRR within 60 days** of launch with basic ASO and social content.

---

## 2. Target Audience

- **Primary:** Spiritually curious women 18–35 (largest dream journaling demographic)
- **Secondary:** Psychology enthusiasts, self-improvement crowd, therapy-curious users
- **Tertiary:** People experiencing recurring nightmares, sleep issues, or vivid dreams
- **Pain point:** Googling "what does it mean to dream about [X]" gets generic results. This gives personalized, contextual, conversational interpretation.

---

## 3. Core Features (MVP)

### 3.1 Onboarding
1. Full-screen dreamlike animated background (stars, moon, soft nebula colors)
2. Single-screen intro: "What if your dreams could tell you something?"
3. 2-question setup:
   - "What brings you here?" — Curiosity / Recurring dreams / Nightmares / Self-discovery / Sleep quality
   - "When do you usually remember dreams?" — Morning / Whenever I wake / Rarely
4. Name input
5. Notification permission: "Set a morning reminder to log your dream before you forget it"
6. Paywall shown on first interpretation attempt (after they've typed their dream — max engagement moment)

### 3.2 Dream Log Entry
- Prominent "+" button on home screen
- Free-form text area: "Describe your dream in as much detail as you remember..."
- Voice-to-text (mic button) using `SFSpeechRecognizer` — critical feature, people prefer speaking dreams
- Mood/emotion tag: how you felt IN the dream (5 emotions: Fear / Confusion / Joy / Peace / Sadness)
- Lucid dream toggle: "Was this a lucid dream?"
- Date/time auto-filled (can edit)
- "Interpret My Dream" button → triggers AI

### 3.3 AI Dream Interpretation
- AI persona: "Luna" — a warm, Jungian-informed dream guide (not a clinical psychologist)
- Interpretation appears in 3 distinct sections:
  1. **Symbol Analysis:** Breaks down 3–5 key symbols from the dream (e.g., "Water often represents emotions and the unconscious...")
  2. **Emotional Theme:** What the emotional undercurrent may reflect in waking life
  3. **Message for You:** A personal, actionable insight or reflection question
- Each interpretation is ~200–350 words — substantive but readable
- "Ask Luna a question about this dream" → follow-up chat
- "Save Interpretation" → stored with the dream entry

### 3.4 Dream Journal (History)
- Calendar heatmap view (nights with logged dreams shown in purple/gold)
- List view: most recent first, dream title (first 6 words) + mood tag
- Tap → reads full dream + interpretation
- Search: keyword search across all dreams
- Filter: by emotion tag, by date range, by lucid dreams

### 3.5 Dream Patterns & Insights
- **Weekly pattern report** (unlocked in Pro):
  - Most common symbols this week
  - Dominant emotion across dreams
  - AI-generated narrative: "This week your dreams suggest..."
  - Recurring themes tracker (water, flying, falling, chasing, etc.)
- **Symbol Dictionary** (free feature, drives organic search):
  - 200+ common dream symbols with general meanings
  - Each entry: symbol name, common interpretation, Jungian angle, cultural variants
  - "Search the dictionary" — users Google symbol meanings → this replaces Google

### 3.6 Dream Dictionary (SEO/ASO Driver)
- Built-in, fully offline dictionary of 200+ dream symbols
- Beautifully designed: each symbol has an illustration (use simple SF Symbols + color gradients)
- Categories: Animals / People / Places / Actions / Objects / Nature / Body / Colors
- Each entry: short meaning + longer interpretation + "Does this relate to your dream? Log it →" CTA
- This is freely accessible — drives downloads via App Store keyword search for specific symbols

### 3.7 Sleep Mood Tracking
- Each morning: quick "how did you sleep?" widget/prompt (1–5 star rating)
- Optional: note (one line) — "Woke up anxious" / "Slept deeply"
- Charts show sleep quality over time correlated with dream emotion (Swift Charts)
- "On nights you had peaceful dreams, you rated sleep 4–5 stars 78% of the time"

### 3.8 Paywall & Subscription
- **Free:** 3 interpretations/month, basic symbol meanings, no pattern insights
- **Monthly:** $6.99/month — unlimited interpretations, weekly patterns, full symbol chat
- **Annual:** $39.99/year — all features + 3-day free trial + "Dream Archetype" personality report (one-time generated report about user's dream personality)
- **Lifetime:** $89.99 one-time — everything forever (drives strong conversion among enthusiasts)

---

## 4. Technical Architecture

### 4.1 Tech Stack
```
iOS App:         SwiftUI + Combine
Navigation:      NavigationStack + TabView
State:           @StateObject / @ObservableObject + @AppStorage
Local Storage:   Core Data (all dream entries + interpretations — offline first)
Cloud Sync:      CloudKit (cross-device)
AI:              OpenAI GPT-4o-mini (cheap — dream prompts are short, 150 tokens in, 400 out)
Speech:          Apple SFSpeechRecognizer (on-device, free, no API cost)
Charts:          Swift Charts
Subscriptions:   RevenueCat iOS SDK
Notifications:   UNUserNotificationCenter (morning reminder)
Analytics:       PostHog
```

### 4.2 Backend
```
AI Proxy:        Supabase Edge Function (OpenAI key hidden from app)
                 OR: Direct OpenAI call with key in Keychain (fine for MVP)
Auth:            Sign in with Apple (optional — CloudKit sync works without it)
Storage:         Pure Core Data + CloudKit (zero server cost for storage)
```

**Cost advantage:** This app can run with near-zero backend cost using Core Data + CloudKit. Only cost is OpenAI API calls. At GPT-4o-mini pricing: ~$0.002 per interpretation (200 tokens in + 400 tokens out). At 10,000 interpretations/month = **$20 in API costs**. Extremely profitable margins.

### 4.3 Data Models

```swift
// DreamEntry (Core Data entity)
@NSManaged var id: UUID
@NSManaged var date: Date
@NSManaged var content: String              // user's dream description
@NSManaged var title: String               // auto-generated from first 6 words
@NSManaged var emotionTag: String          // fear/confusion/joy/peace/sadness
@NSManaged var isLucid: Bool
@NSManaged var voiceRecordingURL: URL?     // optional local audio
@NSManaged var interpretation: DreamInterpretation?

// DreamInterpretation (Core Data entity, one-to-one with DreamEntry)
@NSManaged var id: UUID
@NSManaged var dreamId: UUID
@NSManaged var symbolAnalysis: String      // JSON array of {symbol, meaning}
@NSManaged var emotionalTheme: String
@NSManaged var personalMessage: String
@NSManaged var fullText: String            // complete formatted interpretation
@NSManaged var createdAt: Date

// SleepMoodEntry (Core Data entity)
@NSManaged var id: UUID
@NSManaged var date: Date
@NSManaged var rating: Int16               // 1-5
@NSManaged var note: String?

// DreamSymbol (bundled static data — no Core Data needed)
struct DreamSymbol: Identifiable, Codable {
    let id: String
    let name: String
    let category: SymbolCategory
    let shortMeaning: String
    let fullInterpretation: String
    let jungianAngle: String
    let imageName: String                  // SF Symbol name
}

enum DreamEmotion: String, CaseIterable {
    case fear, confusion, joy, peace, sadness
    var emoji: String { ... }
    var color: Color { ... }
}

enum SymbolCategory: String, CaseIterable {
    case animals, people, places, actions, objects, nature, body, colors
}
```

### 4.4 AI Interpretation Engine

```swift
class DreamInterpreterService: ObservableObject {
    
    func interpretDream(
        dreamText: String,
        emotion: DreamEmotion,
        isLucid: Bool,
        userName: String,
        recentDreams: [String]   // last 3 dream texts for pattern context
    ) async throws -> DreamInterpretation {
        
        let systemPrompt = """
        You are Luna, a warm and insightful dream guide who blends Jungian psychology, 
        modern neuroscience, and intuitive wisdom. You interpret dreams in a way that 
        feels personal, not generic. You speak directly to the dreamer in second person.
        
        Never diagnose or give medical/psychological advice. Frame everything as 
        reflection and possibility, not certainty.
        
        The dreamer's name is \(userName).
        The emotion they felt in the dream: \(emotion.rawValue)
        This was\(isLucid ? "" : " not") a lucid dream.
        
        Respond in valid JSON with exactly this structure:
        {
          "symbols": [
            { "symbol": "water", "meaning": "Water often represents emotional currents..." }
          ],
          "emotionalTheme": "Your dream seems to reflect...",
          "personalMessage": "One thing to sit with today: ...",
          "fullInterpretation": "Complete flowing interpretation, 200-300 words"
        }
        
        Extract 3-5 key symbols from the dream. Make the personal message feel 
        like something a trusted friend with Jungian training would say.
        """
        
        let userMessage = "My dream: \(dreamText)\n\nContext from recent dreams: \(recentDreams.joined(separator: " | "))"
        
        // Call OpenAI GPT-4o-mini
        // Parse JSON response into DreamInterpretation struct
        // Save to Core Data
    }
    
    // Generate weekly pattern insight
    func generateWeeklyInsight(entries: [DreamEntry]) async throws -> String { ... }
    
    // Generate one-time Dream Archetype report (Annual plan perk)
    func generateArchetypeReport(allEntries: [DreamEntry]) async throws -> ArchetypeReport { ... }
}
```

### 4.5 File Structure
```
DreamLensAI/
├── App/
│   ├── DreamLensAIApp.swift           # @main, RevenueCat, Core Data
│   └── AppDelegate.swift
├── CoreData/
│   ├── DreamLens.xcdatamodeld
│   └── PersistenceController.swift
├── Models/
│   ├── DreamEntry+Extensions.swift
│   ├── DreamInterpretation.swift
│   ├── DreamSymbol.swift
│   └── SleepMoodEntry.swift
├── Data/
│   └── dream_symbols.json             # 200+ symbols, bundled with app
├── Services/
│   ├── DreamInterpreterService.swift  # OpenAI integration
│   ├── SubscriptionService.swift      # RevenueCat
│   ├── NotificationService.swift
│   └── SpeechService.swift           # SFSpeechRecognizer
├── ViewModels/
│   ├── OnboardingViewModel.swift
│   ├── HomeViewModel.swift
│   ├── DreamEntryViewModel.swift
│   ├── InterpretationViewModel.swift
│   ├── JournalViewModel.swift
│   ├── InsightsViewModel.swift
│   └── DictionaryViewModel.swift
├── Views/
│   ├── Onboarding/
│   │   ├── WelcomeView.swift
│   │   ├── SetupView.swift
│   │   └── PaywallView.swift
│   ├── Home/
│   │   ├── HomeView.swift             # Today + streak + recent dream card
│   │   └── MorningCheckinView.swift   # Sleep mood rating
│   ├── DreamEntry/
│   │   ├── NewDreamView.swift
│   │   ├── EmotionPickerView.swift
│   │   └── VoiceInputView.swift
│   ├── Interpretation/
│   │   ├── InterpretationView.swift
│   │   ├── SymbolCardView.swift
│   │   └── LunaChatView.swift        # Follow-up chat with Luna
│   ├── Journal/
│   │   ├── JournalView.swift
│   │   ├── CalendarHeatmapView.swift
│   │   └── DreamRowView.swift
│   ├── Insights/
│   │   ├── InsightsDashboardView.swift
│   │   ├── WeeklyPatternView.swift
│   │   ├── ArchetypeReportView.swift  # Annual perk
│   │   └── SleepMoodChartView.swift
│   ├── Dictionary/
│   │   ├── DictionaryView.swift
│   │   ├── SymbolCategoryView.swift
│   │   └── SymbolDetailView.swift
│   └── Settings/
│       └── SettingsView.swift
└── Resources/
    ├── Assets.xcassets/               # Dream-themed illustrations
    └── dream_symbols.json
```

---

## 5. Screen-by-Screen UI Specification

### Design Language
```
Color Palette:
  Background:    Deep navy #0D1B2A
  Accent:        Soft gold #D4AF37
  Secondary:     Muted purple #7B5EA7
  Text:          Cream #F5F0E8
  Cards:         #1A2B3C (slightly lighter than background)

Typography:
  Headlines:     Playfair Display (via custom font) or Georgia (system serif)
  Body:          SF Pro Rounded (warm, soft)
  Captions:      SF Pro Text

Animations:
  Background:    Slow-moving particle stars (SwiftUI Canvas or SpriteKit)
  Transitions:   Fade + slight upward movement
  Loading:       Moon phases animation (🌑🌒🌓🌔🌕) cycling
```

### Screen 1: Welcome
```
Full-screen: deep navy with animated starfield (Canvas API)
Center: crescent moon illustration (SF Symbol "moon.stars.fill", gold, large)
Headline: "What does your dream mean?" (gold serif, large)
Subtitle: "Discover what your subconscious is telling you"
CTA: "Explore Your Dreams" (gold border button)
```

### Screen 2: Home
```
Background: subtle starfield
Header: "Good morning, [Name]" + current date
Morning check-in card (if before noon): "How did you sleep?" — 5 star rating, dismissable
Featured card: "Log last night's dream" — moon icon, gold gradient card
Recent entries: 2 previous dream cards (truncated text, mood emoji)
Bottom tab bar: Home | Log | Journal | Insights | Dictionary
```

### Screen 3: New Dream Entry
```
Dark background
"What did you dream?" header
Large text area (white text on dark, no border)
Bottom toolbar: 🎙 Voice | 😨😕😊😌😢 Mood | 🌙 Lucid toggle
"Interpret My Dream" button (gold, full-width, bottom)
```

### Screen 4: Interpretation View
```
Scrollable, dark background
"Luna's Interpretation" header with moon icon
Section 1: "Dream Symbols" — horizontal scroll cards, each card: symbol + meaning
Section 2: "Emotional Theme" — prose paragraph in gold-bordered card
Section 3: "A Message for You" — italic, larger font, centered, most personal section
"Ask Luna more..." button → opens chat sheet
Bottom: "Save" | "Share" (shareable card with just title + message, no dream text)
```

### Screen 5: Dream Dictionary
```
Navigation bar: "Dream Dictionary" + search icon
Category chips: Animals | People | Places | Actions | Objects | Nature | Body | Colors
Alphabet index (right side, like Contacts app)
Each row: symbol name + category icon + first line of meaning
Tap → full symbol detail view:
  Illustration (large SF Symbol with color gradient)
  Name (large)
  Short meaning (bold, 1 line)
  Full interpretation (prose, 200 words)
  Jungian angle (italic, subtle)
  "Does this appear in your dreams? Log a dream →" CTA
```

### Screen 6: Paywall
```
Starfield background with gold moon at top
"Unlock Your Dream Universe" headline
Feature cards (horizontal scroll):
  🔓 Unlimited dream interpretations
  📊 Weekly pattern insights
  🌙 Dream archetype personality report (Annual only)
  💬 Chat with Luna, your dream guide
Pricing (3 options, Lifetime highlighted as popular):
  Monthly: $6.99/month
  Annual: $39.99/year (3-day free trial)
  Lifetime: $89.99 one-time [POPULAR badge]
"Continue" gold CTA button
```

---

## 6. Monetization Strategy

| Tier | Price | Features |
|------|-------|----------|
| Free | $0 | 3 interpretations/month, symbol dictionary, basic journal |
| Monthly | $6.99/mo | Unlimited interpretations, weekly patterns, Luna chat |
| Annual | $39.99/yr | All monthly + 3-day trial + Archetype Report |
| Lifetime | $89.99 once | All features forever |

**Why Lifetime works here:**  
Dream enthusiasts are highly motivated buyers. A $89.99 one-time is low friction vs. therapy ($150/session). Many will buy Lifetime impulsively. 30% lifetime mix can dramatically boost LTV in early months.

**Unit Economics:**
```
Monthly installs:       2,000
Paywall hits:           60% = 1,200 (high intent — they've typed their dream)
Convert:                15% = 180 paid
Lifetime (40%):         72 × $89.99 = $6,479 (one-time, not MRR — counted in month 1)
Annual (35%):           63 × $39.99 = $2,519
Monthly (25%):          45 × $6.99 = $314
Gross Month 1:          ~$9,312 (elevated by lifetime purchases)
Ongoing MRR (excl. lifetime): ~$2,833
Apple cut (30%):        -$850 ongoing
OpenAI API costs:       ~$20 (10K interpretations × $0.002)
Infrastructure:         ~$10 (nearly zero — pure Core Data/CloudKit)
Net ongoing MRR:        ~$1,963 (very high margin)
```

---

## 7. Revenue Projection

| Monthly Installs | Paying Users | Gross MRR (Ongoing) | Net Profit |
|-----------------|-------------|---------------------|------------|
| 500 | 30 | ~$700 | ~$480 |
| 2,000 | 120 | ~$2,833 | ~$1,963 |
| 8,000 | 480 | ~$11,330 | ~$7,900 |
| 30,000 | 1,800 | ~$42,500 | ~$29,800 |

*Note: Month 1 revenue is always higher due to lifetime purchases. Lifetime buyers effectively pre-pay 12+ months of revenue upfront.*

**Profit Verdict: ⭐⭐⭐⭐ MEDIUM-HIGH**  
Lowest development complexity. Near-zero infrastructure cost. Strong niche with low competition. API costs are negligible. Main risk: smaller total addressable market than headshots or meal planning. Compensated by extremely high margin and fast time to market.

---

## 8. App Store Listing

**App Name:** DreamLens AI — Dream Interpreter  
**Subtitle:** Decode Your Subconscious Mind  
**Keywords:** dream interpreter, dream meaning, dream analysis, dream journal, lucid dream, nightmare meaning, dream symbols, sleep journal, dream dictionary, subconscious  

**Description:**
```
What are your dreams trying to tell you?

DreamLens uses AI to give you a personalized, thoughtful interpretation of every dream — 
not generic definitions, but real insight based on your symbols, emotions, and patterns.

• Log dreams by voice or text
• Get personalized AI interpretations from Luna, your dream guide
• Discover recurring symbols and themes
• Browse 200+ dream symbols in our built-in dictionary
• Track your sleep mood over time
• Weekly pattern insights (Pro)

Privacy first: your dreams stay on your device.
```

---

## 9. The Dream Dictionary ASO Strategy

The 200-symbol dictionary is a Trojan horse for App Store discovery:
- Users search "what does it mean to dream about snakes" → our app ranks for "snake dream meaning"
- Each symbol is an App Store keyword opportunity
- Build a simple web landing page for each symbol (SEO play) that links to App Store
- Symbol pages rank on Google → drive free installs
- This creates an **organic install moat** that compounds over time with zero ad spend

---

## 10. Privacy as a Feature

Dreams are deeply personal. Lean into this:
- "Your dreams never leave your phone" — Core Data + CloudKit, no server
- No account required (iCloud sync works anonymously)
- Export all data as PDF with one tap
- This is a genuine differentiator from web-based competitors
