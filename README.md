# StoryBuddy MVP

An iOS app that guides children ages 6-12 through creating complete stories using voice-first interaction, card-based interface, and AI enhancement.

## Product Overview

StoryBuddy helps kids create real, complete stories by:
- **Card-based interface**: Swipeable questions that guide the creative process
- **Voice-first interaction**: Kids can speak or type their answers
- **Creative Companion**: A warm, supportive persona that guides (not teaches)
- **Drawing with AI**: Optional drawing with AI enhancement
- **Complete stories**: Real beginning-to-end narratives with PDF export

## Technical Stack

- **Platform**: iOS 15.0+
- **Framework**: SwiftUI
- **Storage**: CoreData (local only)
- **Voice**: iOS Speech Framework & AVSpeechSynthesizer
- **Drawing**: PencilKit
- **PDF**: PDFKit
- **AI Services**:
  - GPT-4 API for dynamic follow-ups
  - Stable Diffusion/Midjourney for image generation

## Project Structure

```
StoryBuddy/
├── App/
│   ├── StoryBuddyApp.swift          # Main app entry point
│   └── ContentView.swift             # Root view
├── Models/
│   ├── Story.swift                   # Story data model
│   ├── Section.swift                 # Story section model
│   ├── Card.swift                    # Card model
│   ├── Response.swift                # User response model
│   └── CoreDataManager.swift         # CoreData persistence
├── Views/
│   ├── Onboarding/
│   │   └── OnboardingView.swift
│   ├── Cards/
│   │   ├── CardView.swift            # Individual card
│   │   ├── CardNavigationView.swift  # Card swipe navigation
│   │   └── ProgressView.swift        # Progress indicator
│   ├── Sections/
│   │   ├── CharacterSectionView.swift
│   │   ├── SettingSectionView.swift
│   │   ├── BeginningSectionView.swift
│   │   ├── ObstaclesSectionView.swift
│   │   └── EndingSectionView.swift
│   ├── Drawing/
│   │   ├── DrawingCanvasView.swift   # PencilKit canvas
│   │   └── DrawingEnhancementView.swift
│   ├── Story/
│   │   ├── StoryViewerView.swift     # Read completed story
│   │   └── StoryExportView.swift     # PDF export
│   └── Components/
│       ├── VoiceInputButton.swift
│       ├── AudioPlayerButton.swift
│       └── CelebrationView.swift
├── Services/
│   ├── VoiceService.swift            # Speech-to-text
│   ├── TTSService.swift              # Text-to-speech
│   ├── AIService.swift               # GPT-4 integration
│   ├── ImageGenerationService.swift  # AI image enhancement
│   └── PDFService.swift              # PDF generation
├── ViewModels/
│   ├── StoryViewModel.swift
│   ├── CardViewModel.swift
│   └── DrawingViewModel.swift
└── Resources/
    ├── Assets.xcassets
    └── Info.plist
```

## Story Structure (5 Sections)

### 1. Character Development (5-8 cards)
- Character name
- Type of character
- What they want/goal
- What they fear
- Key personality trait
- Optional: Drawing prompt

### 2. Setting (4-6 cards)
- Where story takes place
- What makes this place special
- Time period/context
- What can happen here
- Optional: Drawing prompt

### 3. Beginning (3-5 cards)
- Normal day/world before change
- Inciting incident
- First reaction to the change

### 4. Obstacles (3-5 cards)
- First major challenge
- Second major challenge
- Optional third challenge
- How challenges escalate

### 5. Ending (3-4 cards)
- The big moment/climax
- How it resolves
- What changed

**Total**: 20-30 cards for complete story

## Features

### Core Interactions
- ✅ Voice input (tap-to-speak)
- ✅ Text-to-speech for questions
- ✅ Card swipe navigation
- ✅ Auto-save on completion
- ✅ Progress tracking

### Drawing
- ✅ Simple drawing tools (PencilKit)
- ✅ AI enhancement option
- ✅ Describe instead of drawing
- ✅ Keep original or enhanced

### Story Output
- ✅ Story compilation from all answers
- ✅ Illustrations inserted at key points
- ✅ PDF export
- ✅ Share via iOS share sheet
- ✅ Read-aloud option

### Save & Resume
- ✅ Auto-save every card
- ✅ Resume where left off
- ✅ Local storage only
- ✅ Single story at a time

## Performance Targets
- Card load time: <200ms
- Voice recognition start: <500ms
- Drawing save: <1s
- Image generation: <30s
- PDF export: <5s
- App launch: <2s

## Development Timeline (8 Weeks)

- **Week 1-2**: Core card system + Character section
- **Week 3-4**: All 5 sections + dynamic follow-ups
- **Week 5-6**: Drawing + AI enhancement
- **Week 7**: Story output + PDF export
- **Week 8**: Polish + beta testing

## Setup Instructions

### Prerequisites
- Xcode 13.0+
- iOS 15.0+ device or simulator
- Apple Developer account
- API keys for:
  - OpenAI GPT-4
  - Image generation service (Stable Diffusion or Midjourney)

### Installation

1. Clone the repository
2. Open `StoryBuddy.xcodeproj` in Xcode
3. Add your API keys to `Config.xcconfig`
4. Build and run on simulator or device

### Environment Variables

Create a `Config.xcconfig` file:
```
OPENAI_API_KEY = your_openai_key_here
IMAGE_API_KEY = your_image_api_key_here
```

## Privacy & Compliance

- **COPPA compliance**: TBD
- **Data storage**: Local only, no cloud sync in MVP
- **Parental consent**: Required for <13
- **No social features**: No sharing within app
- **No accounts**: No user registration required

## Launch Criteria

Before public launch:
- ✅ 20+ kid beta tests completed
- ✅ 60%+ beta completion rate
- ✅ No critical bugs
- ✅ All 5 sections fully functional
- ✅ PDF export working reliably
- ✅ Voice input <5% error rate
- ✅ iOS review guidelines compliance

## Success Metrics

### Quantitative
- 40%+ complete full story
- 70%+ complete at least 1 section
- 60%+ return for session 2
- 60%+ use voice input primarily
- 80%+ export final story

### Qualitative
- "I made a real story!"
- "That was fun!"
- Kid feels proud of output
- Parent: "My kid stayed engaged"

## Post-MVP Roadmap

### v1.1-1.3
- Multiple illustration styles
- Story library
- Section jumping
- Basic revision/editing

### v2.0-2.5
- Engagement detection
- Parent dashboard
- Story sharing features
- Multiple languages
- Android version

### v3.0+
- Collaborative storytelling
- Community features
- Print-on-demand books
- Audio narration with voices

## License

TBD

## Support

TBD
