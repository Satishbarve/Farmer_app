# Farmer Registration App

A Flutter application for managing farmer registrations with Firebase integration, location services, and local data storage capabilities.

## Features

- **Farmer Registration**: Complete registration form with validation
- **Firebase Integration**: Cloud Firestore for data persistence
- **Location Services**: GPS-based location tracking and distance calculation
- **Responsive UI**: Material Design 3 with green theme
- **Navigation Flow**: Seamless navigation from registration to main screen
- **Data Management**: CRUD operations for farmer records

## Prerequisites

Before running this application, make sure you have the following installed:

- **Flutter SDK**: Version 2.17.0 or higher
- **Dart SDK**: Version 2.17.0 or higher
- **Android Studio** or **VS Code** with Flutter extensions
- **Firebase Account**: For cloud database functionality

## Firebase Setup

### 1. Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or "Add project"
3. Enter your project name (e.g., "farmer-app-demo")
4. Follow the setup wizard to create your project

### 2. Enable Firestore Database

1. In your Firebase project, go to "Firestore Database"
2. Click "Create database"
3. Choose "Start in test mode" for development
4. Select a location for your database

### 3. Configure Authentication (Optional)

If you want to add user authentication:

1. Go to "Authentication" in Firebase Console
2. Click "Get started"
3. Enable the sign-in methods you want to use

### 4. Get Firebase Configuration

1. Go to "Project settings" (gear icon)
2. Scroll down to "Your apps" section
3. Click "Add app" and select the platforms you need:
   - For Web: Click "</>" icon
   - For Android: Click "Android" icon
   - For iOS: Click "iOS" icon

### 5. Update Firebase Configuration

Replace the placeholder values in `lib/firebase_options.dart` with your actual Firebase configuration:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_WEB_API_KEY',
  appId: 'YOUR_WEB_APP_ID',
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
  storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  measurementId: 'G-XXXXXXXXXX',
);
```

## Installation

### 1. Clone the Repository

```bash
git clone https://github.com/your-username/farmer-registration-app.git
cd farmer-registration-app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

Update the `lib/firebase_options.dart` file with your Firebase project configuration as described above.

### 4. Run the Application

#### For Web:
```bash
flutter run -d chrome
```

#### For Android:
```bash
flutter run -d android
```

#### For iOS (macOS only):
```bash
flutter run -d ios
```

## Project Structure

```
lib/
├── main.dart                    # Application entry point
├── firebase_options.dart        # Firebase configuration
├── models/
│   └── farmer.dart              # Farmer data model
├── screens/
│   ├── login_screen.dart        # Login screen
│   ├── registration_screen.dart # Farmer registration form
│   └── farmers_list_screen.dart # Main screen with farmer list
├── services/
│   └── location_service.dart    # Location and distance services
├── database/
│   └── firebase_database_helper.dart # Firebase database operations
└── widgets/                     # Reusable UI components (if any)
```

## Key Features Explained

### Registration Flow
1. User fills out the registration form with farmer details
2. Form validation ensures all required fields are completed
3. Location services calculate distance to APMC market
4. Data is saved to Firebase Firestore
5. User is automatically navigated to the main screen with success message

### Location Services
- **GPS Tracking**: Gets current location using device GPS
- **Distance Calculation**: Calculates distance to Kalmeshwar APMC Market
- **Fallback Options**: IP-based location as backup
- **Permission Handling**: Proper location permission requests

### Database Operations
- **Firebase Firestore**: Cloud database for data persistence
- **CRUD Operations**: Create, Read, Update, Delete farmer records
- **Real-time Sync**: Automatic data synchronization across devices

## Dependencies

### Core Dependencies
- `flutter`: Flutter framework
- `firebase_core`: Firebase initialization
- `cloud_firestore`: Firebase Firestore database
- `geolocator`: Location services
- `latlong2`: Geographic calculations

### Development Dependencies
- `build_runner`: Code generation
- `hive_generator`: Hive database code generation

## Troubleshooting

### Common Issues

1. **Firebase Configuration Error**
   - Ensure `firebase_options.dart` has correct values
   - Check Firebase project settings match your configuration

2. **Location Permission Denied**
   - Grant location permissions in device settings
   - Check location services are enabled

3. **Build Errors**
   - Run `flutter clean` then `flutter pub get`
   - Ensure Flutter SDK version matches requirements

4. **Web Deployment Issues**
   - For web builds, ensure Firebase web configuration is correct
   - Check browser console for JavaScript errors

### Debug Commands

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run -d chrome

# Check device connectivity
flutter devices

# Analyze code
flutter analyze

# Run tests
flutter test
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support, email your-email@example.com or create an issue in this repository.

---

**Note**: This application uses Firebase services. Make sure to review Firebase pricing and usage limits for production deployments.