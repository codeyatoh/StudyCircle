# Study Circle - System Overview

This document explains how the Study Circle frontend works, the architecture, and how different parts of the app connect together.

## 🏗️ Architecture Overview

Study Circle follows a **Provider-based state management** architecture with clear separation between:
- **UI Layer** (Pages & Components)
- **State Management Layer** (Contexts/Controllers)
- **Data Layer** (Models & Mappers)

```
┌─────────────────────────────────────────────────────────┐
│                     User Interface                       │
│  (Pages: Home, StudyRoom, Friends, Chats, etc.)        │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│              State Management Layer                      │
│  (Controllers: Auth, Timers, Friends, Chats, etc.)     │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│                   Data Layer                             │
│      (Models, AppDataMapper, Local Storage)             │
└──────────────────────────────────────────────────────────┘
```

## 📂 Folder Structure Explained

### `/lib/components/common/`
**Purpose**: Reusable UI components used across the app

- **glass_button.dart** - Styled button with glassmorphism effect
- **glass_card.dart** - Card container with glass effect and hover animations
- **glass_dropdown.dart** - Dropdown selector with glass styling
- **glass_input.dart** - Text input field with glass styling
- **logo.dart** - App logo component

**When to use**: Import these when you need standard UI elements to maintain design consistency.

### `/lib/components/contexts/`
**Purpose**: State management using Provider pattern

Each context file contains:
- **Controller class** - Manages state and business logic
- **Provider widget** - Provides state to child widgets
- **Consumer/Context methods** - Access state from UI

Example files:
- `auth_context.dart` - User authentication state
- `friends_context.dart` - Friends list and social features
- `chat_context.dart` - Chat messages and conversations
- `timers_context.dart` - Study timer sessions
- `tasks_context.dart` - To-do list and tasks
- `notifications_context.dart` - User notifications
- `notes_context.dart` - Study notes

**How it works**:
```dart
// In app.dart, controllers are created
_authController = AuthController();
_friendsController = FriendsController();

// Wrapped in Provider widgets
AuthProvider(
  controller: _authController,
  child: FriendsProvider(
    controller: _friendsController,
    child: ... // Your app
  )
)

// Access in pages using context
final auth = AuthController.of(context);
final friends = FriendsController.of(context);
```

### `/lib/components/layout/`
**Purpose**: Main app layout and navigation structure

- **app_layout.dart** - Bottom navigation bar, consistent layout for all main pages

**Structure**:
- Header (optional)
- Content area (scrollable)
- Bottom navigation (Home, Study Room, Friends, My Page, More)

### `/lib/components/pages/`
**Purpose**: Full-screen pages/views in the app

Each page is a complete screen with its own UI and logic:

| Page | Description |
|------|-------------|
| `splash_screen.dart` | App loading screen |
| `login.dart` | User login |
| `signup.dart` | New user registration |
| `onboarding.dart` | Profile setup for new users |
| `home.dart` | Main feed with study posts |
| `study_room.dart` | Study session management |
| `subject_room.dart` | Active study room view |
| `friends.dart` | Friends list |
| `my_page.dart` | User profile & statistics |
| `chats.dart` | Chat conversations list |
| `individual_chat.dart` | One-on-one chat |
| `group_chat.dart` | Group conversation |
| `group_details.dart` | Group settings & members |
| `notifications.dart` | Notification feed |
| `notes.dart` | Study notes manager |
| `settings.dart` | App settings |
| `user_info.dart` | Friend profile details |
| `other_user_profile.dart` | Other user's public profile |

### `/lib/components/shared/`
**Purpose**: Specialized reusable widgets

- `avatar.dart` - User profile picture display
- `avatar_stack.dart` - Overlapping avatars for groups
- `category_badge.dart` - Category/tag badges
- `color_picker.dart` - Color selection widget
- `day_selector.dart` - Day of week selector
- `empty_state.dart` - Empty state placeholder
- `time_picker.dart` - Time selection widget
- `user_selector.dart` - User/friend picker

### `/lib/components/ui/`
**Purpose**: Complex UI components

- **modal.dart** - Dialog/modal system with animations
  - Sizes: sm (420px), md (520px), lg (640px)
  - Features: backdrop, keyboard shortcuts (ESC to close), animations

## 🔄 Application Flow

### 1. App Startup
```
main.dart
  └─> Calls runApp(StudyCircleApp())
       └─> app.dart initializes
            ├─> Creates all Controllers
            ├─> Wraps app in Providers
            └─> Sets up MaterialApp with routing
```

### 2. Authentication Flow
```
Splash Screen (2 seconds)
  └─> Login Page
       ├─> Login Success → Onboarding Page
       │                    └─> Complete → Home Page
       │
       └─> Signup Link → Signup Page
                          └─> Success → Onboarding Page
```

