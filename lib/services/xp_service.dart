import 'package:cloud_firestore/cloud_firestore.dart';

class XPService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addXP(String userId, int xp) async {
    final userDoc = _db.collection('users').doc(userId);
    await userDoc.update({'xp': FieldValue.increment(xp)});
  }

  Future<void> addAchievement(String userId, String achievementId) async {
    final userDoc = _db.collection('users').doc(userId);
    await userDoc.update({
      'achievements': FieldValue.arrayUnion([achievementId])
    });
  }
}
