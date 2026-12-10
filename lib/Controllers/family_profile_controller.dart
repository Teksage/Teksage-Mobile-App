import 'package:astro_prompt/Services/Family/family_service.dart';
import 'package:astro_prompt/Utility/customLoader.dart';
import 'package:astro_prompt/config/LocallySavedData/activeCustomerId.dart';
import 'package:astro_prompt/config/LocallySavedData/name.dart';
import 'package:astro_prompt/config/LocallySavedData/premiumUser.dart';
import 'package:get/get.dart';

/// Shared active family/primary profile for the floating nav switcher.
class FamilyProfileController extends GetxController {
  final FamilyService _service = FamilyService();

  final members = <FamilyMember>[].obs;
  final activeId = 0.obs;
  final loading = true.obs;
  final switching = false.obs;
  /// Account-owner initials for Primary avatar (e.g. UF) — label stays "Primary".
  final primaryInitials = 'P'.obs;

  bool get hasFamily => members.isNotEmpty;

  String get activeLabel {
    if (activeId.value == 0) return 'Primary'.tr;
    for (final m in members) {
      if (m.customerId == activeId.value) {
        return m.firstName.isNotEmpty ? m.firstName : m.displayName;
      }
    }
    return 'Primary'.tr;
  }

  String get activeInitials {
    if (activeId.value == 0) return primaryInitials.value;
    for (final m in members) {
      if (m.customerId == activeId.value) {
        final a = m.firstName.isNotEmpty ? m.firstName[0] : '?';
        final b = m.lastName.isNotEmpty ? m.lastName[0] : '';
        return '$a$b'.toUpperCase();
      }
    }
    return primaryInitials.value;
  }

  static String initialsFromName(String first, String last) {
    final a = first.trim();
    final b = last.trim();
    if (a.isEmpty && b.isEmpty) return 'P';
    if (b.isEmpty) {
      return (a.length >= 2 ? a.substring(0, 2) : a).toUpperCase();
    }
    return '${a[0]}${b[0]}'.toUpperCase();
  }

  Future<void> refreshPrimaryInitials() async {
    final first = await getUserName();
    final last = await getLastName();
    primaryInitials.value = initialsFromName(first, last);
  }

  @override
  void onInit() {
    super.onInit();
    refreshPrimaryInitials();
    refreshMembers();
  }

  /// Drop in-memory family state (logout). Prefs must already be cleared.
  void clearSession() {
    members.clear();
    activeId.value = 0;
    primaryInitials.value = 'P';
    loading.value = false;
    switching.value = false;
  }

  /// After login: always start on Primary, then reload family list.
  Future<void> resetToPrimaryAndRefresh() async {
    await clearActiveCustomerId();
    activeId.value = 0;
    switching.value = false;
    await refreshPrimaryInitials();
    await refreshMembers();
  }

  Future<void> refreshMembers() async {
    loading.value = true;
    try {
      await refreshPrimaryInitials();
      final active = await getActiveCustomerId();
      final rows = await _service.listMembers();
      final valid = active == 0 || rows.any((m) => m.customerId == active);
      if (!valid) {
        await saveActiveCustomerId(0);
        activeId.value = 0;
      } else {
        activeId.value = active;
        if (active > 0) {
          FamilyMember? current;
          for (final m in rows) {
            if (m.customerId == active) {
              current = m;
              break;
            }
          }
          if (current != null) {
            final label = current.firstName.isNotEmpty
                ? current.firstName
                : current.displayName;
            await saveActiveProfileMeta(
              customerId: active,
              relatedProfileId: current.id,
              displayName: label,
              firstName:
                  current.firstName.isNotEmpty ? current.firstName : label,
              lastName: current.lastName,
            );
          }
        }
      }
      members.assignAll(rows);
    } catch (_) {
      // Logged out / unauthorized — hide the switcher.
      members.clear();
      activeId.value = 0;
    } finally {
      loading.value = false;
      // Recover if a prior switch left this stuck after navigation.
      switching.value = false;
    }
  }

  Future<void> select(int customerId, {FamilyMember? member}) async {
    if (customerId == activeId.value) return;
    if (switching.value) return;
    switching.value = true;

    final overlayCtx = Get.overlayContext;
    if (overlayCtx != null) CustomLoader.show(overlayCtx);

    try {
      if (customerId <= 0) {
        await saveActiveCustomerId(0);
      } else {
        final label = member == null
            ? 'Family'.tr
            : (member.firstName.isNotEmpty
                ? member.firstName
                : member.displayName);
        await saveActiveCustomerId(customerId);
        await saveActiveProfileMeta(
          customerId: customerId,
          relatedProfileId: member?.id ?? 0,
          displayName: label,
          firstName: member?.firstName ?? label,
          lastName: member?.lastName ?? '',
        );
      }
      await savePremiumUser(false);
      await savePremiumUserId(0);
      activeId.value = customerId <= 0 ? 0 : customerId;
      // Clear before navigation so the next open is never blocked.
      switching.value = false;
      CustomLoader.hide();
      await Get.offAllNamed('/home');
    } catch (_) {
      switching.value = false;
      CustomLoader.hide();
      rethrow;
    }
  }
}
