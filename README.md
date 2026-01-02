# Client Appointment Management System

A Flutter application for managing client appointments with a clean, modern UI and local data storage using Hive.

## 📋 Table of Contents

- [Features](#features)
- [Screenshots](#screenshots)
- [Getting Started](#getting-started)
- [Installation](#installation)
- [Usage](#usage)
- [Project Structure](#project-structure)
- [Technologies Used](#technologies-used)
- [Architecture](#architecture)
- [Contributing](#contributing)
- [License](#license)

## ✨ Features

### Admin Features
- ✅ **Client Management**: Create, edit, and delete client records
- ✅ **Appointment Management**: Schedule, modify, and cancel appointments
- ✅ **View All Appointments**: See all appointments across all clients
- ✅ **Filter Appointments**: Filter by date range and confirmation status
- ✅ **Dashboard**: Overview of all system activities

### Staff Features
- ✅ **View Own Appointments**: Access personal appointment schedule
- ✅ **Appointment Details**: View detailed information about appointments

### General Features
- ✅ **User Authentication**: Secure login system with role-based access
- ✅ **Local Storage**: Offline-first architecture using Hive database
- ✅ **Modern UI**: Material Design 3 with custom theming
- ✅ **Responsive Design**: Works on mobile, tablet, and desktop
- ✅ **French Localization**: Date formatting and UI in French

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>=3.3.4)
- Dart SDK (compatible with Flutter version)
- Android Studio / VS Code with Flutter extensions
- For Android: Android SDK
- For iOS: Xcode (macOS only)
- For Web: Chrome browser

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/gestion_patients.git
   cd gestion_patients
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters** (if needed)
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the application**
   ```bash
   # For web
   flutter run -d chrome
   
   # For Android
   flutter run -d android
   
   # For iOS
   flutter run -d ios
   
   # For Windows
   flutter run -d windows
   ```

## 📱 Usage

### First Time Setup

1. Launch the application
2. If no admin account exists, click "Créer le compte Manager" (Create Manager Account)
3. Fill in the admin account details:
   - Email
   - Password (minimum 6 characters)
   - First Name
   - Last Name
4. You will be automatically logged in as admin

### Admin Workflow

1. **Create Clients**
   - Navigate to "Gérer les clients" (Manage Clients)
   - Click the ➕ button
   - Fill in client information
   - Save the client

2. **Schedule Appointments**
   - Go to "Voir tous les rendez-vous" (View All Appointments)
   - Click the ➕ FAB button
   - Select a client
   - Choose date and time
   - Add service description
   - Set confirmation status
   - Save the appointment

3. **Manage Appointments**
   - View all appointments with filtering options
   - Edit or delete appointments as needed
   - Filter by date range or confirmation status

### Staff Workflow

1. Log in with staff credentials
2. View personal appointments in "Mes rendez-vous" (My Appointments)
3. View appointment details (read-only)

## 📁 Project Structure

```
lib/
├── main.dart                    # Application entry point
├── Auth/
│   └── LoginPage.dart           # Authentication page
├── models/
│   ├── user_hive_model.dart     # User/Client model
│   ├── user_hive_model.g.dart   # Generated Hive adapter
│   ├── appointment_hive_model.dart  # Appointment model
│   └── appointment_hive_model.g.dart # Generated Hive adapter
├── services/
│   ├── hive_service.dart        # Hive initialization
│   ├── user_service.dart        # User/Client CRUD operations
│   ├── appointment_service.dart # Appointment CRUD operations
│   └── auth_service.dart        # Authentication logic
└── Pages/
    ├── manager_dashboard.dart   # Admin dashboard
    ├── staff_dashboard.dart     # Staff dashboard
    ├── client_list_page.dart    # Client list (admin)
    ├── add_client_page.dart     # Add client form
    ├── edit_client_page.dart    # Edit client form
    ├── appointment_list_page.dart # All appointments (admin)
    ├── add_appointment_page.dart  # Add appointment form
    ├── edit_appointment_page.dart # Edit appointment form
    ├── appointment_details_page.dart # Appointment details
    ├── client_appointments_page.dart # Client's appointments
    ├── my_appointments_page.dart    # Staff's appointments
    └── init_manager_page.dart   # First admin creation
```

## 🛠️ Technologies Used

- **Flutter** - Cross-platform UI framework
- **Dart** - Programming language
- **Hive** - Fast, lightweight NoSQL database
- **Hive Flutter** - Flutter integration for Hive
- **intl** - Internationalization and date formatting
- **Material Design 3** - Modern UI components

## 🏗️ Architecture

The application follows a **layered architecture** pattern:

```
┌─────────────────────────────┐
│      UI Layer (Pages)       │
│   Widgets & User Interface  │
└──────────────┬──────────────┘
               │
┌──────────────▼──────────────┐
│      Service Layer          │
│  UserService, Appointment   │
│  Service, AuthService       │
└──────────────┬──────────────┘
               │
┌──────────────▼──────────────┐
│    Data Layer (Hive)        │
│  UserHiveModel,             │
│  AppointmentHiveModel       │
└─────────────────────────────┘
```

### Key Principles

- **Separation of Concerns**: Each layer has a specific responsibility
- **Service Layer Pattern**: Business logic separated from UI
- **Repository Pattern**: Data access abstracted through services
- **Reactive UI**: ValueListenableBuilder for real-time updates

## 🔐 User Roles

### Admin
- Full access to all features
- Can create, edit, and delete clients
- Can create, edit, and delete appointments
- Can view all appointments across all clients
- Can filter and search appointments

### Staff
- Limited access
- Can view own appointments only
- Read-only access to appointment details

## 💾 Data Storage

The application uses **Hive** for local data storage:

- **Offline-first**: Works without internet connection
- **Fast**: High-performance NoSQL database
- **Type-safe**: Generated adapters for type safety
- **Reactive**: Real-time UI updates with ValueListenableBuilder

### Data Models

- **UserHiveModel**: Stores user/client information
  - ID, email, password, name, role
- **AppointmentHiveModel**: Stores appointment data
  - ID, client ID, appointment date, service description, confirmation status

## 🎨 UI/UX Features

- **Material Design 3**: Modern, clean interface
- **Custom Theme**: Professional blue color scheme
- **Responsive Cards**: Clean card-based layouts
- **Floating Action Buttons**: Quick access to common actions
- **Filter Chips**: Easy-to-use filter interface
- **Date Pickers**: Intuitive date selection
- **Confirmation Dialogs**: Safe deletion with confirmations
- **Snackbars**: User feedback for actions

## 🔧 Development

### Running Tests

```bash
flutter test
```

### Building for Production

```bash
# Android APK
flutter build apk --release

# iOS
flutter build ios --release

# Web
flutter build web --release

# Windows
flutter build windows --release
```

### Code Generation

If you modify the Hive models, regenerate the adapters:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## 📝 Notes

- Passwords are currently stored in plain text (consider hashing for production)
- Data is stored locally on the device
- No cloud synchronization (can be added as a future feature)
- First admin account must be created manually

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👤 Author

Your Name - [Your GitHub Profile](https://github.com/yourusername)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Hive team for the excellent local database solution
- Material Design team for the design system

---

**Made with ❤️ using Flutter**
