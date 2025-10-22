# Smart Planner App - Design Document

## 1. Overview

Smart Planner is a collaborative daily routine planning application built with Flutter that helps users plan their daily routines, track completion, and optimize their schedules using AI-powered features. The app enables real-time collaboration between multiple users and devices while providing intelligent scheduling suggestions.

### 1.1 Key Features

1. **Daily Routine Planning**: Create, manage, and track daily routines with an intuitive calendar-based interface
2. **Real-time Collaboration**: Share and co-edit routines with other users across multiple devices
3. **AI-Powered Scheduling**: Get intelligent schedule suggestions and optimization recommendations
4. **Progress Tracking**: Visual indicators showing routine completion rates and patterns
5. **Smart Notifications**: Reminders and alerts for upcoming routines

## 2. Architecture

### 2.1 Technology Stack

- **Frontend**: Flutter (Dart)
- **State Management**: Riverpod
- **Backend**: Firebase (Firestore, Authentication, Storage)
- **AI Integration**: Google Gemini API (via google_generative_ai)
- **UI Components**: Material Design 3

### 2.2 Project Structure

```
planner_app/
├── lib/
│   ├── main.dart                          # App entry point
│   ├── models/                            # Data models
│   │   ├── routine.dart                   # Routine item model
│   │   ├── user_model.dart                # User profile model
│   │   └── meeting.dart                   # Meeting model
│   ├── services/                          # Business logic layer
│   │   ├── auth_service.dart              # Authentication service
│   │   ├── routine_service.dart           # Routine CRUD operations
│   │   └── ai_service.dart                # AI integration service
│   └── screens/                           # UI screens
│       ├── auth/                          # Authentication screens
│       │   ├── login_screen.dart
│       │   └── register_screen.dart
│       ├── planner/                       # Planning screens
│       │   ├── daily_planner_screen.dart
│       │   ├── add_routine_screen.dart
│       │   └── routine_detail_screen.dart
│       ├── collaboration/                 # Collaboration features
│       │   └── collaboration_screen.dart
│       ├── ai/                            # AI assistant
│       │   └── ai_assistant_screen.dart
│       └── profile/                       # User profile
│           └── profile_screen.dart
├── pubspec.yaml                           # Dependencies
├── README.md                              # User documentation
└── DESIGN_DOC.md                          # This file
```

## 3. Core Features

### 3.1 Daily Routine Planning

#### User Stories
- As a user, I can create daily routines with title, description, time range, and category
- As a user, I can view my routines in a calendar view
- As a user, I can mark routines as completed, pending, or skipped
- As a user, I can see my completion rate for each day

#### Data Model
```dart
class RoutineItem {
  String id;
  String title;
  String? description;
  DateTime startTime;
  DateTime endTime;
  RoutineStatus status;
  String userId;
  List<String> collaborators;
  String? category;
  int priority;           // 1-5 scale
  RecurrenceType recurrence;
  List<int>? weekDays;
  DateTime createdAt;
  DateTime updatedAt;
  String? aiSuggested;
}
```

#### UI Components
1. **Calendar Widget**: Week view with day selection
2. **Routine List**: Scrollable list with completion checkboxes
3. **Progress Bar**: Visual representation of daily completion
4. **Routine Card**: Displays routine details with priority indicator

### 3.2 Real-time Collaboration

#### Features
- Add collaborators by email
- Share specific routines with selected users
- Real-time synchronization across devices
- View shared routines from other users

#### Implementation
- Firebase Firestore for real-time data sync
- Security rules to control access
- User collection with collaborator relationships
- Routine collection with collaborator arrays

#### Firestore Structure
```
users/
  {userId}/
    - email
    - displayName
    - collaboratingWith: [userId1, userId2, ...]
    - preferences: {}

routines/
  {routineId}/
    - title
    - description
    - startTime
    - endTime
    - userId (owner)
    - collaborators: [userId1, userId2, ...]
    - status
    - category
    - priority
```

