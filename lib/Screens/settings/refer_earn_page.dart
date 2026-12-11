import 'dart:convert';

import 'package:astro_prompt/Components/Common/primary_only_gate.dart';
import 'package:astro_prompt/Services/RefreshToken/autoRefreshToken.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:astro_prompt/config/api_endpoints.dart';
import 'package:astro_prompt/config/ask_astrologer_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

/// Settings → Refer & Earn: the account holder's TKS code, share link, rules,
/// referred friends and active referral rewards (applied automatically at
/// checkout). Typography follows the chat screen (AppFont + MyUtility sizes).
class ReferEarnPage extends StatelessWidget {
  const ReferEarnPage({super.key});

  @override
  Widget build(BuildContext context) =>
      PrimaryOnlyGate(builder: (_) => const _ReferEarnBody());
}

class _ReferEarnBody extends StatefulWidget {
  const _ReferEarnBody();

  @override
  State<_ReferEarnBody> createState() => _ReferEarnBodyState();
}

const _darkGreen = Color(0xFF0A7A00);

class _ReferEarnBodyState extends State<_ReferEarnBody> {
  Map<String, dynamic>? _data;
  bool _failed = false;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final response = await APIRequest.getRequest(ApiEndpoint.referralMe);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final body = json.decode(response.body);
        if (!mounted) return;
        setState(() => _data = Map<String, dynamic>.from(body as Map));
        return;
      }
    } catch (_) {}
    if (mounted) setState(() => _failed = true);
  }

  num _num(dynamic v, [num fallback = 0]) => v is num ? v : fallback;

  String _date(dynamic iso) {
    if (iso == null) return '';
    final raw = iso.toString();
    final hasZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(raw);
    final d = DateTime.tryParse(hasZone ? raw : '${raw}Z')?.toLocal();
    if (d == null) return '';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  String _shareText(String code, String sharePath) {
    final url = '${AskAstrologerScreenCopy.publicSiteOrigin}$sharePath';
    final text =
        'Join me on Teksage for personalised astrology. Use my code @code to get your first month of Premium for less:'
            .trParams({'code': code});
    return '$text $url';
  }

  Future<void> _share(String code, String sharePath) async {
    await SharePlus.instance
        .share(ShareParams(text: _shareText(code, sharePath)));
  }

  Future<void> _copyLink(String code, String sharePath) async {
    await Clipboard.setData(ClipboardData(text: _shareText(code, sharePath)));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Invite link copied'.tr),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Same font family/weights as chat messages (medium body, semibold titles).
  TextStyle _t(FontType type, double size, [Color? color, double? height]) =>
      TextStyle(
        fontFamily: AppFont.get(type),
        fontSize: size,
        color: color ?? blackColor,
        height: height,
      );

  Widget _card(List<Widget> children) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: whiteColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: blackColor.withValues(alpha: 0.06)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final u = MyUtility(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        backgroundColor: whiteColor,
        foregroundColor: blackColor,
        elevation: 0,
        title:
            Text('Refer & Earn'.tr, style: _t(FontType.semiBold, u.fontSize18)),
      ),
      body: _failed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load your referral details. Please try again.'.tr,
                  textAlign: TextAlign.center,
                  style: _t(FontType.medium, u.fontSize16,
                      blackColor.withValues(alpha: 0.7)),
                ),
              ),
            )
          : _data == null
              ? Center(child: CircularProgressIndicator(color: mainColor))
              : RefreshIndicator(
                  color: mainColor,
                  onRefresh: _load,
                  child: _content(u, _data!),
                ),
    );
  }

  Widget _content(MyUtility u, Map<String, dynamic> data) {
    final code = (data['code'] ?? '').toString();
    final sharePath = (data['share_path'] ?? '/?ref=$code').toString();
    final rules = Map<String, dynamic>.from((data['rules'] ?? {}) as Map);
    final coupons = ((data['coupons'] ?? []) as List)
        .map((c) => Map<String, dynamic>.from(c as Map))
        .toList();
    final pastCoupons = ((data['past_coupons'] ?? []) as List)
        .map((c) => Map<String, dynamic>.from(c as Map))
        .toList();
    final friends = ((data['friends'] ?? []) as List)
        .map((f) => Map<String, dynamic>.from(f as Map))
        .toList();
    final referredBy = data['referred_by_name']?.toString();
    final referredCount = _num(data['referred_count']).round();
    final pct = _num(rules['reward_pct'], 20).round();
    final cap = _num(rules['reward_cap_inr']).round();
    final welcome = _num(rules['welcome_cap_inr']).round();
    final days = _num(rules['validity_days'], 30).round();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _hero(u, code, sharePath, welcome, pct, referredBy, referredCount,
            coupons.length),
        const SizedBox(height: 14),
        _howItWorks(u, welcome, pct, cap, days),
        _rewards(u, coupons, pastCoupons, code, sharePath),
        if (referredCount > 0 || friends.isNotEmpty)
          _friends(u, friends, referredCount),
      ],
    );
  }

  // ---------------------------------------------------------------- hero
  Widget _hero(MyUtility u, String code, String sharePath, int welcome, int pct,
      String? referredBy, int referredCount, int rewardCount) {
    final white90 = whiteColor.withValues(alpha: 0.9);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF10B100), Color(0xFF0E9E00), _darkGreen],
        ),
        boxShadow: [
          BoxShadow(
            color: mainColor.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: whiteColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.card_giftcard, size: 14, color: whiteColor),
              const SizedBox(width: 6),
              Text('Refer & Earn'.tr,
                  style: _t(FontType.semiBold, u.fontSize12, whiteColor)),
            ]),
          ),
          const SizedBox(height: 12),
          Text(
            'Give ₹@welcome, get @pct% off'
                .trParams({'welcome': '$welcome', 'pct': '$pct'}),
            style: _t(FontType.bold, u.fontSize24, whiteColor, 1.2),
          ),
          const SizedBox(height: 8),
          Text(
            'Invite friends to Teksage. They save on their first month of Premium, and you get a discount on your next consultation.'
                .tr,
            style: _t(FontType.medium, u.fontSize15, whiteColor, 1.4),
          ),
          if (referredBy != null && referredBy.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: blackColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.person_add_alt_1, size: 16, color: whiteColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Invited by @name'.trParams({'name': referredBy}),
                    style: _t(FontType.semiBold, u.fontSize14, whiteColor),
                  ),
                ),
              ]),
            ),
          ],
          const SizedBox(height: 20),
          Text('Your referral code'.tr.toUpperCase(),
              style: _t(FontType.semiBold, u.fontSize12, white90)
                  .copyWith(letterSpacing: 1)),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _copy(code),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: whiteColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: whiteColor.withValues(alpha: 0.6), width: 1.5),
              ),
              child: Row(children: [
                Expanded(
                  child: Text(code,
                      style: _t(FontType.bold, u.fontSize22, whiteColor)
                          .copyWith(letterSpacing: 4)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: whiteColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(_copied ? Icons.check : Icons.copy_rounded,
                        size: 14, color: mainColor),
                    const SizedBox(width: 4),
                    Text(_copied ? 'Copied'.tr : 'Copy'.tr,
                        style: _t(FontType.semiBold, u.fontSize12, mainColor)),
                  ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: whiteColor,
                  foregroundColor: mainColor,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: const StadiumBorder(),
                ),
                onPressed: () => _share(code, sharePath),
                icon: const Icon(Icons.share, size: 18),
                label: Text('Share'.tr,
                    style: _t(FontType.semiBold, u.fontSize14, mainColor)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: whiteColor,
                  side: BorderSide(color: whiteColor.withValues(alpha: 0.6)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: const StadiumBorder(),
                ),
                onPressed: () => _copyLink(code, sharePath),
                icon: const Icon(Icons.link, size: 18),
                label: Text('Copy link'.tr,
                    style: _t(FontType.semiBold, u.fontSize14, whiteColor)),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _stat(u, '$referredCount', 'Friends joined'.tr)),
            const SizedBox(width: 10),
            Expanded(child: _stat(u, '$rewardCount', 'Active rewards'.tr)),
          ]),
        ],
      ),
    );
  }

  Widget _stat(MyUtility u, String value, String label) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: whiteColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: _t(FontType.bold, u.fontSize29, whiteColor)),
            const SizedBox(height: 2),
            Text(label,
                style: _t(FontType.semiBold, u.fontSize14, whiteColor)),
          ],
        ),
      );

  // -------------------------------------------------------- how it works
  Widget _howItWorks(MyUtility u, int welcome, int pct, int cap, int days) {
    final steps = <(IconData, String, String)>[
      (
        Icons.share,
        'Share your code'.tr,
        'Share your code or invite link with a friend.'.tr,
      ),
      (
        Icons.person_add_alt_1,
        'Friend joins'.tr,
        'Your friend enters the code while creating their profile and gets ₹@welcome off their first month of Premium.'
            .trParams({'welcome': '$welcome'}),
      ),
      (
        Icons.card_giftcard,
        'You earn'.tr,
        'When they complete their profile, you get @pct% off a 30-minute consultation (up to ₹@cap).'
            .trParams({'pct': '$pct', 'cap': '$cap'}),
      ),
    ];
    return _card([
      Text('How it works'.tr, style: _t(FontType.bold, u.fontSize18)),
      const SizedBox(height: 14),
      for (var i = 0; i < steps.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(clipBehavior: Clip.none, children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: mainColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(steps[i].$1, color: mainColor, size: 22),
                ),
                Positioned(
                  right: -5,
                  top: -5,
                  child: Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: mainColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: whiteColor, width: 2),
                    ),
                    child: Text('${i + 1}',
                        style: _t(FontType.bold, u.fontSize10, whiteColor)),
                  ),
                ),
              ]),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(steps[i].$2, style: _t(FontType.bold, u.fontSize16)),
                    const SizedBox(height: 2),
                    Text(steps[i].$3,
                        style: _t(FontType.medium, u.fontSize14,
                            blackColor.withValues(alpha: 0.7), 1.4)),
                  ],
                ),
              ),
            ],
          ),
        ),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: blackColor.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'Rewards are valid for @days days and apply automatically at checkout.'
              .trParams({'days': '$days'}),
          style: _t(FontType.medium, u.fontSize14,
              blackColor.withValues(alpha: 0.7), 1.4),
        ),
      ),
    ]);
  }

  // -------------------------------------------------------------- rewards
  Widget _rewards(MyUtility u, List<Map<String, dynamic>> coupons,
      List<Map<String, dynamic>> pastCoupons, String code, String sharePath) {
    return _card([
      Text('Your rewards'.tr, style: _t(FontType.bold, u.fontSize18)),
      const SizedBox(height: 12),
      if (coupons.isEmpty)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: blackColor.withValues(alpha: 0.1)),
          ),
          child: Column(children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: mainColor.withValues(alpha: 0.1),
              child: Icon(Icons.confirmation_number_outlined,
                  color: mainColor, size: 26),
            ),
            const SizedBox(height: 10),
            Text('No active rewards yet. Invite a friend to earn one.'.tr,
                textAlign: TextAlign.center,
                style: _t(FontType.medium, u.fontSize14,
                    blackColor.withValues(alpha: 0.7))),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: mainColor,
                foregroundColor: whiteColor,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
              onPressed: () => _share(code, sharePath),
              icon: const Icon(Icons.share, size: 16),
              label: Text('Share invite link'.tr,
                  style: _t(FontType.semiBold, u.fontSize13, whiteColor)),
            ),
          ]),
        )
      else
        for (final c in coupons) _ticket(u, c),
      if (pastCoupons.isNotEmpty) ...[
        const SizedBox(height: 14),
        Text('Used & expired'.tr.toUpperCase(),
            style: _t(FontType.semiBold, u.fontSize12,
                    blackColor.withValues(alpha: 0.5))
                .copyWith(letterSpacing: 0.5)),
        const SizedBox(height: 10),
        for (final c in pastCoupons) _ticket(u, c),
      ],
    ]);
  }

  Widget _ticket(MyUtility u, Map<String, dynamic> c) {
    final isReward = c['kind'] == 'reward';
    final cap = _num(c['local_max_cap']).round();
    final pct = _num(c['percentage']).round();
    final friendName = c['friend_name']?.toString();
    final state = c['state']?.toString(); // null = active; used / expired
    final past = state != null;
    final border = past
        ? blackColor.withValues(alpha: 0.1)
        : mainColor.withValues(alpha: 0.2);
    final Widget footer = past
        ? Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(
                state == 'used'
                    ? Icons.check_circle_outline
                    : Icons.calendar_today_outlined,
                size: 13,
                color: blackColor.withValues(alpha: 0.6)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                state == 'used'
                    ? (c['used_at'] != null
                        ? 'You used this reward on @date'
                            .trParams({'date': _date(c['used_at'])})
                        : 'You used this reward'.tr)
                    : 'Expired on @date'
                        .trParams({'date': _date(c['end_date'])}),
                style: _t(FontType.semiBold, u.fontSize12,
                    blackColor.withValues(alpha: 0.6)),
              ),
            ),
          ])
        : Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.calendar_today_outlined,
                    size: 13, color: blackColor.withValues(alpha: 0.6)),
                const SizedBox(width: 4),
                Text(
                  'Valid till @date'.trParams({'date': _date(c['end_date'])}),
                  style: _t(FontType.semiBold, u.fontSize12,
                      blackColor.withValues(alpha: 0.6)),
                ),
              ]),
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.check_circle_outline,
                    size: 13, color: _darkGreen),
                const SizedBox(width: 4),
                Text('Auto-applied'.tr,
                    style: _t(FontType.semiBold, u.fontSize12, _darkGreen)),
              ]),
            ],
          );
    const stubWidth = 84.0;
    Widget notch({double? top, double? bottom}) => Positioned(
          left: stubWidth - 8,
          top: top,
          bottom: bottom,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: whiteColor,
              shape: BoxShape.circle,
              border: Border.all(color: border),
            ),
          ),
        );
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        gradient: LinearGradient(colors: [
          past
              ? blackColor.withValues(alpha: 0.02)
              : mainColor.withValues(alpha: 0.06),
          whiteColor,
          whiteColor,
        ]),
        boxShadow: past ? null : [
          BoxShadow(
            color: mainColor.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: stubWidth,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: past
                        ? const [Color(0xFF9CA3AF), Color(0xFF9CA3AF)]
                        : const [Color(0xFF10B100), _darkGreen],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(isReward ? '$pct%' : '₹$cap',
                        style: _t(FontType.bold, u.fontSize24, whiteColor)
                            .copyWith(
                                decoration: past
                                    ? TextDecoration.lineThrough
                                    : null,
                                decorationColor: whiteColor)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: whiteColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                          past
                              ? (state == 'used' ? 'Used' : 'Expired').tr
                              : 'OFF'.tr,
                          style: _t(FontType.bold, u.fontSize10, whiteColor)
                              .copyWith(letterSpacing: 1.5)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (isReward ? 'Consultation reward' : 'Welcome reward')
                            .tr
                            .toUpperCase(),
                        style: _t(FontType.semiBold, u.fontSize11,
                                past
                                    ? blackColor.withValues(alpha: 0.45)
                                    : mainColor)
                            .copyWith(letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isReward
                            ? '@pct% off a consultation (up to ₹@cap)'
                                .trParams({'pct': '$pct', 'cap': '$cap'})
                            : '₹@cap off your first month of Premium'
                                .trParams({'cap': '$cap'}),
                        style: _t(
                            FontType.bold,
                            u.fontSize15,
                            past ? blackColor.withValues(alpha: 0.55) : null,
                            1.3),
                      ),
                      if (friendName != null && friendName.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.fromLTRB(2, 2, 10, 2),
                          decoration: BoxDecoration(
                            color: blackColor.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: mainColor,
                              child: Text(friendName[0].toUpperCase(),
                                  style: _t(FontType.bold, u.fontSize10,
                                      whiteColor)),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                (isReward
                                        ? 'Because @name joined'
                                        : 'Invited by @name')
                                    .trParams({'name': friendName}),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _t(FontType.semiBold, u.fontSize13,
                                    blackColor.withValues(alpha: 0.75)),
                              ),
                            ),
                          ]),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Divider(
                          height: 1, color: blackColor.withValues(alpha: 0.08)),
                      const SizedBox(height: 8),
                      footer,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!past) notch(top: -8),
        if (!past) notch(bottom: -8),
      ]),
    );
  }

  // -------------------------------------------------------------- friends
  Widget _friends(
      MyUtility u, List<Map<String, dynamic>> friends, int referredCount) {
    return _card([
      Row(children: [
        Expanded(
          child:
              Text('Your friends'.tr, style: _t(FontType.bold, u.fontSize18)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: blackColor.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text('$referredCount',
              style: _t(FontType.semiBold, u.fontSize14,
                  blackColor.withValues(alpha: 0.7))),
        ),
      ]),
      const SizedBox(height: 6),
      if (friends.isEmpty)
        Text('Friends who join with your code will appear here.'.tr,
            style: _t(FontType.medium, u.fontSize14,
                blackColor.withValues(alpha: 0.7)))
      else
        for (var i = 0; i < friends.length; i++) ...[
          if (i > 0)
            Divider(height: 1, color: blackColor.withValues(alpha: 0.06)),
          _friendRow(u, friends[i]),
        ],
    ]);
  }

  Widget _friendRow(MyUtility u, Map<String, dynamic> f) {
    final name = (f['name'] ?? 'Friend').toString();
    final status = (f['status'] ?? 'rewarded').toString();
    final joined = _date(f['joined_at']);
    final (String label, Color bg, Color fg) = switch (status) {
      'used' => (
          'Reward used'.tr,
          blackColor.withValues(alpha: 0.06),
          blackColor.withValues(alpha: 0.7),
        ),
      'pending' => (
          'Profile pending'.tr,
          const Color(0xFFFEF3C7),
          const Color(0xFF92400E),
        ),
      _ => ('Reward earned'.tr, mainColor.withValues(alpha: 0.12), _darkGreen),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: mainColor.withValues(alpha: 0.12),
          child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
              style: _t(FontType.bold, u.fontSize15, _darkGreen)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _t(FontType.bold, u.fontSize15)),
              if (joined.isNotEmpty)
                Text('Joined @date'.trParams({'date': joined}),
                    style: _t(FontType.medium, u.fontSize12,
                        blackColor.withValues(alpha: 0.65))),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(label, style: _t(FontType.semiBold, u.fontSize12, fg)),
        ),
      ]),
    );
  }
}
