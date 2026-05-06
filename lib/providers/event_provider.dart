import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/event.dart';
import '../models/participant.dart';
import '../services/database_service.dart';

/// Provider that manages all event and participant state.
class EventProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  final Uuid _uuid = const Uuid();

  List<Event> _events = [];
  Event? _selectedEvent;
  List<Participant> _participants = [];
  bool _isLoading = false;
  String? _errorMessage;

  // ─── Getters ───────────────────────────────────────────────

  List<Event> get events => _events;
  Event? get selectedEvent => _selectedEvent;
  List<Participant> get participants => _participants;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ─── Event Operations ─────────────────────────────────────

  /// Loads all events from the database.
  Future<void> loadEvents() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _events = await _dbService.getEvents();
    } catch (e) {
      _errorMessage = 'Failed to load events: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Creates a new event and persists it.
  Future<bool> createEvent({
    required String name,
    required DateTime dateTime,
    required int maxCapacity,
  }) async {
    _errorMessage = null;

    if (name.trim().isEmpty) {
      _errorMessage = 'Event name cannot be empty.';
      notifyListeners();
      return false;
    }
    if (maxCapacity <= 0) {
      _errorMessage = 'Maximum capacity must be greater than 0.';
      notifyListeners();
      return false;
    }

    try {
      final event = Event(
        id: _uuid.v4(),
        name: name.trim(),
        dateTime: dateTime,
        maxCapacity: maxCapacity,
      );
      await _dbService.insertEvent(event);
      _events.insert(0, event);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create event: $e';
      notifyListeners();
      return false;
    }
  }

  /// Selects an event and loads its participants.
  Future<void> selectEvent(Event event) async {
    _selectedEvent = event;
    _errorMessage = null;
    notifyListeners();
    await loadParticipants();
  }

  /// Deletes an event.
  Future<void> deleteEvent(String eventId) async {
    try {
      await _dbService.deleteEvent(eventId);
      _events.removeWhere((e) => e.id == eventId);
      if (_selectedEvent?.id == eventId) {
        _selectedEvent = null;
        _participants = [];
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to delete event: $e';
      notifyListeners();
    }
  }

  // ─── Participant / Check-in Operations ────────────────────

  /// Loads participants for the currently selected event.
  Future<void> loadParticipants() async {
    if (_selectedEvent == null) return;

    try {
      _participants = await _dbService.getParticipants(_selectedEvent!.id);
      // Refresh checked-in count
      final count = await _dbService.getCheckedInCount(_selectedEvent!.id);
      _selectedEvent = _selectedEvent!.copyWith(checkedInCount: count);
      // Update the event in the list too
      final idx = _events.indexWhere((e) => e.id == _selectedEvent!.id);
      if (idx != -1) {
        _events[idx] = _selectedEvent!;
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load participants: $e';
      notifyListeners();
    }
  }

  /// Checks in a participant. Returns a message string.
  Future<String> checkInParticipant({
    required String participantId,
    required String name,
  }) async {
    if (_selectedEvent == null) {
      return 'No event selected.';
    }

    final pId = participantId.trim();
    final pName = name.trim();

    if (pId.isEmpty) {
      return 'Participant ID cannot be empty.';
    }
    if (pName.isEmpty) {
      return 'Participant name cannot be empty.';
    }

    // Check capacity
    if (_selectedEvent!.checkedInCount >= _selectedEvent!.maxCapacity) {
      return 'Event is at full capacity! Cannot check in.';
    }

    // Check duplicate
    final isDuplicate =
        await _dbService.isParticipantCheckedIn(pId, _selectedEvent!.id);
    if (isDuplicate) {
      return 'Participant "$pId" is already checked in!';
    }

    try {
      final participant = Participant(
        id: _uuid.v4(),
        participantId: pId,
        name: pName,
        eventId: _selectedEvent!.id,
        checkInTime: DateTime.now(),
      );

      await _dbService.insertParticipant(participant);

      // Update local state
      final newCount = _selectedEvent!.checkedInCount + 1;
      await _dbService.updateCheckedInCount(_selectedEvent!.id, newCount);
      _selectedEvent = _selectedEvent!.copyWith(checkedInCount: newCount);

      final idx = _events.indexWhere((e) => e.id == _selectedEvent!.id);
      if (idx != -1) {
        _events[idx] = _selectedEvent!;
      }

      _participants.insert(0, participant);
      notifyListeners();

      return 'SUCCESS: $pName ($pId) checked in successfully!';
    } catch (e) {
      return 'Failed to check in: $e';
    }
  }

  /// Searches participants by ID or name.
  Future<void> searchParticipants(String query) async {
    if (_selectedEvent == null) return;

    try {
      if (query.trim().isEmpty) {
        _participants = await _dbService.getParticipants(_selectedEvent!.id);
      } else {
        _participants =
            await _dbService.searchParticipants(_selectedEvent!.id, query);
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Search failed: $e';
      notifyListeners();
    }
  }

  /// Clears error message.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