#### Security Considerations
- Users can only read routines they own or are collaborators on
- Only routine owners can delete routines
- Collaborators can update routine status
- Email-based collaborator discovery

### 3.3 AI-Powered Features

#### 3.3.1 Smart Scheduling

**Capabilities:**
- Analyze existing routines and suggest optimal new activities
- Consider work-life balance
- Identify gaps in schedules
- Recommend appropriate break times
- Suggest activities based on user preferences

**Implementation:**
```dart
Future<List<RoutineItem>> suggestDailySchedule({
  required DateTime date,
  required List<RoutineItem> existingRoutines,
  required Map<String, dynamic> userPreferences,
})
```

**AI Prompt Strategy:**
- Provide context about existing routines
- Include user preferences and patterns
- Request structured output for easy parsing
- Consider time of day and routine durations

#### 3.3.2 Productivity Insights

**Features:**
- Completion rate analysis
- Pattern recognition (best times for tasks)
- Category-based productivity tracking
- Personalized recommendations

**Metrics:**
- Total routines created
- Completion percentage
- Average completion time
- Category distribution
- Peak productivity hours

#### 3.3.3 Meeting Scheduler

**Features:**
- Find optimal meeting times for multiple participants
- Consider existing schedules
- Respect working hours
- Buffer time management
- Time zone awareness

**Algorithm:**
1. Fetch schedules for all participants
2. Identify common free slots
3. Apply constraints (working hours, buffer time)
4. Rank suggestions by optimality
5. Generate meeting agenda using AI

#### 3.3.4 Task Prioritization

**Features:**
- Intelligent task ranking
- Urgency and importance analysis
- Deadline consideration
- Impact assessment

## 4. User Experience Design

### 4.1 Navigation Structure

```
Home (Bottom Navigation Bar)
├── Planner Tab
│   ├── Calendar View
│   ├── Routine List
│   └── Add/Edit Routine
├── Collaborate Tab
│   ├── Collaborator List
│   └── Shared Routines
├── AI Assistant Tab
│   ├── Schedule Suggestions
│   ├── Productivity Insights
│   └── Meeting Scheduler
└── Profile Tab
    ├── User Info
    ├── Settings
    └── Statistics
```

### 4.2 Color Scheme & Visual Design

- **Primary Color**: Deep Purple (Material 3)
- **Priority Indicators**:
  - High (4-5): Red
  - Medium (3): Orange
  - Low (1-2): Green
- **Status Colors**:
  - Completed: Green
  - Pending: Orange
  - Overdue: Red
  - AI Suggested: Purple

### 4.3 Key UI Patterns

1. **Cards**: Used for routines, insights, and feature containers
2. **Bottom Navigation**: Main app navigation
3. **Floating Action Button**: Quick access to add routine
4. **Progress Bars**: Visual completion tracking
5. **Chips**: Category tags
6. **Dialogs**: Confirmations and forms

## 5. Data Flow

### 5.1 Routine Creation Flow

```
User Input → Validation → Create RoutineItem
    ↓
Routine Service → Firestore
    ↓
Real-time Update → All Devices
    ↓
UI Refresh (Riverpod)
```

### 5.2 Collaboration Flow

```
User A adds User B by email
    ↓
Auth Service searches for User B
    ↓
Update both users' collaboratingWith arrays
    ↓
User A shares routine with User B
    ↓
Add User B to routine.collaborators
    ↓
User B sees routine in shared view
```

### 5.3 AI Integration Flow

```
User requests AI suggestions
    ↓
Fetch existing routines from Firestore
    ↓
Prepare context and prompt
    ↓
Call Gemini API
    ↓
Parse AI response
    ↓
Display suggestions in UI
    ↓
User accepts suggestion
    ↓
Create routine in Firestore
```

## 6. State Management

### 6.1 Riverpod Providers

