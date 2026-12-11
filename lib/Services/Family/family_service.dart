import 'dart:convert';

import 'package:astro_prompt/Services/RefreshToken/autoRefreshToken.dart';
import 'package:astro_prompt/config/api_endpoints.dart';

class FamilyMember {
  final int id;
  final int? customerId;
  final String firstName;
  final String lastName;
  final String displayName;
  final String relationship;
  final String preferredLocation;
  final String? dateOfBirth;
  final String? timeOfBirth;
  final String? placeOfBirth;
  final String? rashi;
  final String? nakshatra;
  final int birthEditCount;
  final int pendingAnswersCount;

  FamilyMember({
    required this.id,
    required this.customerId,
    required this.firstName,
    required this.lastName,
    required this.displayName,
    required this.relationship,
    required this.preferredLocation,
    required this.dateOfBirth,
    required this.timeOfBirth,
    required this.placeOfBirth,
    this.rashi,
    this.nakshatra,
    required this.birthEditCount,
    required this.pendingAnswersCount,
  });

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      id: json['id'] as int? ?? 0,
      customerId: json['customer_id'] as int?,
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      displayName: (json['display_name'] ??
              '${json['first_name'] ?? ''} ${json['last_name'] ?? ''}')
          .toString()
          .trim(),
      relationship: (json['relationship'] ?? '').toString(),
      preferredLocation: (json['preferred_location'] ?? '').toString(),
      dateOfBirth: json['date_of_birth']?.toString(),
      timeOfBirth: json['time_of_birth']?.toString(),
      placeOfBirth: json['place_of_birth']?.toString(),
      rashi: json['rashi']?.toString(),
      nakshatra: json['nakshatra']?.toString(),
      birthEditCount: json['birth_edit_count'] as int? ?? 0,
      pendingAnswersCount: json['pending_answers_count'] as int? ?? 0,
    );
  }
}

class FamilyService {
  Future<List<FamilyMember>> listMembers() async {
    final response = await APIRequest.getRequest(ApiEndpoint.familyMembers);
    if (response.statusCode != 200) return [];
    final decoded = json.decode(response.body);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(FamilyMember.fromJson)
        .toList();
  }

  Future<FamilyMember?> createMember(Map<String, dynamic> body) async {
    final response =
        await APIRequest.postRequest(ApiEndpoint.familyMembers, body);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(_detail(response.body));
    }
    final decoded = json.decode(response.body);
    if (decoded is Map<String, dynamic>) {
      return FamilyMember.fromJson(decoded);
    }
    return null;
  }

  Future<FamilyMember?> updateMember(
    int memberId,
    Map<String, dynamic> body,
  ) async {
    final response = await APIRequest.patchRequest(
      '${ApiEndpoint.familyMembers}/$memberId',
      body,
    );
    if (response.statusCode != 200) {
      throw Exception(_detail(response.body));
    }
    final decoded = json.decode(response.body);
    if (decoded is Map<String, dynamic>) {
      return FamilyMember.fromJson(decoded);
    }
    return null;
  }

  Future<void> deleteMember(int memberId) async {
    final response = await APIRequest.deleteRequest(
      '${ApiEndpoint.familyMembers}/$memberId',
    );
    if (response.statusCode != 200) {
      throw Exception(_detail(response.body));
    }
  }

  String _detail(String body) {
    try {
      final decoded = json.decode(body);
      if (decoded is Map && decoded['detail'] != null) {
        return decoded['detail'].toString();
      }
    } catch (_) {}
    return 'Request failed';
  }
}
