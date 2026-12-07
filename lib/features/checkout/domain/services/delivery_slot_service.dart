import 'package:basket_run/core/constants/app_constants.dart';
import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/checkout/domain/entities/delivery_slot.dart';
import 'package:intl/intl.dart';

class DeliverySlotDay {
  const DeliverySlotDay({
    required this.dateLabel,
    required this.dayShort,
    required this.slots,
  });

  final String dateLabel;
  final String dayShort;
  final List<DeliverySlot> slots;
}

class DeliverySlotService {
  const DeliverySlotService(this._clock);

  final Clock _clock;

  static const _windows = [
    (
      id: 'w1',
      startHour: 8,
      label: '8:00 – 10:00 AM',
      fee: AppConstants.offPeakDeliveryFeeCents,
      peak: false,
    ),
    (
      id: 'w2',
      startHour: 12,
      label: '12:00 – 2:00 PM',
      fee: AppConstants.standardDeliveryFeeCents,
      peak: false,
    ),
    (id: 'w3', startHour: 16, label: '4:00 – 6:00 PM', fee: 0, peak: false),
    (
      id: 'w4',
      startHour: 18,
      label: '6:00 – 8:00 PM',
      fee: AppConstants.peakDeliveryFeeCents,
      peak: true,
    ),
    (
      id: 'w5',
      startHour: 20,
      label: '8:00 – 10:00 PM',
      fee: AppConstants.offPeakDeliveryFeeCents,
      peak: false,
    ),
  ];

  /// Generates 5 rolling days of 2-hour delivery windows.
  List<DeliverySlotDay> generateDays({int days = 5}) {
    final now = _clock.now();
    final dateFmt = DateFormat('d MMM');
    final weekdayFmt = DateFormat('EEE');

    return List.generate(days, (dayOffset) {
      final date = DateTime(now.year, now.month, now.day + dayOffset);
      final dayShort = switch (dayOffset) {
        0 => 'Today',
        1 => 'Tomorrow',
        _ => weekdayFmt.format(date),
      };
      final dateLabel = dateFmt.format(date);

      final slots = _windows.map((w) {
        // On Today, windows starting within 1 hour or in the past are marked full.
        final isPastCutoff = dayOffset == 0 && now.hour >= (w.startHour - 1);
        final isLimited = !isPastCutoff && w.id == 'w3' && dayOffset <= 1;

        final availability = isPastCutoff
            ? SlotAvailability.full
            : isLimited
            ? SlotAvailability.limited
            : SlotAvailability.available;

        final remaining = switch (availability) {
          SlotAvailability.full => 0,
          SlotAvailability.limited => 2,
          SlotAvailability.available => 6,
        };

        return DeliverySlot(
          id: 'd${dayOffset}_${w.id}',
          dateLabel: '$dayShort, $dateLabel',
          dayShort: dayShort,
          windowLabel: w.label,
          feeCents: w.fee,
          availability: availability,
          remainingCount: remaining,
          isPeak: w.peak,
        );
      }).toList();

      return DeliverySlotDay(
        dateLabel: dateLabel,
        dayShort: dayShort,
        slots: slots,
      );
    });
  }
}
