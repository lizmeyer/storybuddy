# StoryBuddy Architecture

This document explains how StoryBuddy is architected and how the components work together.

## Architecture Overview

StoryBuddy follows a modern iOS architecture using:
- **SwiftUI** for declarative UI
- **MVVM** (Model-View-ViewModel) pattern
- **Combine** for reactive state management
- **Native iOS frameworks** for core functionality
- **RESTful APIs** for AI services

## Core Architecture Layers

```
┌─────────────────────────────────────┐
│            Views (SwiftUI)           │
│   ┌─────────────────────────────┐   │
│   │ ContentView, CardView, etc. │   │
│   └─────────────────────────────┘   │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│          ViewModels                  │
│   ┌──────────────────────────────┐  │
│   │     StoryViewModel           │  │
│   │  (Business Logic & State)    │  │
│   └──────────────────────────────┘  │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│           Services                   │
│  ┌────────────┬────────────────┐    │
│  │ VoiceService│ AIService      │    │
│  │ TTSService  │ ImageService   │    │
│  │ PDFService  │ CoreDataMgr    │    │
│  └────────────┴────────────────┘    │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│            Models                    │
│  ┌────────────────────────────────┐ │
│  │  Story → Section → Card        │ │
│  │          ↓                     │ │
│  │       Response                 │ │
│  └────────────────────────────────┘ │
└─────────────────────────────────────┘
```

## Data Flow

### 1. Story Creation Flow

```
User launches app
    ↓
StoryViewModel.loadOrCreateStory()
    ↓
Check CoreDataManager for existing story
    ↓
If none: Story.createNew()
    ↓
Creates 5 sections with predefined cards
    ↓
Display first card in ContentView
```

### 2. Card Interaction Flow

```
User sees CardView
    ↓
TTS reads question aloud
    ↓
User taps voice button
    ↓
VoiceService.startRecording()
    ↓
Speech-to-text transcription
    ↓
User reviews and confirms
    ↓
StoryViewModel.saveResponse()
    ↓
CoreDataManager.saveStory()
    ↓
Move to next card
```

### 3. Drawing Flow

```
User taps "Draw" button
    ↓
Present DrawingCanvasView
    ↓
PencilKit canvas for drawing
    ↓
User completes drawing
    ↓
Convert PKDrawing to UIImage
    ↓
(Optional) ImageGenerationService.enhanceDrawing()
    ↓
User selects version
    ↓
CoreDataManager.saveImage()
    ↓
Save response with image path
```

### 4. Story Completion Flow

```
User completes all cards in section
    ↓
Section.isComplete = true
    ↓
Show celebration animation
    ↓
Move to next section
    ↓
Repeat until all sections complete
    ↓
Story.isComplete = true
    ↓
Display StoryViewerView
    ↓
User can export PDF or start new story
```

## Key Components

### Models

#### Story
- **Purpose**: Top-level container for entire story
- **Contains**: 5 sections (Character, Setting, Beginning, Obstacles, Ending)
- **Responsibilities**:
  - Track overall completion
  - Compile narrative from all responses
  - Calculate progress
  - Manage metadata (title, author, timestamps)

#### Section
- **Purpose**: Represents one of 5 story sections
- **Contains**: Array of Cards and Responses
- **Responsibilities**:
  - Track section completion
  - Manage card progression
  - Store all responses for the section

#### Card
- **Purpose**: Individual question/prompt
- **Types**: Text, Drawing, Choice
- **Contains**: Question text, follow-up prompts, drawing prompts
- **Factory Methods**: Predefined cards for each section

#### Response
- **Purpose**: User's answer to a card
- **Contains**: Text content, image paths, metadata
- **Tracks**: Input method (voice/typing/drawing), completion status

### Services

#### VoiceService
- **Framework**: iOS Speech Framework
- **Responsibilities**:
  - Request microphone and speech permissions
  - Real-time speech-to-text
  - Handle audio session management
  - Error handling and authorization

#### TTSService
- **Framework**: AVSpeechSynthesizer
- **Responsibilities**:
  - Text-to-speech for questions
  - Voice selection and configuration
  - Playback control (play, pause, stop)
  - Creative Companion voice persona

#### AIService
- **API**: OpenAI GPT-4
- **Responsibilities**:
  - Generate dynamic follow-up questions
  - Enhance story narrative
  - Validate story coherence
  - Enhance drawing descriptions for image generation

#### ImageGenerationService
- **APIs**: DALL-E 3 or Stable Diffusion
- **Responsibilities**:
  - Generate images from text descriptions
  - Enhance kid's drawings
  - Image-to-image transformation
  - Support multiple providers

#### PDFService
- **Framework**: PDFKit
- **Responsibilities**:
  - Generate PDF from completed story
  - Layout title page and content
  - Insert illustrations
  - Export and share functionality

#### CoreDataManager
- **Framework**: CoreData
- **Responsibilities**:
  - Local persistence of Story objects
  - Image file management
  - Single story storage (MVP)
  - Auto-save functionality

### ViewModels

#### StoryViewModel
- **Pattern**: MVVM
- **Responsibilities**:
  - Central state management
  - Coordinate between views and services
  - Handle navigation logic
  - Manage current card/section
  - Trigger AI operations
  - Save/load stories

### Views

