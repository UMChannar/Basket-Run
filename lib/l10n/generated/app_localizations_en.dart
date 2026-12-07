// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Basket Run';

  @override
  String get appTagline => 'Fresh groceries, right on schedule';

  @override
  String get navShop => 'Shop';

  @override
  String get navLists => 'Lists';

  @override
  String get navBasket => 'Basket';

  @override
  String get navOrders => 'Orders';

  @override
  String get navProfile => 'Profile';

  @override
  String get actionRetry => 'Try Again';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionDone => 'Done';

  @override
  String get actionSave => 'Save';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDelete => 'Delete';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorCache => 'Unable to read local data. Please try again.';

  @override
  String get errorValidation => 'Please check your input and try again.';

  @override
  String get emptyDefaultTitle => 'Nothing here yet';

  @override
  String get emptyDefaultSubtitle => 'Items you add will show up here.';

  @override
  String get comingSoonTitle => 'Coming in next milestone';

  @override
  String get comingSoonSubtitle =>
      'Core foundation is ready. Feature screens are being wired up next.';

  @override
  String get onboardingSlide1Badge => 'Scheduled Slots';

  @override
  String get onboardingSlide1Title => 'Fresh groceries, right on your schedule';

  @override
  String get onboardingSlide1Desc =>
      'Pick a guaranteed 2-hour delivery window that fits your day—never wait around.';

  @override
  String get onboardingSlide2Badge => 'Barcode Scan';

  @override
  String get onboardingSlide2Title => 'Scan anything in your pantry';

  @override
  String get onboardingSlide2Desc =>
      'Point your camera at any barcode to find exact items and restock in seconds.';

  @override
  String get onboardingSlide3Badge => 'Offline Basket';

  @override
  String get onboardingSlide3Title => 'Build lists anywhere, even offline';

  @override
  String get onboardingSlide3Desc =>
      'Your basket and reusable lists stay saved locally and ready whenever you are.';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String get onboardingExploreDemo => 'Continue as Guest';

  @override
  String get loginTitle => 'Welcome to Basket Run';

  @override
  String get loginSubtitle =>
      'Enter your mobile number to sign in or create an account with a one-time code.';

  @override
  String get loginPhoneLabel => 'Phone Number';

  @override
  String get loginPhoneHint => '(415) 890-4421';

  @override
  String get loginSmsHelper =>
      'We’ll send a 6-digit SMS verification code to confirm your number.';

  @override
  String get loginSendOtp => 'Send Verification Code';

  @override
  String get loginOrContinue => 'or continue with';

  @override
  String get loginDemoMode => 'Continue as Guest';

  @override
  String get loginTerms =>
      'By continuing, you agree to Basket Run’s Terms & Privacy Policy.';

  @override
  String get otpTitle => 'Verify Phone';

  @override
  String get otpHeading => 'Enter 6-digit code';

  @override
  String otpSentTo(String phone) {
    return 'Sent via SMS to $phone';
  }

  @override
  String get otpCodeLabel => '6-Digit Code';

  @override
  String get otpCodeHint => '123456';

  @override
  String get otpVerifyCta => 'Verify & Continue';

  @override
  String get otpResendPrompt => 'Didn’t receive it?';

  @override
  String get otpResendAction => 'Resend code';

  @override
  String get otpResentSnack => 'Verification code resent.';

  @override
  String get addressBookTitle => 'Address Book';

  @override
  String get addressBookBanner => 'Delivering fresh within your neighborhood';

  @override
  String get addressDefaultBadge => 'Default';

  @override
  String get addressSetDefault => 'Set default';

  @override
  String get addressAddNew => 'Add New Delivery Address';

  @override
  String get addressEditTitle => 'Edit Address';

  @override
  String get addressNewTitle => 'New Delivery Address';

  @override
  String get addressLabelField => 'Label (e.g. Home, Office)';

  @override
  String get addressStreetField => 'Street Address & Apt';

  @override
  String get addressCityField => 'City, State & ZIP';

  @override
  String get addressNotesField => 'Delivery Instructions (optional)';

  @override
  String get addressMakeDefault => 'Set as default delivery address';

  @override
  String get addressEmptyTitle => 'No saved addresses';

  @override
  String get addressEmptySubtitle =>
      'Add a home or office address to schedule your first grocery delivery.';

  @override
  String get addressDeleteTitle => 'Delete address?';

  @override
  String get addressDeleteMessage =>
      'This delivery address will be removed from your address book.';

  @override
  String get shopDeliverTo => 'Deliver to';

  @override
  String get shopNextSlotShort => 'Today, 4:00 – 6:00 PM';

  @override
  String get shopSlotsPill => 'Slots';

  @override
  String get shopSearchHint => 'Search fruits, milk, bread...';

  @override
  String get shopBannerBadge => 'Free delivery over \$35';

  @override
  String get shopBannerTitle => 'Reserve your evening slot';

  @override
  String get shopBannerSubtitle => 'Next window: Today 4–6 PM · 2 slots left';

  @override
  String get shopByCategory => 'Shop by Category';

  @override
  String get shopSeeAll => 'See all';

  @override
  String get shopFreshPicks => 'Fresh Picks';

  @override
  String get shopUpdatedToday => 'Updated today';

  @override
  String get stockInStock => 'In Stock';

  @override
  String stockLowStock(int count) {
    return 'Only $count left';
  }

  @override
  String get stockOutOfStock => 'Out of Stock';

  @override
  String get stockNotifyMe => 'Notify';

  @override
  String get searchTitle => 'Search Groceries';

  @override
  String get searchFilterInStock => 'In Stock';

  @override
  String get searchFilterOrganic => 'Organic';

  @override
  String get searchFilterUnderFive => 'Under \$5';

  @override
  String get searchEmptyTitle => 'No matching groceries';

  @override
  String get searchEmptySubtitle =>
      'Try a different keyword or clear your active filters.';

  @override
  String get productDetailsTitle => 'Product Details';

  @override
  String get productSelectUnit => 'Select Unit / Weight';

  @override
  String get productIfOutOfStock => 'If out of stock';

  @override
  String get productSubSimilar => 'Similar brand';

  @override
  String get productSubRefund => 'Same item only (Refund)';

  @override
  String get productSubCall => 'Call me first';

  @override
  String productAddToBasket(String price) {
    return 'Add to Basket · $price';
  }

  @override
  String productAddedSnack(String name) {
    return 'Added $name to basket';
  }

  @override
  String get barcodeTitle => 'Scan Product Barcode';

  @override
  String get barcodeHint =>
      'Align barcode inside the frame or pick a sample item below';

  @override
  String get barcodeManualLabel => 'Enter barcode manually';

  @override
  String get barcodeLookupCta => 'Look Up';

  @override
  String get barcodeDemoSamples => 'Quick Sample Barcodes';

  @override
  String get barcodeMatchFound => 'Product Match Found';

  @override
  String get barcodeViewDetails => 'View Details';

  @override
  String get barcodeScanAnother => 'Scan Another';

  @override
  String get cartTitle => 'Your Basket';

  @override
  String get cartOfflineBadge => 'Saved Offline';

  @override
  String get cartEmptyTitle => 'Your basket is empty';

  @override
  String get cartEmptySubtitle =>
      'Browse fresh produce, scan a pantry barcode, or reorder from a past grocery run.';

  @override
  String get cartStartShopping => 'Start Shopping';

  @override
  String get cartFreeDeliveryUnlocked => 'Free delivery unlocked!';

  @override
  String cartAddForFreeDelivery(String amount) {
    return 'Add $amount for FREE delivery';
  }

  @override
  String get cartMinOrderMet => 'Minimum order (\$15.00) met ✓';

  @override
  String cartMinOrderRemaining(String amount) {
    return 'Add $amount more to meet the \$15.00 minimum';
  }

  @override
  String get cartSubtotal => 'Subtotal';

  @override
  String get cartChooseSlotCta => 'Choose Delivery Slot';

  @override
  String get slotPickerTitle => 'Delivery Slot';

  @override
  String get slotPickerStep => 'Step 1 of 2';

  @override
  String get slotSelectWindow => 'Select 2-hour delivery window';

  @override
  String get slotStatusAvailable => 'Available';

  @override
  String slotStatusLimited(int count) {
    return '$count slots left';
  }

  @override
  String get slotStatusFull => 'Full';

  @override
  String get slotStatusPeak => 'Peak window';

  @override
  String get slotFeeFree => 'FREE';

  @override
  String get slotConfirmCta => 'Confirm Slot & Review Order';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get checkoutStep => 'Step 2 of 2';

  @override
  String get checkoutPaymentTitle => 'Payment Method';

  @override
  String get checkoutMockBadge => 'Saved';

  @override
  String get checkoutSummaryTitle => 'Order Summary';

  @override
  String checkoutItemsSubtotal(int count) {
    return 'Items Subtotal ($count)';
  }

  @override
  String get checkoutDeliveryFee => 'Delivery Fee';

  @override
  String get checkoutTotal => 'Total';

  @override
  String checkoutPlaceOrder(String total) {
    return 'Place Order · $total';
  }

  @override
  String get checkoutOrderPlacedSnack =>
      'Order placed! Tracking your fresh basket now.';

  @override
  String get listsTitle => 'Lists & Reorder';

  @override
  String get listsNewButton => 'New List';

  @override
  String get listsNewTitle => 'Create Shopping List';

  @override
  String get listsNameLabel => 'List Name';

  @override
  String get listsNameHint => 'e.g. Smoothie Pack';

  @override
  String get listsSectionReusable => 'REUSABLE LISTS';

  @override
  String get listsAddAll => 'Add All';

  @override
  String listsAddAllWithPrice(String price) {
    return 'Add All to Basket · $price';
  }

  @override
  String listsAddedToBasketSnack(int count) {
    return 'Added $count items to your basket';
  }

  @override
  String get listsEmptyTitle => 'No shopping lists yet';

  @override
  String get listsEmptySubtitle =>
      'Create reusable lists for weekly essentials or brunch runs.';

  @override
  String get listsSubHint =>
      'Tap any substitution rule to customize what your shopper does if an item is out of stock.';

  @override
  String get listsReorderBannerTitle => 'One-Tap Reorder from Past Orders';

  @override
  String get listsReorderBannerSubtitle =>
      'Jump to your order history to refill your basket in a single tap.';

  @override
  String get listsGoToPastOrders => 'View Past Orders';

  @override
  String get ordersTitle => 'Orders & Tracking';

  @override
  String get ordersEmptyTitle => 'No orders yet';

  @override
  String get ordersEmptySubtitle =>
      'Your active grocery deliveries and past order history will appear here.';

  @override
  String get ordersHistoryHeader => 'ORDER HISTORY';

  @override
  String get ordersReorderCta => 'Reorder';

  @override
  String get ordersSimulateNextStep => 'Next Step';

  @override
  String get ordersAskSupportBot => 'Support Bot';

  @override
  String get orderStepPlaced => 'Order Placed';

  @override
  String get orderStepConfirmed => 'Confirmed by Store';

  @override
  String get orderStepPacking => 'Packing Fresh Items';

  @override
  String get orderStepOutForDelivery => 'Out for Delivery';

  @override
  String get orderStepDelivered => 'Delivered';

  @override
  String get supportHubTitle => 'Help & Support';

  @override
  String get supportBotName => 'Basket Buddy Bot';

  @override
  String get supportBotTagline => 'Instant help with orders, slots & refunds';

  @override
  String get supportStartChat => 'Start Support Chat';

  @override
  String get supportQuickTopics => 'QUICK TOPICS';

  @override
  String get supportTopicSlot => 'Reschedule Slot';

  @override
  String get supportTopicSlotSub => 'Change 2-hr window';

  @override
  String get supportTopicMissing => 'Missing Item';

  @override
  String get supportTopicMissingSub => 'Instant credit / refund';

  @override
  String get supportTopicSubs => 'Substitutions';

  @override
  String get supportTopicSubsSub => 'Edit item rules';

  @override
  String get supportTopicHuman => 'Human Agent';

  @override
  String get supportTopicHumanSub => 'Escalate a ticket';

  @override
  String get supportInputHint => 'Ask Basket Buddy anything...';

  @override
  String get profileTitle => 'Profile & Settings';

  @override
  String get profileEditTitle => 'Edit Profile';

  @override
  String get profileNameLabel => 'Full Name';

  @override
  String get profileEmailLabel => 'Email (optional)';

  @override
  String get profileUpdatedSnack => 'Profile updated';

  @override
  String get profileAppearance => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get profileNotifications => 'Slot & Order Alerts';

  @override
  String get profileNotificationsSub => 'Delivery window & packing updates';

  @override
  String get profileSignOutTitle => 'Sign out?';

  @override
  String get profileSignOutMessage =>
      'You can sign back in anytime with your phone number.';

  @override
  String get profileSignOutCta => 'Sign Out';
}
