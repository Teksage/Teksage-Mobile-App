import 'dart:io';

import 'package:astro_prompt/Model/AstrologerUserConsult/slot_model.dart';
import 'package:astro_prompt/Utility/colorConstant.dart';
import 'package:astro_prompt/Utility/utility.dart';
import 'package:astro_prompt/config/Helper/appFont.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Today's availability on the astrologer home — prompts to add slots when empty.
class SlotStatusCard extends StatelessWidget {
  final AstrologerSlotSummary summary;
  final VoidCallback onManage;

  const SlotStatusCard({
    super.key,
    required this.summary,
    required this.onManage,
  });

  @override
  Widget build(BuildContext context) {
    final util = MyUtility(context);
    final Color accent = Platform.isAndroid ? mainColor : iosMainColor;
    final bool hasOpen = summary.todayOpenSlots > 0;
    final Color tone = hasOpen ? accent : Colors.red;

    String title;
    if (!hasOpen) {
      title = 'You have no slots today'.tr;
    } else if (summary.todayOpenSlots == 1) {
      title = 'You have 1 open slot today'.tr;
    } else {
      title = 'You have @count open slots today'
          .trParams({'count': '${summary.todayOpenSlots}'});
    }
    if (hasOpen && summary.todayBookedSlots > 0) {
      title +=
          ' (${'@booked booked'.trParams({'booked': '${summary.todayBookedSlots}'})})';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tone.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppFont.get(FontType.semiBold),
                    fontSize: util.fontSize14,
                    color: blackColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasOpen
                      ? 'Customers can book these slots now.'.tr
                      : 'Add availability so customers can consult you.'.tr,
                  style: TextStyle(
                    fontFamily: AppFont.get(FontType.medium),
                    fontSize: util.fontSize12,
                    color: blackColor.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onManage,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: hasOpen ? Colors.transparent : accent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accent),
              ),
              child: Text(
                hasOpen ? 'Manage'.tr : 'Add slots'.tr,
                style: TextStyle(
                  fontFamily: AppFont.get(FontType.semiBold),
                  fontSize: util.fontSize12,
                  color: hasOpen ? accent : whiteColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
