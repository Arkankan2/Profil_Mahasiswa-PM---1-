import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class ProfileService {
  final CollectionReference<Map<String, dynamic>> _users =
      FirebaseFirestore.instance.collection('users');

  Future<void> save(String uid, User profile) {
    return _users.doc(uid).set({
      ...profile.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<User?> get(String uid) async {
    final snap = await _users.doc(uid).get();
    final data = snap.data();
    return data == null ? null : User.fromMap(data);
  }

  Stream<User?> watch(String uid) {
    return _users.doc(uid).snapshots().map((snap) {
      final data = snap.data();
      return data == null ? null : User.fromMap(data);
    });
  }

  Future<void> update(String uid, Map<String, Object?> data) {
    return _users.doc(uid).set(data, SetOptions(merge: true));
  }
}