### 3. Main App Flow (After Login)
```
Home (Bottom Nav Index 0)
  ├─> View Posts
  ├─> Create Posts (QuickComposer)
  │    ├─> Regular Post
  │    └─> Challenge Mode Post
  ├─> Comment on Posts
  │    └─> View Comments → Reply to Comments
  ├─> Share/Quote Share Posts
  └─> View User Profiles

Study Room (Bottom Nav Index 1)
  ├─> View Study Timers
  ├─> Create New Timer
  └─> Click Timer → "Coming Soon" Dialog
                     (Subject Room - Future Feature)

Friends (Bottom Nav Index 2)
  ├─> View Friends List
  ├─> See Online Status
  └─> View Friend Profile

My Page (Bottom Nav Index 3)
  ├─> View Profile Stats
  ├─> View Posts (My Posts & Shared Posts)
  ├─> Manage To-Do List
  └─> Track Current Challenge

More (Bottom Nav Index 4)
  ├─> Chats → Chat List
  │            ├─> Individual Chat
  │            └─> Group Chat
  │                 └─> Group Details
  ├─> Notifications
  ├─> Notes
  └─> Settings → Logout
```

## 🔌 How Components Connect

### Data Flow Example: Home Feed

```
1. User opens app → Home Page loads

2. Home Page requests data from AppDataMapper
   homeRoute.dart:
   - initialSessions: mapper.homeSessions
   - onlineFriends: mapper.homeOnlineFriends

3. AppDataMapper aggregates data from Controllers
   app.dart:
   - friends.friends → maps to homeOnlineFriends
   - _sampleSessions → maps to homeSessions

4. Home Page renders UI
   home.dart:
   - Displays QuickComposer
   - Maps sessions to _SessionCard widgets
   - Shows sidebar with online friends

5. User interacts (e.g., clicks comment)
   - State updates locally
   - Comments section expands
   - User can view/add comments
```

### Navigation Flow

All navigation is centralized in `app.dart`:

```dart
// Route handling
_handleRoute(RouteSettings settings, AppDataMapper mapper) {
  switch (settings.name) {
    case '/home':
      return HomeRoute(mapper: mapper);
    case '/studyroom':
      return StudyRoomRoute(mapper: mapper);
    // ... etc
  }
}

// Navigation from pages
Navigator.pushNamed(context, '/chats');
Navigator.push(context, MaterialPageRoute(builder: ...));
```

### State Access Pattern

```dart
// 1. Get controller from context
final auth = AuthController.of(context);

// 2. Listen to changes
final friends = FriendsController.watch(context);

// 3. Access data
final String username = auth.currentUser?.name ?? '';
final List<Friend> myFriends = friends.friends;

// 4. Trigger actions
auth.login(email, password);
friends.addFriend(userId);
```

## 🎨 UI Component Hierarchy

### Example: Home Page

```
HomePage
├── AppLayout (navigation wrapper)
│   ├── Search Bar
│   │   └── _SearchBar widget
│   │
│   ├── Main Content (SingleChildScrollView)
│   │   ├── QuickComposer
│   │   │   ├── _QuickComposerButton (collapsed)
│   │   │   └── _QuickComposer (expanded)
│   │   │       ├── Text Input
│   │   │       ├── Subject Input
│   │   │       ├── Challenge Mode Toggle
│   │   │       └── if (isChallenge):
│   │   │           ├── Date Range Picker
│   │   │           └── Additional Subjects
│   │   │
│   │   └── Feed
│   │       └── For each session:
│   │           └── _SessionCard
│   │               ├── User Info
│   │               ├── Post Content
│   │               ├── Subjects/Progress (if challenge)
│   │               ├── Action Buttons Row
│   │               │   ├── Comment Button
│   │               │   ├── Like Button
│   │               │   ├── Star Button
│   │               │   └── Share Menu Button
│   │               │
│   │               └── if (commentsExpanded):
│   │                   └── _CommentsSection
│   │                       ├── Comments List
│   │                       │   └── _CommentCard
│   │                       │       ├── Comment Content
│   │                       │       ├── Reply Button
│   │                       │       └── if (hasReplies):
│   │                       │           └── Replies (nested)
│   │                       └── Add Comment Input
│   │
│   ├── Sidebar
│   │   ├── Who's Studying Now
│   │   │   └── Online Friends List
│   │   └── Recommended Users
│   │
│   └── Bottom Navigation
│       ├── Home
│       ├── Study Room
│       ├── Friends
│       ├── My Page
│       └── More
```

## 🔑 Key Features Implementation

### 1. QuickComposer (Post Creation)

**Location**: `home.dart` → `_QuickComposer` widget

**States**:
- Collapsed: Shows button "Share your study progress..."
- Expanded: Shows full form
- Regular Mode: Basic post (text + subject)
- Challenge Mode: Extended form (date range, multiple subjects, hours)

**Toggle Logic**:
```dart
bool _showComposer = false;  // collapsed/expanded
bool _isChallenge = false;   // regular/challenge mode
```

