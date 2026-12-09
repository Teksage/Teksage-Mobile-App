import 'package:astro_prompt/Components/Common/customDropDown.dart';
import 'package:astro_prompt/Components/Consultation-User/LanguageDropDown.dart';
import 'package:astro_prompt/Model/location_selection_model.dart';
import 'package:astro_prompt/Services/Family/family_service.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/snackBarHelper.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddFamilyMemberPage extends StatefulWidget {
  final FamilyMember? member;

  const AddFamilyMemberPage({super.key, this.member});

  @override
  State<AddFamilyMemberPage> createState() => _AddFamilyMemberPageState();
}

class _AddFamilyMemberPageState extends State<AddFamilyMemberPage> {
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
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _pob = TextEditingController();
  final _location = TextEditingController();
  String _pobFull = '';
  String _locationFull = '';
  String _relationship = '';
  String _relationshipError = '';
  DateTime? _dob;
  TimeOfDay? _tob;
  bool _busy = false;

  bool get _isEdit => widget.member != null;
  bool get _birthLocked => (widget.member?.birthEditCount ?? 0) >= 1;

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    if (m == null) return;
    _first.text = m.firstName;
    _last.text = m.lastName;
    _relationship = m.relationship;
    _pob.text = m.placeOfBirth ?? '';
    _pobFull = m.placeOfBirth ?? '';
    _location.text = m.preferredLocation;
    _locationFull = m.preferredLocation;
    _dob = _parseDob(m.dateOfBirth);
    _tob = _parseTob(m.timeOfBirth);
  }

  DateTime? _parseDob(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  TimeOfDay? _parseTob(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _pob.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    if (_birthLocked) return;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 30),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _pickTob() async {
    if (_birthLocked) return;
    final picked = await showTimePicker(
      context: context,
      initialTime: _tob ?? const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked != null) setState(() => _tob = picked);
  }

  Future<void> _save() async {
    final birthPlace =
        _pobFull.trim().isNotEmpty ? _pobFull.trim() : _pob.text.trim();
    final currentPlace = _locationFull.trim().isNotEmpty
        ? _locationFull.trim()
        : (_location.text.trim().isNotEmpty
            ? _location.text.trim()
            : birthPlace);

    if (_first.text.trim().isEmpty ||
        _last.text.trim().isEmpty ||
        _dob == null ||
        _tob == null ||
        birthPlace.isEmpty) {
      showErrorSnackBar(context, 'Please fill all required fields'.tr);
      return;
    }
    if (_relationship.trim().isEmpty) {
      setState(() => _relationshipError = 'Select a relationship.'.tr);
      return;
    }
    setState(() => _busy = true);
    try {
      final dob =
          '${_dob!.year.toString().padLeft(4, '0')}-${_dob!.month.toString().padLeft(2, '0')}-${_dob!.day.toString().padLeft(2, '0')}';
      final tob =
          '${_tob!.hour.toString().padLeft(2, '0')}:${_tob!.minute.toString().padLeft(2, '0')}:00';
      final body = {
        'first_name': _first.text.trim(),
        'last_name': _last.text.trim(),
        'relationship': _relationship,
        'date_of_birth': dob,
        'time_of_birth': tob,
        'place_of_birth': birthPlace,
        'preferred_location': currentPlace,
      };
      if (_isEdit) {
        await _service.updateMember(widget.member!.id, body);
      } else {
        await _service.createMember(body);
      }
      if (!mounted) return;
      showSuccessSnackBar(
        context,
        _isEdit ? 'Edit family member'.tr : 'Add family member'.tr,
      );
      Get.back();
    } catch (e) {
      if (!mounted) return;
      showErrorSnackBar(
        context,
        e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    final labelStyle = TextStyle(
      fontFamily: AppFont.get(FontType.bold),
      fontSize: util.fontSize14,
      color: blackColor,
      height: 1.3,
    );
    final inputStyle = TextStyle(
      fontFamily: AppFont.get(FontType.regular),
      fontSize: util.fontSize14,
      color: blackColor,
    );

    return Scaffold(
      backgroundColor: whiteColor,
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit family member'.tr : 'Add family member'.tr,
          style: TextStyle(
            fontFamily: AppFont.get(FontType.bold),
            color: blackColor,
          ),
        ),
        backgroundColor: whiteColor,
        foregroundColor: blackColor,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _labeled(
            label: 'First name'.tr,
            labelStyle: labelStyle,
            child: TextField(
              controller: _first,
              style: inputStyle,
              decoration: _outline(),
            ),
          ),
          _labeled(
            label: 'Last name'.tr,
            labelStyle: labelStyle,
            child: TextField(
              controller: _last,
              style: inputStyle,
              decoration: _outline(),
            ),
          ),
          UserLanguageDropDown(
            title: 'Relationship to you'.tr,
            isMandatory: true,
            neutral: true,
            options: _relationships.values.map((label) => label.tr).toList(),
            selectedValue: _relationship.isEmpty
                ? null
                : _relationships[_relationship]?.tr,
            errorFlag: _relationshipError.isNotEmpty,
            errorText: _relationshipError.isEmpty ? null : _relationshipError,
            onChanged: (label) {
              final code = _relationships.entries
                  .firstWhere(
                    (e) => e.value.tr == label || e.value == label,
                    orElse: () => const MapEntry('', ''),
                  )
                  .key;
              setState(() {
                _relationship = code;
                _relationshipError = '';
              });
            },
          ),
          const SizedBox(height: 12),
          _labeled(
            label: 'Date of birth'.tr,
            labelStyle: labelStyle,
            child: InkWell(
              onTap: _pickDob,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: _outline(
                  suffix: Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: blackColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  _dob == null
                      ? 'dd-mm-yyyy'
                      : '${_dob!.day.toString().padLeft(2, '0')}-${_dob!.month.toString().padLeft(2, '0')}-${_dob!.year}',
                  style: inputStyle.copyWith(
                    color: _dob == null
                        ? blackColor.withValues(alpha: 0.35)
                        : blackColor,
                  ),
                ),
              ),
            ),
          ),
          _labeled(
            label: 'Time of birth'.tr,
            labelStyle: labelStyle,
            child: InkWell(
              onTap: _pickTob,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: _outline(
                  suffix: Icon(
                    Icons.access_time_rounded,
                    size: 20,
                    color: blackColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  _tob == null ? '-- : --' : _tob!.format(context),
                  style: inputStyle.copyWith(
                    color: _tob == null
                        ? blackColor.withValues(alpha: 0.35)
                        : blackColor,
                  ),
                ),
              ),
            ),
          ),
          CustomDropDown(
            title: 'Place of Birth'.tr,
            textController: _pob,
            enableEdit: !_birthLocked,
            isMandatory: true,
            onLocationChanged: (LocationSelection location) {
              setState(() {
                _pob.text = location.selectedText;
                _pobFull = location.displayText;
              });
            },
          ),
          const SizedBox(height: 10),
          CustomDropDown(
            title: 'Current Location'.tr,
            textController: _location,
            enableEdit: true,
            isMandatory: false,
            onLocationChanged: (LocationSelection location) {
              setState(() {
                _location.text = location.selectedText;
                _locationFull = location.displayText;
              });
            },
          ),
          if (_birthLocked) ...[
            const SizedBox(height: 8),
            Text(
              'Birth details can only be edited once.'.tr,
              style: TextStyle(
                fontFamily: AppFont.get(FontType.medium),
                fontSize: util.fontSize12,
                color: blackColor.withValues(alpha: 0.5),
              ),
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _busy ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: mainColor,
              foregroundColor: whiteColor,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: Text(
              _busy ? 'Save member...'.tr : 'Save member'.tr,
              style: TextStyle(fontFamily: AppFont.get(FontType.semiBold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _labeled({
    required String label,
    required TextStyle labelStyle,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: labelStyle),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  InputDecoration _outline({Widget? suffix}) {
    return InputDecoration(
      filled: true,
      fillColor: whiteColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: blackColor.withValues(alpha: 0.12)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: blackColor.withValues(alpha: 0.12)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: mainColor),
      ),
      suffixIcon: suffix,
    );
  }
}
