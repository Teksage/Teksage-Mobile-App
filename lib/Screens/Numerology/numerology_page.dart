import 'dart:async';

import 'package:astro_prompt/Components/Common/app_floating_bottom_nav.dart';
import 'package:astro_prompt/Components/EventPlanner/event_planner_header.dart';
import 'package:astro_prompt/Components/Numerology/numerology_empty_state.dart';
import 'package:astro_prompt/Components/Numerology/numerology_gate.dart';
import 'package:astro_prompt/Components/Numerology/numerology_input_card.dart';
import 'package:astro_prompt/Components/Numerology/numerology_result_view.dart';
import 'package:astro_prompt/Components/Numerology/numerology_status_banner.dart';
import 'package:astro_prompt/Model/numerology_model.dart';
import 'package:astro_prompt/Services/NumerologyService/numerologyService.dart';
import 'package:astro_prompt/Services/ProfileService/profileService.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/config/LocallySavedData/accessToken.dart';
import 'package:astro_prompt/config/numerology_config.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NumerologyPage extends StatefulWidget {
  const NumerologyPage({super.key});

  @override
  State<NumerologyPage> createState() => _NumerologyPageState();
}

class _NumerologyPageState extends State<NumerologyPage> {
  final _controller = TextEditingController();
  bool _loading = true, _isLoggedIn = false, _isPremium = false;
  String _name = '', _dob = '';

  String _submitted = '';
  NumerologyInputKind _kind = NumerologyInputKind.name;
  NumerologyInputKind _submittedKind = NumerologyInputKind.name;
  NumerologyDateIssue? _issue;
  NumerologyResult? _data;
  bool _inFlight = false, _showCancel = false, _filterNotice = false;
  NumerologyErrorKind? _error;
  String? _errorMessage;
  int _selected = -1, _requestId = 0;
  Timer? _cancelTimer;
  final List<NumerologyHistoryItem> _history = [];

  @override
  void initState() {
    super.initState();
    _initAccess();
  }

