import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:splash_app/models/epds_assessment.dart';
import 'package:splash_app/services/epds_service.dart';

void main() {
  group('EPDS validation', () {
    final service = EpdsService();

    test('rejects fewer than 10 answers', () {
      expect(() => service.calculateScore([0, 0, 0]), throwsArgumentError);
    });

    test('rejects invalid answer values', () {
      expect(
        () => service.calculateScore([0, 0, 0, 0, 0, 0, 0, 0, 0, -1]),
        throwsArgumentError,
      );
      expect(
        () => service.calculateScore([0, 0, 0, 0, 0, 0, 0, 0, 0, 4]),
        throwsArgumentError,
      );
    });

    test('accepts a valid set of 10 answers', () {
      expect(service.calculateScore(List.filled(10, 1)), 12);
    });

    test('rejects a response set that would produce a score below 0', () {
      expect(
        () => service.calculateScore([0, 0, 0, 0, 0, 0, 0, 0, 0, -1]),
        throwsArgumentError,
      );
    });

    test('rejects an out-of-range response that could exceed the score maximum', () {
      expect(
        () => service.calculateScore([3, 3, 3, 3, 3, 3, 3, 3, 0, 4]),
        throwsArgumentError,
      );
    });

    test('accepts the valid EPDS score boundaries', () {
      expect(service.calculateScore([0, 0, 0, 0, 0, 0, 0, 0, 3, 3]), 0);
      expect(service.calculateScore([3, 3, 3, 3, 3, 3, 3, 3, 0, 0]), 30);
    });
  });

  group('EPDS model parsing', () {
    late FakeFirebaseFirestore firestore;

    setUp(() {
      firestore = FakeFirebaseFirestore();
    });

    test('parses a valid Firestore assessment', () async {
      await firestore.collection('assessments').doc('assessment-1').set({
        'userId': 'user-1',
        'score': 14,
        'answers': [1, 2, 3, 0, 1, 2, 3, 0, 1, 2],
        'riskLevel': 'High Symptom Level',
        'selfHarmFlag': true,
        'completedAt': Timestamp.fromDate(DateTime(2026, 8, 28, 10)),
      });

      final snapshot = await firestore
          .collection('assessments')
          .doc('assessment-1')
          .get();
      final assessment = EpdsAssessment.fromFirestore(snapshot);

      expect(assessment.id, 'assessment-1');
      expect(assessment.userId, 'user-1');
      expect(assessment.score, 14);
      expect(assessment.answers, [1, 2, 3, 0, 1, 2, 3, 0, 1, 2]);
      expect(assessment.riskLevel, 'High Symptom Level');
      expect(assessment.selfHarmFlag, isTrue);
      expect(assessment.completedAt, DateTime(2026, 8, 28, 10));
    });

    test('handles a missing completedAt safely', () async {
      await firestore.collection('assessments').doc('assessment-2').set({
        'userId': 'user-1',
        'score': 5,
        'answers': [0, 0, 0, 0, 0, 0, 0, 0, 3, 3],
        'riskLevel': 'Minimal Symptoms',
      });

      final snapshot = await firestore
          .collection('assessments')
          .doc('assessment-2')
          .get();
      final assessment = EpdsAssessment.fromFirestore(snapshot);

      expect(assessment.completedAt, isNull);
      expect(assessment.answers, hasLength(10));
    });

    test('handles missing and malformed fields safely', () async {
      await firestore.collection('assessments').doc('assessment-3').set({
        'userId': 42,
        'score': 'not a score',
        'answers': 'not a list',
        'riskLevel': null,
        'selfHarmFlag': 'not a bool',
        'completedAt': 'not a timestamp',
      });

      final snapshot = await firestore
          .collection('assessments')
          .doc('assessment-3')
          .get();
      final assessment = EpdsAssessment.fromFirestore(snapshot);

      expect(assessment.userId, isEmpty);
      expect(assessment.score, 0);
      expect(assessment.answers, isEmpty);
      expect(assessment.riskLevel, isEmpty);
      expect(assessment.selfHarmFlag, isFalse);
      expect(assessment.completedAt, isNull);
    });
  });

  group('latest assessment and user isolation', () {
    late FakeFirebaseFirestore firestore;
    late MockFirebaseAuth auth;
    late EpdsService service;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'user-1'),
        signedIn: true,
      );
      service = EpdsService(firestore: firestore, auth: auth);
    });

    Future<void> addAssessment({
      required String userId,
      required String id,
      required int score,
      DateTime? completedAt,
    }) {
      return firestore
          .collection('users')
          .doc(userId)
          .collection('epds_assessments')
          .doc(id)
          .set({
            'userId': userId,
            'score': score,
            'answers': List.filled(10, 1),
            'riskLevel': 'Minimal Symptoms',
            'selfHarmFlag': false,
            if (completedAt != null)
              'completedAt': Timestamp.fromDate(completedAt),
          });
    }

    test('orders multiple assessments newest-first', () async {
      await addAssessment(
        userId: 'user-1',
        id: 'older',
        score: 8,
        completedAt: DateTime(2026, 8, 1),
      );
      await addAssessment(
        userId: 'user-1',
        id: 'newer',
        score: 16,
        completedAt: DateTime(2026, 8, 28),
      );
      await addAssessment(userId: 'user-1', id: 'no-date', score: 4);

      final history = await service.getAssessmentHistory('user-1');

      expect(history.map((assessment) => assessment.id), [
        'newer',
        'older',
        'no-date',
      ]);
    });

    test('returns the newest assessment as latest', () async {
      await addAssessment(
        userId: 'user-1',
        id: 'older',
        score: 8,
        completedAt: DateTime(2026, 8, 1),
      );
      await addAssessment(
        userId: 'user-1',
        id: 'newer',
        score: 16,
        completedAt: DateTime(2026, 8, 28),
      );

      final latest = await service.getLatestAssessment('user-1');

      expect(latest?.id, 'newer');
      expect(latest?.score, 16);
      expect(latest?.id, isNot('older'));
    });

    test('returns null when the user has no assessments', () async {
      expect(await service.getLatestAssessment('user-1'), isNull);
      expect(await service.getAssessmentHistory('user-1'), isEmpty);
    });

    test('does not retrieve another user assessment', () async {
      await addAssessment(
        userId: 'user-1',
        id: 'mine',
        score: 7,
        completedAt: DateTime(2026, 8, 28),
      );
      await addAssessment(
        userId: 'user-2',
        id: 'other-user',
        score: 30,
        completedAt: DateTime(2026, 8, 29),
      );

      final history = await service.getAssessmentHistory('user-1');

      expect(history.map((assessment) => assessment.id), ['mine']);
      await expectLater(
        service.getAssessmentHistory('user-2'),
        throwsA(isA<StateError>()),
      );
    });
  });
}
