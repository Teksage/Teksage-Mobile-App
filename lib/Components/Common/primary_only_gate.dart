import 'package:astro_prompt/Controllers/family_profile_controller.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:astro_prompt/config/LocallySavedData/activeCustomerId.dart';
import 'package:astro_prompt/config/LocallySavedData/name.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Account-only screens (profile, WhatsApp updates, family members, delete
/// account). While a family member chip is active these would act on the
/// account holder, so show a "switch back" prompt instead of the page.
class PrimaryOnlyGate extends StatefulWidget {
  final WidgetBuilder builder;

  /// Optional page shown instead of the "switch back" prompt while a member
  /// is active (e.g. Profile opens the member's own details).
  final WidgetBuilder? memberBuilder;

  const PrimaryOnlyGate({super.key, required this.builder, this.memberBuilder});

  @override
  State<PrimaryOnlyGate> createState() => _PrimaryOnlyGateState();
}

class _PrimaryOnlyGateState extends State<PrimaryOnlyGate> {
  bool? _memberActive;
  String _memberName = '';
  String _ownerName = '';
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final active = await getActiveCustomerId() > 0;
    final member = active ? (await getActiveFamilyMemberName() ?? '') : '';
    final owner = active ? await getUserName() : '';
    if (!mounted) return;
    setState(() {
      _memberActive = active;
      _memberName = member;
      _ownerName = owner;
    });
  }

  Future<void> _switchToOwner() async {
    if (_switching) return;
    setState(() => _switching = true);
    final ctrl = Get.isRegistered<FamilyProfileController>()
        ? Get.find<FamilyProfileController>()
        : Get.put(FamilyProfileController(), permanent: true);
    try {
      await ctrl.select(0);
    } finally {
      if (mounted) setState(() => _switching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_memberActive == null) {
      return const Scaffold(backgroundColor: whiteColor);
    }
    if (_memberActive == false) return widget.builder(context);
    if (widget.memberBuilder != null) return widget.memberBuilder!(context);

    final owner = _ownerName.trim().isEmpty ? 'your profile'.tr : _ownerName;
    return Scaffold(
      backgroundColor: whiteColor,
      appBar: AppBar(
        backgroundColor: whiteColor,
        foregroundColor: blackColor,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.lock_outline_rounded, size: 48, color: mainColor),
            const SizedBox(height: 16),
            Text(
              'Switch to your own profile to use this'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFont.get(FontType.bold),
                fontSize: 18,
                color: blackColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You are viewing @name\'s profile. Account settings can only be changed from your own profile.'
                  .trParams({'name': _memberName}),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFont.get(FontType.regular),
                fontSize: 14,
                height: 1.4,
                color: blackColor.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _switching ? null : _switchToOwner,
              style: ElevatedButton.styleFrom(
                backgroundColor: mainColor,
                foregroundColor: whiteColor,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text(
                _switching
                    ? 'Switching profile...'.tr
                    : 'Switch to @name'.trParams({'name': owner}),
                style: TextStyle(fontFamily: AppFont.get(FontType.semiBold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
