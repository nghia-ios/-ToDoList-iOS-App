# ToDoList iOS App

A personal task management application built with SwiftUI and Firebase.

ToDoList helps users organize daily tasks, manage priorities, set deadlines, and track task completion progress.

## Features

### Authentication
- User registration and login.
- Logout with confirmation.
- Firebase Authentication.
- User profile management.

### Task Management
- Create new tasks.
- Edit task information.
- Delete tasks.
- Mark tasks as completed or pending.
- Store tasks separately for each authenticated user.

### Task Organization
- Search tasks by title and description.
- Filter tasks by completion status.
- Filter tasks by priority.
- Sort tasks by due date.
- Set task priorities: Low, Medium, High.
- Set task deadlines.

### Statistics
- Total tasks.
- Completed tasks.
- Pending tasks.
- Completion percentage.
- Overdue tasks.
- Upcoming deadlines.

## Technologies

- Swift
- SwiftUI
- Combine
- Firebase Authentication
- Cloud Firestore
- Swift Concurrency (async/await)
- MVVM Architecture
- Repository Pattern

## Architecture

```text
ToDoListApp/
├── Core/
├── Models/
├── Repositories/
├── Services/
├── ViewModels/
├── Views/
│   ├── Authentication/
│   ├── Home/
│   ├── Profile/
│   └── Todo/
├── ToDoListApp/
└── ToDoListAppTests/
```

### Architecture Overview

- **View:** Displays the user interface using SwiftUI.
- **ViewModel:** Manages application state and business logic.
- **Repository:** Handles data operations and coordinates authentication and database access.
- **Service:** Communicates with Firebase services.
- **Model:** Represents application data.

## Screenshots

Screenshots will be added:

| Screen | Preview |
|---|---|
| Login | Coming soon |
| Register | Coming soon |
| Home | Coming soon |
| Task Editor | Coming soon |
| Profile | Coming soon |

## Requirements

- macOS
- Xcode 15.2 or later
- Swift 5.9 or later
- iOS 17.2 or later
- Firebase project

## Installation

1. Clone the repository:

```bash
git clone https://github.com/nghia-ios/-ToDoList-iOS-App.git
```

2. Open `ToDoListApp.xcodeproj` in Xcode.

3. Create and configure your Firebase project.

4. Enable Firebase Authentication with Email/Password.

5. Create a Cloud Firestore database.

6. Add your own `GoogleService-Info.plist` to the Xcode project. This configuration file is intentionally excluded from the public repository.

7. Resolve Swift Package Manager dependencies.

8. Build and run the application.

## What I Learned

Through this project, I practiced:

- Building applications with SwiftUI.
- Implementing MVVM architecture.
- Applying Repository Pattern.
- Integrating Firebase Authentication.
- Working with Cloud Firestore.
- Managing asynchronous operations with async/await.
- Handling application state with Combine.
- Implementing search, filtering, sorting, and statistics.

## Author

**Nguyen Huy Nghia**

Aspiring iOS Developer

GitHub: https://github.com/nghia-ios

## Project

[ToDoList iOS App](https://github.com/nghia-ios/-ToDoList-iOS-App)
