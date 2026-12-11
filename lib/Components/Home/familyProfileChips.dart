import 'package:astro_prompt/Services/Family/family_service.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/customLoader.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:astro_prompt/config/LocallySavedData/activeCustomerId.dart';
import 'package:astro_prompt/config/LocallySavedData/premiumUser.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Home profile switcher — horizontal chips under the greeting.
class FamilyProfileChips extends StatefulWidget {
  const FamilyProfileChips({super.key});

  @override
  State<FamilyProfileChips> createState() => _FamilyProfileChipsState();
}

class _FamilyProfileChipsState extends State<FamilyProfileChips> {
  final FamilyService _service = FamilyService();
  List<FamilyMember> _members = [];
  int _activeId = 0;
  bool _loading = true;
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final active = await getActiveCustomerId();
    final members = await _service.listMembers();
    if (!mounted) return;
    final valid = active == 0 || members.any((m) => m.customerId == active);
    if (!valid) {
      await saveActiveCustomerId(0);
      _activeId = 0;
    } else {
      _activeId = active;
      if (active > 0) {
        FamilyMember? current;
        for (final m in members) {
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
            firstName: current.firstName.isNotEmpty ? current.firstName : label,
            lastName: current.lastName,
          );
        }
      }
    }
    setState(() {
      _members = members;
      _loading = false;
    });
  }

  Future<void> _select(int customerId, {FamilyMember? member}) async {
    if (_switching || customerId == _activeId) return;
    setState(() => _switching = true);
    CustomLoader.show(context);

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
      // Premium is per profile — clear cache so home reloads from /profile.
      await savePremiumUser(false);
      await savePremiumUserId(0);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      await Get.offAllNamed('/home');
    } finally {
      CustomLoader.hide();
      if (mounted) setState(() => _switching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _members.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Switch profile'.tr,
          style: TextStyle(
            fontFamily: AppFont.get(FontType.medium),
            fontSize: 11,
            color: blackColor.withValues(alpha: 0.45),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _chip(
                label: 'Primary'.tr,
                selected: _activeId == 0,
                badge: 0,
                onTap: () => _select(0),
              ),
              ..._members.map((m) {
                final cid = m.customerId ?? 0;
                final label =
                    m.firstName.isNotEmpty ? m.firstName : m.displayName;
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _chip(
                    label: label,
                    selected: _activeId == cid && cid > 0,
                    badge: m.pendingAnswersCount,
                    onTap: () => _select(cid, member: m),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required int badge,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? mainColor.withValues(alpha: 0.12) : whiteColor,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? mainColor : blackColor.withValues(alpha: 0.18),
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: _switching ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: const BoxDecoration(
                    color: mainColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppFont.get(FontType.semiBold),
                    fontSize: 12,
                    color: selected ? mainColor : blackColor,
                  ),
                ),
              ),
              if (badge > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: errorColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge > 9 ? '9+' : '$badge',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
