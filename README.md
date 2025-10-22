# Smart Planner App

A collaborative daily routine planning application with AI-powered scheduling automation built with Flutter.

![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-Enabled-FFCA28?logo=firebase)
![AI](https://img.shields.io/badge/AI-Gemini-4285F4?logo=google)
![License](https://img.shields.io/badge/License-MIT-green)

## Features

### 1. Daily Routine Planning
- Create and manage daily routines with an intuitive calendar interface
- Set time ranges, priorities, and categories for each routine
- Mark routines as completed, pending, or skipped
- Visual progress tracking with completion rates
- Recurring routines (daily, weekly, monthly)

### 2. Real-time Collaboration
- Add collaborators by email
- Share and co-edit routines with team members
- Real-time synchronization across multiple devices
- View and manage shared routines
- Collaborative scheduling for team coordination

### 3. AI-Powered Features
- **Smart Scheduling**: Get AI-generated schedule suggestions based on your patterns
- **Productivity Insights**: Analyze your routine completion patterns
- **Meeting Scheduler**: Find optimal meeting times for multiple participants
- **Task Prioritization**: AI-powered task ranking and optimization

### 4. User Experience
- Clean, modern Material Design 3 UI
- Dark mode support
- Offline functionality
- Push notifications for reminders
- Progress visualization and statistics

## Screenshots

*Coming soon...*

## Getting Started

### Prerequisites

- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Firebase account
- Google AI API key (for AI features)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/planner-app.git
   cd planner-app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**

   a. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com)

   b. Enable the following Firebase services:
      - Authentication (Email/Password)
      - Cloud Firestore
      - Firebase Storage (optional)

   c. Download configuration files:
      - For Android: Download `google-services.json` and place it in `android/app/`
      - For iOS: Download `GoogleService-Info.plist` and place it in `ios/Runner/`

   d. Run Firebase configuration:
   ```bash
   flutterfire configure
   ```

4. **Configure Firestore Security Rules**

   In your Firebase Console, go to Firestore Database → Rules and add:

   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId} {
         allow read, write: if request.auth.uid == userId;
       }

       match /routines/{routineId} {
         allow read: if request.auth.uid == resource.data.userId ||
                        request.auth.uid in resource.data.collaborators;
         allow create: if request.auth.uid == request.resource.data.userId;
         allow update: if request.auth.uid == resource.data.userId ||
                         request.auth.uid in resource.data.collaborators;
         allow delete: if request.auth.uid == resource.data.userId;
       }
     }
   }
   ```

5. **Set up Google AI API (Optional for AI features)**

   a. Get an API key from [Google AI Studio](https://makersuite.google.com/app/apikey)

   b. Set the environment variable:
   ```bash
   export GEMINI_API_KEY='your-api-key-here'
   ```

   Or add to your launch configuration:
   ```dart
   flutter run --dart-define=GEMINI_API_KEY=your-api-key-here
   ```

6. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

```
planner_app/
├── lib/
│   ├── main.dart                          # App entry point
│   ├── models/                            # Data models
│   │   ├── routine.dart
│   │   ├── user_model.dart
│   │   └── meeting.dart
│   ├── services/                          # Business logic
│   │   ├── auth_service.dart
│   │   ├── routine_service.dart
│   │   └── ai_service.dart
│   └── screens/                           # UI screens
│       ├── auth/
│       ├── planner/
│       ├── collaboration/
│       ├── ai/
│       └── profile/
├── pubspec.yaml
├── README.md
└── DESIGN_DOC.md
```

## Usage

### Creating Your First Routine

1. Open the app and sign up for an account
2. Navigate to the Planner tab
3. Tap the "Add Routine" floating action button
4. Fill in the routine details:
   - Title (required)
   - Description (optional)
   - Start and end time
   - Category
   - Priority level (1-5)
   - Recurrence pattern
5. Tap "Create Routine"

### Collaborating with Others

1. Navigate to the Collaborate tab
2. Tap "Add Collaborator"
3. Enter the collaborator's email address
4. Once added, you can share specific routines with them
5. Collaborators will see shared routines in their view

### Using AI Features

#### Generate Schedule Suggestions
1. Go to the AI Assistant tab
2. Tap "Generate Schedule Suggestions"
3. Review AI-generated routine suggestions
4. Tap the + icon to add suggestions to your schedule

#### View Productivity Insights
1. Go to the AI Assistant tab
2. Tap "Analyze My Patterns"
3. View your completion rate and personalized insights
4. Use recommendations to optimize your schedule

## Configuration

### Customizing Categories

Edit the categories list in `lib/screens/planner/add_routine_screen.dart`:

```dart
final List<String> _categories = [
  'Work',
  'Personal',
  'Health',
  'Learning',
  'Social',
  'Other',
];
```

### Adjusting AI Prompts

Customize AI behavior by editing prompts in `lib/services/ai_service.dart`.

## Building for Production

### Android

```bash
flutter build apk --release
# or for app bundle
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

