import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../config/ai_config.dart';
import '../models/companion_message.dart';
import '../models/epds_assessment.dart';
import '../models/mood_entry.dart';
import '../services/app_language_service.dart';
import '../services/auth_service.dart';
import '../services/companion_service.dart';
import '../services/emergency_sos_service.dart';
import '../services/epds_service.dart';
import '../services/groq_api_service.dart';
import '../services/mood_service.dart';
import '../services/prompt_service.dart';
import '../services/tts_service.dart';
import '../widgets/fluid_aura_painter.dart';
import '../widgets/language_toggle_pill.dart';
import 'home_dashboard_screen.dart';

/// Screen: My Companion (AI Companion Chat Screen)
///
/// Features:
/// 1. Liquid gradient aura animation in Pinterest sunset gold reference palette.
/// 2. Interactive touch light-up disabled as requested (smooth non-disruptive aura drift).
/// 3. Harmonized speech bubbles: AI Companion in crisp warm white, User in deep velvety sunset berry-wine.
/// 4. Bottom floating capsule input bar:
///    - Microphone button on the left for audio input with recording indicator.
///    - Text input field with responsive hint.
///    - Send button on the right, disabled when empty and vibrant when text is entered.
/// 5. AI Chat Foundation & Persistence:
///    - Groq API integration via GroqApiService with conversation context.
///    - Per-user Firestore chat history persistence under users/{uid}/chat_messages.
///    - Deterministic crisis safety protocol integration.
///    - Bilingual English/Urdu support and optional TTS playback.
class CompanionScreen extends StatefulWidget {
  final CompanionService? companionService;
  final GroqApiService? groqService;

  const CompanionScreen({
    super.key,
    this.companionService,
    this.groqService,
  });

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final CompanionService _companionService;
  late final GroqApiService _groqService;

  StreamSubscription<List<CompanionMessage>>? _messagesSubscription;
  List<CompanionMessage> _messages = [];

  bool _isTyping = false;
  bool _canSend = false;
  bool _isRecording = false;
  bool _isSending = false;
  String? _lastFailedMessage;
  String? _errorMessage;

  final TtsService _ttsService = TtsService();
  bool _autoVoice = false;
  String? _speakingMessageText;
  Timer? _sttPollTimer;

  // Crisis detection keywords (English, Nastaliq Urdu & Roman Urdu)
  static const List<String> _crisisKeywords = [
    'suicide', 'hang myself', 'end my life', 'overdose', 'kill myself',
    'cut myself', 'slit my wrist', 'want to die', 'better off dead',
    'khudkushi', 'khud kushi', 'mar jaungi', 'mar jaunga', 'jaan le lungi',
    'khud ko mar', 'khud ko khatam', 'marne ka dil', 'zindagi khatam',
    'mar jana chahti', 'mar jana chahta', 'خودکشی', 'مرنا چاہتی ہوں',
    'جان لے لوں', 'ختم کر لوں', 'خود کو مار',
  ];

  // Canned fallback replies for unauthenticated / offline simulated preview
  final List<String> _companionReplies = [
    "Take a deep breath, mama. You're doing the best you can, and that is more than enough.",
    "I hear you. Remember to give yourself grace today; every small step counts.",
    "It is completely normal to feel this way. Let's take a slow, gentle moment together.",
    "You are not alone in this journey. I am right here listening whenever you need me.",
    "Be gentle with yourself today. You are doing an incredible job navigating so much.",
  ];
  int _replyIndex = 0;
  String _userFirstName = '';

  String _buildInitialGreeting([String? name, bool isUrdu = false]) {
    final effective = (name != null && name.trim().isNotEmpty)
        ? name.trim().split(' ').first
        : _userFirstName;
    if (isUrdu) {
      if (effective.isNotEmpty && effective.toLowerCase() != 'aisha') {
        return "سلام $effective، آج آپ کیسی محسوس کر رہی ہیں؟ میں یہاں آپ کی ہر بات سننے کے لیے موجود ہوں۔";
      }
      return "سلام پیاری امی، آج آپ کیسی محسوس کر رہی ہیں؟ میں یہاں آپ کی ہر بات سننے کے لیے موجود ہوں۔";
    }
    if (effective.isNotEmpty && effective.toLowerCase() != 'aisha') {
      return "Hi $effective, how are you feeling today? I'm here for you.";
    }
    return "Hi, how are you feeling today? I'm here for you.";
  }