```dart
// Authentication
authServiceProvider → AuthService instance
authStateProvider → Stream<User?>
currentUserProvider → Stream<UserModel?>

// Routines
routineServiceProvider → RoutineService instance
routinesProvider(date) → Stream<List<RoutineItem>>
allRoutinesProvider → Stream<List<RoutineItem>>

// AI
aiServiceProvider → AIService instance

// UI State
selectedDateProvider → StateProvider<DateTime>
```

### 6.2 State Flow

1. **Provider Initialization**: Services are instantiated via providers
2. **Stream Subscriptions**: UI watches stream providers for data changes
3. **Real-time Updates**: Firestore streams automatically update UI
4. **Optimistic Updates**: UI updates immediately, syncs with backend

## 7. API Integration

### 7.1 Firebase Services

#### Authentication
- Email/Password authentication
- User profile creation
- Session management

#### Firestore
- Real-time data synchronization
- Offline support
- Query optimization with indexes
- Batch operations for efficiency

#### Security Rules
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

### 7.2 Google Gemini AI

#### Configuration
- API key stored as environment variable
- Model: gemini-pro
- Timeout: 30 seconds
- Retry logic for network failures

#### Prompt Engineering
- Clear, structured prompts
- Context-rich information
- Specific output format requirements
- Error handling for unexpected responses

## 8. Performance Considerations

### 8.1 Optimization Strategies

1. **Pagination**: Limit Firestore queries to recent data
2. **Caching**: Use Riverpod for state caching
3. **Lazy Loading**: Load screens and data on demand
4. **Image Optimization**: Compress and cache user avatars
5. **Query Indexing**: Create composite indexes for complex queries

### 8.2 Offline Support

- Firestore offline persistence enabled
- Queue operations when offline
- Sync when connection restored
- Visual indicators for sync status

## 9. Testing Strategy

### 9.1 Unit Tests
- Service layer methods
- Data model serialization
- Business logic validation

### 9.2 Widget Tests
- UI component rendering
- User interaction flows
- State management

### 9.3 Integration Tests
- End-to-end user flows
- Firebase integration
- AI service calls

## 10. Future Enhancements

### 10.1 Phase 2 Features
1. **Voice Commands**: Add routines via voice
2. **Smart Notifications**: Context-aware reminders
3. **Habit Tracking**: Long-term habit formation
4. **Team Workspaces**: Organization-level collaboration
5. **Advanced Analytics**: Detailed productivity reports

### 10.2 Phase 3 Features
1. **Calendar Integration**: Sync with Google Calendar, Outlook
2. **Time Tracking**: Automatic time logging
3. **Gamification**: Achievements and streaks
4. **Social Features**: Share achievements
5. **ML-based Predictions**: Predict task completion times

## 11. Security & Privacy

### 11.1 Data Protection
- End-to-end encryption for sensitive data
- Secure authentication flows
- Regular security audits
- GDPR compliance

### 11.2 Privacy Features
- User data deletion
- Export user data
- Granular privacy controls
- Transparent data usage policies

## 12. Deployment

### 12.1 Build Configurations
- Development: Local Firebase emulators
- Staging: Test Firebase project
- Production: Production Firebase project

### 12.2 Release Process
1. Version bump
2. Run test suite
3. Build release artifacts
4. Deploy to app stores
5. Monitor crash reports

## 13. Monitoring & Analytics

### 13.1 Metrics to Track
- Daily active users
- Routine creation rate
- Completion rates
- Collaboration usage
- AI feature adoption
- App crashes and errors

### 13.2 Tools
- Firebase Analytics
- Crashlytics
- Performance Monitoring
- User feedback systems

## 14. Accessibility

### 14.1 Features
- Screen reader support
- High contrast mode
- Adjustable font sizes
- Keyboard navigation
- Color blind friendly palette

## 15. Localization

### 15.1 Supported Languages (Future)
- English (primary)
- Spanish
- French
- German
- Chinese
- Japanese

### 15.2 Implementation
- Use Flutter's intl package
- Externalize strings
- Date/time formatting
- Cultural considerations

---

## Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2025-10-22 | Claude | Initial design document |

## Contact & Support

For questions or suggestions about this design document, please open an issue in the project repository.
