import 'package:basket_run/core/utils/clock.dart';
import 'package:basket_run/features/checkout/domain/entities/delivery_slot.dart';
import 'package:basket_run/features/checkout/domain/services/delivery_slot_service.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FixedClock implements Clock {
  const _FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;

  @override
  DateTime nowUtc() => _now.toUtc();
}

void main() {
  test('generates 5 days and marks past cutoff slots full on Today', () {
    // At 13:00, 8-10 AM (cutoff 7:00) and 12-2 PM (cutoff 11:00) are full.
    final service = DeliverySlotService(
      _FixedClock(DateTime(2026, 12, 7, 13, 0)),
    );

    final days = service.generateDays();
    expect(days, hasLength(5));
    expect(days[0].dayShort, 'Today');
    expect(days[1].dayShort, 'Tomorrow');

    final todaySlots = days[0].slots;
    expect(todaySlots[0].availability, SlotAvailability.full);
    expect(todaySlots[1].availability, SlotAvailability.full);
    expect(todaySlots[2].availability, SlotAvailability.limited);
    expect(todaySlots[2].feeCents, 0);
    expect(todaySlots[3].isPeak, isTrue);
    expect(todaySlots[3].isSelectable, isTrue);

    // Future day has all windows selectable
    expect(days[2].slots.every((s) => s.isSelectable), isTrue);
  });
}
