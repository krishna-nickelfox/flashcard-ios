# Setup Instructions for FlashCard Demo

## Files Created ✅

1. **UIColor+Hex.swift** - Hex color extension (replaces FLUtilities)
2. **Delay.swift** - Utility function for delayed execution
3. **FlashCardViewWrapper.swift** - SwiftUI wrapper for UIKit FlashCardView
4. **DummyData.swift** - 8 sample flashcards for testing
5. **ContentView.swift** - Updated with FlashCard demo UI

## Steps to Run on Real Device

### 1. Add Files to Xcode Project

Open your project in Xcode and add these folders/files:

```bash
# In Xcode:
1. Right-click on "flashcard" folder in Project Navigator
2. Select "Add Files to flashcard..."
3. Navigate to and select the entire "FlashCardView" folder
4. Make sure these options are checked:
   ✅ Copy items if needed
   ✅ Create groups
   ✅ Add to targets: flashcard
5. Click "Add"

# Also add these new files:
- FlashCardViewWrapper.swift
- DummyData.swift
- (ContentView.swift is already in project, just updated)
```

### 2. Fix Bundle References

The XIB file needs to load from the main bundle. Update `FlashCardView.swift`:

Find this line (around line 95):
```swift
if let viewToAdd = Bundle.module.loadNibNamed("FlashCardView",
```

Change to:
```swift
if let viewToAdd = Bundle.main.loadNibNamed("FlashCardView",
```

### 3. Remove FLUtilities Import

In `FlashCardView.swift`, remove or comment out:
```swift
// import FLUtilities  // ❌ Remove this line
```

In `FlashcardColor.swift`, remove or comment out:
```swift
// import FLUtilities  // ❌ Remove this line
```

### 4. Fix FlashCardConstant

The `FlashCardConstant.swift` file references a view controller that doesn't exist in your project.

Replace the language code logic with a simple default:

```swift
// At the top of FlashCardConstant.swift, add:
private static let languageCode = "en"

// Then all the computed properties will work
```

### 5. Connect Your Device

1. Connect your iPhone/iPad via USB
2. In Xcode, select your device from the device dropdown (top toolbar)
3. Make sure your Apple ID is added in Xcode > Settings > Accounts
4. Select your team in project settings > Signing & Capabilities

### 6. Build and Run

Press **Cmd + R** or click the Play button

## What You'll See

- **Black background** with white text
- **Card type selector** (Key Terms / Definitions)
- **FlashCard** in the center showing:
  - Chapter badge at top
  - Word or Meaning (depending on mode)
  - Reveal/Hide buttons
  - Previous/Next buttons at bottom
- **8 sample cards** about Swift programming

## Features to Test

1. **Switch modes**: Tap "Key Terms" or "Definitions"
2. **Navigate**: Use Previous/Next buttons
3. **Reveal content**: 
   - In Key Terms mode: Tap "Reveal Meaning"
   - In Definitions mode: Tap "Reveal Word"
4. **Hide content**: Tap "Hide" buttons after revealing

## Troubleshooting

**If XIB doesn't load:**
- Make sure FlashCardView.xib is added to the target
- Check Bundle.main is used instead of Bundle.module

**If colors don't work:**
- Verify UIColor+Hex.swift is added to project
- Check FLUtilities import is removed

**If fonts don't work:**
- The app will fall back to system fonts
- This is normal if custom fonts aren't installed

**Build errors:**
- Clean build folder: Cmd + Shift + K
- Rebuild: Cmd + B

## Demo Data

8 flashcards covering:
- Swift programming language
- SwiftUI & UIKit
- Closures & Protocols
- Optionals
- Async/Await
- Combine framework

Ready to test! 🚀
