# StudyFlow: Study Planner and Focus Timer

CS310 Mobile Application Development - Group Number 19

*Nazim Mammadov, Javidan Gasimli, Alimert Demirel*

### **StudyFlow** is a mobile study planner for university students, developed using **Flutter**. It aims to help students organize courses, manage assignment and exam deadlines, and stay focused with a built in study timer. All in one simple app.

## App Overview

### What does it do?

StudyFlow will allow students to keep track of their courses, assignments, and exams while planning focused study sessions. A configurable focus/break timer will help users structure their study time. App data is stored in Cloud Firestore under each user's account, so it is kept after the app is closed and is available after logging in again.

### Who is it for?

StudyFlow is intended for university students, especially those taking multiple courses who want a useful study & planning tool.

### What problem does it address?

University students often manage several courses at once, with deadlines scattered across different platforms. This can make it difficult to keep track of upcoming work and organize study time. StudyFlow aims to bring course deadlines, tasks, and study sessions into one convenient place.

## Planned Core Features

- **Course management:** Add, edit, and delete courses with a name and label.
- **Task and deadline tracking:** Create tasks linked to courses, with titles, due dates, priorities, notes, and completion status.
- **Task list views:** Sort tasks by deadline and filter them by course or completion status.
- **Focus timer:** Configure focus and break durations; start, pause, and reset the timer, optionally linking a session to a task.
- **Local reminders:** Receive device notifications before deadlines and when timer sessions end.
- **Study session history:** Save completed focus sessions with their associated course and duration.

## Optional Features

- *Weekly study statistics and charts*

- *A calendar view of deadlines*

- *Dark mode and theme settings*

- *Data export/backup to a file*
  

## Technologies

| Technology | Purpose |
| --- | --- |
| **Flutter (Dart)** | Mobile app development |
| **Firebase Authentication** | Email and password sign-up, log in and log out |
| **Cloud Firestore** | Cloud storage for courses, tasks and focus sessions, linked to each user's ID |
| **`provider`** | Shared app state (signed-in user, courses, tasks, sessions, settings) |
| **`shared_preferences`** | Timer durations and notification settings saved on the device |

## Running the app

**Flutter version used:** Flutter 3.50.0 (stable channel), Dart DART_VERSION

```bash
git clone https://github.com/Javidan57/studyflow.git
cd studyflow
flutter pub get
flutter run
```

Run it on an Android emulator or an iOS simulator. The Firebase configuration files (`lib/firebase_options.dart`, `android/app/google-services.json`) are included in the repository, so no extra setup is needed to run the app against our Firebase project. Create an account on the sign-up screen, or use the test account given in our Step 3 PDF.

### Using your own Firebase project (optional)

1. Create a project in the [Firebase console](https://console.firebase.google.com).
2. Enable **Authentication → Sign-in method → Email/Password**.
3. Create a **Cloud Firestore** database and paste the contents of `firestore.rules` into **Firestore → Rules**.
4. From the project root, run `dart pub global activate flutterfire_cli`, then `flutterfire configure`, to regenerate the config files.

## Data and architecture

```
lib/
  models/     Course, Task, StudySession (fromMap / toMap)
  services/   AuthService, CourseService, TaskService, SessionService, SettingsService
  providers/  AppAuthProvider, CourseProvider, TaskProvider, SessionProvider, SettingsProvider
  screens/    one folder per feature; screens only talk to providers
  widgets/    reusable widgets, including loading and error views
  utils/      validators, date formatting, safe parsing of Firestore values
```

Firestore collections: `users/{uid}` (name, email), `courses`, `tasks` and `sessions`. Every course, task and session document stores `createdBy` (the user's ID) and `createdAt`, and the security rules in `firestore.rules` only let users read and write their own documents. Widgets never call Firebase directly: services read and write Firestore, providers listen to the live streams, and screens rebuild through Provider, so a change on one screen appears on every other screen immediately.

## Team Members

| Member | Step 1 Responsibilities |
| --- | --- |
| **Nazim Mammadov** | Step 1 coordinator; meetings and TA communication; core features, data requirements, potential challenges; final review and submission |
| **Javidan Gasimli** | GitHub repository setup, collaborators, Flutter `.gitignore`, and make the initial commit |
| **Alimert Demirel** | README.md (title, description, group details) and the App Overview section of the proposal |

| Member | Step 2 Responsibilities |
| --- | --- |
| **Nazim Mammadov** | Project setup, shared theme files, models and placeholder data, reusable widgets and validators, Welcome, Log in, Sign up, Home, and the bottom navigation. |
| **Javidan Gasimli** | Tasks list, Add/Edit Task form, Task Details and Study History. |
| **Alimert Demirel** | Courses grid, Add/Edit Course form, Course Details, Focus Timer and Settings. |

| Member | Step 3 Responsibilities |
| --- | --- |
| **Nazim Mammadov** | Step 3 coordinator; Firebase setup and security rules; Firebase Authentication (sign-up, log in, log out, staying signed in); Provider setup; settings saved with SharedPreferences; Home dashboard on live data; README |
| **Javidan Gasimli** | Task model, `TaskService` and `TaskProvider` (Firestore CRUD); Tasks list, Add/Edit Task, Task Details; Study History on live data |
| **Alimert Demirel** | Course and StudySession models, `CourseService`, `SessionService` and their providers (Firestore CRUD); Courses grid, Add/Edit Course, Course Details; Focus Timer saving sessions to Firestore |


## Potential Challenges

During development, we expect to encounter some technical challenges:

- Implementing reliable local notifications and handling permissions.
- Maintaining timer accuracy while the app runs in the background.
- Managing application state across different screens.
- Designing a Firestore data model that keeps each user's data separate.
- Handling dates, deadlines, and time zones correctly.
- Coordinating team contributions through GitHub and avoiding merge conflicts.

## Repository

[StudyFlow on GitHub](https://github.com/Javidan57/studyflow)
> **Project status:** Step 3 complete: authentication, Cloud Firestore data and Provider state management are working.


---

*This README will be updated as development progresses.*
