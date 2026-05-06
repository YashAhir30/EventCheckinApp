/// Model representing a Participant check-in record.
class Participant {
  final String id;
  final String participantId;
  final String name;
  final String eventId;
  final DateTime checkInTime;
  final bool isCheckedIn;

  Participant({
    required this.id,
    required this.participantId,
    required this.name,
    required this.eventId,
    required this.checkInTime,
    this.isCheckedIn = true,
  });

  /// Creates a copy with optional overrides.
  Participant copyWith({
    String? id,
    String? participantId,
    String? name,
    String? eventId,
    DateTime? checkInTime,
    bool? isCheckedIn,
  }) {
    return Participant(
      id: id ?? this.id,
      participantId: participantId ?? this.participantId,
      name: name ?? this.name,
      eventId: eventId ?? this.eventId,
      checkInTime: checkInTime ?? this.checkInTime,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
    );
  }

  /// Creates a Participant from a database map.
  factory Participant.fromMap(Map<String, dynamic> map) {
    return Participant(
      id: map['id'] as String,
      participantId: map['participantId'] as String,
      name: map['name'] as String,
      eventId: map['eventId'] as String,
      checkInTime: DateTime.parse(map['checkInTime'] as String),
      isCheckedIn: (map['isCheckedIn'] as int? ?? 1) == 1,
    );
  }

  /// Converts this Participant to a database map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'participantId': participantId,
      'name': name,
      'eventId': eventId,
      'checkInTime': checkInTime.toIso8601String(),
      'isCheckedIn': isCheckedIn ? 1 : 0,
    };
  }
}
