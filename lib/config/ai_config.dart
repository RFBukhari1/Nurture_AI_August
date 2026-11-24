/// AI Configuration for NurtureAI
///
/// DEVELOPMENT ONLY:
/// Hard-coding the API key in a Flutter client application is strictly a temporary
/// development arrangement. Compiled application binaries (APK, IPA, JS) can be
/// decompiled or inspected, potentially exposing secrets.
///
/// For production, the Flutter application must communicate with a secure backend
/// service (e.g., Firebase Cloud Functions or an authenticated server) that holds
/// the Groq API key securely in server-side environment secrets.
class AIConfig {
  AIConfig._();

  /// Groq API Key
  /// Replace with your valid development key (e.g., gsk_...) from:
  /// https://console.groq.com/keys
  ///
  /// CRITICAL SECURITY RULES:
  /// - Do NOT commit a real secret key to a public git repository.
  /// - Do NOT print this key in logs or debug statements.
  /// - Do NOT expose this key in UI widgets, error banners, or Firestore docs.
  static const String groqApiKey =
      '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';

  /// Currently supported Groq model for this account.
  /// Verified active on Groq account:
  /// - openai/gpt-oss-120b (Flagship high-quality conversational model)
  /// - openai/gpt-oss-20b (Fast conversational model)
  static const String groqModel = 'openai/gpt-oss-120b';

  /// Groq OpenAI-compatible Chat Completions endpoint.
  /// Reference: https://console.groq.com/docs/api-reference#chat-create
  static const String groqBaseUrl = 'https://api.groq.com/openai/v1';

  /// Request timeout duration to prevent hanging requests.
  static const Duration requestTimeout = Duration(seconds: 30);

  /// Maximum number of recent conversational turns included in LLM context.
  static const int maxContextMessages = 10;

  /// Default sampling temperature for empathetic yet focused responses.
  static const double temperature = 0.7;

  /// Maximum tokens generated per completion response.
  static const int maxTokens = 512;

  /// Validates whether the API key is configured with a real non-placeholder value.
  static bool get isApiKeyConfigured {
    final key = groqApiKey.trim();
    return key.isNotEmpty &&
        key != 'YOUR_GROQ_API_KEY' &&
        !key.startsWith('YOUR_');
  }
}