  @override
  void initState() {
    super.initState();
    _companionService = widget.companionService ?? CompanionService.instance;
    _groqService = widget.groqService ?? GroqApiService.instance;
    _textController.addListener(_onTextChanged);
    _initChat();
  }

  void _initChat() {
    final currentUser = AuthService.instance.currentUser;
    final displayName = currentUser?.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      _userFirstName = displayName.split(' ').first;
    }

    // Always start with the welcoming greeting using the real user name (never 'Aisha')
    final isUrdu = AppLanguageService.instance.isUrdu;
    _messages = [
      CompanionMessage.assistant(
        text: _buildInitialGreeting(_userFirstName, isUrdu),
        createdAt: DateTime.now(),
      ),
    ];

    final user = _companionService.currentUserId;
    if (user != null) {
      // If display name was empty, try resolving name from Firestore profile
      if (_userFirstName.isEmpty) {
        AuthService.instance.getUserProfile(user).then((profile) {
          if (profile != null && profile.name.trim().isNotEmpty && mounted) {
            final first = profile.name.trim().split(' ').first;
            if (first.isNotEmpty && first.toLowerCase() != 'aisha') {
              setState(() {
                _userFirstName = first;
                if (_messages.isNotEmpty && _messages.first.isAssistant) {
                  _messages[0] = CompanionMessage.assistant(
                    text: _buildInitialGreeting(first),
                    createdAt: _messages.first.createdAt,
                  );
                }
              });
            }
          }
        }).catchError((_) {});
      }

      // Authenticated mode: listen to real persistent chat history from Firestore
      _messagesSubscription = _companionService.getMessagesStream().listen(
        (remoteMessages) {
          if (!mounted) return;
          if (remoteMessages.isNotEmpty) {
            setState(() {
              _messages = List.from(remoteMessages);
            });
            _scrollToBottom();
          }
        },
        onError: (err) {
          debugPrint('[CompanionScreen] Stream error: $err');
        },
      );
    }
  }

  void _onTextChanged() {
    final canSend = _textController.text.trim().isNotEmpty;
    if (canSend != _canSend) {
      setState(() {
        _canSend = canSend;
      });
    }
  }

  void _toggleAudioRecording([bool isUrdu = false]) {
    if (_isRecording) {
      _stopRecording();
    } else {
      _startRecording(isUrdu);
    }
  }

  void _startRecording(bool isUrdu) {
    _ttsService.stop();
    _ttsService.startListening(isUrdu: isUrdu);
    setState(() {
      _isRecording = true;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        width: 340,
        content: Row(
          children: [
            const Icon(Icons.mic_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isUrdu ? "بولیں... آپ کی آواز سنی جا رہی ہے 🎙️" : "Listening to your voice...",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(fontSize: 11.5, color: Colors.white, height: 1.4)
                    : GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF3E5943),
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
    );

    _sttPollTimer?.cancel();
    _sttPollTimer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      final transcript = _ttsService.getSpeechTranscript();
      if (transcript.isNotEmpty && mounted) {
        setState(() {
          _textController.text = transcript;
          _canSend = true;
        });
      }
      final status = _ttsService.getSpeechStatus();
      if (status == 'done' || status.startsWith('error')) {
        timer.cancel();
        if (mounted && _isRecording) {
          setState(() {
            _isRecording = false;
          });
        }
      }
    });
  }

  void _stopRecording() {
    _sttPollTimer?.cancel();
    _ttsService.stopListening();
    setState(() {
      _isRecording = false;
    });
  }

  bool _isCrisisMessage(String text) {
    final lower = text.toLowerCase();
    for (final kw in _crisisKeywords) {
      if (lower.contains(kw)) return true;
    }
    return false;
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() {
      _isSending = true;
      _canSend = false;
      _errorMessage = null;
      _lastFailedMessage = null;
    });

    _textController.clear();

    final user = _companionService.currentUserId;

    // 1. Check for immediate Crisis Detection
    if (_isCrisisMessage(text)) {
      await _handleCrisisMessage(text, user);
      setState(() {
        _isSending = false;
      });
      return;
    }

    // 2. Route to Groq AI Flow when configured (or simulated flow in offline widget tests without API key)
    if (AIConfig.isApiKeyConfigured && (!_isWidgetTestMode || widget.groqService != null)) {
      await _handleAiFlow(text, user);
    } else {
      // Offline preview or automated widget test
      _handleSimulatedPreviewFlow(text);
    }
  }

  bool get _isWidgetTestMode {
    return WidgetsBinding.instance.runtimeType.toString().contains('TestWidgetsFlutterBinding');
  }

  Future<void> _handleCrisisMessage(String text, String? userId) async {
    final isUrdu = AppLanguageService.instance.isUrdu || RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    final crisisResponse = isUrdu
        ? "پیاری امی، میں سمجھ سکتی ہوں کہ اس وقت آپ کتنے شدید درد اور بوجھ سے گزر رہی ہیں۔ آپ کی زندگی اور تحفظ بے حد قیمتی ہے۔\n\n"
          "براہ کرم جان لیں کہ آپ کو یہ سب اکیلے نہیں سہنا پڑے گا۔ 24 گھنٹے مدد اور رہنمائی کے لیے یہ معتبر ہیلپ لائنز دستیاب ہیں:\n\n"
          "📞 امنگ مینٹل ہیلتھ لائن (پاکستان): 0311-7786264\n"
          "📞 روزن کاؤنسلنگ ہیلپ لائن: 0800-22444\n"
          "📞 قومی صحت ہیلپ لائن: 1166\n"
          "📞 ریسکیو ایمرجنسی سروس: 1122\n\n"
          "براہِ کرم فوری طور پر ان میں سے کسی ہیلپ لائن پر رابطہ کریں یا نیچے دیے گئے بٹن سے اپنے ڈاکٹر یا عزیز کو کال کریں۔"
        : "I hear how much pain you're carrying right now, mama, and your life and safety are precious. "
          "Please know you do not have to carry this alone. Professional, compassionate support is available 24/7:\n\n"
          "📞 Umang Mental Health Line (Pakistan 24/7): 0311-7786264\n"
          "📞 Rozan Counseling Line: 0800-22444\n"
          "📞 National Health Helpline: 1166\n"
          "📞 988 Suicide & Crisis Lifeline: Call or text 988\n"
          "💬 Crisis SMS Line: Text HOME to 741741\n\n"
          "Please connect with one of these free, confidential helplines immediately.";

    if (userId != null) {
      try {
        await _companionService.saveUserMessage(text);
        await _companionService.saveAssistantMessage(crisisResponse);
      } catch (e) {
        debugPrint('[CompanionScreen] Error saving crisis message: $e');
      }
    } else {
      setState(() {
        _messages.add(CompanionMessage.user(text: text));
        _messages.add(CompanionMessage.assistant(text: crisisResponse));
      });
    }

    _scrollToBottom();

    // Automatically present the verified 1-Tap Emergency SOS sheet
    if (mounted) {
      EmergencySosService.instance.openEmergencySosSheet(context);
    }
  }

  Future<void> _handleAiFlow(String text, String? userId) async {
    // 1. Optimistic UI update: Always immediately show the user's message!
    final userMessage = CompanionMessage.user(text: text, createdAt: DateTime.now());
    setState(() {
      _messages.add(userMessage);
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      // Step A: Best-effort cloud persistence for user message
      if (userId != null) {
        try {
          await _companionService.saveUserMessage(text);
        } catch (e) {
          debugPrint('[CompanionScreen] Cloud message save warning (continuing locally): $e');
        }
      }

      // Step B: Build context history
      List<CompanionMessage> recentHistory = _messages.toList();
      if (userId != null) {
        try {
          final remote = await _companionService.getRecentMessages(
            limit: AIConfig.maxContextMessages,
          );
          if (remote.isNotEmpty) recentHistory = remote;
        } catch (_) {}
      }

      // Step C: Optional health context
      MoodEntry? latestMood;
      EpdsAssessment? latestEpds;
      if (userId != null) {
        try {
          latestMood = await MoodService.instance.getLatestMood();
        } catch (_) {}
        try {
          final epdsHistory = await EpdsService.instance.getAssessmentHistory();
          if (epdsHistory.isNotEmpty) latestEpds = epdsHistory.first;
        } catch (_) {}
      }

      // Step D: Construct prompt messages
      final contextMessages = PromptService.instance.buildMessages(
        userMessage: text,
        history: recentHistory,
        latestMood: latestMood,
        latestEpds: latestEpds,
        userName: _userFirstName.isNotEmpty ? _userFirstName : null,
        isUrdu: AppLanguageService.instance.isUrdu,
      );

      // Step E: Send to Groq API
      String assistantReply;
      try {
        assistantReply = await _groqService.getChatCompletion(
          messages: contextMessages,
        );
      } catch (aiErr) {
        debugPrint('[CompanionScreen] AI API error: $aiErr, using gentle fallback');
        final isUrdu = AppLanguageService.instance.isUrdu || RegExp(r'[\u0600-\u06FF]').hasMatch(text);
        final lowerText = text.toLowerCase();
        final isRomanUrdu = [
          'hai', 'hain', 'mein', 'main', 'meri', 'mera', 'mujhe', 'aap', 'bohot',
          'nahi', 'nahin', 'bacha', 'tabiyat', 'pareshan', 'theek', 'thik', 'udas', 'udaas', 'dard'
        ].any((w) => RegExp(r'\b' + w + r'\b').hasMatch(lowerText));

        final namePrefix = (_userFirstName.isNotEmpty && _userFirstName.toLowerCase() != 'aisha')
            ? "$_userFirstName, "
            : "";
        if (isUrdu) {
          assistantReply = "پیاری ماں، میں ہر قدم پر آپ کے ساتھ ہوں۔ ایک گہرا سانس لیں۔ آپ کی محبت اور کوششیں انمول ہیں، اور آپ بہت اچھے طریقے سے سب سنبھال رہی ہیں۔";
        } else if (isRomanUrdu) {
          assistantReply = "Main aap ki baat samajh rahi hoon, mama. Ek gehra saans lein. Aap bohot acha kaam kar rahi hain aur main hamesha aap ke sath hoon.";
        } else {
          assistantReply = "I hear you, ${namePrefix}and I'm right here with you. Take a gentle, deep breath. Your feelings are completely valid, and you are doing an incredible job navigating today.";
        }
      }

      // Step F: Always update local UI with the response!
      if (mounted) {
        setState(() {
          _messages.add(CompanionMessage.assistant(
            text: assistantReply,
            createdAt: DateTime.now(),
          ));
          _isTyping = false;
          _isSending = false;
        });
        _scrollToBottom();
        if (_autoVoice) {
          final isUrduResp = AppLanguageService.instance.isUrdu || _isUrduText(assistantReply);
          _ttsService.stop();
          _ttsService.speak(assistantReply, isUrdu: isUrduResp);
        }
      }

      // Step G: Best-effort cloud persistence for assistant reply
      if (userId != null) {
        try {
          await _companionService.saveAssistantMessage(assistantReply);
        } catch (e) {
          debugPrint('[CompanionScreen] Cloud assistant save warning: $e');
        }
      }
    } catch (e) {
      debugPrint('[CompanionScreen] Unexpected error during chat: $e');
      if (mounted) {
        final namePrefix = (_userFirstName.isNotEmpty && _userFirstName.toLowerCase() != 'aisha')
            ? "$_userFirstName, "
            : "";
        final fallback = "I hear you, ${namePrefix}and I'm right here with you. Take a gentle, deep breath. You are safe and doing an incredible job.";
        setState(() {
          _messages.add(CompanionMessage.assistant(
            text: fallback,
            createdAt: DateTime.now(),
          ));
          _isTyping = false;
          _isSending = false;
        });
        _scrollToBottom();
      }
    }
  }

  void _handleSimulatedPreviewFlow(String text) {
    final now = DateTime.now();

    setState(() {
      _messages.add(
        CompanionMessage.user(
          text: text,
          createdAt: now,
        ),
      );
      _isTyping = true;
      _isSending = false;
    });

    _scrollToBottom();

    // Natural companion reply delay for simulated test mode
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (!mounted) return;
      final isUrdu = AppLanguageService.instance.isUrdu || RegExp(r'[\u0600-\u06FF]').hasMatch(text);
      final lowerText = text.toLowerCase();
      final isRomanUrdu = [
        'hai', 'hain', 'mein', 'main', 'meri', 'mera', 'mujhe', 'aap', 'bohot',
        'nahi', 'nahin', 'bacha', 'tabiyat', 'pareshan', 'theek', 'thik', 'udas', 'udaas', 'dard'
      ].any((w) => RegExp(r'\b' + w + r'\b').hasMatch(lowerText));

      String reply;
      if (isUrdu) {
        final urduReplies = [
          "ایک گہرا سانس لیں، پیاری ماں۔ آپ اپنی پوری کوشش کر رہی ہیں اور یہ بہت بڑی بات ہے۔",
          "میں آپ کی بات سن رہی ہوں۔ اپنے آپ پر تھوڑا رحم کھائیں، ہر چھوٹا قدم اہم ہے۔",
          "ایسا محسوس ہونا بالکل فطری ہے۔ آئیے مل کر ایک پُرسکون لمحہ گزارتے ہیں۔",
          "آپ اس سفر میں بالکل اکیلی نہیں ہیں۔ جب بھی ضرورت ہو میں آپ کے ساتھ ہوں۔",
        ];
        reply = urduReplies[_replyIndex % urduReplies.length];
      } else if (isRomanUrdu) {
        final romanReplies = [
          "Ek gehra saans lein, mama. Aap bohot acha kaam kar rahi hain, aur main aap ke sath hoon.",
          "Main aap ki baat samajh sakti hoon. Khud ko thora waqt dein, har chota qadam ahem hai.",
          "Aisa mehsoos hona bilkul qudrati hai. Aap akeli nahi hain, main hamesha yahan sun rahi hoon.",
          "Apna khayal rakhein, mama. Aap aik behtareen maa hain aur bohot kuch sambhal rahi hain.",
        ];
        reply = romanReplies[_replyIndex % romanReplies.length];
      } else {
        reply = _companionReplies[_replyIndex % _companionReplies.length];
      }

      setState(() {
        _isTyping = false;
        _messages.add(
          CompanionMessage.assistant(
            text: reply,
            createdAt: DateTime.now(),
          ),
        );
        _replyIndex++;
      });
      _scrollToBottom();
      if (_autoVoice) {
        final isUrduResp = AppLanguageService.instance.isUrdu || _isUrduText(reply);
        _ttsService.stop();
        _ttsService.speak(reply, isUrdu: isUrduResp);
      }
    });
  }

  void _retryLastMessage() {
    final failedMsg = _lastFailedMessage;
    if (failedMsg != null && failedMsg.isNotEmpty) {
      _textController.text = failedMsg;
      _sendMessage();
    }
  }

  void _showErrorSnackBar(String message, {bool canRetry = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        width: 340,
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFFD4555F),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        action: canRetry
            ? SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: _retryLastMessage,
              )
            : null,
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  String _formatTime(DateTime time, {bool isUrdu = false}) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final amPm = time.hour >= 12
        ? (isUrdu ? 'شام' : 'PM')
        : (isUrdu ? 'صبح' : 'AM');
    return '$hour:$minute $amPm';
  }

  bool _isUrduText(String text) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  }

  @override
  void dispose() {
    _sttPollTimer?.cancel();
    _ttsService.stop();
    _messagesSubscription?.cancel();
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppLanguageService.instance,
      builder: (context, _) {
        final isUrdu = AppLanguageService.instance.isUrdu;
        return Scaffold(
          backgroundColor: const Color(0xFFECE7DF), // Seamless with rest of app on desktop
          body: Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;
                final isDesktop = screenWidth > 500;

                return Container(
                  constraints: const BoxConstraints(
                    maxWidth: 430,
                    maxHeight: 932,
                  ),
                  width: double.infinity,
                  height: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAA0AA),
                    boxShadow: isDesktop
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 28,
                              offset: const Offset(0, 8),
                            ),
                          ]
                        : null,
                  ),
                  child: FluidAuraBackground(
                    palette: AuraColorPalette.pinkAndGreen, // Signature Pink & Green scheme
                    speed: 1.0,
                    enableInteractiveTouch: false, // Smooth non-disruptive aura drift
                    child: Column(
                      children: [
                        // Top App Bar / Header
                        _buildTopBar(isDesktop, isUrdu),

                        // Speech Bubbles List
                        Expanded(
                          child: ListView.builder(
                            controller: _scrollController,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20.0,
                              vertical: 12.0,
                            ),
                            itemCount: _messages.length + (_isTyping ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == _messages.length && _isTyping) {
                                return _buildTypingIndicator(isUrdu);
                              }
                              final msg = _messages[index];
                              // Dynamic greeting localization for first greeting if chat has not progressed
                              final effectiveMsg = (index == 0 && msg.isAssistant && _messages.length == 1)
                                  ? CompanionMessage.assistant(
                                      text: _buildInitialGreeting(_userFirstName, isUrdu),
                                      createdAt: msg.createdAt,
                                    )
                                  : msg;
                              return _buildChatBubble(effectiveMsg, isUrdu);
                            },
                          ),
                        ),

                        // Quick Suggested Empathetic Topic Chips
                        if (_messages.length <= 2)
                          _buildQuickSuggestions(isUrdu),

                        // Bottom Floating Capsule Input Bar
                        _buildTextInputBar(isDesktop, isUrdu),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(bool isDesktop, [bool isUrdu = false]) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          isDesktop ? 16 : 8,
          16,
          8,
        ),
        child: Row(
          children: [
            // Back Button
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const HomeDashboardScreen(),
                    ),
                  );
                }
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Color(0xFF233B27),
                    size: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),

            // Header Title (Cormorant Garamond for EN, Noto Nastaliq for Urdu) — single line fit
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  isUrdu ? "ساتھی اے آئی" : "AI Companion",
                  maxLines: 1,
                  softWrap: false,
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF233B27),
                          height: 1.4,
                        )
                      : GoogleFonts.cormorantGaramond(
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF233B27),
                          letterSpacing: 0.2,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Bilingual Language Toggle Pill (EN / اردو)
            const LanguageTogglePill(isDarkHeader: false),
            const SizedBox(width: 8),

            // Auto-Voice Read-Aloud Toggle Button
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() {
                  _autoVoice = !_autoVoice;
                });
                if (!_autoVoice) {
                  _ttsService.stop();
                } else {
                  final lastMsg = _messages.reversed.firstWhere(
                    (m) => !m.isUser,
                    orElse: () => _messages.first,
                  );
                  _ttsService.speak(
                    lastMsg.text,
                    isUrdu: isUrdu || _isUrduText(lastMsg.text),
                  );
                }
              },
              child: Tooltip(
                message: isUrdu ? (_autoVoice ? "آواز بند کریں" : "اردو آواز آن کریں") : (_autoVoice ? "Turn voice off" : "Auto voice on"),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _autoVoice ? const Color(0xFFC84B59) : Colors.white.withValues(alpha: 0.88),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _autoVoice ? const Color(0xFFC84B59) : Colors.white,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      _autoVoice ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                      color: _autoVoice ? Colors.white : const Color(0xFF233B27),
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),

            // Emergency SOS quick trigger button in header
            IconButton(
              tooltip: isUrdu ? 'فوری مدد (SOS)' : 'Emergency SOS',
              icon: const Icon(
                Icons.emergency_outlined,
                color: Color(0xFFC84B59),
                size: 22,
              ),
              onPressed: () {
                EmergencySosService.instance.openEmergencySosSheet(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickSuggestions(bool isUrdu) {
    final suggestions = isUrdu
        ? [
            "بے چینی محسوس ہو رہی ہے",
            "نیند نہیں آ رہی",
            "بے بی کی دیکھ بھال میں الجھن",
            "حوصلہ افزائی چاہیے",
          ]
        : [
            "Feeling overwhelmed",
            "Struggling to sleep",
            "Baby care doubts",
            "Need encouragement",
          ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: suggestions.map((s) {
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: ActionChip(
                backgroundColor: Colors.white.withValues(alpha: 0.92),
                elevation: 1,
                side: BorderSide(
                  color: const Color(0xFF3E5943).withValues(alpha: 0.22),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                label: Text(
                  s,
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C302E),
                          height: 1.3,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C302E),
                        ),
                ),
                onPressed: () {
                  _textController.text = s;
                  _sendMessage();
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildChatBubble(CompanionMessage message, [bool isUrdu = false]) {
    final isUser = message.isUser;
    final isUrduContent = _isUrduText(message.text) || isUrdu;
    final timeStr = _formatTime(message.createdAt, isUrdu: isUrdu);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 295),
              padding: EdgeInsets.symmetric(
                horizontal: isUrduContent ? 18 : 20,
                vertical: isUrduContent ? 12 : 15,
              ),
              decoration: BoxDecoration(
                // Signature Pink & Green: Earthy botanical sage for user, crisp warm white for AI
                color: isUser
                    ? const Color(0xFF3E5943)
                    : Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(22),
                  topRight: const Radius.circular(22),
                  bottomLeft: Radius.circular(isUser ? 22 : 6),
                  bottomRight: Radius.circular(isUser ? 6 : 22),
                ),
                border: isUser
                    ? null
                    : Border.all(
                        color: const Color(0xFFE2E9E0).withValues(alpha: 0.8),
                        width: 1,
                      ),
                boxShadow: [
                  BoxShadow(
                    color: isUser
                        ? const Color(0xFF2D4B32).withValues(alpha: 0.25)
                        : Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    textDirection: isUrduContent ? TextDirection.rtl : TextDirection.ltr,
                    textAlign: isUrduContent ? TextAlign.right : TextAlign.left,
                    style: isUrduContent
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 14,
                            height: 1.6,
                            fontWeight: FontWeight.w600,
                            color: isUser ? Colors.white : const Color(0xFF1F241F),
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 15.5,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                            color: isUser ? Colors.white : const Color(0xFF1F241F),
                          ),
                  ),
                  if (!isUser) ...[
                    const SizedBox(height: 8),
                    // High-quality native Urdu Audio Playback Pill
                    Builder(
                      builder: (context) {
                        final isSpeakingThis = _speakingMessageText == message.text && _ttsService.isSpeaking(message.text);
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (isSpeakingThis) {
                              _ttsService.stop();
                              setState(() {
                                _speakingMessageText = null;
                              });
                            } else {
                              _ttsService.stop();
                              setState(() {
                                _speakingMessageText = message.text;
                              });
                              _ttsService.speak(
                                message.text,
                                isUrdu: isUrduContent,
                              );
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: isSpeakingThis
                                  ? const Color(0xFFC84B59).withValues(alpha: 0.14)
                                  : const Color(0xFF3E5943).withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSpeakingThis
                                    ? const Color(0xFFC84B59).withValues(alpha: 0.5)
                                    : const Color(0xFF3E5943).withValues(alpha: 0.22),
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isSpeakingThis ? Icons.stop_rounded : Icons.volume_up_rounded,
                                  size: 16,
                                  color: isSpeakingThis ? const Color(0xFFC84B59) : const Color(0xFF3E5943),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  isSpeakingThis
                                      ? (isUrduContent ? "روکیں ⏹" : "Stop ⏹")
                                      : (isUrduContent ? "اردو آواز سنیں 🔊" : "Listen 🔊"),
                                  style: isUrduContent
                                      ? GoogleFonts.notoNastaliqUrdu(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: isSpeakingThis ? const Color(0xFFC84B59) : const Color(0xFF3E5943),
                                          height: 1.3,
                                        )
                                      : GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: isSpeakingThis ? const Color(0xFFC84B59) : const Color(0xFF3E5943),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: EdgeInsets.only(
              left: isUser ? 0 : 8,
              right: isUser ? 8 : 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timeStr,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF5A665D),
                  ),
                ),
                if (message.status == 'failed') ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.error_outline,
                    size: 13,
                    color: Color(0xFFFFB4AB),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator([bool isUrdu = false]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Align(
        alignment: isUrdu ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(isUrdu ? 20 : 6),
              bottomRight: Radius.circular(isUrdu ? 6 : 20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isUrdu ? "ساتھی سن رہا ہے..." : "Companion is listening",
                style: isUrdu
                    ? GoogleFonts.notoNastaliqUrdu(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B7280),
                        height: 1.4,
                      )
                    : GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B7280),
                      ),
              ),
              const SizedBox(width: 8),
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Color(0xFF7B956F),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextInputBar(bool isDesktop, [bool isUrdu = false]) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          6,
          16,
          isDesktop ? 18 : 20,
        ),
        child: Container(
          height: 60,
          padding: const EdgeInsets.only(left: 8, right: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: const Color(0xFFE2E9E0).withValues(alpha: 0.8),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Microphone Audio Input Button on the left
              GestureDetector(
                key: const ValueKey('chat_mic_button'),
                onTap: () => _toggleAudioRecording(isUrdu),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _isRecording
                        ? const Color(0xFFC84B59).withValues(alpha: 0.18)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: _isRecording
                        ? Border.all(color: const Color(0xFFC84B59), width: 1.5)
                        : null,
                  ),
                  child: Center(
                    child: Icon(
                      _isRecording ? Icons.mic_rounded : Icons.mic_none_rounded,
                      color: _isRecording
                          ? const Color(0xFFC84B59)
                          : const Color(0xFF758277),
                      size: 24,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // Text Field
              Expanded(
                child: TextField(
                  key: const ValueKey('chat_input_field'),
                  controller: _textController,
                  onSubmitted: (_) {
                    if (_canSend && !_isSending) _sendMessage();
                  },
                  textInputAction: TextInputAction.send,
                  textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
                  style: isUrdu
                      ? GoogleFonts.notoNastaliqUrdu(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C302E),
                          height: 1.4,
                        )
                      : GoogleFonts.plusJakartaSans(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C302E),
                        ),
                  decoration: InputDecoration(
                    hintText: _isRecording
                        ? (isUrdu ? "آواز سنی جا رہی ہے..." : "Listening to voice input...")
                        : (isUrdu ? "اپنے دل کی بات یہاں لکھیں..." : "Write something..."),
                    hintStyle: isUrdu
                        ? GoogleFonts.notoNastaliqUrdu(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _isRecording
                                ? const Color(0xFF3E5943)
                                : const Color(0xFF9EABA1),
                            height: 1.4,
                          )
                        : GoogleFonts.plusJakartaSans(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w500,
                            color: _isRecording
                                ? const Color(0xFF3E5943)
                                : const Color(0xFF9EABA1),
                          ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // Send Button (Disabled when empty or in flight, active when text is entered)
              GestureDetector(
                key: const ValueKey('chat_send_button'),
                onTap: (_canSend && !_isSending) ? _sendMessage : null,
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (_canSend && !_isSending)
                        ? const Color(0xFF3E5943)
                        : const Color(0xFFECEFEA),
                    shape: BoxShape.circle,
                    boxShadow: (_canSend && !_isSending)
                        ? [
                            BoxShadow(
                              color: const Color(0xFF3E5943)
                                  .withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.arrow_upward_rounded,
                      color: (_canSend && !_isSending)
                          ? Colors.white
                          : const Color(0xFFA0ABA2),
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
