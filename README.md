# FitForm AI - Flutter Exercise Detection App

A Flutter mobile application for AI-powered exercise detection and posture correction using Google ML Kit.

## Features

- ✅ **User Authentication** - Login and Signup screens
- ✅ **Exercise Library** - 10 different exercises with difficulty levels
- ✅ **Real-time Pose Detection** - Using Google ML Kit
- ✅ **Rep Counting** - Automatic counting for Bicep Curls and Squats
- ✅ **Form Analysis** - Real-time feedback on exercise form
- ✅ **Progress Tracking** - Stats, charts, and achievements
- ✅ **User Profile** - Track BMI, weight, and personal information
- ✅ **Animated UI** - Smooth Flutter animations throughout

## Tech Stack

- **Flutter** - Cross-platform mobile development
- **Google ML Kit Pose Detection** - Real-time pose tracking
- **Provider** - State management
- **FL Chart** - Beautiful charts and graphs
- **Camera** - Access device camera
- **Flutter Animate** - Smooth animations

## Setup Instructions

### Prerequisites

1. Install Flutter SDK: https://docs.flutter.dev/get-started/install
2. Install Android Studio or Xcode (for iOS)
3. Set up an emulator or connect a physical device

### Installation

1. Navigate to the flutter_app directory:
```bash
cd flutter_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Project Structure

```
flutter_app/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/
│   │   └── exercise.dart            # Exercise model
│   ├── providers/
│   │   └── user_provider.dart       # User state management
│   ├── screens/
│   │   ├── login_screen.dart        # Login page
│   │   ├── signup_screen.dart       # Signup page
│   │   ├── main_navigation.dart     # Bottom navigation
│   │   ├── home_screen.dart         # Home dashboard
│   │   ├── exercises_screen.dart    # Exercise list
│   │   ├── camera_screen.dart       # Camera & pose detection
│   │   ├── stats_screen.dart        # Progress & charts
│   │   └── profile_screen.dart      # User profile
│   └── utils/
│       ├── curl_detector.dart       # Bicep curl detection logic
│       ├── squat_detector.dart      # Squat detection logic
│       └── pose_detector_painter.dart # Draw pose on screen
└── pubspec.yaml                     # Dependencies

```

## How It Works

### Pose Detection

The app uses **Google ML Kit Pose Detection** to identify 33 body landmarks in real-time:

1. **Camera captures video** frames from the front camera
2. **ML Kit processes** each frame to detect body pose
3. **Custom detectors** calculate angles between joints:
   - **Bicep Curls**: Shoulder-Elbow-Wrist angle
   - **Squats**: Hip-Knee-Ankle angle
4. **Rep counting** triggers when angles cross specific thresholds
5. **Form feedback** evaluates quality based on angle ranges

### Exercise Detection Logic

**Bicep Curls:**
- Angle > 160° = "down" position
- Angle < 40° while in "down" = "up" position (rep counted)
- Tracks left and right arms separately

**Squats:**
- Angle > 160° = "up" position  
- Angle < 90° while in "up" = "down" position (rep counted)

## Permissions

The app requires camera permission to function. Add to your `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.CAMERA" />
```

For iOS, add to `Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is required for exercise pose detection</string>
```

## Key Packages

- `google_mlkit_pose_detection: ^0.12.0` - Pose detection
- `camera: ^0.10.5+5` - Camera access
- `provider: ^6.1.1` - State management
- `fl_chart: ^0.66.0` - Charts
- `flutter_animate: ^4.5.0` - Animations
- `google_fonts: ^6.1.0` - Typography

## Extending the App

### Adding New Exercises

1. Create a new detector class in `utils/`:
```dart
class PlankDetector {
  // Add detection logic
}
```

2. Update `camera_screen.dart` to initialize your detector
3. Add exercise to `models/exercise.dart`

### Adding Supabase Backend

To add real authentication and data persistence:

1. Add `supabase_flutter` package
2. Set up Supabase project
3. Replace mock authentication with Supabase auth
4. Store workout history in Supabase database

## Known Limitations

- Pose detection works best in good lighting
- Requires full body to be visible in frame
- Detection accuracy depends on ML Kit model
- Currently supports front camera only

## Screenshots

- Login/Signup with gradient backgrounds
- Home dashboard with stats
- Exercise library with difficulty badges  
- Real-time camera with skeleton overlay
- Progress charts and achievements
- Editable user profile

## Contributing

Feel free to submit issues and enhancement requests!

## License

This project is open source and available for educational purposes.
