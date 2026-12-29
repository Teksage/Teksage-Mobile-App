import 'dart:convert';
import 'dart:io';

import 'package:astro_prompt/Services/RefreshToken/autoRefreshToken.dart';
import 'package:astro_prompt/config/api_endpoints.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

const int askVoiceMaxBytes = 25 * 1024 * 1024;

const List<String> askVoiceAllowedExtensions = [
  'm4a',
  'mp3',
  'wav',
  'aac',
  'ogg',
  'opus',
  'mp4',
  'webm',
];

String askVoiceContentTypeForPath(String filePath) {
  switch (p.extension(filePath).replaceFirst('.', '').toLowerCase()) {
    case 'm4a':
    case 'mp4':
    case 'aac':
      return 'audio/mp4';
    case 'mp3':
      return 'audio/mpeg';
    case 'wav':
      return 'audio/wav';
    case 'ogg':
    case 'opus':
      return 'audio/ogg';
    case 'webm':
      return 'audio/webm';
    default:
      return 'application/octet-stream';
  }
}

/// Uploads the answer audio straight to S3 and returns the public URL.
Future<String> uploadAskVoiceViaPresign({
  required int requestId,
  required File voiceFile,
}) async {
  final bytes = await voiceFile.readAsBytes();
  if (bytes.length > askVoiceMaxBytes) {
    throw const AskVoiceUploadException(
      'This voice file is too large. Please record a shorter answer (under 25 MB).',
    );
  }

  final filename = p.basename(voiceFile.path);
  final contentType = askVoiceContentTypeForPath(voiceFile.path);
  final presign = await APIRequest.postRequest(
    '${ApiEndpoint.astrologerAskRequests}/$requestId/answer-voice-upload-url',
    {'filename': filename, 'content_type': contentType},
  );
  if (presign.statusCode != 200) {
    throw const AskVoiceUploadException('Voice upload failed. Please try again.');
  }

  final data = json.decode(presign.body) as Map<String, dynamic>;
  final uploadUrl = data['upload_url'] as String?;
  final publicUrl = data['public_url'] as String?;
  final signedType = (data['content_type'] as String?) ?? contentType;
  if (uploadUrl == null || publicUrl == null) {
    throw const AskVoiceUploadException('Voice upload failed. Please try again.');
  }

  final put = await http.put(
    Uri.parse(uploadUrl),
    headers: {'Content-Type': signedType},
    body: bytes,
  );
  if (put.statusCode < 200 || put.statusCode >= 300) {
    throw const AskVoiceUploadException('Voice upload failed. Please try again.');
  }
  return publicUrl;
}

class AskVoiceUploadException implements Exception {
  final String message;
  const AskVoiceUploadException(this.message);
}
