# Tic Tac Toe - Betclic Technical Test

A modern Tic Tac Toe game built with Flutter, showcasing Clean Architecture, advanced state management, and stunning cyberpunk-inspired design.

## Features

- **Configurable Grid Sizes**: Play on 3x3, 6x6, or 9x9 grids
- **Offline Persistence**: Game history saved locally using Hive
- **Dark/Light Theme**: Full theme support with Material 3
- **Smooth Animations**: Fluid interactions powered by flutter_animate
- **Internationalization**: Ready for localization (English)
- **Clean Architecture**: Separation of concerns with domain/data/presentation layers

## Tech Stack

| Category | Technology | Version |
|----------|------------|---------|
| **Framework** | Flutter | 3.38.1 |
| **Language** | Dart | 3.8.0 |
| **State Management** | Riverpod (flutter_riverpod) | 3.0.3 |
| **Code Generation** | riverpod_generator | 3.0.3 |
| **Navigation** | go_router | 17.0.0 |
| **Immutability** | Freezed | 3.2.3 |
| **Serialization** | json_serializable | 6.11.1 |
| **Local Storage** | hive_ce | 2.15.1 |
| **Animations** | flutter_animate | 4.5.2 |
| **Icons** | lucide_icons_flutter | 3.1.6 |
| **Typography** | google_fonts | 6.3.2 |

## Architecture

This project follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # MaterialApp configuration
├── core/                     # Shared utilities
│   ├── constants/            # App-wide constants
│   ├── l10n/                 # Localization
│   ├── router/               # go_router configuration
│   └── theme/                # ThemeData (dark/light)
└── features/
    └── game/
        ├── data/             # Data layer
        │   ├── datasources/  # Local storage implementation
        │   ├── models/       # Hive persistence models
        │   └── repositories/ # Repository implementations
        ├── domain/           # Business logic (pure Dart)
        │   ├── entities/     # Immutable data models (Freezed)
        │   ├── repositories/ # Abstract interfaces
        │   └── usecases/     # Business rules
        └── presentation/     # UI layer
            ├── pages/        # Screen widgets
            ├── providers/    # Riverpod state management
            └── widgets/      # Reusable UI components
```

## Prerequisites

- **FVM** (Flutter Version Management) - [Install FVM](https://fvm.app/documentation/getting-started/installation)
- **Flutter 3.38.1** (managed via FVM)
- **Dart SDK 3.8.0+**

## Installation

### 1. Clone the repository

```bash
git clone <repository-url>
cd tic_tact_toe
```

### 2. Install Flutter version via FVM

```bash
fvm install
```

This will install Flutter 3.38.1 as specified in `.fvmrc`.

### 3. Get dependencies

```bash
fvm flutter pub get
```

### 4. Generate code

**Generated files are NOT committed to version control** (see `.gitignore`).

Run the code generator:

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

### 5. Generate localizations

```bash
fvm flutter gen-l10n
```

This generates `AppLocalizations` class from `lib/l10n/app_en.arb`.

## Running the App

```bash
# Run in debug mode
fvm flutter run

# Run on specific device
fvm flutter run -d <device_id>

# Run in release mode
fvm flutter run --release
```

## Testing

```bash
# Run all tests
fvm flutter test
```

## Build for Production

```bash
# Android APK
fvm flutter build apk --release

# Android App Bundle
fvm flutter build appbundle --release

# iOS
fvm flutter build ios --release
```
