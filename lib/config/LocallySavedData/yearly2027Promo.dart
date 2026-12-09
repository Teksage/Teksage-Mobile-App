import 'package:astro_prompt/config/LocallySavedData/activeCustomerId.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _dismissedOnKey = 'yearly_2027_promo_dismissed_on';
const _legacyHiddenOnKey = 'yearly_2027_promo_hidden_on';

String yearly2027LocalTodayIso() {
  final d = DateTime.now();
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

Future<String> _scopedDismissKey() async {
  final customerId = await getActiveCustomerId();
  return '$_dismissedOnKey:${customerId > 0 ? customerId : 0}';
}

Future<String?> getYearly2027PromoDismissedOn() async {
  final prefs = await SharedPreferences.getInstance();
  final scopedKey = await _scopedDismissKey();
  final scoped = prefs.getString(scopedKey);
  if (scoped != null) return scoped;

  final customerId = await getActiveCustomerId();
  // Migrate legacy account-wide keys only for the primary chip.
  if (customerId > 0) return null;

  final current = prefs.getString(_dismissedOnKey);
  if (current != null) {
    await prefs.setString(scopedKey, current);
    await prefs.remove(_dismissedOnKey);
    return current;
  }
  final legacy = prefs.getString(_legacyHiddenOnKey);
  if (legacy != null) {
    await prefs.setString(scopedKey, legacy);
    await prefs.remove(_legacyHiddenOnKey);
  }
  return legacy;
}

Future<void> setYearly2027PromoDismissedOn(String isoDate) async {
  final prefs = await SharedPreferences.getInstance();
  final scopedKey = await _scopedDismissKey();
  await prefs.setString(scopedKey, isoDate);
  await prefs.remove(_dismissedOnKey);
  await prefs.remove(_legacyHiddenOnKey);
}

Future<void> clearYearly2027PromoDismissedLocal() async {
  final prefs = await SharedPreferences.getInstance();
  final scopedKey = await _scopedDismissKey();
  await prefs.remove(scopedKey);
  final customerId = await getActiveCustomerId();
  if (customerId <= 0) {
    await prefs.remove(_dismissedOnKey);
    await prefs.remove(_legacyHiddenOnKey);
  }
}

Future<bool> isYearly2027PromoHiddenLocallyToday() async {
  final saved = await getYearly2027PromoDismissedOn();
  return saved == yearly2027LocalTodayIso();
}

Future<void> markYearly2027PromoHiddenLocallyToday() async {
  await setYearly2027PromoDismissedOn(yearly2027LocalTodayIso());
}
