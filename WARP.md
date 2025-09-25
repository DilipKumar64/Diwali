# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

This is a standard Flutter application project using Material Design. The app is configured for multi-platform deployment (Android, iOS, Web, macOS, Linux, Windows) with Flutter SDK 3.8.0+ and Dart 3.8.0.

### Architecture

- **Entry Point**: `lib/main.dart` - Contains `MyApp` (root widget) and `MyHomePage` (stateful home page)
- **State Management**: Uses basic Flutter `setState()` for local state management
- **UI Framework**: Material Design 3 with dynamic color scheme from seed color
- **Testing**: Widget tests in `test/` directory using `flutter_test` framework

## Development Commands

### Core Development
```bash
# Install dependencies
flutter pub get

# Run the app on available device
flutter run

# Run on specific platform
flutter run -d chrome      # Web browser
flutter run -d macos       # macOS desktop
flutter run -d android     # Android device/emulator
flutter run -d ios         # iOS device/simulator

# Run with hot reload enabled (default)
flutter run --hot

# Run in debug mode with more verbose logging
flutter run --debug --verbose
```

### Testing
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/widget_test.dart

# Run tests with coverage
flutter test --coverage

# Run tests in watch mode
flutter test --watch
```

### Code Quality
```bash
# Analyze code for issues
flutter analyze

# Format code according to Dart style guide
dart format .

# Format specific files
dart format lib/main.dart

# Check for outdated dependencies
flutter pub outdated

# Upgrade dependencies
flutter pub upgrade
```

### Building
```bash
# Build for Android (APK)
flutter build apk

# Build for Android (App Bundle)
flutter build appbundle

# Build for iOS
flutter build ios

# Build for web
flutter build web

# Build for macOS
flutter build macos

# Build for Linux
flutter build linux

# Build for Windows
flutter build windows
```

### Debugging & Development Tools
```bash
# Launch Flutter DevTools
flutter pub global activate devtools
flutter pub global run devtools

# Inspector and debugging
flutter run --debug
# Then press 'p' for debug painting
# Press 'i' for widget inspector
# Press 'r' for hot reload
# Press 'R' for hot restart
# Press 'q' to quit

# Performance profiling
flutter run --profile

# Check Flutter installation
flutter doctor

# Clean build files
flutter clean
```

## Project Structure

```
lib/
  main.dart           # App entry point and main widgets
test/
  widget_test.dart    # Widget tests
android/              # Android-specific code and configuration  
ios/                  # iOS-specific code and configuration
web/                  # Web-specific assets and configuration
macos/                # macOS-specific code and configuration
linux/                # Linux-specific code and configuration
windows/              # Windows-specific code and configuration
```

## Development Notes

### Linting Configuration
- Uses `package:flutter_lints/flutter.yaml` for recommended Flutter linting rules
- Linting rules can be customized in `analysis_options.yaml`
- Analysis can be run with `flutter analyze`

### Hot Reload Development
- The app is configured for optimal hot reload development
- State is preserved during hot reload (counter example demonstrates this)
- Use hot restart (R) when changing app initialization or main() function

### Multi-Platform Support
- Configured for all Flutter-supported platforms
- Platform-specific code should be placed in respective directories
- Uses Material Design which adapts well across platforms

### Dependencies
- **cupertino_icons**: iOS-style icons (^1.0.8)
- **flutter_lints**: Dart/Flutter linting rules (^5.0.0)
- **flutter_test**: Testing framework (SDK package)