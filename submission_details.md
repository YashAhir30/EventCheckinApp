# StudentID_EventCheckinApp

## Smart Event Check-in & Crowd Management App

### App Overview

EventFlow is a Flutter-based mobile application designed to solve the challenges of managing participant entry at large-scale events organized by universities and organizations. The app digitizes the entire check-in process, replacing inefficient manual entry systems that cause long queues, duplicate entries, and poor crowd visibility.

---

## Features Implemented

### 1. Event Setup Screen
The Event Setup Screen serves as the home screen of the application. It displays a list of all created events with their current crowd status. Each event card shows:
- Event name and date/time
- A color-coded crowd level badge (Safe / Moderate / Full)
- A progress bar showing current occupancy
- Checked-in count vs. total capacity

Organizers can create a new event by tapping the floating action button (+), which opens a bottom sheet with fields for Event Name, Date (via date picker), Time (via time picker), and Maximum Capacity. Events can also be deleted with a confirmation dialog.

### 2. Dashboard Screen (Live Attendance Overview)
The Dashboard provides a real-time overview of the selected event's attendance. It features:
- A large circular progress indicator showing the occupancy percentage
- Color-coded crowd level status (Green = Safe, Yellow = Moderate, Red = Full)
- Three stat cards displaying: Total Capacity, Checked-In count, and Remaining Capacity
- Action buttons to navigate to the Check-in Screen or Logs Screen

All values update in real-time as participants are checked in.

### 3. Check-in Screen (QR + Manual Entry)
The Check-in Screen offers two modes, toggled with styled buttons:
- **QR Scanner Mode**: Uses the device camera to scan QR codes. Expected format is "ParticipantID:Name" or just "ParticipantID".
- **Manual Entry Mode**: A form with Participant ID and Name fields with validation.

Upon check-in, a dialog appears showing success (with participant details) or failure (with the reason — duplicate entry, full capacity, or invalid data). The system:
- Prevents duplicate entries for the same event
- Enforces the maximum capacity limit
- Provides clear, visual feedback for every action

### 4. Logs/Search Screen
The Logs Screen displays all checked-in participants for the selected event. Features include:
- A search bar to filter participants by ID or name in real-time
- Each entry shows: participant name, ID, check-in status badge, and time of entry
- Participant avatars with the first letter of their name
- Total participant count header

### 5. Offline-First Architecture
All data is stored locally using SQLite (sqflite package). The app works completely offline:
- Event creation persists locally
- Check-ins are stored in the local database
- Participant search queries the local database
- No internet connection is required for any functionality

### 6. Validation & Error Handling
- Empty field validation on all forms
- Duplicate entry detection with clear error messages
- Capacity limit enforcement with user-friendly alerts
- Invalid QR code handling
- Form validation with inline error messages

---

## Technical Architecture

| Layer              | Implementation                  |
| ------------------ | ------------------------------- |
| UI Framework       | Flutter (Material Design 3)     |
| State Management   | Provider (ChangeNotifier)       |
| Local Database     | SQLite via sqflite package      |
| QR Code Scanning   | mobile_scanner plugin           |
| Unique ID Gen      | uuid package                    |
| Date Formatting    | intl package                    |
| Design Pattern     | MVVM-inspired with services     |

### Database Schema
- **events** table: id, name, dateTime, maxCapacity, checkedInCount, createdAt
- **participants** table: id, participantId, name, eventId, checkInTime, isCheckedIn
- Unique index on (participantId, eventId) for O(1) duplicate detection

---

## Screenshots

> [Insert screenshots of all 4 screens here]
> 1. Event Setup Screen (empty state + with events)
> 2. Dashboard Screen (with crowd level indicator)
> 3. Check-in Screen (QR mode + Manual mode)
> 4. Logs/Search Screen (with participants listed)

---

## Future Scope

1. **Firebase Cloud Sync**: Integrate Firebase Firestore for real-time cloud synchronization across multiple devices, enabling a team of organizers to manage check-ins simultaneously.

2. **QR Code Generation**: Add the ability to generate and share QR codes for registered participants directly from the app or via email.

3. **Pre-registered Participant Lists**: Allow organizers to import a CSV or Excel file of pre-registered participants, enabling the app to validate against a known list.

4. **Analytics & Reports**: Post-event analytics with charts showing check-in patterns over time, peak hours, and attendance statistics that can be exported as PDF reports.

5. **Multi-Event Management**: Support managing multiple concurrent events with separate dashboards and unified reporting.

6. **Push Notifications**: Alert organizers when capacity reaches certain thresholds (e.g., 80%, 90%, 100%).

7. **Role-Based Access**: Add different user roles (Admin, Scanner, Viewer) with appropriate permissions.

8. **NFC Support**: Extend check-in methods to include NFC tag scanning for faster entry.

9. **Dark/Light Theme Toggle**: Allow users to switch between dark and light themes.

10. **Internationalization**: Support multiple languages for use in international events.

---

## Conclusion

The Smart Event Check-in & Crowd Management App successfully addresses the core challenges faced by universities and organizations conducting large-scale events. By digitizing the check-in process through QR code scanning and manual entry, the application eliminates long queues and reduces human error. The real-time dashboard provides organizers with instant visibility into crowd levels, enabling proactive crowd management decisions.

The offline-first architecture, powered by SQLite, ensures that the app remains fully functional even in areas with poor network connectivity — a common scenario at large outdoor events or venues with congested networks. The clean, modular code structure using the Provider pattern makes the application maintainable and easily extensible.

Key achievements of this project include:
- A premium, modern UI with glassmorphism design and smooth animations
- Robust duplicate entry prevention and capacity enforcement
- Complete offline functionality with local data persistence
- Intuitive user experience requiring minimal training for event staff
- Clean, well-documented code following Flutter best practices

This solution provides a solid foundation that can be extended with cloud sync, analytics, and additional check-in methods to serve increasingly complex event management needs.
