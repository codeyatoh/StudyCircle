# Study Circle

A modern study companion app built with Flutter that helps students track their study sessions, collaborate with friends, and manage their academic life.

## 🎯 What is Study Circle?

Study Circle is a social study platform where students can:
- **Track study sessions** and create study challenges
- **Collaborate with friends** in virtual study rooms
- **Share progress** and achievements with the community
- **Manage tasks** and to-do lists
- **Take notes** and organize study materials
- **Chat** with friends and study groups

## 🛠️ Tech Stack

### Core Framework
- **Flutter 3.10.0+** - Cross-platform UI framework
- **Dart SDK ^3.10.0** - Programming language

### Key Dependencies
- **google_fonts** (^6.1.0) - Custom typography
- **lucide_icons_flutter** (^3.1.0) - Modern icon library
- **shared_preferences** (^2.2.3) - Local data storage
- **image_picker** (^1.0.8) - Image selection functionality
- **cupertino_icons** (^1.0.8) - iOS-style icons

### Development Tools
- **flutter_lints** (^6.0.0) - Code quality checks
- **flutter_test** - Testing framework

## 📁 Project Structure

```
studycircle/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── app.dart                  # Main app configuration & routing
│   └── components/
│       ├── common/               # Reusable UI components
│       │   ├── glass_button.dart
│       │   ├── glass_card.dart
│       │   ├── glass_dropdown.dart
│       │   ├── glass_input.dart
│       │   └── logo.dart
│       ├── contexts/             # State management (Controllers & Providers)
│       │   ├── auth_context.dart
│       │   ├── chat_context.dart
│       │   ├── friends_context.dart
│       │   ├── notes_context.dart
│       │   ├── notifications_context.dart
│       │   ├── tasks_context.dart
│       │   └── timers_context.dart
│       ├── layout/               # App layout components
│       │   └── app_layout.dart   # Main layout with navigation
│       ├── pages/                # All app screens/pages
│       │   ├── splash_screen.dart
│       │   ├── login.dart
│       │   ├── signup.dart
│       │   ├── onboarding.dart
│       │   ├── home.dart
│       │   ├── study_room.dart
│       │   ├── subject_room.dart
│       │   ├── friends.dart
│       │   ├── my_page.dart
│       │   ├── chats.dart
│       │   ├── individual_chat.dart
│       │   ├── group_chat.dart
│       │   ├── group_details.dart
│       │   ├── notifications.dart
│       │   ├── notes.dart
│       │   ├── settings.dart
│       │   ├── user_info.dart
│       │   └── other_user_profile.dart
│       ├── shared/               # Shared widgets
│       │   ├── avatar.dart
│       │   ├── avatar_stack.dart
│       │   ├── category_badge.dart
│       │   ├── color_picker.dart
│       │   ├── day_selector.dart
│       │   ├── empty_state.dart
│       │   ├── time_picker.dart
│       │   └── user_selector.dart
│       ├── ui/                   # UI utilities
│       │   └── modal.dart        # Modal dialog component
│       └── utils/                # Helper functions
├── android/                      # Android platform files
├── ios/                          # iOS platform files
├── linux/                        # Linux platform files
├── macos/                        # macOS platform files
├── windows/                      # Windows platform files
├── web/                          # Web platform files
├── test/                         # Test files
└── pubspec.yaml                  # Project configuration
```

## 🚀 Installation & Setup

### Prerequisites

- **Flutter SDK** (version 3.10.0 or higher)
- **Dart SDK** (version 3.10.0 or higher)
- A code editor (VS Code, Android Studio, or IntelliJ IDEA recommended)
- Chrome browser (for web development)

### Step-by-Step Installation

1. **Clone or download the project**
   ```bash
   cd "d:/3rd Year Project/Clients (Projects)/Study Circle - Christine/studycircle"
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Verify Flutter installation**
   ```bash
   flutter doctor
   ```
   Make sure all required dependencies are installed.

4. **Run the app on Chrome (Web)**
   ```bash
   flutter run -d chrome
   ```

5. **Run the app on other platforms**
   ```bash
   # Android
   flutter run -d android
   
   # iOS (macOS only)
   flutter run -d ios
   
   # Windows
   flutter run -d windows
   
   # macOS
   flutter run -d macos
   
   # Linux
   flutter run -d linux
   ```

## 🎮 How to Use

### First Time Setup

1. **Launch the app** - You'll see a splash screen
2. **Login/Signup** - Create an account or login
3. **Onboarding** - Set up your profile (avatar, nickname, bio)
4. **Home Screen** - Start using Study Circle!

### Main Features

- **Home Feed** - View study posts from friends, create your own posts
  - Regular posts or Challenge Mode posts
  - Like, comment, and share posts
  - Click comment icon to see all comments and reply
  - Click share icon for share/quote share options

- **Study Room** - Create and manage study sessions
  - Set up study timers for different subjects
  - Invite friends to study together
  - Schedule recurring study sessions
  - (Note: Room entry is disabled - "For Future Scope")

- **Friends** - Connect with other students
  - View friends list
  - See who's online
  - Check friends' study activity

- **My Page** - Your personal profile
  - View your posts and shared posts
  - Track study statistics
  - Manage your to-do list
  - See your current challenge

- **Chats** - Message friends and groups
  - One-on-one chats
  - Group conversations
  - Create new groups

- **Notes** - Organize study materials
  - Create and edit notes
  - Organize by groups/subjects

## 🎨 Design System

The app uses a custom glassmorphism design with:
- **Primary Color**: `#5EADAF` (Teal)
- **Background**: `#F6FAFA` (Light blue-gray)
- **Typography**: Poppins (body text), Pacifico (headings)
- **Icons**: Lucide Icons

## 🔧 Development Tips

- **Hot Reload**: Press `r` in terminal while app is running
- **Hot Restart**: Press `R` in terminal
- **Stop App**: Press `q` in terminal

## 📝 Current Status

✅ **Working Features:**
- Authentication (Login/Signup)
- Home feed with posts
- QuickComposer with Challenge Mode
- Expandable comments with replies
- Share/Quote share functionality
- Study room management
- Friends list
- Chat system
- Notes system
- Notifications
- User profiles

⏳ **Future Scope:**
- Subject room entry (currently shows "Coming Soon" dialog)
- Backend integration
- Real-time messaging
- Analytics and reports

## 👥 Credits

Developed by **Christine Joy Esuan**

---

For technical details and architecture information, see [SYSTEMOVERVIEW.md](SYSTEMOVERVIEW.md)