  @override
  void dispose() {
    _cancelTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initAccess() async {
    if ((await getAccessToken()).isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final profile = await ProfileService().fetchUserProfile();
      final plan =
          (profile?.subscription?.planStatus ?? '').toLowerCase().trim();
      final name = '${profile?.firstName ?? ''} ${profile?.lastName ?? ''}';
      if (mounted) {
        setState(() {
          _isLoggedIn = true;
          _isPremium = plan == 'active';
          _name = NumerologyConfig.sanitize(name).trim();
          _dob = NumerologyConfig.displayDateFromProfile(
              profile?.dateOfBirth ?? '');
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoggedIn = true;
          _loading = false;
        });
      }
    }
  }

  bool get _isDirty =>
      _data != null &&
      (_controller.text.trim() != _submitted || _kind != _submittedKind);

  /// Switching the box clears the text so the new placeholder (and format) is obvious.
  void _changeKind(NumerologyInputKind next) {
    if (_inFlight || next == _kind) return;
    _controller.clear();
    setState(() {
      _kind = next;
      _issue = null;
      _filterNotice = false;
      _error = null;
    });
  }

  void _revert() {
    _setText(_submitted);
    setState(() {
      _kind = _submittedKind;
      _issue = null;
    });
  }

  void _onChanged(String raw) {
    final clean = NumerologyConfig.sanitize(raw);
    if (clean != raw) {
      _controller.value = TextEditingValue(
          text: clean,
          selection: TextSelection.collapsed(offset: clean.length));
    }
    setState(() {
      _filterNotice = clean != raw;
      _issue = null;
    });
  }

  /// Puts a value in the box without calling the API.
  void _fill(String value, NumerologyInputKind kind) {
    if (_inFlight) return;
    _setText(NumerologyConfig.sanitize(value));
    setState(() {
      _kind = kind;
      _issue = null;
      _filterNotice = false;
      _error = null;
    });
  }

  void _setText(String value) => _controller.value = TextEditingValue(
      text: value, selection: TextSelection.collapsed(offset: value.length));

  /// The only path that calls the API (Analyze / Enter / sample / quick-fill / retry).
  Future<void> _analyze([String? value, NumerologyInputKind? kind]) async {
    if (_inFlight) return;
    if (value != null) _setText(NumerologyConfig.sanitize(value));
    final input = _controller.text.trim();
    if (input.isEmpty) return;
    final inputKind = kind ?? _kind;
    final issue = inputKind == NumerologyInputKind.dobNumber
        ? NumerologyConfig.validateDate(input)
        : null;
    if (issue != null) {
      setState(() {
        _kind = inputKind;
        _issue = issue;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    final id = ++_requestId;
    _cancelTimer?.cancel();
    _cancelTimer = Timer(NumerologyConfig.cancelReveal, () {
      if (mounted && id == _requestId && _inFlight) {
        setState(() => _showCancel = true);
      }
    });
    setState(() {
      _inFlight = true;
      _issue = null;
      _kind = inputKind;
      _showCancel = false;
      _error = null;
      _filterNotice = false;
    });
    try {
      final result = await NumerologyService().analyze(input);
      if (!mounted || id != _requestId) return;
      setState(() {
        _data = result;
        _submitted = input;
        _submittedKind = inputKind;
        _selected = -1;
        _history.removeWhere((h) => h.input == input);
        _history.insert(0, NumerologyHistoryItem(input, result));
        if (_history.length > NumerologyConfig.historyLimit) {
          _history.removeLast();
        }
      });
    } on NumerologyException catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = e.kind;
        _errorMessage = e.message;
      });
    } finally {
      if (mounted && id == _requestId) _stopLoading();
    }
  }

  void _stopLoading() {
    _cancelTimer?.cancel();
    setState(() {
      _inFlight = false;
      _showCancel = false;
    });
  }

  /// Late responses are ignored via [_requestId].
  void _cancel() {
    _requestId++;
    _stopLoading();
  }

  void _selectHistory(NumerologyHistoryItem item) {
    _setText(item.input);
    final itemKind = item.result.mode == 'NAME'
        ? NumerologyInputKind.name
        : NumerologyInputKind.dobNumber;
    setState(() {
      _kind = itemKind;
      _issue = null;
      _submittedKind = itemKind;
      _data = item.result;
      _submitted = item.input;
      _selected = -1;
      _error = null;
    });
  }

  String _errorText() => switch (_error) {
        NumerologyErrorKind.validation =>
          _errorMessage ?? 'Please check your input and try again.'.tr,
        NumerologyErrorKind.premium => 'Numerology is a premium feature'.tr,
        NumerologyErrorKind.rateLimit =>
          'Too many requests. Please wait a minute and try again.'.tr,
        NumerologyErrorKind.unavailable =>
          'Numerology service is temporarily unavailable. Please try again.'.tr,
        _ => 'Something went wrong. Please try again.'.tr,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: numerologyPageBg,
      extendBody: true,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: mainColor))
          : !_isLoggedIn
              ? NumerologyGate.login(context)
              : !_isPremium
                  ? NumerologyGate.premium(context)
                  : _analyzer(),
      bottomNavigationBar: const AppFloatingBottomNav(popToRootOnTap: true),
    );
  }

  Widget _analyzer() {
    final data = _data;
    return SingleChildScrollView(
      child: Column(children: [
        EventPlannerHeader(
          title: 'Numerology'.tr,
          subtitle:
              'Chaldean numerology for a name, date of birth or number.'.tr,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            NumerologyInputCard(
              controller: _controller,
              kind: _kind,
              issue: _issue,
              onKindChange: _changeKind,
              onPickDate: (value) {
                _setText(value);
                setState(() {
                  _issue = null;
                  _filterNotice = false;
                });
              },
              inFlight: _inFlight,
              showCancel: _showCancel,
              filterNotice: _filterNotice,
              quickFills: [
                if (_name.isNotEmpty)
                  ('Use Chart Name'.tr, _name, NumerologyInputKind.name),
                if (_dob.isNotEmpty)
                  ('Use Chart DOB'.tr, _dob, NumerologyInputKind.dobNumber),
              ],
              history: _history,
              onSubmit: _analyze,
              onClear: () => setState(() {
                _controller.clear();
                _filterNotice = false;
                _issue = null;
              }),
              onCancel: _cancel,
              onChanged: _onChanged,
              onFillValue: _fill,
              onHistory: _selectHistory,
            ),
            if (_error != null)
              NumerologyStatusBanner.error(
                  message: _errorText(), onRetry: _inFlight ? null : _analyze),
            if (_isDirty && !_inFlight)
              NumerologyStatusBanner.dirty(onRevert: _revert),
            const SizedBox(height: 16),
            if (data == null)
              NumerologyEmptyState(onSample: _analyze, disabled: _inFlight)
            else if (data.isEmpty)
              const NumerologyEmptyState.noResult()
            else
              Opacity(
                opacity: _inFlight ? 0.6 : (_isDirty ? 0.4 : 1),
                child: NumerologyResultView(
                  result: data,
                  selected: _selected,
                  onSelect: (i) => setState(() => _selected = i),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}
