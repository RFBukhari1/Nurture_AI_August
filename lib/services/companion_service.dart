import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/companion_message.dart';

class CompanionService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> sendMessage(String text, bool isUser) async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception('unauthenticated');

    final message = CompanionMessage(
      text: text,
      isUser: isUser,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('companion_messages')
        .add(message.toMap());
  }

  Stream<List<CompanionMessage>> getMessagesStream() {
    final User? user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('companion_messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CompanionMessage.fromFirestore(doc))
            .toList());
  }
}
