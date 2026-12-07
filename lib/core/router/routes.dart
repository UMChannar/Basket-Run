abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String addresses = '/addresses';

  static const String shop = '/shop';
  static const String search = '/shop/search';
  static const String productDetail = '/shop/product/:productId';
  static const String barcode = '/shop/barcode';

  static const String lists = '/lists';
  static const String listDetail = '/lists/:listId';

  static const String basket = '/basket';
  static const String slotPicker = '/basket/slots';
  static const String checkout = '/basket/checkout';

  static const String orders = '/orders';
  static const String orderDetail = '/orders/:orderId';

  static const String profile = '/profile';
  static const String supportHub = '/support';
  static const String supportChat = '/support/chat';

  static String productDetailPath(String productId) =>
      '/shop/product/$productId';
  static String listDetailPath(String listId) => '/lists/$listId';
  static String orderDetailPath(String orderId) => '/orders/$orderId';
}
