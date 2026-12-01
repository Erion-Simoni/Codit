import 'package:cloud_firestore/cloud_firestore.dart';

class ProgressService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> updateProgress(String userId, String courseId, double percent) async {
    await _db.collection('progress').doc(userId).set({courseId: percent}, SetOptions(merge: true));
  }

  Future<Map<String, double>> fetchProgress(String userId) async {
    final doc = await _db.collection('progress').doc(userId).get();
    if (!doc.exists) return {};
    final data = doc.data() ?? {};
    return data.map((key, value) => MapEntry(key, (value as num).toDouble()));
  }
}
