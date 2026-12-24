import 'dart:convert';

import 'package:astro_prompt/Model/numerology_model.dart';
import 'package:astro_prompt/Services/RefreshToken/autoRefreshToken.dart';
import 'package:astro_prompt/config/api_endpoints.dart';

enum NumerologyErrorKind { validation, premium, rateLimit, unavailable, generic }

class NumerologyException implements Exception {
  final NumerologyErrorKind kind;
  final String? message;

  NumerologyException(this.kind, [this.message]);
}

class NumerologyService {
  /// One explicit submission → one POST. Never call per keystroke (backend: 30 uncached/min).
  Future<NumerologyResult> analyze(String input) async {
    try {
      final response =
          await APIRequest.postRequest(ApiEndpoint.numerology, {'input': input});
      if (response.statusCode == 200) {
        return NumerologyResult.fromJson(
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>);
      }
      throw NumerologyException(_kindFor(response.statusCode), _detail(response.body));
    } on NumerologyException {
      rethrow;
    } catch (_) {
      throw NumerologyException(NumerologyErrorKind.unavailable);
    }
  }

  NumerologyErrorKind _kindFor(int status) {
    if (status == 400) return NumerologyErrorKind.validation;
    if (status == 403) return NumerologyErrorKind.premium;
    if (status == 429) return NumerologyErrorKind.rateLimit;
    if (status == 502 || status == 503 || status == 504) {
      return NumerologyErrorKind.unavailable;
    }
    return NumerologyErrorKind.generic;
  }

  String? _detail(String body) {
    try {
      final detail = (jsonDecode(body) as Map<String, dynamic>)['detail'];
      if (detail is String) return detail;
      if (detail is Map && detail['detail'] is String) return detail['detail'] as String;
    } catch (_) {}
    return null;
  }
}
