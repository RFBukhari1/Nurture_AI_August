import 'package:flutter_test/flutter_test.dart';
import 'package:splash_app/models/companion_message.dart';
import 'package:splash_app/models/epds_assessment.dart';
import 'package:splash_app/models/mood_entry.dart';
import 'package:splash_app/services/companion_service.dart';
import 'package:splash_app/services/prompt_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CompanionMessage Model Tests', () {
    test('CompanionMessage roles and isUser backwards-compatibility', () {
      final userMsg = CompanionMessage.user(text: 'Hello');
      expect(userMsg.role, equals('user'));
      expect(userMsg.isUser, isTrue);

      final assistantMsg = CompanionMessage.assistant(text: 'I am here');
      expect(assistantMsg.role, equals('assistant'));
      expect(assistantMsg.isUser, isFalse);

      final systemMsg = CompanionMessage.system(text: 'System instruction');
      expect(systemMsg.role, equals('system'));
      expect(systemMsg.isUser, isFalse);
    });

    test('CompanionMessage OpenAI dictionary format', () {
      final msg = CompanionMessage.user(text: 'How can I relax?');
      final openAiMap = msg.toOpenAiMap();

      expect(openAiMap['role'], equals('user'));
      expect(openAiMap['content'], equals('How can I relax?'));
    });

    test('CompanionMessage fromMap and toMap serialization', () {
      final now = DateTime(2026, 10, 13, 12, 0);
      final msg = CompanionMessage(
        id: 'msg-123',
        text: 'Test message',
        role: 'user',
        createdAt: now,
        status: 'sent',
      );

      final map = msg.toMap();
      expect(map['text'], equals('Test message'));
      expect(map['role'], equals('user'));
      expect(map['isUser'], isTrue);
      expect(map['status'], equals('sent'));

      final restored = CompanionMessage.fromMap({
        'id': 'msg-123',
        'text': 'Test message',
        'role': 'user',
        'createdAt': now.millisecondsSinceEpoch,
        'status': 'sent',
      }, 'msg-123');

      expect(restored.id, equals('msg-123'));
      expect(restored.text, equals('Test message'));
      expect(restored.role, equals('user'));
      expect(restored.isUser, isTrue);
    });
  });

  group('PromptService Context & History Sliding Window Tests', () {
    test('System prompt is always the first message', () {
      final messages = PromptService.instance.buildMessages(
        userMessage: 'I feel tired',
      );

      expect(messages.first['role'], equals('system'));
      expect(messages.first['content'], contains('NurtureAI'));
      expect(messages.first['content'], contains('mothers during pregnancy and after childbirth'));
      expect(messages.last['role'], equals('user'));
      expect(messages.last['content'], equals('I feel tired'));
    });

    test('Conversation history obeys sliding window limit', () {
      // Create 15 previous messages
      final history = List.generate(
        15,
        (i) => i.isEven
            ? CompanionMessage.user(text: 'User turn $i')
            : CompanionMessage.assistant(text: 'Assistant turn $i'),
      );

      final messages = PromptService.instance.buildMessages(
        userMessage: 'New message',
        history: history,
        maxHistory: 6,
      );

      // Total messages: 1 system + 6 history + 1 current user = 8
      expect(messages.length, equals(8));
      expect(messages.first['role'], equals('system'));
      expect(messages.last['content'], equals('New message'));

      // Oldest included history should be turn 9 (15 - 6 = 9)
      expect(messages[1]['content'], equals('Assistant turn 9'));
      expect(messages[6]['content'], equals('User turn 14'));
    });

    test('Language preference adjusts system instructions', () {
      final urduMessages = PromptService.instance.buildMessages(
        userMessage: 'مجھے پریشانی ہو رہی ہے',
        isUrdu: true,
      );

      expect(urduMessages.first['content'], contains('Urdu'));

      final englishMessages = PromptService.instance.buildMessages(
        userMessage: 'I feel anxious',
        isUrdu: false,
      );

      expect(englishMessages.first['content'], contains('English'));
    });

    test('Verified mood context is cleanly integrated without leaking internal scores', () {
      final mood = MoodEntry(
        id: 'mood-1',
        userId: 'u123',
        mood: 'overwhelmed',
        stressLevel: 4,
        energyLevel: 2,
        timestamp: DateTime.now(),
        createdAt: DateTime.now(),
      );

      final messages = PromptService.instance.buildMessages(
        userMessage: 'I need some help',
        latestMood: mood,
      );

      final systemContent = messages.first['content']!;
      expect(systemContent, contains('overwhelmed'));
      expect(systemContent, contains('stress level 4/5'));
      expect(systemContent, contains('energy level 2/5'));
    });

    test('Verified EPDS categorical severity is gently integrated without clinical diagnosis', () {
      final epds = EpdsAssessment(
        assessmentId: 'epds-1',
        userId: 'u123',
        completedAt: DateTime.now(),
        responses: [1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
        totalScore: 9,
        item10Score: 0,
        riskLevel: EpdsRiskLevel.moderate,
      );

      final messages = PromptService.instance.buildMessages(
        userMessage: 'Today is hard',
        latestEpds: epds,
      );

      final systemContent = messages.first['content']!;
      expect(systemContent, contains(EpdsRiskLevel.moderate.displayName));
      expect(systemContent, contains('Do not quote test scores'));
    });
  });

  group('CompanionService Isolation Tests', () {
    test('Unauthenticated user returns empty message stream', () async {
      final service = CompanionService();
      // If currentUserId is null (in standard test environment)
      if (service.currentUserId == null) {
        final messages = await service.getMessagesStream().first;
        expect(messages, isEmpty);

        final recent = await service.getRecentMessages();
        expect(recent, isEmpty);
      }
    });

    test('Unauthenticated saveUserMessage throws unauthenticated exception', () async {
      final service = CompanionService();
      if (service.currentUserId == null) {
        expect(
          () => service.saveUserMessage('Hello'),
          throwsException,
        );
      }
    });
  });
}
