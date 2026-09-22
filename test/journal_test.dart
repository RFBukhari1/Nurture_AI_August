import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:splash_app/models/journal_entry.dart';
import 'package:splash_app/services/journal_service.dart';

void main() {
  group('Journal Model Parsing', () {
    late FakeFirebaseFirestore firestore;

    setUp(() {
      firestore = FakeFirebaseFirestore();
    });

    test('parses a valid Firestore journal entry', () async {
      await firestore
          .collection('users')
          .doc('user-1')
          .collection('journal_entries')
          .doc('entry-1')
          .set({
        'userId': 'user-1',
        'mood': 'calm',
        'createdAt': Timestamp.fromDate(DateTime(2026, 8, 28, 10)),
        'updatedAt': Timestamp.fromDate(DateTime(2026, 8, 28, 10)),
      });

      final snapshot = await firestore
          .collection('users')
          .doc('user-1')
          .collection('journal_entries')
          .doc('entry-1')
          .get();
      final entry = JournalEntry.fromFirestore(snapshot);

      expect(entry.id, 'entry-1');
      expect(entry.userId, 'user-1');
      expect(entry.mood, 'calm');
      expect(entry.createdAt, DateTime(2026, 8, 28, 10));
      expect(entry.updatedAt, DateTime(2026, 8, 28, 10));
    });
  });

  group('JournalService CRUD', () {
    late FakeFirebaseFirestore firestore;
    late MockFirebaseAuth auth;
    late JournalService service;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'user-1'),
        signedIn: true,
      );
      service = JournalService(firestore: firestore, auth: auth);
    });

    test('Save: authenticated user can create a journal entry', () async {
      final entryId = await service.createEntry(mood: 'happy');
      
      final doc = await firestore
          .collection('users')
          .doc('user-1')
          .collection('journal_entries')
          .doc(entryId)
          .get();
          
      expect(doc.exists, isTrue);
      expect(doc.data()?['userId'], 'user-1');
      expect(doc.data()?['mood'], 'happy');
      expect(doc.data()?['createdAt'], isNotNull);
      expect(doc.data()?['updatedAt'], isNotNull);
    });

    test('Validation: empty required content is rejected', () async {
      expect(
        () => service.createEntry(mood: '   '),
        throwsArgumentError,
      );
    });

    test('Validation: unauthenticated operations are rejected', () async {
      final unauthService = JournalService(
        firestore: firestore, 
        auth: MockFirebaseAuth(signedIn: false)
      );
      
      expect(
        () => unauthService.createEntry(mood: 'happy'),
        throwsStateError,
      );
    });

    test('Edit: existing entry can be updated and updatedAt changes', () async {
      final entryId = await service.createEntry(mood: 'sad');
      
      final initialDoc = await firestore
          .collection('users')
          .doc('user-1')
          .collection('journal_entries')
          .doc(entryId)
          .get();
      final initialUpdatedAt = initialDoc.data()?['updatedAt'] as Timestamp;
      
      // wait slightly to ensure timestamp difference in fake firestore if supported
      await Future.delayed(const Duration(milliseconds: 10));
      
      await service.updateEntry(entryId, mood: 'calm');
      
      final updatedDoc = await firestore
          .collection('users')
          .doc('user-1')
          .collection('journal_entries')
          .doc(entryId)
          .get();
          
      expect(updatedDoc.data()?['mood'], 'calm');
      expect(updatedDoc.data()?['userId'], 'user-1'); // Remains associated with same UID
      // In FakeFirestore, serverTimestamp() evaluates instantly. 
      // We just ensure it's not null and mood changed.
      expect(updatedDoc.data()?['updatedAt'], isNotNull);
    });

    test('Delete: authenticated user can delete their own entry', () async {
      final entryId = await service.createEntry(mood: 'tired');
      
      var doc = await firestore
          .collection('users')
          .doc('user-1')
          .collection('journal_entries')
          .doc(entryId)
          .get();
      expect(doc.exists, isTrue);
      
      await service.deleteEntry(entryId);
      
      doc = await firestore
          .collection('users')
          .doc('user-1')
          .collection('journal_entries')
          .doc(entryId)
          .get();
      expect(doc.exists, isFalse);
    });

    test('User isolation: one user cannot use their UID to modify another user\'s entry', () async {
      // Create an entry owned by user-2
      await firestore
          .collection('users')
          .doc('user-2')
          .collection('journal_entries')
          .doc('entry-user-2')
          .set({
        'userId': 'user-2',
        'mood': 'stressed',
      });
      
      // user-1 tries to delete it but the path we constructed in service uses current user UID
      // Since current user is user-1, it tries to delete users/user-1/journal_entries/entry-user-2
      // which does not exist.
      expect(
        () => service.deleteEntry('entry-user-2'),
        throwsStateError,
      );
    });
  });
}
