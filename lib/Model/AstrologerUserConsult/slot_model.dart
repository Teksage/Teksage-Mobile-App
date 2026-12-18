class SlotModel {
  final String startTime;
  final String endTime;
  final bool eventBooked;

  SlotModel({
    required this.startTime,
    required this.endTime,
    required this.eventBooked,
  });

  factory SlotModel.fromJson(Map<String, dynamic> json) {
    return SlotModel(
      startTime: json['start_datetime'],
      endTime: json['end_datetime'],
      eventBooked: json['event_booked'],
    );
  }
}

/// `GET /astrologer/slots/summary` — the astrologer's slots for their local today.
class AstrologerSlotSummary {
  final int todayOpenSlots;
  final int todayBookedSlots;
  final DateTime? nextAvailableAt;

  const AstrologerSlotSummary({
    required this.todayOpenSlots,
    required this.todayBookedSlots,
    this.nextAvailableAt,
  });

  factory AstrologerSlotSummary.fromJson(Map<String, dynamic> json) {
    return AstrologerSlotSummary(
      todayOpenSlots: (json['today_open_slots'] as num?)?.toInt() ?? 0,
      todayBookedSlots: (json['today_booked_slots'] as num?)?.toInt() ?? 0,
      nextAvailableAt: json['next_available_at'] is String
          ? DateTime.tryParse(json['next_available_at'])?.toLocal()
          : null,
    );
  }
}
