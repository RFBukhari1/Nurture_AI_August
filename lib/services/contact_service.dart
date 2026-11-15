<<<<<<< HEAD
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/personal_contact.dart';
import 'local_storage_service.dart';

/// Service managing Personal Safety/Emergency Contacts.
/// Offline-First: caches contacts in Hive (`safety_contacts_{uid}`) with 256-bit AES encryption
/// and syncs to Cloud Firestore (`users/{uid}/personal_contacts`).
=======
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/personal_contact.dart';

>>>>>>> origin/main
class ContactService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

<<<<<<< HEAD
  String? get _currentUid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>>? _contactsCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('personal_contacts');
  }

  /// Adds a personal safety contact offline-first (Hive + Firestore).
  Future<void> addContact(PersonalContact contact) async {
    final uid = _currentUid;
    if (uid == null) throw Exception('unauthenticated');

    final collection = _contactsCollection(uid);
    if (collection == null) throw Exception('Firestore not initialized');

    final docRef = collection.doc();
    final contactWithId = PersonalContact(
      id: docRef.id,
      name: contact.name,
      relationship: contact.relationship,
      phoneNumber: contact.phoneNumber,
      createdAt: contact.createdAt,
    );

    // 1. Immediately cache in Hive for offline access
    await LocalStorageService.instance.saveSingleSafetyContact(uid, contactWithId);

    // 2. Persist to Firestore or queue offline task
    try {
      await docRef.set(contactWithId.toMap());
    } catch (e) {
      debugPrint('[ContactService] Firestore addContact failed, queueing offline sync: $e');
      await LocalStorageService.instance.queuePendingSync(PendingSyncItem(
        id: 'sync_contact_${docRef.id}',
        uid: uid,
        collection: 'personal_contacts',
        documentId: docRef.id,
        action: 'create',
        payload: {
          'id': docRef.id,
          'name': contactWithId.name,
          'relationship': contactWithId.relationship,
          'phoneNumber': contactWithId.phoneNumber,
          'createdAt': contactWithId.createdAt.toIso8601String(),
        },
        createdAt: DateTime.now(),
      ));
    }
  }

  /// Deletes a safety contact offline-first (Hive + Firestore).
  Future<void> deleteContact(String id) async {
    final uid = _currentUid;
    if (uid == null) throw Exception('unauthenticated');

    // 1. Delete from Hive local storage
    await LocalStorageService.instance.deleteSafetyContact(uid, id);

    // 2. Delete from Firestore or queue offline task
    try {
      final collection = _contactsCollection(uid);
      await collection?.doc(id).delete();
    } catch (e) {
      debugPrint('[ContactService] Firestore deleteContact failed, queueing offline sync: $e');
      await LocalStorageService.instance.queuePendingSync(PendingSyncItem(
        id: 'sync_del_contact_$id',
        uid: uid,
        collection: 'personal_contacts',
        documentId: id,
        action: 'delete',
        payload: {},
        createdAt: DateTime.now(),
      ));
    }
  }

  /// Streams safety contacts with offline fallback.
  Stream<List<PersonalContact>> getContactsStream() {
    final uid = _currentUid;
    if (uid == null) return Stream.value([]);

    final collection = _contactsCollection(uid);
    if (collection == null) {
      return Stream.fromFuture(LocalStorageService.instance.getCachedSafetyContacts(uid));
    }

    return collection
        .orderBy('createdAt', descending: false)
        .snapshots()
        .asyncMap((snapshot) async {
      final cloudList = snapshot.docs
          .map((doc) => PersonalContact.fromFirestore(doc))
          .toList();
      if (cloudList.isNotEmpty) {
        await LocalStorageService.instance.saveSafetyContacts(uid, cloudList);
      }
      return cloudList;
    }).handleError((error) async {
      debugPrint('[ContactService] Error in contacts stream, falling back to Hive: $error');
      return await LocalStorageService.instance.getCachedSafetyContacts(uid);
    });
  }

  /// Direct retrieval of contacts (cached + cloud).
  Future<List<PersonalContact>> getContacts() async {
    final uid = _currentUid;
    if (uid == null) return [];

    final cached = await LocalStorageService.instance.getCachedSafetyContacts(uid);

    try {
      final snapshot = await _contactsCollection(uid)
          ?.orderBy('createdAt', descending: false)
          .get();
      if (snapshot != null && snapshot.docs.isNotEmpty) {
        final list = snapshot.docs
            .map((doc) => PersonalContact.fromFirestore(doc))
            .toList();
        await LocalStorageService.instance.saveSafetyContacts(uid, list);
        return list;
      }
    } catch (e) {
      debugPrint('[ContactService] Cloud fetch failed, returning Hive cache: $e');
    }

    return cached;
=======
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
>>>>>>> origin/main
  }
}
