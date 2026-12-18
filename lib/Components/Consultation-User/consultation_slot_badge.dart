import 'dart:io';

import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Today's open-slot count, or "No slots available today".
class ConsultationSlotBadge extends StatelessWidget {
  final int todayOpenSlots;

  const ConsultationSlotBadge({
    super.key,
    required this.todayOpenSlots,
  });

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    final Color accent = Platform.isAndroid ? mainColor : iosMainColor;

    late final String label;
    late final Color fg;
    late final Color bg;
    if (todayOpenSlots > 0) {
      label = todayOpenSlots == 1
          ? '1 slot available today'.tr
          : '@count slots available today'
              .trParams({'count': '$todayOpenSlots'});
      fg = accent;
      bg = accent.withValues(alpha: 0.12);
    } else {
      label = 'No slots available today'.tr;
      fg = blackColor.withValues(alpha: 0.4);
      bg = blackColor.withValues(alpha: 0.04);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: AppFont.get(FontType.semiBold),
          fontSize: util.fontSize11,
          height: 1.15,
          color: fg,
        ),
      ),
    );
  }
}
