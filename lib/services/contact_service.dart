import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/personal_contact.dart';

class ContactService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addContact(PersonalContact contact) async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception('unauthenticated');

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('personal_contacts')
        .add(contact.toMap());
  }

  Future<void> deleteContact(String id) async {
    final User? user = _auth.currentUser;
    if (user == null) throw Exception('unauthenticated');

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('personal_contacts')
        .doc(id)
        .delete();
  }

  Stream<List<PersonalContact>> getContactsStream() {
    final User? user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('personal_contacts')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PersonalContact.fromFirestore(doc))
            .toList());
  }
}
