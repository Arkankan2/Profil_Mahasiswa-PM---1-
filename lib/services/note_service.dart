import 'package:cloud_firestore/cloud_firestore.dart';

class NoteService {
  NoteService(String uid)
      : _col = FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('notes');

  final CollectionReference<Map<String, dynamic>> _col;

  Future<void> addNote(String title, String content) {
    return _col.add({
      'title': title,
      'content': content,
      'important': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateNote(
    String id, {
    required String title,
    required String content,
  }) {
    return _col.doc(id).update({
      'title': title,
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setImportant(String id, bool value) {
    return _col.doc(id).update({
      'important': value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteNote(String id) => _col.doc(id).delete();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchNotes({
    bool onlyImportant = false,
  }) {
    if (onlyImportant) {
      return _col.where('important', isEqualTo: true).snapshots();
    }
    return _col.orderBy('updatedAt', descending: true).snapshots();
  }
}