### 2. Comments System

**Location**: `home.dart` → `_CommentsSection` widget

**Features**:
- Expandable on comment button click
- Nested comments (replies)
- Add comment functionality
- Reply to specific comments

**State**:
```dart
Set<String> _expandedComments = {};  // Track which posts have comments open
```

### 3. Share Menu

**Location**: `home.dart` → `_ShareMenuButton` widget

**Implementation**:
- `PopupMenuButton` with 2 options
- Share (regular share)
- Quote Share (share with comment)

### 4. Modal System

**Location**: `ui/modal.dart`

**Usage**:
```dart
Modal(
  isOpen: _showModal,
  onClose: () => setState(() => _showModal = false),  
  title: 'Modal Title',
  size: ModalSize.lg,  // sm, md, or lg
  child: YourContentWidget(),
)
```

**Features**:
- Backdrop blur
- Smooth animations
- Keyboard shortcuts (ESC to close)
- Scrollable content
- Responsive sizing

## 🚦 State Management

### Controller Pattern

Each controller manages a specific domain:

```dart
class FriendsController extends ChangeNotifier {
  List<FriendModel> _friends = [];
  
  // Getters
  List<FriendModel> get friends => _friends;
  
  // Actions
  void addFriend(String userId) {
    // Add friend logic
    notifyListeners();  // Notify UI to rebuild
  }
  
  void removeFriend(String userId) {
    // Remove friend logic
    notifyListeners();
  }
}
```

### Provider Usage

```dart
// Provide the state
FriendsProvider(
  controller: _friendsController,
  child: MyApp(),
)

// Consume the state
class SomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final friends = FriendsController.watch(context);
    return ListView(
      children: friends.friends.map((f) => FriendTile(f)).toList(),
    );
  }
}
```

## 📱 Responsive Design

The app uses several strategies for responsiveness:

1. **LayoutBuilder** - Adapts to available space
2. **MediaQuery** - Gets screen dimensions
3. **Flexible/Expanded** - Flexible layouts
4. **SingleChildScrollView** - Prevents overflow
5. **Breakpoints** - Different layouts for different sizes

Example from home.dart:
```dart
LayoutBuilder(
  builder: (context, constraints) {
    final showSidebar = constraints.maxWidth >= 1024;
    return Row(
      children: [
        Expanded(child: mainContent),
        if (showSidebar) sidebar,  // Only show on large screens
      ],
    );
  },
)
```

## 🔐 Authentication

Currently uses mock authentication:

```dart
// Login
await auth.login('christine@studycircle.app', 'password');

// Signup  
await auth.signup(name, email, password);

// Onboarding
mapper.saveOnboardingProfile(profile);
mapper.completeOnboarding();

// Navigate to main app
Navigator.pushReplacementNamed(context, '/home');
```

## 🎯 Design Patterns Used

1. **Provider Pattern** - State management
2. **Repository Pattern** - Data access (via Controllers)
3. **Mapper Pattern** - Data transformation (AppDataMapper)
4. **Widget Composition** - Reusable UI components
5. **Single Responsibility** - Each component has one job

## 🔄 Data Flow Summary

```
User Action (e.g., clicks button)
  ↓
Widget event handler
  ↓
Controller method call
  ↓
Update internal state
  ↓
notifyListeners()
  ↓
Provider notifies consumers
  ↓
Widgets rebuild with new data
  ↓
UI updates
```

## 🚀 Adding New Features

### To add a new page:

1. Create file in `/lib/components/pages/your_page.dart`
2. Add route in `app.dart`:
   ```dart
   case '/yourpage':
     return YourPageRoute(mapper: mapper);
   ```
3. Create route widget in `app.dart`:
   ```dart
   class YourPageRoute extends StatelessWidget {
     // Route implementation
   }
   ```
4. Navigate to it:
   ```dart
   Navigator.pushNamed(context, '/yourpage');
   ```

### To add a new state:

1. Create controller in `/lib/components/contexts/your_context.dart`
2. Initialize in `app.dart`:
   ```dart
   _yourController = YourController();
   ```
3. Wrap in Provider
4. Access in pages using `YourController.of(context)`

## 📚 Additional Resources

- **Flutter Documentation**: https://flutter.dev/docs
- **Provider Package**: https://pub.dev/packages/provider
- **Google Fonts**: https://pub.dev/packages/google_fonts
- **Lucide Icons**: https://pub.dev/packages/lucide_icons_flutter

## 💡 Development Tips

1. **Hot Reload** works for most UI changes
2. **Hot Restart** needed for state/controller changes
3. Use `Flutter DevTools` for debugging
4. Check `flutter analyze` for code quality
5. Most state is currently **local** (not persisted)
6. Mock data is in controllers and `app.dart`

---

This system is designed to be **modular**, **maintainable**, and **scalable**. Each component has a clear purpose and the architecture makes it easy to add new features or modify existing ones.
