import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:http/http.dart' as http;
import 'package:mind_choices_app/core/network/ai_request_context.dart';

class RecoveryExchangeResult {
  const RecoveryExchangeResult({
    required this.customToken,
    required this.authUid,
    required this.platform,
    required this.recoveryCode,
  });

  final String customToken;
  final String authUid;
  final String platform;
  final String recoveryCode;

  factory RecoveryExchangeResult.fromJson(Map<String, dynamic> json) {
    final token = json['customToken'] as String?;
    final authUid = json['authUid'] as String?;
    final platform = json['platform'] as String?;
    final recoveryCode = json['recoveryCode'] as String?;
    if (token == null || authUid == null || platform == null || recoveryCode == null) {
      throw const RecoveryExchangeException('Server returned an incomplete recovery response.');
    }
    return RecoveryExchangeResult(
      customToken: token,
      authUid: authUid,
      platform: platform,
      recoveryCode: recoveryCode,
    );
  }
}

class RecoveryExchangeException implements Exception {
  const RecoveryExchangeException(this.message, {this.code, this.statusCode});

  final String message;
  final String? code;
  final int? statusCode;

  @override
  String toString() => message;
}

class RemoteRecoveryService {
  RemoteRecoveryService({
    String? baseUrl,
    String? appId,
    http.Client? client,
    FirebaseFunctions? functions,
    this.timeout = const Duration(seconds: 30),
  })  : baseUrl = baseUrl ?? '',
        appId = appId ?? '',
        _client = client ?? http.Client(),
        _functions = functions ?? FirebaseFunctions.instance;

  final String baseUrl;
  final String appId;
  final Duration timeout;
  final http.Client _client;
  final FirebaseFunctions _functions;

  Future<RecoveryExchangeResult> exchangeCode(String recoveryCode) async {
    try {
      return await _exchangeViaFirebase(recoveryCode);
    } on RecoveryExchangeException catch (error) {
      if (!_shouldFallbackToAiback(error)) rethrow;
      return _exchangeViaAiback(recoveryCode);
    }
  }

  Future<RecoveryExchangeResult> _exchangeViaFirebase(String recoveryCode) async {
    try {
      final callable = _functions.httpsCallable('exchangeRecoveryCode');
      final response = await callable.call({'recoveryCode': recoveryCode}).timeout(timeout);
      final raw = response.data;
      if (raw is! Map) {
        throw const RecoveryExchangeException(
          'Recovery service returned an empty response.',
          code: 'empty_response',
        );
      }
      return RecoveryExchangeResult.fromJson(Map<String, dynamic>.from(raw));
    } on FirebaseFunctionsException catch (error) {
      throw _mapFirebaseError(error);
    }
  }

  bool _shouldFallbackToAiback(RecoveryExchangeException error) {
    final code = error.code;
    if (code == 'recovery_code_not_found' || code == 'invalid_recovery_code') {
      return false;
    }
    if (code == 'recovery_code_corrupt') return false;
    return true;
  }

  Future<RecoveryExchangeResult> _exchangeViaAiback(String recoveryCode) async {
    if (baseUrl.isEmpty) {
      throw const RecoveryExchangeException(
        'Recovery is not available right now. Try again in a moment.',
        code: 'server_not_configured',
        statusCode: 503,
      );
    }

    final root = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final uri = Uri.parse('$root/v1/mindchoices/recovery');
    final anonymousId = await AiRequestContext.resolveAnonymousId();

    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-anonymous-id': anonymousId,
            'x-app-id': appId,
          },
          body: jsonEncode({'recoveryCode': recoveryCode}),
        )
        .timeout(timeout);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return RecoveryExchangeResult.fromJson(body);
    }

    throw _mapAibackError(response);
  }

  RecoveryExchangeException _mapAibackError(http.Response response) {
    String? code;
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      code = body['error']?.toString();
    } catch (_) {
      code = null;
    }

    final message = switch (response.statusCode) {
      400 => 'Enter a valid 6-character recovery code.',
      403 => 'This app is not allowed to use recovery on the server.',
      404 => 'Code not found. Check the code and try again.',
      503 => 'Recovery is not available right now. Try again in a moment.',
      _ => 'Could not restore your heroine right now. Please try again.',
    };

    return RecoveryExchangeException(message, code: code, statusCode: response.statusCode);
  }

  RecoveryExchangeException _mapFirebaseError(FirebaseFunctionsException error) {
    final detail = error.message ?? '';
    if (error.code == 'not-found' && detail == 'recovery_code_not_found') {
      return const RecoveryExchangeException(
        'Code not found. Check the code and try again.',
        code: 'recovery_code_not_found',
      );
    }
    if (error.code == 'not-found' && detail == 'invalid_recovery_code') {
      return const RecoveryExchangeException(
        'Enter a valid 6-character recovery code.',
        code: 'invalid_recovery_code',
      );
    }
    if (detail == 'recovery_code_corrupt') {
      return const RecoveryExchangeException(
        'This recovery code looks damaged. Contact support.',
        code: 'recovery_code_corrupt',
      );
    }

    final message = switch (error.code) {
      'invalid-argument' => 'Enter a valid 6-character recovery code.',
      'failed-precondition' => 'This recovery code looks damaged. Contact support.',
      'unavailable' || 'internal' || 'not-found' || 'unimplemented' =>
        'Recovery is not available right now. Try again in a moment.',
      _ => 'Could not restore your heroine right now. Please try again.',
    };
    return RecoveryExchangeException(
      message,
      code: error.code,
      statusCode: 503,
    );
  }
}
