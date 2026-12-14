
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/incident.dart';

class IncidentService {
  IncidentService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('incidents');

  // Staff: all reports
  Stream<List<Incident>> watchAll() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Incident.fromDoc).toList());
  }

  // Student: only own reports
  Stream<List<Incident>> watchMine(String uid) {
    return _col
        .where('reporterId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Incident.fromDoc).toList());
  }

  Future<String> create(Incident incident) async {
    final ref = _col.doc();
    await ref.set(incident.toMap());
    return ref.id;
  }

  Future<void> updateDetails(
    String id, {
    required String title,
    required String description,
  }) {
    return _col.doc(id).update({
      'title': title.trim(),
      'description': description.trim(),
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> updateStatus(
    String id, {
    required IncidentStatus status,
    required String staffName,
    String? note,
  }) {
    final trimmed = note?.trim() ?? '';
    final change = StatusChange(
      status: status,
      changedBy: staffName,
      timestamp: DateTime.now(),
      note: trimmed,
    );
    return _col.doc(id).update({
      'status': status.value,
      'updatedAt': Timestamp.now(),
      if (trimmed.isNotEmpty) 'staffNote': trimmed,
      'statusHistory': FieldValue.arrayUnion([change.toMap()]),
    });
  }

  Future<void> delete(String id) => _col.doc(id).delete();

  Future<List<Incident>> findOpenDuplicates(
    IncidentCategory category,
    String location,
  ) async {
    final snap = await _col
        .where('category', isEqualTo: category.name)
        .where('location', isEqualTo: location)
        .get();

    return snap.docs
        .map(Incident.fromDoc)
        .where((i) => i.status != IncidentStatus.resolved)
        .toList();
  }
}
