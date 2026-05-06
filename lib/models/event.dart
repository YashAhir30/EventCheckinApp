/// Model representing an Event.
class Event {
  final String id;
  final String name;
  final DateTime dateTime;
  final int maxCapacity;
  final int checkedInCount;
  final DateTime createdAt;

  Event({
    required this.id,
    required this.name,
    required this.dateTime,
    required this.maxCapacity,
    this.checkedInCount = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Creates a copy of this event with optional overrides.
  Event copyWith({
    String? id,
    String? name,
    DateTime? dateTime,
    int? maxCapacity,
    int? checkedInCount,
    DateTime? createdAt,
  }) {
    return Event(
      id: id ?? this.id,
      name: name ?? this.name,
      dateTime: dateTime ?? this.dateTime,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      checkedInCount: checkedInCount ?? this.checkedInCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Creates an Event from a database map.
  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'] as String,
      name: map['name'] as String,
      dateTime: DateTime.parse(map['dateTime'] as String),
      maxCapacity: map['maxCapacity'] as int,
      checkedInCount: map['checkedInCount'] as int? ?? 0,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  /// Converts this Event to a database map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dateTime': dateTime.toIso8601String(),
      'maxCapacity': maxCapacity,
      'checkedInCount': checkedInCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Returns the remaining capacity.
  int get remainingCapacity => maxCapacity - checkedInCount;

  /// Returns the crowd level status.
  CrowdLevel get crowdLevel {
    final percentage = checkedInCount / maxCapacity;
    if (percentage >= 0.9) return CrowdLevel.full;
    if (percentage >= 0.6) return CrowdLevel.moderate;
    return CrowdLevel.safe;
  }

  /// Returns the occupancy percentage (0.0 - 1.0).
  double get occupancyPercentage =>
      maxCapacity > 0 ? checkedInCount / maxCapacity : 0.0;
}

/// Enum representing crowd level status.
enum CrowdLevel { safe, moderate, full }
