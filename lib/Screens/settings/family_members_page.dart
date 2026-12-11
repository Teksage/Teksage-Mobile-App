import 'package:astro_prompt/Controllers/family_profile_controller.dart';
import 'package:astro_prompt/Screens/settings/add_family_member_page.dart';
import 'package:astro_prompt/Services/Family/family_service.dart';
import 'package:astro_prompt/Services/ProfileService/profileService.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/imageConstant.dart';
import 'package:astro_prompt/Utility/snackBarHelper.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:astro_prompt/config/Helper/show_subscribe_prompt.dart';
import 'package:astro_prompt/Components/Common/primary_only_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class FamilyMembersPage extends StatefulWidget {
  const FamilyMembersPage({super.key});

  @override
  State<FamilyMembersPage> createState() => _FamilyMembersPageState();
}

class _FamilyMembersPageState extends State<FamilyMembersPage> {
  static const _relationships = <String, String>{
    'spouse': 'Spouse',
    'brother': 'Brother',
    'sister': 'Sister',
    'father': 'Father',
    'mother': 'Mother',
    'son': 'Son',
    'daughter': 'Daughter',
    'friend': 'Friend',
    'other': 'Others',
  };

  final _service = FamilyService();
  List<FamilyMember> _members = [];
  bool _loading = true;
  bool _isPremium = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      // Create gate uses primary Premium, not the active family chip plan.
      final profile = await ProfileService().fetchUserProfile();
      final rows = await _service.listMembers();
      if (!mounted) return;
      setState(() {
        _isPremium = profile?.primaryHasPremium == true;
        _members = rows;
        _loading = false;
      });
      if (Get.isRegistered<FamilyProfileController>()) {
        await Get.find<FamilyProfileController>().refreshMembers();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _add() async {
    if (!_isPremium) {
      _openSubscribe();
      return;
    }
    await Get.to(() => const AddFamilyMemberPage());
    await _load();
  }

  Future<void> _edit(FamilyMember m) async {
    await Get.to(() => AddFamilyMemberPage(member: m));
    await _load();
  }

  Future<void> _remove(FamilyMember m) async {
    final name = m.displayName.isNotEmpty
        ? m.displayName
        : '${m.firstName} ${m.lastName}'.trim();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: whiteColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Remove family member?'.tr,
            style: TextStyle(
              fontFamily: AppFont.get(FontType.bold),
              fontSize: 16,
            ),
          ),
          content: Text(
            'Are you sure you want to remove @name? If they have an active Premium plan, it will also be removed.'
                .trParams({'name': name.isEmpty ? 'Family'.tr : name}),
            style: TextStyle(
              fontFamily: AppFont.get(FontType.medium),
              fontSize: 14,
              height: 1.35,
              color: blackColor.withValues(alpha: 0.75),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                'Cancel'.tr,
                style: TextStyle(
                  fontFamily: AppFont.get(FontType.semiBold),
                  color: blackColor.withValues(alpha: 0.6),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'Remove'.tr,
                style: TextStyle(
                  fontFamily: AppFont.get(FontType.semiBold),
                  color: errorColor,
                ),
              ),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    try {
      await _service.deleteMember(m.id);
      await _load();
    } catch (e) {
      if (!mounted) return;
      showErrorSnackBar(
        context,
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> _openSubscribe() async {
    await showSubscribePromptDialog(
      context,
      reDirectHome: false,
    );
  }

  String _initials(FamilyMember m) {
    final a = m.firstName.trim();
    final b = m.lastName.trim();
    if (a.isEmpty && b.isEmpty) return '?';
    if (b.isEmpty) return a.substring(0, a.length >= 2 ? 2 : 1).toUpperCase();
    return '${a[0]}${b[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) =>
      PrimaryOnlyGate(builder: _buildPage);

  Widget _buildPage(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteColor,
      appBar: AppBar(
        title: Text('Family members'.tr),
        backgroundColor: whiteColor,
        foregroundColor: blackColor,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Like the website: members already created stay listed when
                // the primary's Premium lapses; only adding new ones is gated.
                if (!_isPremium && _members.isEmpty)
                  _premiumGate()
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Family members'.tr,
                          style: TextStyle(
                            fontFamily: AppFont.get(FontType.bold),
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (_isPremium && _members.length < 3)
                        TextButton(
                          onPressed: _add,
                          child: Text(
                            'Add family member'.tr,
                            style: TextStyle(color: mainColor),
                          ),
                        ),
                    ],
                  ),
                  if (!_isPremium)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Active Premium is required to add a family member.'.tr,
                        style: TextStyle(
                          fontSize: 12,
                          color: blackColor.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (_members.isEmpty)
                    _emptyPremium()
                  else
                    ..._members.map(_memberCard),
                ],
              ],
            ),
    );
  }

  Widget _memberCard(FamilyMember m) {
    final name = m.displayName.isNotEmpty
        ? m.displayName
        : '${m.firstName} ${m.lastName}'.trim();
    final relation =
        (_relationships[m.relationship] ?? m.relationship).tr;
    final meta = m.preferredLocation.trim().isEmpty
        ? relation
        : '$relation · ${m.preferredLocation}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: blackColor.withValues(alpha: 0.07)),
        boxShadow: [
          BoxShadow(
            color: blackColor.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: homeScreenMint.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _initials(m),
              style: TextStyle(
                fontFamily: AppFont.get(FontType.bold),
                color: mainColor,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontFamily: AppFont.get(FontType.semiBold),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  style: TextStyle(
                    fontFamily: AppFont.get(FontType.medium),
                    fontSize: 12,
                    color: blackColor.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          _iconAction(
            icon: Icons.edit_outlined,
            onTap: () => _edit(m),
            tooltip: 'Edit'.tr,
          ),
          const SizedBox(width: 6),
          _iconAction(
            icon: Icons.delete_outline_rounded,
            onTap: () => _remove(m),
            tooltip: 'Remove'.tr,
            danger: true,
          ),
        ],
      ),
    );
  }

  Widget _iconAction({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
    bool danger = false,
  }) {
    return Material(
      color: whiteColor,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: danger
                    ? Colors.red.withValues(alpha: 0.2)
                    : blackColor.withValues(alpha: 0.08),
              ),
            ),
            child: Icon(
              icon,
              size: 18,
              color: danger ? Colors.red.shade600 : blackColor.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }

  Widget _premiumGate() {
    final benefits = [
      'Create profiles for parents, spouse, or children'.tr,
      'Book consultations and Ask for each member'.tr,
      'Switch active profile from the Home header'.tr,
    ];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: mainColor.withValues(alpha: 0.25)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [homeScreenMint.withValues(alpha: 0.9), whiteColor],
        ),
        boxShadow: [
          BoxShadow(
            color: mainColor.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: mainColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  subscription,
                  width: 14,
                  height: 14,
                  colorFilter:
                      const ColorFilter.mode(whiteColor, BlendMode.srcIn),
                ),
                const SizedBox(width: 6),
                Text(
                  'PREMIUM'.tr,
                  style: TextStyle(
                    fontFamily: AppFont.get(FontType.bold),
                    fontSize: 11,
                    color: whiteColor,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Family profiles are a Premium feature'.tr,
            style: TextStyle(
              fontFamily: AppFont.get(FontType.bold),
              fontSize: 18,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add up to 3 family members, book consultations for them, and switch profiles from Home.'.tr,
            style: TextStyle(
              fontFamily: AppFont.get(FontType.medium),
              fontSize: 14,
              color: blackColor.withValues(alpha: 0.55),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          ...benefits.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: mainColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      b,
                      style: TextStyle(
                        fontFamily: AppFont.get(FontType.medium),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _openSubscribe,
              style: ElevatedButton.styleFrom(
                backgroundColor: mainColor,
                foregroundColor: whiteColor,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text('Upgrade to Premium'.tr),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyPremium() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: homeScreenMint.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: mainColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: whiteColor,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: SvgPicture.asset(
              profile,
              width: 22,
              height: 22,
              colorFilter: const ColorFilter.mode(mainColor, BlendMode.srcIn),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'No family members yet'.tr,
            style: TextStyle(
              fontFamily: AppFont.get(FontType.bold),
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Add a family member to book for them and switch profiles from Home.'.tr,
            style: TextStyle(
              fontFamily: AppFont.get(FontType.medium),
              fontSize: 14,
              color: blackColor.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}
