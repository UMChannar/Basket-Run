import 'package:basket_run/core/error/failures.dart';
import 'package:basket_run/core/error/result.dart';
import 'package:basket_run/core/usecase/usecase.dart';
import 'package:basket_run/features/lists/domain/entities/shopping_list.dart';
import 'package:basket_run/features/lists/domain/usecases/shopping_list_usecases.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class ShoppingListsEvent extends Equatable {
  const ShoppingListsEvent();

  @override
  List<Object?> get props => [];
}

final class ShoppingListsStarted extends ShoppingListsEvent {
  const ShoppingListsStarted();
}

final class ShoppingListCreated extends ShoppingListsEvent {
  const ShoppingListCreated({required this.name, this.icon = '📝'});

  final String name;
  final String icon;

  @override
  List<Object?> get props => [name, icon];
}

final class ShoppingListDeleted extends ShoppingListsEvent {
  const ShoppingListDeleted(this.listId);

  final String listId;

  @override
  List<Object?> get props => [listId];
}

final class ShoppingListAddedToCart extends ShoppingListsEvent {
  const ShoppingListAddedToCart(this.listId);

  final String listId;

  @override
  List<Object?> get props => [listId];
}

final class ListItemSubstitutionUpdated extends ShoppingListsEvent {
  const ListItemSubstitutionUpdated({
    required this.itemId,
    required this.substitutionPref,
  });

  final String itemId;
  final String substitutionPref;

  @override
  List<Object?> get props => [itemId, substitutionPref];
}

enum ShoppingListsStatus { initial, loading, success, empty, failure }

final class ShoppingListsState extends Equatable {
  const ShoppingListsState({
    this.status = ShoppingListsStatus.initial,
    this.lists = const [],
    this.lastAddedCount,
    this.failure,
  });

  final ShoppingListsStatus status;
  final List<ShoppingList> lists;
  final int? lastAddedCount;
  final Failure? failure;

  ShoppingListsState copyWith({
    ShoppingListsStatus? status,
    List<ShoppingList>? lists,
    int? lastAddedCount,
    bool clearAddedCount = false,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ShoppingListsState(
      status: status ?? this.status,
      lists: lists ?? this.lists,
      lastAddedCount: clearAddedCount
          ? null
          : (lastAddedCount ?? this.lastAddedCount),
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [status, lists, lastAddedCount, failure];
}

class ShoppingListsBloc extends Bloc<ShoppingListsEvent, ShoppingListsState> {
  ShoppingListsBloc({
    required this._watchLists,
    required this._createList,
    required this._deleteList,
    required this._updateSubstitution,
    required this._addListToCart,
  }) : super(const ShoppingListsState()) {
    on<ShoppingListsStarted>(_onStarted, transformer: restartable());
    on<ShoppingListCreated>(_onCreated, transformer: droppable());
    on<ShoppingListDeleted>(_onDeleted, transformer: droppable());
    on<ShoppingListAddedToCart>(_onAddedToCart, transformer: droppable());
    on<ListItemSubstitutionUpdated>(_onSubUpdated, transformer: sequential());
  }

  final WatchShoppingLists _watchLists;
  final CreateShoppingList _createList;
  final DeleteShoppingList _deleteList;
  final UpdateListItemSubstitution _updateSubstitution;
  final AddListToCart _addListToCart;

  Future<void> _onStarted(
    ShoppingListsStarted event,
    Emitter<ShoppingListsState> emit,
  ) async {
    emit(
      state.copyWith(status: ShoppingListsStatus.loading, clearFailure: true),
    );
    await emit.forEach<Result<List<ShoppingList>>>(
      _watchLists(const NoParams()),
      onData: (result) => switch (result) {
        Ok(:final value) => state.copyWith(
          status: value.isEmpty
              ? ShoppingListsStatus.empty
              : ShoppingListsStatus.success,
          lists: value,
          clearAddedCount: true,
          clearFailure: true,
        ),
        Err(:final failure) => state.copyWith(
          status: ShoppingListsStatus.failure,
          failure: failure,
        ),
      },
    );
  }

  Future<void> _onCreated(
    ShoppingListCreated event,
    Emitter<ShoppingListsState> emit,
  ) async {
    final result = await _createList((name: event.name, icon: event.icon));
    if (result case Err(:final failure)) {
      emit(
        state.copyWith(status: ShoppingListsStatus.failure, failure: failure),
      );
    }
  }

  Future<void> _onDeleted(
    ShoppingListDeleted event,
    Emitter<ShoppingListsState> emit,
  ) async {
    final result = await _deleteList(event.listId);
    if (result case Err(:final failure)) {
      emit(
        state.copyWith(status: ShoppingListsStatus.failure, failure: failure),
      );
    }
  }

  Future<void> _onAddedToCart(
    ShoppingListAddedToCart event,
    Emitter<ShoppingListsState> emit,
  ) async {
    final result = await _addListToCart(event.listId);
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(lastAddedCount: value));
      case Err(:final failure):
        emit(
          state.copyWith(status: ShoppingListsStatus.failure, failure: failure),
        );
    }
  }

  Future<void> _onSubUpdated(
    ListItemSubstitutionUpdated event,
    Emitter<ShoppingListsState> emit,
  ) async {
    final result = await _updateSubstitution((
      itemId: event.itemId,
      substitutionPref: event.substitutionPref,
    ));
    if (result case Err(:final failure)) {
      emit(
        state.copyWith(status: ShoppingListsStatus.failure, failure: failure),
      );
    }
  }
}
