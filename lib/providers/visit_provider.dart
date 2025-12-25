import 'package:flutter/foundation.dart'; // Додано для debugPrint
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/visit_model.dart';

class VisitProvider with ChangeNotifier {
  List<Visit> _visits = [];
  String _searchQuery = '';
  final String? userId;

  VisitProvider(this.userId);

  List<Visit> get visits {
    // Якщо користувач вийшов, повертаємо пустий список
    if (userId == null) return [];

    if (_searchQuery.isEmpty) {
      _visits.sort((a, b) => b.date.compareTo(a.date));
      return _visits;
    } else {
      final query = _searchQuery.toLowerCase();
      return _visits.where((visit) {
        return visit.doctorName.toLowerCase().contains(query) ||
            visit.specialty.toLowerCase().contains(query) ||
            visit.notes.toLowerCase().contains(query);
      }).toList();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  CollectionReference? get _visitsCollection {
    if (userId == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('visits');
  }

  Future<void> loadVisits() async {
    if (_visitsCollection == null) {
      _visits = [];
      notifyListeners();
      return;
    }

    try {
      final snapshot = await _visitsCollection!.get();
      _visits = snapshot.docs.map((doc) {
        return Visit.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
      notifyListeners();
    } catch (e) {
      debugPrint("Помилка завантаження: $e");
    }
  }

  Future<void> addVisit(Visit visit) async {
    if (_visitsCollection == null) return;
    _visits.add(visit);
    notifyListeners();
    await _visitsCollection!.doc(visit.id).set(visit.toMap());
  }

  Future<void> updateVisit(Visit updatedVisit) async {
    if (_visitsCollection == null) return;
    final index = _visits.indexWhere((v) => v.id == updatedVisit.id);
    if (index >= 0) {
      _visits[index] = updatedVisit;
      notifyListeners();
      await _visitsCollection!.doc(updatedVisit.id).update(updatedVisit.toMap());
    }
  }

  Future<void> deleteVisit(String id) async {
    if (_visitsCollection == null) return;
    _visits.removeWhere((v) => v.id == id);
    notifyListeners();
    await _visitsCollection!.doc(id).delete();
  }
}