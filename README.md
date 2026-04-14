# Expense Tracker

A cross-platform personal expense tracking application built with Flutter.

## Features

- **Multi-book Support**: Manage multiple expense books (e.g., Personal, Business)
- **Category Management**: Create custom categories with icons and colors
- **Transaction Tracking**: Record income and expenses with notes
- **Budget Planning**: Set monthly budgets and track progress
- **Statistics & Charts**: Visualize spending patterns with pie and bar charts
- **Data Export/Import**: Backup and restore your data
- **Local Encryption**: Secure your data with password protection
- **Offline-First**: All data stored locally, no internet required

## Supported Platforms

- Android
- iOS
- Windows
- macOS
- Linux
- Web

## Tech Stack

- **Framework**: Flutter 3.22+
- **Database**: Isar 4.0
- **State Management**: Riverpod 2.5
- **Routing**: GoRouter
- **Charts**: FL Chart
- **UI**: Material Design 3

## Project Structure

```
lib/
├── data/
│   ├── datasources/      # Database service
│   ├── models/           # Isar database models
│   └── repositories/     # Data repositories
├── domain/
│   ├── entities/         # Business entities
│   ├── repositories/     # Repository interfaces
│   └── usecases/         # Business logic
├── presentation/
│   ├── pages/           # UI screens
│   ├── providers/        # Riverpod providers
│   ├── router/           # GoRouter configuration
│   └── widgets/          # Reusable widgets
└── utils/
    ├── constants/        # App constants, theme
    ├── extensions/       # Utility extensions
    └── services/         # Helper services
```

## Getting Started

### Prerequisites

- Flutter SDK 3.22 or higher
- Dart SDK 3.4 or higher

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd expense_tracker
```

2. Install dependencies:
```bash
flutter pub get
```

3. Generate Isar code (if needed):
```bash
dart run build_runner build --delete-conflicting-outputs
```

### Running the App

#### Android
```bash
flutter run -d android
```

#### iOS
```bash
flutter run -d ios
```

#### Windows
```bash
flutter run -d windows
```

#### macOS
```bash
flutter run -d macos
```

#### Linux
```bash
flutter run -d linux
```

#### Web
```bash
flutter run -d chrome
```

### Building for Production

#### Android (APK)
```bash
flutter build apk --release
```

#### Android (App Bundle)
```bash
flutter build appbundle --release
```

#### iOS
```bash
flutter build ios --release
```

#### Windows
```bash
flutter build windows --release
```

#### macOS
```bash
flutter build macos --release
```

#### Linux
```bash
flutter build linux --release
```

#### Web
```bash
flutter build web --release
```

## Usage

### Adding a Transaction
1. Tap the + button on the home screen
2. Select Income or Expense
3. Enter the amount
4. Choose a category
5. Select date and add optional note
6. Tap Save

### Managing Categories
1. Go to the Categories page
2. Tap the + button to add a new category
3. Choose an icon and color
4. Tap Save

### Setting Budgets
1. Go to the Budgets page
2. Tap the + button to add a budget
3. Select a category and set the monthly limit
4. Tap Save

### Viewing Statistics
1. Navigate to the Statistics tab
2. View expense/income breakdown by category
3. Use pie charts and bar charts for visual analysis

### Exporting Data
1. Go to Settings
2. Tap Export Data
3. Choose where to save the JSON file

### Importing Data
1. Go to Settings
2. Tap Import Data
3. Select the JSON file to import

## License

This project is licensed under the MIT License.
