# StoryBuddy MVP Setup Guide

This guide will help you set up and build the StoryBuddy iOS app.

## Prerequisites

- macOS with Xcode 13.0 or later
- iOS 15.0+ device or simulator
- Apple Developer account
- OpenAI API key (for GPT-4 and DALL-E)
- OR Stability AI API key (for Stable Diffusion)

## Project Structure

The project is organized as follows:

```
StoryBuddy/
├── App/                          # Main app files
│   ├── StoryBuddyApp.swift       # App entry point
│   └── ContentView.swift         # Main content view
├── Models/                       # Data models
│   ├── Story.swift               # Story model
│   ├── Section.swift             # Section model
│   ├── Card.swift                # Card model (with predefined questions)
│   ├── Response.swift            # Response model
│   └── CoreDataManager.swift     # Persistence layer
├── Services/                     # Business logic
│   ├── VoiceService.swift        # Speech-to-text
│   ├── TTSService.swift          # Text-to-speech
│   ├── AIService.swift           # GPT-4 integration
│   ├── ImageGenerationService.swift  # Image generation
│   └── PDFService.swift          # PDF export
├── ViewModels/                   # State management
│   └── StoryViewModel.swift      # Main view model
├── Views/                        # UI components
│   ├── Cards/                    # Card views
│   ├── Components/               # Reusable components
│   ├── Drawing/                  # Drawing canvas
│   ├── Onboarding/               # First-time user flow
│   └── Story/                    # Story viewer
└── Resources/                    # Assets and config
    └── Info.plist
```

## Setup Instructions

### 1. Create Xcode Project

Since this is a command-line generated structure, you need to create an Xcode project:

1. Open Xcode
2. File > New > Project
3. Choose "iOS" > "App"
4. Product Name: **StoryBuddy**
5. Interface: **SwiftUI**
6. Language: **Swift**
7. Organization Identifier: `com.storybuddy` (or your own)
8. Leave "Use Core Data" **unchecked** (we have custom implementation)
9. Click "Next" and save to this directory

### 2. Add Files to Xcode Project

After creating the project, add all the Swift files to your Xcode project:

1. In Xcode, right-click on the project in the navigator
2. Choose "Add Files to StoryBuddy..."
3. Select all folders (App, Models, Services, ViewModels, Views)
4. Ensure "Copy items if needed" is **unchecked**
5. Ensure "Create groups" is selected
6. Click "Add"

### 3. Configure API Keys

1. Copy the config template:
   ```bash
   cp Config.template.xcconfig Config.xcconfig
   ```

2. Edit `Config.xcconfig` and add your API keys:
   ```
   OPENAI_API_KEY = sk-your-actual-openai-key-here
   IMAGE_API_KEY = sk-your-actual-key-here
   IMAGE_PROVIDER = dalle
   ```

3. In Xcode:
   - Select your project in the navigator
   - Select the StoryBuddy target
   - Go to "Build Settings" tab
   - Under "+" click "Add User-Defined Setting"
   - Add the keys from Config.xcconfig

### 4. Set Environment Variables

Since we're loading API keys from environment variables:

1. In Xcode, go to Product > Scheme > Edit Scheme
2. Select "Run" on the left
3. Go to "Arguments" tab
4. Under "Environment Variables" add:
   - Name: `OPENAI_API_KEY`, Value: `your-key-here`
   - Name: `IMAGE_API_KEY`, Value: `your-key-here`

### 5. Configure Info.plist

The `Info.plist` is already configured with necessary permissions:
- Speech recognition
- Microphone access
- Photo library access

Verify these are in your project's Info.plist.

### 6. Create Core Data Model (Optional)

The app uses a custom CoreData implementation. To create the data model:

1. In Xcode: File > New > File
2. Choose "Data Model"
3. Name it "StoryBuddy"
4. Add entity "StoryEntity" with attributes:
   - `id`: String
   - `title`: String (Optional)
   - `authorName`: String (Optional)
   - `createdAt`: Date
   - `lastModifiedAt`: Date
   - `isComplete`: Boolean
   - `completedAt`: Date (Optional)
   - `storyData`: Binary Data

Note: The app will work without this, but persistence won't function properly.

### 7. Build and Run

1. Select your target device (iPhone 12 or later recommended)
2. Press Cmd+R or click the Play button
3. Grant permissions when prompted:
   - Speech recognition
   - Microphone access

## Testing Without API Keys

For testing the UI without API functionality:

1. Comment out the AI service configuration in `StoryBuddyApp.swift`
2. The app will work with voice input, drawing, and story compilation
3. AI features (image generation, follow-ups) will be disabled

## Troubleshooting

### Speech Recognition Not Working

- Check that microphone permissions are granted in Settings > Privacy > Microphone
- Ensure speech recognition is enabled in Settings > Privacy > Speech Recognition

### Build Errors

- Clean build folder: Cmd+Shift+K
- Delete derived data: Xcode > Preferences > Locations > Derived Data > Delete
- Restart Xcode

### API Errors

- Verify your OpenAI API key is valid and has credits
- Check that you have access to GPT-4 and DALL-E APIs
- Monitor your API usage in the OpenAI dashboard

### Drawing Canvas Issues

- Ensure you're testing on an actual device or using Apple Pencil in simulator
- Drawing works with finger/mouse but is optimized for Apple Pencil

## Next Steps

After setup:

1. **Test the onboarding flow** - First launch should show onboarding
2. **Create a test story** - Go through all 5 sections
3. **Test voice input** - Ensure microphone permissions work
4. **Test drawing** - Try drawing a character
5. **Export PDF** - Complete a story and export

## Production Considerations

Before deploying:

1. **Security**: Never commit API keys to version control
2. **Key Management**: Use secure key storage (Keychain, environment variables)
3. **Error Handling**: Add user-friendly error messages
4. **Loading States**: Add loading indicators for API calls
5. **Offline Mode**: Handle network failures gracefully
6. **Testing**: Run through all user flows on physical devices
7. **App Store**: Prepare screenshots, description, and privacy policy
8. **COPPA Compliance**: Add parental consent if targeting users under 13

## MVP Limitations

This MVP includes:
- ✅ All 5 story sections with predefined cards
- ✅ Voice input and text-to-speech
- ✅ Drawing canvas
- ✅ PDF export
- ✅ Auto-save and resume
- ✅ Single story at a time

Not included in MVP (planned for v2.0):
- ❌ Multiple story library
- ❌ AI image enhancement (UI ready, needs testing)
- ❌ Dynamic card generation
- ❌ Engagement detection
- ❌ Story revision tools
- ❌ Social features
- ❌ Cloud sync

## Support

For issues or questions:
- Check the main README.md
- Review the MVP specification document
- Check code comments in Swift files

## API Cost Estimates

Approximate costs per story completion:
- GPT-4 API: ~$0.10-0.50 per story (for follow-ups)
- DALL-E 3: ~$0.04-0.12 per image (1-3 images per story)
- Total: ~$0.20-1.00 per completed story

Monitor your usage in the OpenAI dashboard.

---

**Ready to build!** Open the project in Xcode and start creating stories! 🎉