#### ContentView
- **Purpose**: Root view and navigation
- **Responsibilities**:
  - Route to appropriate screen
  - Display progress bar
  - Handle celebrations
  - Navigation controls

#### CardView
- **Purpose**: Display individual card
- **Responsibilities**:
  - Show question
  - Voice/text input interface
  - Drawing prompt
  - Auto-play question audio
  - Response validation

#### DrawingCanvasView
- **Purpose**: Drawing interface
- **Framework**: PencilKit
- **Responsibilities**:
  - Drawing canvas
  - Tool selection
  - Save/clear/undo
  - Enhancement flow

#### StoryViewerView
- **Purpose**: Display completed story
- **Responsibilities**:
  - Scrollable story view
  - Show all sections and responses
  - Insert illustrations
  - Read-aloud functionality
  - PDF export

## State Management

### Published Properties

StoryViewModel uses `@Published` properties to notify views of changes:

```swift
@Published var currentStory: Story?
@Published var currentSection: Section?
@Published var currentCard: Card?
@Published var isLoading: Bool
@Published var errorMessage: String?
@Published var showCelebration: Bool
```

### Data Persistence

Auto-save strategy:
1. Every card completion triggers save
2. CoreDataManager encodes Story to JSON
3. JSON stored in CoreData entity
4. Images saved separately as files
5. On app launch, load latest story

## API Integration

### OpenAI GPT-4

**Endpoints Used:**
- `/v1/chat/completions` - For follow-ups and story enhancement

**Request Flow:**
```swift
async throws -> String
```

**Error Handling:**
- Network failures
- API rate limits
- Invalid responses
- API key issues

### Image Generation

**DALL-E 3:**
- `/v1/images/generations` - Text to image
- `/v1/images/variations` - Drawing enhancement

**Stable Diffusion:**
- `/v1/generation/.../text-to-image`
- `/v1/generation/.../image-to-image`

## Performance Optimizations

### Target Performance
- Card load: <200ms
- Voice start: <500ms
- Drawing save: <1s
- Image gen: <30s (with loading indicator)
- PDF export: <5s
- App launch: <2s

### Strategies
1. **Lazy Loading**: Load cards as needed
2. **Async Operations**: All AI calls are async
3. **Image Compression**: JPEG at 80% quality
4. **Auto-save**: Background save doesn't block UI
5. **Local Storage**: No network for core features

## Error Handling

### Graceful Degradation
1. **Voice fails** → Fall back to typing
2. **AI unavailable** → Skip follow-ups, use static prompts
3. **Image gen fails** → Keep original drawing
4. **PDF export fails** → Retry with simpler layout

### User-Facing Errors
- Clear, friendly error messages
- Suggestions for resolution
- Never expose technical details
- Always provide alternative action

## Security & Privacy

### Data Storage
- **Local only** (MVP): No cloud sync
- **CoreData**: Encrypted on device
- **Images**: Stored in app's document directory
- **No analytics**: No usage tracking in MVP

### API Keys
- **Never in code**: Use environment variables
- **Config ignored**: .gitignore includes Config.xcconfig
- **User data**: Never sent to third parties except OpenAI

### Privacy Compliance
- **COPPA**: Parental consent required for <13
- **Permissions**: Clear purpose strings in Info.plist
- **Data retention**: User controls all data
- **Deletion**: Easy story deletion

## Testing Strategy

### Unit Tests (Planned)
- Model logic (Story, Section, Card)
- Service methods
- ViewModel state management

### Integration Tests (Planned)
- Voice → Text flow
- Drawing → Image flow
- Story → PDF flow

### UI Tests (Planned)
- Complete story creation flow
- Navigation between cards
- Error states

### Manual Testing Checklist
- [ ] Voice input and permissions
- [ ] Text input fallback
- [ ] Drawing with PencilKit
- [ ] PDF export and sharing
- [ ] Auto-save and resume
- [ ] Celebration animations
- [ ] All 5 sections complete
- [ ] Error handling

## Extension Points

### Future Enhancements

1. **Multiple Stories**
   - Add story library view
   - Update CoreDataManager for multiple stories
   - Add story selection UI

2. **Cloud Sync**
   - Add CloudKit integration
   - Sync stories across devices
   - Account management

3. **Adaptive Prompts**
   - Track engagement metrics
   - Use GPT-4 to adapt difficulty
   - Personalized follow-ups

4. **Collaboration**
   - Multi-user stories
   - Real-time sync
   - Sharing features

5. **Monetization**
   - In-app purchases
   - Premium features
   - Print-on-demand

## Dependencies

### Native iOS Frameworks
- **SwiftUI**: UI framework
- **Speech**: Speech recognition
- **AVFoundation**: Audio and TTS
- **PencilKit**: Drawing
- **PDFKit**: PDF generation
- **CoreData**: Persistence

### External APIs
- **OpenAI**: GPT-4, DALL-E
- **Stability AI**: (Alternative) Stable Diffusion

### No Third-Party Libraries
MVP uses only native iOS frameworks to minimize dependencies and app size.

## Build Configuration

### Debug
- Verbose logging
- API call debugging
- Mock data options

### Release
- Optimized performance
- No logging
- Production API keys

---

This architecture supports the MVP scope while being extensible for future features. The clean separation of concerns makes it easy to test, maintain, and enhance.
