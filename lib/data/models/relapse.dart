import 'dart:convert';

class Relapse {
  final String id;
  final DateTime date;
  final List<String> triggers;
  final int intensity; // 1-10
  final String? notes;

  Relapse({
    required this.id,
    required this.date,
    required this.triggers,
    required this.intensity,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'triggers': jsonEncode(triggers),
      'intensity': intensity,
      'notes': notes,
      'created_at': date.toIso8601String(),
    };
  }

  factory Relapse.fromMap(Map<String, dynamic> map) {
    return Relapse(
      id: map['id'],
      date: DateTime.parse(map['date']),
      triggers: List<String>.from(jsonDecode(map['triggers'] ?? '[]')),
      intensity: map['intensity'] ?? 5,
      notes: map['notes'],
    );
  }
}

/// Available triggers
const List<String> availableTriggers = [
  'Stress',
  'Lonely',
  'Bored',
  'Late Night',
  'Anxiety',
  'Other',
];