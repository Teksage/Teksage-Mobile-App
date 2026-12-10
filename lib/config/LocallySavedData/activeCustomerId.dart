import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

const _key = 'ActiveCustomerId';
const _metaKey = 'ActiveProfileMeta';

Future<void> saveActiveCustomerId(int customerId) async {
  final prefs = await SharedPreferences.getInstance();
  if (customerId <= 0) {
    await prefs.remove(_key);
    await prefs.remove(_metaKey);
    return;
  }
  await prefs.setInt(_key, customerId);
}

Future<int> getActiveCustomerId() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getInt(_key) ?? 0;
}

Future<void> clearActiveCustomerId() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_key);
  await prefs.remove(_metaKey);
}

Future<void> saveActiveProfileMeta({
  required int customerId,
  required String displayName,
  required String firstName,
  required String lastName,
  int relatedProfileId = 0,
}) async {
  final prefs = await SharedPreferences.getInstance();
  if (customerId <= 0) {
    await prefs.remove(_metaKey);
    return;
  }
  await prefs.setString(
    _metaKey,
    jsonEncode({
      'customerId': customerId,
      'relatedProfileId': relatedProfileId > 0 ? relatedProfileId : 0,
      'displayName': displayName,
      'firstName': firstName,
      'lastName': lastName,
    }),
  );
}

Future<Map<String, dynamic>?> getActiveProfileMeta() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_metaKey);
  if (raw == null || raw.isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
  } catch (_) {}
  return null;
}

Future<int?> getActiveRelatedProfileId() async {
  final meta = await getActiveProfileMeta();
  if (meta == null) return null;
  final raw = meta['relatedProfileId'];
  final id = raw is int ? raw : int.tryParse('$raw');
  if (id == null || id <= 0) return null;
  return id;
}

/// Display name of the active family member, or null when the primary
/// account is active (matches website `active.isFamilyActive`).
Future<String?> getActiveFamilyMemberName() async {
  if (await getActiveRelatedProfileId() == null) return null;
  final meta = await getActiveProfileMeta();
  final display = (meta?['displayName'] ?? '').toString().trim();
  if (display.isNotEmpty) return display;
  final full = '${meta?['firstName'] ?? ''} ${meta?['lastName'] ?? ''}'.trim();
  return full.isEmpty ? null : full;
}

/// First and last name for the active chip: the family member when one is
/// selected, else the account holder's saved name.
Future<({String firstName, String lastName})> getActiveProfileName() async {
  final prefs = await SharedPreferences.getInstance();
  final primaryFirst = prefs.getString('userName') ?? '';
  final primaryLast = prefs.getString('lastName') ?? '';
  if ((prefs.getInt(_key) ?? 0) <= 0) {
    return (firstName: primaryFirst, lastName: primaryLast);
  }
  final meta = await getActiveProfileMeta();
  final first = (meta?['firstName'] ?? meta?['displayName'] ?? '').toString().trim();
  if (first.isEmpty) {
    return (firstName: primaryFirst, lastName: primaryLast);
  }
  return (firstName: first, lastName: (meta?['lastName'] ?? '').toString().trim());
}
