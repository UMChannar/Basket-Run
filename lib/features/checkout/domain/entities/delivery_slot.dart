import 'package:equatable/equatable.dart';

enum SlotAvailability { available, limited, full }

class DeliverySlot extends Equatable {
  const DeliverySlot({
    required this.id,
    required this.dateLabel,
    required this.dayShort,
    required this.windowLabel,
    required this.feeCents,
    required this.availability,
    required this.remainingCount,
    this.isPeak = false,
  });

  final String id;
  final String dateLabel;
  final String dayShort;
  final String windowLabel;
  final int feeCents;
  final SlotAvailability availability;
  final int remainingCount;
  final bool isPeak;

  bool get isSelectable => availability != SlotAvailability.full;

  @override
  List<Object?> get props => [
    id,
    dateLabel,
    dayShort,
    windowLabel,
    feeCents,
    availability,
    remainingCount,
    isPeak,
  ];
}
