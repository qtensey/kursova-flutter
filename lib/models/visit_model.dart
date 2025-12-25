import 'package:cloud_firestore/cloud_firestore.dart';

class Visit {
  final String id;
  final String doctorName;
  final String specialty;
  final DateTime date;
  final String notes;

  Visit({
    required this.id,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.notes,
  });

  // Для відправки в Firebase (JSON map)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'doctorName': doctorName,
      'specialty': specialty,
      'date': Timestamp.fromDate(date), // Конвертуємо DateTime у Timestamp
      'notes': notes,
    };
  }

  // Отримання з Firebase
  factory Visit.fromMap(Map<String, dynamic> map) {
    return Visit(
      id: map['id'] ?? '',
      doctorName: map['doctorName'] ?? '',
      specialty: map['specialty'] ?? '',
      // Конвертуємо Timestamp назад у DateTime
      date: (map['date'] as Timestamp).toDate(),
      notes: map['notes'] ?? '',
    );
  }
}