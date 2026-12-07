import 'package:basket_run/features/checkout/domain/entities/delivery_slot.dart';
import 'package:basket_run/features/checkout/domain/services/delivery_slot_service.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class SlotPickerState extends Equatable {
  const SlotPickerState({
    required this.days,
    required this.selectedDayIndex,
    this.selectedSlot,
  });

  final List<DeliverySlotDay> days;
  final int selectedDayIndex;
  final DeliverySlot? selectedSlot;

  DeliverySlotDay get activeDay => days[selectedDayIndex];

  SlotPickerState copyWith({
    List<DeliverySlotDay>? days,
    int? selectedDayIndex,
    DeliverySlot? selectedSlot,
  }) {
    return SlotPickerState(
      days: days ?? this.days,
      selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
      selectedSlot: selectedSlot ?? this.selectedSlot,
    );
  }

  @override
  List<Object?> get props => [days, selectedDayIndex, selectedSlot];
}

class SlotPickerCubit extends Cubit<SlotPickerState> {
  SlotPickerCubit(DeliverySlotService slotService)
    : super(_initialState(slotService));

  static SlotPickerState _initialState(DeliverySlotService slotService) {
    final days = slotService.generateDays();
    DeliverySlot? firstAvailable;
    var dayIdx = 0;

    for (var i = 0; i < days.length; i++) {
      for (final slot in days[i].slots) {
        if (slot.isSelectable) {
          firstAvailable = slot;
          dayIdx = i;
          break;
        }
      }
      if (firstAvailable != null) break;
    }

    return SlotPickerState(
      days: days,
      selectedDayIndex: dayIdx,
      selectedSlot: firstAvailable,
    );
  }

  void selectDay(int index) {
    if (index < 0 || index >= state.days.length) return;
    final daySlots = state.days[index].slots;
    final currentStillOnDay = daySlots.any(
      (s) => s.id == state.selectedSlot?.id,
    );
    DeliverySlot? nextSlot = state.selectedSlot;
    if (!currentStillOnDay) {
      for (final s in daySlots) {
        if (s.isSelectable) {
          nextSlot = s;
          break;
        }
      }
    }
    emit(state.copyWith(selectedDayIndex: index, selectedSlot: nextSlot));
  }

  void selectSlot(DeliverySlot slot) {
    if (!slot.isSelectable) return;
    emit(state.copyWith(selectedSlot: slot));
  }
}
