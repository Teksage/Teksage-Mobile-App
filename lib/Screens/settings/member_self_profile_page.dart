import 'package:astro_prompt/Screens/settings/add_family_member_page.dart';
import 'package:astro_prompt/Services/Family/family_service.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/config/LocallySavedData/activeCustomerId.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Profile while a family member is active: the member edits their own
/// details (name, birth details, location). Email / mobile / WhatsApp stay
/// with the account holder.
class MemberSelfProfilePage extends StatefulWidget {
  const MemberSelfProfilePage({super.key});

  @override
  State<MemberSelfProfilePage> createState() => _MemberSelfProfilePageState();
}

class _MemberSelfProfilePageState extends State<MemberSelfProfilePage> {
  FamilyMember? _member;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    FamilyMember? found;
    try {
      final activeId = await getActiveCustomerId();
      final members = await FamilyService().listMembers();
      for (final m in members) {
        if (m.customerId == activeId) {
          found = m;
          break;
        }
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _member = found;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final member = _member;
    if (member != null) return AddFamilyMemberPage(member: member);
    return Scaffold(
      backgroundColor: whiteColor,
      appBar: AppBar(
        backgroundColor: whiteColor,
        foregroundColor: blackColor,
        elevation: 0,
      ),
      body: Center(
        child: _loading
            ? CircularProgressIndicator(color: mainColor)
            : Text('Could not load profile. Please try again.'.tr),
      ),
    );
  }
}