### Web

```bash
flutter build web --release
```

## Testing

Run unit and widget tests:

```bash
flutter test
```

Run integration tests:

```bash
flutter test integration_test
```

## Performance Optimization

- **Firestore Indexes**: Create composite indexes for complex queries in Firebase Console
- **Image Caching**: User avatars are cached automatically
- **Offline Mode**: Firestore persistence is enabled for offline support
- **Pagination**: Limit queries to recent data for better performance

## Troubleshooting

### Firebase Connection Issues

- Ensure `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) is properly configured
- Check that Firebase project is correctly linked
- Verify internet connectivity

### AI Features Not Working

- Verify `GEMINI_API_KEY` is set correctly
- Check API key permissions in Google AI Studio
- Ensure network requests are allowed in app permissions

### Build Errors

- Run `flutter clean` and `flutter pub get`
- Update Flutter SDK: `flutter upgrade`
- Check for dependency conflicts in `pubspec.yaml`

## Dependencies

### Core Dependencies
- `flutter` - UI framework
- `firebase_core` - Firebase initialization
- `firebase_auth` - User authentication
- `cloud_firestore` - Database
- `flutter_riverpod` - State management
- `google_generative_ai` - AI integration

### UI Dependencies
- `google_fonts` - Custom fonts
- `table_calendar` - Calendar widget
- `fl_chart` - Charts and graphs
- `animations` - Smooth transitions

See `pubspec.yaml` for complete list.

## Architecture

The app follows a clean architecture pattern:

1. **Presentation Layer**: Flutter widgets and screens
2. **Business Logic Layer**: Services and state management (Riverpod)
3. **Data Layer**: Firebase Firestore and models

See [DESIGN_DOC.md](DESIGN_DOC.md) for detailed architecture documentation.

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Use meaningful variable and function names
- Add comments for complex logic
- Write tests for new features

## Roadmap

### Version 1.1
- [ ] Voice command integration
- [ ] Advanced analytics dashboard
- [ ] Export data to CSV/PDF
- [ ] Habit tracking features

### Version 1.2
- [ ] Google Calendar integration
- [ ] Outlook Calendar integration
- [ ] Time tracking
- [ ] Gamification (achievements, streaks)

### Version 2.0
- [ ] Team workspaces
- [ ] Video meeting integration
- [ ] Mobile widget support
- [ ] Desktop applications (Windows, macOS, Linux)

See [DESIGN_DOC.md](DESIGN_DOC.md) for complete feature roadmap.

## Security

- User passwords are securely hashed by Firebase Authentication
- Firestore security rules restrict data access
- API keys should never be committed to version control
- Use environment variables for sensitive data

## Privacy

- User data is stored securely in Firebase
- Data is not shared with third parties
- Users can export or delete their data
- See privacy policy for details

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend infrastructure
- Google AI for Gemini API
- Material Design team for design guidelines

## Support

For issues, questions, or suggestions:

- Open an issue on GitHub
- Email: support@smartplanner.app
- Documentation: [Wiki](https://github.com/yourusername/planner-app/wiki)

## Authors

- **Your Name** - Initial work

## Related Projects

- [Flutter Documentation](https://flutter.dev/docs)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Google AI Documentation](https://ai.google.dev/docs)

---

Made with ❤️ using Flutter and powered by AI

**Note**: This app requires an active internet connection for real-time collaboration and AI features. Offline mode is supported for viewing and editing local data.
