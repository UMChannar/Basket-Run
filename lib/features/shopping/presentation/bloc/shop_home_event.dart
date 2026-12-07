import 'package:equatable/equatable.dart';

sealed class ShopHomeEvent extends Equatable {
  const ShopHomeEvent();

  @override
  List<Object?> get props => [];
}

final class ShopHomeStarted extends ShopHomeEvent {
  const ShopHomeStarted();
}

final class ShopHomeRefreshed extends ShopHomeEvent {
  const ShopHomeRefreshed();
}
