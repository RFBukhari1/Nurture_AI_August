import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/ai_config.dart';

/// Base exception class for Groq API errors.
/// Never exposes API keys, authorization tokens, or sensitive headers in messages.
class GroqApiException implements Exception {
  final String message;
  final int? statusCode;

  const GroqApiException(this.message, {this.statusCode});

  @override
  String toString() => 'GroqApiException: $message${statusCode != null ? ' (Status: $statusCode)' : ''}';
}

/// Thrown when the Groq API key is missing or still set to the placeholder.
class GroqMissingKeyException extends GroqApiException {
  const GroqMissingKeyException()
      : super(
          'Groq API key is not configured. Please set a valid key in lib/config/ai_config.dart.',
          statusCode: null,
        );
}

/// Thrown on HTTP 401 Unauthorized errors.
class GroqAuthException extends GroqApiException {
  const GroqAuthException()
      : super(
          'Authentication failed. Please verify that your Groq API key is valid and active.',
          statusCode: 401,
        );
}

/// Thrown on HTTP 429 Rate Limit errors.
class GroqRateLimitException extends GroqApiException {
  const GroqRateLimitException([String? detail])
      : super(
          detail ?? 'Groq API rate limit reached. Please wait a moment before trying again.',
          statusCode: 429,
        );
}

/// Thrown on network connection failures (DNS, socket, offline).
class GroqNetworkException extends GroqApiException {
  const GroqNetworkException([String? detail])
      : super(
          detail ?? 'Network connection error. Please verify your internet connection and try again.',
          statusCode: null,
        );
}

/// Thrown when an API request exceeds the configured timeout.
class GroqTimeoutException extends GroqApiException {
  const GroqTimeoutException()
      : super(
          'Request timed out while waiting for a response from the AI companion.',
          statusCode: 408,
        );
}

/// Thrown on HTTP 5xx server-side failures.
class GroqServerException extends GroqApiException {
  const GroqServerException([int? statusCode])
      : super(
          'Groq AI servers are temporarily unavailable. Please try again shortly.',
          statusCode: statusCode ?? 500,
        );
}

/// Service handling OpenAI-compatible chat completions communication with Groq API.
class GroqApiService {
  final http.Client _client;

  GroqApiService({http.Client? client}) : _client = client ?? http.Client();

  static final GroqApiService instance = GroqApiService();

  /// Sends a list of OpenAI-formatted conversation messages to the Groq Chat Completions endpoint.
  ///
  /// Expected [messages] format:
  /// `[{'role': 'system', 'content': '...'}, {'role': 'user', 'content': '...'}]`
  Future<String> getChatCompletion({
    required List<Map<String, String>> messages,
    String? model,
    double? temperature,
    int? maxTokens,
  }) async {
    // 1. Validate API Key
    if (!AIConfig.isApiKeyConfigured) {
      throw const GroqMissingKeyException();
    }

    // 2. Validate input messages
    if (messages.isEmpty) {
      throw const GroqApiException('Conversation messages list cannot be empty.');
    }

    // Ensure the last message or user messages are not empty/whitespace
    for (final msg in messages) {
      final content = msg['content']?.trim();
      if (content == null || content.isEmpty) {
        throw const GroqApiException('Messages must contain non-empty content.');
      }
    }

    final selectedModel = model ?? AIConfig.groqModel;
    final selectedTemperature = temperature ?? AIConfig.temperature;
    final selectedMaxTokens = maxTokens ?? AIConfig.maxTokens;

    final uri = Uri.parse('${AIConfig.groqBaseUrl}/chat/completions');

    final requestBody = jsonEncode({
      'model': selectedModel,
      'messages': messages,
      'temperature': selectedTemperature,
      'max_tokens': selectedMaxTokens,
    });

    try {
      final response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer ${AIConfig.groqApiKey.trim()}',
            },
            body: requestBody,
          )
          .timeout(AIConfig.requestTimeout);

      return _parseResponse(response);
    } on TimeoutException {
      throw const GroqTimeoutException();
    } on SocketException catch (e) {
      debugPrint('[GroqApiService] SocketException: ${e.message}');
      throw const GroqNetworkException();
    } on http.ClientException catch (e) {
      debugPrint('[GroqApiService] ClientException: ${e.message}');
      throw const GroqNetworkException();
    } on GroqApiException {
      rethrow;
    } catch (e) {
      debugPrint('[GroqApiService] Unexpected error during request: $e');
      throw GroqApiException('An unexpected error occurred while communicating with Groq: $e');
    }
  }

  /// Parses and validates the Groq API response.
  String _parseResponse(http.Response response) {
    final status = response.statusCode;

    if (status == 200) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final choices = decoded['choices'] as List<dynamic>?;
        if (choices == null || choices.isEmpty) {
          throw const GroqApiException('AI returned an empty choice set.');
        }

        final firstChoice = choices[0] as Map<String, dynamic>;
        final message = firstChoice['message'] as Map<String, dynamic>?;
        final content = message?['content'] as String?;

        if (content == null || content.trim().isEmpty) {
          throw const GroqApiException('AI returned a blank response.');
        }

        return content.trim();
      } catch (e) {
        if (e is GroqApiException) rethrow;
        throw GroqApiException('Failed to parse AI response: $e');
      }
    }

    if (status == 401) {
      throw const GroqAuthException();
    }

    if (status == 429) {
      String? errorMessage;
      try {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        errorMessage = decoded['error']?['message'] as String?;
      } catch (_) {}
      throw GroqRateLimitException(errorMessage);
    }

    if (status >= 500) {
      throw GroqServerException(status);
    }

    // Handle any other HTTP client error (e.g. 400 Bad Request, 404, etc.)
    String errorMessage = 'Request failed with HTTP status $status.';
    try {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final remoteError = decoded['error']?['message'] as String?;
      if (remoteError != null && remoteError.isNotEmpty) {
        // Sanitize any accidental credentials in error string
        final sanitized = remoteError.replaceAll(AIConfig.groqApiKey, '[REDACTED]');
        errorMessage = sanitized;
      }
    } catch (_) {}

    throw GroqApiException(errorMessage, statusCode: status);
  }

  /// Disposes the underlying HTTP client if custom-created.
  void dispose() {
    _client.close();
  }
}
