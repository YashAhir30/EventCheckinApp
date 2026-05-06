# EventFlow – Smart Event Check-in & Crowd Management App

A Flutter-based mobile application for efficient participant check-in, real-time crowd monitoring, and offline-first event management.

## Features

- **Event Setup** – Create events with name, date/time, and maximum capacity
- **QR Code Check-in** – Scan participant QR codes for instant check-in
- **Manual Entry** – Enter Participant ID and Name manually
- **Duplicate Prevention** – Prevents the same participant from checking in twice
- **Capacity Enforcement** – Blocks check-ins when event is at full capacity
- **Live Dashboard** – Real-time crowd level (Safe / Moderate / Full) with visual indicators
- **Search & Logs** – Search participants by ID or name, view check-in times
- **Offline-First** – All data stored locally in SQLite; works without internet

## Tech Stack

| Component          | Technology               |
| ------------------ | ------------------------ |
| Framework          | Flutter 3.x              |
| Language           | Dart                     |
| State Management   | Provider                 |
| Local Database     | SQLite (sqflite)         |
| QR Scanning        | mobile_scanner           |
| Architecture       | Clean modular structure  |

## Project Structure

```
lib/
├── main.dart                     # App entry point
├── models/
│   ├── event.dart                # Event data model
│   └── participant.dart          # Participant data model
├── providers/
│   └── event_provider.dart       # State management (Provider)
├── screens/
│   ├── event_setup_screen.dart   # Event creation & listing
│   ├── dashboard_screen.dart     # Live attendance dashboard
│   ├── checkin_screen.dart       # QR + Manual check-in
│   └── logs_screen.dart          # Search & check-in logs
├── services/
│   └── database_service.dart     # SQLite database operations
└── widgets/
    ├── app_theme.dart            # Theme & design system
    └── common_widgets.dart       # Reusable UI components
```

## Getting Started

```bash
# Clone the repository
git clone <your-repo-url>

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## Screens

1. **Event Setup Screen** – View existing events, create new ones
2. **Dashboard Screen** – Circular crowd indicator, stat cards, action buttons
3. **Check-in Screen** – Toggle between QR scanner and manual entry
4. **Logs/Search Screen** – Searchable list of all checked-in participants

## License

MIT
