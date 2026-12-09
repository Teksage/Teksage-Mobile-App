import 'package:astro_prompt/Services/Family/family_service.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/customLoader.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:astro_prompt/config/LocallySavedData/activeCustomerId.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Compact home-header profile switcher (dropdown).
class FamilyProfileChips extends StatefulWidget {
  const FamilyProfileChips({super.key});

  @override
  State<FamilyProfileChips> createState() => _FamilyProfileChipsState();
}

class _FamilyProfileChipsState extends State<FamilyProfileChips> {
  final FamilyService _service = FamilyService();
  final LayerLink _link = LayerLink();
  OverlayEntry? _overlay;
  List<FamilyMember> _members = [];
  int _activeId = 0;
  bool _loading = true;
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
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
      // Backfill relatedProfileId for chips selected before meta included it.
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
    if (_switching) return;
    if (customerId == _activeId) {
      _removeOverlay();
      return;
    }
    _removeOverlay();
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
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      // Restart bottom nav/home so predictions and chat refetch.
      await Get.offAllNamed('/home');
    } finally {
      CustomLoader.hide();
      if (mounted) setState(() => _switching = false);
    }
  }

  void _removeOverlay() {
    _overlay?.remove();
    _overlay = null;
  }

  String get _activeLabel {
    if (_activeId == 0) return 'Primary'.tr;
    FamilyMember? m;
    for (final e in _members) {
      if (e.customerId == _activeId) {
        m = e;
        break;
      }
    }
    if (m == null) return 'Primary'.tr;
    return m.firstName.isNotEmpty ? m.firstName : m.displayName;
  }

  void _toggleMenu() {
    if (_switching) return;
    if (_overlay != null) {
      _removeOverlay();
      return;
    }
    final overlay = Overlay.of(context);
    _overlay = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: _removeOverlay,
                behavior: HitTestBehavior.translucent,
                child: const SizedBox.expand(),
              ),
            ),
            CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              offset: const Offset(0, 40),
              child: Material(
                color: Colors.transparent,
                child: Align(
                  alignment: Alignment.topRight,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: _menuPanel(),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    overlay.insert(_overlay!);
  }

  Widget _menuPanel() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: blackColor.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
            color: blackColor.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
            child: Text(
              'Switch profile'.tr,
              style: TextStyle(
                fontFamily: AppFont.get(FontType.medium),
                fontSize: 11,
                color: blackColor.withValues(alpha: 0.4),
              ),
            ),
          ),
          _option(
            label: 'Primary'.tr,
            initials: 'P',
            selected: _activeId == 0,
            badge: 0,
            onTap: () => _select(0),
          ),
          ..._members.map((m) {
            final cid = m.customerId ?? 0;
            final label =
                m.firstName.isNotEmpty ? m.firstName : m.displayName;
            final initials =
                '${m.firstName.isNotEmpty ? m.firstName[0] : '?'}${m.lastName.isNotEmpty ? m.lastName[0] : ''}'
                    .toUpperCase();
            return _option(
              label: label,
              initials: initials,
              selected: _activeId == cid && cid > 0,
              badge: m.pendingAnswersCount,
              onTap: () => _select(cid, member: m),
            );
          }),
        ],
      ),
    );
  }

  Widget _option({
    required String label,
    required String initials,
    required bool selected,
    required int badge,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? homeScreenMint.withValues(alpha: 0.55) : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? mainColor : blackColor.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Text(
                initials,
                style: TextStyle(
                  fontFamily: AppFont.get(FontType.bold),
                  fontSize: 10,
                  color: selected ? whiteColor : blackColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppFont.get(FontType.semiBold),
                  fontSize: 13,
                  color: selected ? mainColor : blackColor,
                ),
              ),
            ),
            if (badge > 0)
              Container(
                margin: const EdgeInsets.only(right: 6),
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
            if (selected) Icon(Icons.check, size: 16, color: mainColor),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _members.isEmpty) return const SizedBox.shrink();

    return CompositedTransformTarget(
      link: _link,
      child: Material(
        color: whiteColor,
        shape: StadiumBorder(
          side: BorderSide(color: blackColor.withValues(alpha: 0.18)),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: _toggleMenu,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: mainColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 88),
                  child: Text(
                    _activeLabel,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFont.get(FontType.semiBold),
                      fontSize: 12,
                      color: blackColor,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: blackColor.withValues(alpha: 0.45),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
