import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Basket Run'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Fresh groceries, right on schedule'**
  String get appTagline;

  /// No description provided for @navShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get navShop;

  /// No description provided for @navLists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get navLists;

  /// No description provided for @navBasket.
  ///
  /// In en, this message translates to:
  /// **'Basket'**
  String get navBasket;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get actionRetry;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorCache.
  ///
  /// In en, this message translates to:
  /// **'Unable to read local data. Please try again.'**
  String get errorCache;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check your input and try again.'**
  String get errorValidation;

  /// No description provided for @emptyDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyDefaultTitle;

  /// No description provided for @emptyDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Items you add will show up here.'**
  String get emptyDefaultSubtitle;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming in next milestone'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Core foundation is ready. Feature screens are being wired up next.'**
  String get comingSoonSubtitle;

  /// No description provided for @onboardingSlide1Badge.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Slots'**
  String get onboardingSlide1Badge;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Fresh groceries, right on your schedule'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Desc.
  ///
  /// In en, this message translates to:
  /// **'Pick a guaranteed 2-hour delivery window that fits your day—never wait around.'**
  String get onboardingSlide1Desc;

  /// No description provided for @onboardingSlide2Badge.
  ///
  /// In en, this message translates to:
  /// **'Barcode Scan'**
  String get onboardingSlide2Badge;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Scan anything in your pantry'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Desc.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at any barcode to find exact items and restock in seconds.'**
  String get onboardingSlide2Desc;

  /// No description provided for @onboardingSlide3Badge.
  ///
  /// In en, this message translates to:
  /// **'Offline Basket'**
  String get onboardingSlide3Badge;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Build lists anywhere, even offline'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Desc.
  ///
  /// In en, this message translates to:
  /// **'Your basket and reusable lists stay saved locally and ready whenever you are.'**
  String get onboardingSlide3Desc;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingExploreDemo.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get onboardingExploreDemo;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Basket Run'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number to sign in or create an account with a one-time code.'**
  String get loginSubtitle;

  /// No description provided for @loginPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get loginPhoneLabel;

  /// No description provided for @loginPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'(415) 890-4421'**
  String get loginPhoneHint;

  /// No description provided for @loginSmsHelper.
  ///
  /// In en, this message translates to:
  /// **'We’ll send a 6-digit SMS verification code to confirm your number.'**
  String get loginSmsHelper;

  /// No description provided for @loginSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get loginSendOtp;

  /// No description provided for @loginOrContinue.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get loginOrContinue;

  /// No description provided for @loginDemoMode.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get loginDemoMode;

  /// No description provided for @loginTerms.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to Basket Run’s Terms & Privacy Policy.'**
  String get loginTerms;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Phone'**
  String get otpTitle;

  /// No description provided for @otpHeading.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit code'**
  String get otpHeading;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent via SMS to {phone}'**
  String otpSentTo(String phone);

  /// No description provided for @otpCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-Digit Code'**
  String get otpCodeLabel;

  /// No description provided for @otpCodeHint.
  ///
  /// In en, this message translates to:
  /// **'123456'**
  String get otpCodeHint;

  /// No description provided for @otpVerifyCta.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get otpVerifyCta;

  /// No description provided for @otpResendPrompt.
  ///
  /// In en, this message translates to:
  /// **'Didn’t receive it?'**
  String get otpResendPrompt;

  /// No description provided for @otpResendAction.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get otpResendAction;

  /// No description provided for @otpResentSnack.
  ///
  /// In en, this message translates to:
  /// **'Verification code resent.'**
  String get otpResentSnack;

  /// No description provided for @addressBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Address Book'**
  String get addressBookTitle;

  /// No description provided for @addressBookBanner.
  ///
  /// In en, this message translates to:
  /// **'Delivering fresh within your neighborhood'**
  String get addressBookBanner;

  /// No description provided for @addressDefaultBadge.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get addressDefaultBadge;

  /// No description provided for @addressSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Set default'**
  String get addressSetDefault;

  /// No description provided for @addressAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add New Delivery Address'**
  String get addressAddNew;

  /// No description provided for @addressEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Address'**
  String get addressEditTitle;

  /// No description provided for @addressNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Delivery Address'**
  String get addressNewTitle;

  /// No description provided for @addressLabelField.
  ///
  /// In en, this message translates to:
  /// **'Label (e.g. Home, Office)'**
  String get addressLabelField;

  /// No description provided for @addressStreetField.
  ///
  /// In en, this message translates to:
  /// **'Street Address & Apt'**
  String get addressStreetField;

  /// No description provided for @addressCityField.
  ///
  /// In en, this message translates to:
  /// **'City, State & ZIP'**
  String get addressCityField;

  /// No description provided for @addressNotesField.
  ///
  /// In en, this message translates to:
  /// **'Delivery Instructions (optional)'**
  String get addressNotesField;

  /// No description provided for @addressMakeDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default delivery address'**
  String get addressMakeDefault;

  /// No description provided for @addressEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses'**
  String get addressEmptyTitle;

  /// No description provided for @addressEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a home or office address to schedule your first grocery delivery.'**
  String get addressEmptySubtitle;

  /// No description provided for @addressDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete address?'**
  String get addressDeleteTitle;

  /// No description provided for @addressDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This delivery address will be removed from your address book.'**
  String get addressDeleteMessage;

  /// No description provided for @shopDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get shopDeliverTo;

  /// No description provided for @shopNextSlotShort.
  ///
  /// In en, this message translates to:
  /// **'Today, 4:00 – 6:00 PM'**
  String get shopNextSlotShort;

  /// No description provided for @shopSlotsPill.
  ///
  /// In en, this message translates to:
  /// **'Slots'**
  String get shopSlotsPill;

  /// No description provided for @shopSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search fruits, milk, bread...'**
  String get shopSearchHint;

  /// No description provided for @shopBannerBadge.
  ///
  /// In en, this message translates to:
  /// **'Free delivery over \$35'**
  String get shopBannerBadge;

  /// No description provided for @shopBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Reserve your evening slot'**
  String get shopBannerTitle;

  /// No description provided for @shopBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Next window: Today 4–6 PM · 2 slots left'**
  String get shopBannerSubtitle;

  /// No description provided for @shopByCategory.
  ///
  /// In en, this message translates to:
  /// **'Shop by Category'**
  String get shopByCategory;

  /// No description provided for @shopSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get shopSeeAll;

  /// No description provided for @shopFreshPicks.
  ///
  /// In en, this message translates to:
  /// **'Fresh Picks'**
  String get shopFreshPicks;

  /// No description provided for @shopUpdatedToday.
  ///
  /// In en, this message translates to:
  /// **'Updated today'**
  String get shopUpdatedToday;

  /// No description provided for @stockInStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get stockInStock;

  /// No description provided for @stockLowStock.
  ///
  /// In en, this message translates to:
  /// **'Only {count} left'**
  String stockLowStock(int count);

  /// No description provided for @stockOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get stockOutOfStock;

  /// No description provided for @stockNotifyMe.
  ///
  /// In en, this message translates to:
  /// **'Notify'**
  String get stockNotifyMe;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Groceries'**
  String get searchTitle;

  /// No description provided for @searchFilterInStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get searchFilterInStock;

  /// No description provided for @searchFilterOrganic.
  ///
  /// In en, this message translates to:
  /// **'Organic'**
  String get searchFilterOrganic;

  /// No description provided for @searchFilterUnderFive.
  ///
  /// In en, this message translates to:
  /// **'Under \$5'**
  String get searchFilterUnderFive;

  /// No description provided for @searchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching groceries'**
  String get searchEmptyTitle;

  /// No description provided for @searchEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try a different keyword or clear your active filters.'**
  String get searchEmptySubtitle;

  /// No description provided for @productDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get productDetailsTitle;

  /// No description provided for @productSelectUnit.
  ///
  /// In en, this message translates to:
  /// **'Select Unit / Weight'**
  String get productSelectUnit;

  /// No description provided for @productIfOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'If out of stock'**
  String get productIfOutOfStock;

  /// No description provided for @productSubSimilar.
  ///
  /// In en, this message translates to:
  /// **'Similar brand'**
  String get productSubSimilar;

  /// No description provided for @productSubRefund.
  ///
  /// In en, this message translates to:
  /// **'Same item only (Refund)'**
  String get productSubRefund;

  /// No description provided for @productSubCall.
  ///
  /// In en, this message translates to:
  /// **'Call me first'**
  String get productSubCall;

  /// No description provided for @productAddToBasket.
  ///
  /// In en, this message translates to:
  /// **'Add to Basket · {price}'**
  String productAddToBasket(String price);

  /// No description provided for @productAddedSnack.
  ///
  /// In en, this message translates to:
  /// **'Added {name} to basket'**
  String productAddedSnack(String name);

  /// No description provided for @barcodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Product Barcode'**
  String get barcodeTitle;

  /// No description provided for @barcodeHint.
  ///
  /// In en, this message translates to:
  /// **'Align barcode inside the frame or pick a sample item below'**
  String get barcodeHint;

  /// No description provided for @barcodeManualLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter barcode manually'**
  String get barcodeManualLabel;

  /// No description provided for @barcodeLookupCta.
  ///
  /// In en, this message translates to:
  /// **'Look Up'**
  String get barcodeLookupCta;

  /// No description provided for @barcodeDemoSamples.
  ///
  /// In en, this message translates to:
  /// **'Quick Sample Barcodes'**
  String get barcodeDemoSamples;

  /// No description provided for @barcodeMatchFound.
  ///
  /// In en, this message translates to:
  /// **'Product Match Found'**
  String get barcodeMatchFound;

  /// No description provided for @barcodeViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get barcodeViewDetails;

  /// No description provided for @barcodeScanAnother.
  ///
  /// In en, this message translates to:
  /// **'Scan Another'**
  String get barcodeScanAnother;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Basket'**
  String get cartTitle;

  /// No description provided for @cartOfflineBadge.
  ///
  /// In en, this message translates to:
  /// **'Saved Offline'**
  String get cartOfflineBadge;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your basket is empty'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse fresh produce, scan a pantry barcode, or reorder from a past grocery run.'**
  String get cartEmptySubtitle;

  /// No description provided for @cartStartShopping.
  ///
  /// In en, this message translates to:
  /// **'Start Shopping'**
  String get cartStartShopping;

  /// No description provided for @cartFreeDeliveryUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Free delivery unlocked!'**
  String get cartFreeDeliveryUnlocked;

  /// No description provided for @cartAddForFreeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} for FREE delivery'**
  String cartAddForFreeDelivery(String amount);

  /// No description provided for @cartMinOrderMet.
  ///
  /// In en, this message translates to:
  /// **'Minimum order (\$15.00) met ✓'**
  String get cartMinOrderMet;

  /// No description provided for @cartMinOrderRemaining.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} more to meet the \$15.00 minimum'**
  String cartMinOrderRemaining(String amount);

  /// No description provided for @cartSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get cartSubtotal;

  /// No description provided for @cartChooseSlotCta.
  ///
  /// In en, this message translates to:
  /// **'Choose Delivery Slot'**
  String get cartChooseSlotCta;

  /// No description provided for @slotPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery Slot'**
  String get slotPickerTitle;

  /// No description provided for @slotPickerStep.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 2'**
  String get slotPickerStep;

  /// No description provided for @slotSelectWindow.
  ///
  /// In en, this message translates to:
  /// **'Select 2-hour delivery window'**
  String get slotSelectWindow;

  /// No description provided for @slotStatusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get slotStatusAvailable;

  /// No description provided for @slotStatusLimited.
  ///
  /// In en, this message translates to:
  /// **'{count} slots left'**
  String slotStatusLimited(int count);

  /// No description provided for @slotStatusFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get slotStatusFull;

  /// No description provided for @slotStatusPeak.
  ///
  /// In en, this message translates to:
  /// **'Peak window'**
  String get slotStatusPeak;

  /// No description provided for @slotFeeFree.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get slotFeeFree;

  /// No description provided for @slotConfirmCta.
  ///
  /// In en, this message translates to:
  /// **'Confirm Slot & Review Order'**
  String get slotConfirmCta;

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// No description provided for @checkoutStep.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 2'**
  String get checkoutStep;

  /// No description provided for @checkoutPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get checkoutPaymentTitle;

  /// No description provided for @checkoutMockBadge.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get checkoutMockBadge;

  /// No description provided for @checkoutSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Summary'**
  String get checkoutSummaryTitle;

  /// No description provided for @checkoutItemsSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Items Subtotal ({count})'**
  String checkoutItemsSubtotal(int count);

  /// No description provided for @checkoutDeliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery Fee'**
  String get checkoutDeliveryFee;

  /// No description provided for @checkoutTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get checkoutTotal;

  /// No description provided for @checkoutPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place Order · {total}'**
  String checkoutPlaceOrder(String total);

  /// No description provided for @checkoutOrderPlacedSnack.
  ///
  /// In en, this message translates to:
  /// **'Order placed! Tracking your fresh basket now.'**
  String get checkoutOrderPlacedSnack;

  /// No description provided for @listsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lists & Reorder'**
  String get listsTitle;

  /// No description provided for @listsNewButton.
  ///
  /// In en, this message translates to:
  /// **'New List'**
  String get listsNewButton;

  /// No description provided for @listsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Shopping List'**
  String get listsNewTitle;

  /// No description provided for @listsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'List Name'**
  String get listsNameLabel;

  /// No description provided for @listsNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Smoothie Pack'**
  String get listsNameHint;

  /// No description provided for @listsSectionReusable.
  ///
  /// In en, this message translates to:
  /// **'REUSABLE LISTS'**
  String get listsSectionReusable;

  /// No description provided for @listsAddAll.
  ///
  /// In en, this message translates to:
  /// **'Add All'**
  String get listsAddAll;

  /// No description provided for @listsAddAllWithPrice.
  ///
  /// In en, this message translates to:
  /// **'Add All to Basket · {price}'**
  String listsAddAllWithPrice(String price);

  /// No description provided for @listsAddedToBasketSnack.
  ///
  /// In en, this message translates to:
  /// **'Added {count} items to your basket'**
  String listsAddedToBasketSnack(int count);

  /// No description provided for @listsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No shopping lists yet'**
  String get listsEmptyTitle;

  /// No description provided for @listsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create reusable lists for weekly essentials or brunch runs.'**
  String get listsEmptySubtitle;

  /// No description provided for @listsSubHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any substitution rule to customize what your shopper does if an item is out of stock.'**
  String get listsSubHint;

  /// No description provided for @listsReorderBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'One-Tap Reorder from Past Orders'**
  String get listsReorderBannerTitle;

  /// No description provided for @listsReorderBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Jump to your order history to refill your basket in a single tap.'**
  String get listsReorderBannerSubtitle;

  /// No description provided for @listsGoToPastOrders.
  ///
  /// In en, this message translates to:
  /// **'View Past Orders'**
  String get listsGoToPastOrders;

  /// No description provided for @ordersTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders & Tracking'**
  String get ordersTitle;

  /// No description provided for @ordersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get ordersEmptyTitle;

  /// No description provided for @ordersEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your active grocery deliveries and past order history will appear here.'**
  String get ordersEmptySubtitle;

  /// No description provided for @ordersHistoryHeader.
  ///
  /// In en, this message translates to:
  /// **'ORDER HISTORY'**
  String get ordersHistoryHeader;

  /// No description provided for @ordersReorderCta.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get ordersReorderCta;

  /// No description provided for @ordersSimulateNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next Step'**
  String get ordersSimulateNextStep;

  /// No description provided for @ordersAskSupportBot.
  ///
  /// In en, this message translates to:
  /// **'Support Bot'**
  String get ordersAskSupportBot;

  /// No description provided for @orderStepPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order Placed'**
  String get orderStepPlaced;

  /// No description provided for @orderStepConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by Store'**
  String get orderStepConfirmed;

  /// No description provided for @orderStepPacking.
  ///
  /// In en, this message translates to:
  /// **'Packing Fresh Items'**
  String get orderStepPacking;

  /// No description provided for @orderStepOutForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Out for Delivery'**
  String get orderStepOutForDelivery;

  /// No description provided for @orderStepDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderStepDelivered;

  /// No description provided for @supportHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get supportHubTitle;

  /// No description provided for @supportBotName.
  ///
  /// In en, this message translates to:
  /// **'Basket Buddy Bot'**
  String get supportBotName;

  /// No description provided for @supportBotTagline.
  ///
  /// In en, this message translates to:
  /// **'Instant help with orders, slots & refunds'**
  String get supportBotTagline;

  /// No description provided for @supportStartChat.
  ///
  /// In en, this message translates to:
  /// **'Start Support Chat'**
  String get supportStartChat;

  /// No description provided for @supportQuickTopics.
  ///
  /// In en, this message translates to:
  /// **'QUICK TOPICS'**
  String get supportQuickTopics;

  /// No description provided for @supportTopicSlot.
  ///
  /// In en, this message translates to:
  /// **'Reschedule Slot'**
  String get supportTopicSlot;

  /// No description provided for @supportTopicSlotSub.
  ///
  /// In en, this message translates to:
  /// **'Change 2-hr window'**
  String get supportTopicSlotSub;

  /// No description provided for @supportTopicMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing Item'**
  String get supportTopicMissing;

  /// No description provided for @supportTopicMissingSub.
  ///
  /// In en, this message translates to:
  /// **'Instant credit / refund'**
  String get supportTopicMissingSub;

  /// No description provided for @supportTopicSubs.
  ///
  /// In en, this message translates to:
  /// **'Substitutions'**
  String get supportTopicSubs;

  /// No description provided for @supportTopicSubsSub.
  ///
  /// In en, this message translates to:
  /// **'Edit item rules'**
  String get supportTopicSubsSub;

  /// No description provided for @supportTopicHuman.
  ///
  /// In en, this message translates to:
  /// **'Human Agent'**
  String get supportTopicHuman;

  /// No description provided for @supportTopicHumanSub.
  ///
  /// In en, this message translates to:
  /// **'Escalate a ticket'**
  String get supportTopicHumanSub;

  /// No description provided for @supportInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask Basket Buddy anything...'**
  String get supportInputHint;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & Settings'**
  String get profileTitle;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditTitle;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get profileNameLabel;

  /// No description provided for @profileEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get profileEmailLabel;

  /// No description provided for @profileUpdatedSnack.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdatedSnack;

  /// No description provided for @profileAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileAppearance;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Slot & Order Alerts'**
  String get profileNotifications;

  /// No description provided for @profileNotificationsSub.
  ///
  /// In en, this message translates to:
  /// **'Delivery window & packing updates'**
  String get profileNotificationsSub;

  /// No description provided for @profileSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get profileSignOutTitle;

  /// No description provided for @profileSignOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You can sign back in anytime with your phone number.'**
  String get profileSignOutMessage;

  /// No description provided for @profileSignOutCta.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get profileSignOutCta;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
