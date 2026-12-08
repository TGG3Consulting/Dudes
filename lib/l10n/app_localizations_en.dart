// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tabHome => 'Home';

  @override
  String get tabBooking => 'Booking';

  @override
  String get tabShop => 'Shop';

  @override
  String get tabBonuses => 'Bonuses';

  @override
  String get tabProfile => 'Profile';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading...';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get create => 'Create';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get splashTagline => 'BARBER & SHOP · YEREVAN';

  @override
  String get onboardingSlide1Title => 'Book in\n30 seconds';

  @override
  String get onboardingSlide1Body =>
      'Choose a service, barber, and available slot. The schedule comes straight from the salon — taken times are shown instantly.';

  @override
  String get onboardingSlide2Title => 'Bonuses\nwith every visit';

  @override
  String get onboardingSlide2Body =>
      'Earn points with each visit. The more you come, the higher your tier and the bigger your discount.';

  @override
  String get onboardingSlide3Title => 'Care\nfrom the shop';

  @override
  String get onboardingSlide3Body =>
      'Pomades, oils, and clippers — the same ones your barber uses. Orders are picked up at the salon, pay on the spot.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingButtonNext => 'NEXT';

  @override
  String get onboardingButtonStart => 'START';

  @override
  String get loginHeading => 'WELCOME BACK';

  @override
  String get loginFieldEmail => 'Email';

  @override
  String get loginEmailHint => 'name@mail.com';

  @override
  String get loginEmailError => 'Enter a valid email';

  @override
  String get loginFieldPassword => 'Password';

  @override
  String get loginPasswordError => 'Enter password';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginButton => 'SIGN IN';

  @override
  String get loginNoAccount => 'No account?';

  @override
  String get loginRegisterLink => 'Register';

  @override
  String get registerTitle => 'REGISTER';

  @override
  String get registerFieldFullName => 'Full name';

  @override
  String get registerFullNameError => 'Enter your full name';

  @override
  String get registerFieldEmail => 'Email';

  @override
  String get registerEmailError => 'Enter a valid email';

  @override
  String get registerFieldPhone => 'Phone';

  @override
  String get registerPhoneError => 'Enter the 8 digits of your phone number';

  @override
  String get registerFieldAge => 'Age';

  @override
  String get registerFieldPassword => 'Password';

  @override
  String get registerPasswordHelper =>
      'At least 8 characters, letters and numbers';

  @override
  String get registerPasswordError => 'At least 8 characters';

  @override
  String get registerFieldConfirmPassword => 'Confirm password';

  @override
  String get registerPasswordMismatchError => 'Passwords don\'t match';

  @override
  String get registerTermsConsent =>
      'I agree to data processing and booking notifications';

  @override
  String get registerTermsError => 'Data processing consent required';

  @override
  String get registerButton => 'CREATE ACCOUNT';

  @override
  String get emailVerificationHeading => 'CHECK YOUR EMAIL';

  @override
  String get emailVerificationBody1 => 'We sent a link to ';

  @override
  String get emailVerificationBody2 =>
      '. Click the link in the email and your account is ready.';

  @override
  String get emailVerificationSpamHint =>
      'No email? Check Promotions and Spam — it sometimes ends up there.';

  @override
  String get emailVerificationResendCountdown => 'Resend in';

  @override
  String get emailVerificationResendButton => 'RESEND';

  @override
  String get emailVerificationAlreadyConfirmed => 'Already confirmed — sign in';

  @override
  String get forgotPasswordTitle => 'PASSWORD';

  @override
  String get forgotPasswordHeading => 'RECOVER\nACCESS';

  @override
  String get forgotPasswordBody =>
      'Enter the email you registered with. We\'ll send a link to set a new password.';

  @override
  String get forgotPasswordFieldEmail => 'Email';

  @override
  String get forgotPasswordEmailHint => 'name@mail.com';

  @override
  String get forgotPasswordEmailError => 'Enter a valid email';

  @override
  String get forgotPasswordSendButton => 'SEND LINK';

  @override
  String get forgotPasswordSuccessHeading => 'EMAIL\nSENT';

  @override
  String get forgotPasswordSuccessBody =>
      'The link is valid for one hour. If it didn\'t arrive — check the address and try again.';

  @override
  String get forgotPasswordBackToLogin => 'BACK TO SIGN IN';

  @override
  String get forgotPasswordSendAgain => 'Send again';

  @override
  String get defaultTierName => 'Newcomer';

  @override
  String get homeLoyaltyCardLabel => 'BONUSES';

  @override
  String get homeLoyaltyMaxLevel => 'Max level reached!';

  @override
  String get homeLoyaltyFirstVisit =>
      'Your first visit will unlock the «Regular» tier';

  @override
  String homeBonusPercent(Object percent) {
    return '$percent% per visit';
  }

  @override
  String get homeNearestBookingLabel => 'NEXT BOOKING';

  @override
  String homeBookingDateToday(Object date) {
    return 'Today · $date';
  }

  @override
  String homeBookingDateTomorrow(Object date) {
    return 'Tomorrow · $date';
  }

  @override
  String get homeBookingDetailsButton => 'DETAILS';

  @override
  String get homeBookButton => 'BOOK NOW';

  @override
  String get homeEmptyBookingHeading => 'NO BOOKINGS YET';

  @override
  String get homeEmptyBookingBody =>
      'Choose a service and barber —\ntakes about 30 seconds';

  @override
  String get homeShopLinkTitle => 'Care shop';

  @override
  String get homeShopLinkSubtitle => 'Care products';

  @override
  String get homePromoSectionLabel => 'PROMOTIONS';

  @override
  String get homePromoSeeAll => 'All';

  @override
  String get homeServiceFallback => 'Service';

  @override
  String get locationPickerTitle => 'SALON';

  @override
  String get locationPickerLoadError => 'Could not load salon list';

  @override
  String get locationPickerRetryButton => 'RETRY';

  @override
  String get locationPickerDescription =>
      'Schedule, barbers, and pickup — from your selected salon.';

  @override
  String get locationPickerSelectedBadge => 'Selected';

  @override
  String get stepTitleService => 'SERVICE';

  @override
  String get stepTitleBarber => 'BARBER';

  @override
  String get stepTitleTime => 'TIME';

  @override
  String get stepTitleReschedule => 'CHANGE BOOKING';

  @override
  String get stepTitleConfirm => 'REVIEW BOOKING';

  @override
  String get barberSelectionTitle => 'Choose barber';

  @override
  String get dateTimePickerTitle => 'Date & time';

  @override
  String get bookingConfirmationTitle => 'Confirm booking';

  @override
  String get bookingCreatedHeading => 'BOOKING\nCREATED';

  @override
  String get detailLabelWhen => 'When';

  @override
  String get detailLabelBarber => 'Barber';

  @override
  String get detailLabelService => 'Service';

  @override
  String get detailLabelSalon => 'Salon';

  @override
  String get detailLabelPayOnSite => 'Pay at salon';

  @override
  String get detailLabelBonusCredit => 'Bonuses to earn';

  @override
  String get bookingReminderHint =>
      'We\'ll remind you 1 day, 3 hours, and 30 minutes before';

  @override
  String get buttonMyBookings => 'MY BOOKINGS';

  @override
  String get buttonGoHome => 'Home';

  @override
  String get myBookingsTitle => 'MY BOOKINGS';

  @override
  String get errorLoadBookings => 'Could not load bookings';

  @override
  String get tabUpcoming => 'Upcoming';

  @override
  String get tabHistory => 'History';

  @override
  String get groupLabelTomorrow => 'Tomorrow';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCame => 'Came';

  @override
  String get statusNoShow => 'No-show';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get cancelBookingDialogTitle => 'Cancel booking?';

  @override
  String cancelBookingDialogBody(Object timeStr) {
    return 'Booking at $timeStr will be cancelled.';
  }

  @override
  String get cancelDialogButtonBack => 'Back';

  @override
  String get cancelDialogButtonConfirm => 'Cancel booking';

  @override
  String get snackbarCancelFailed => 'Could not cancel booking';

  @override
  String get snackbarConnectionError => 'Connection error';

  @override
  String get buttonReschedule => 'Reschedule';

  @override
  String get buttonCancel => 'Cancel';

  @override
  String modifyUnavailableHint(Object hours) {
    return 'Cannot modify: less than $hours h until booking';
  }

  @override
  String visitConfirmedWithBonus(Object bonus) {
    return 'Visit confirmed · $bonus';
  }

  @override
  String get noShowNoBonuses => 'No-show · no bonuses';

  @override
  String get emptyBookingsLabel => 'No bookings yet';

  @override
  String get newBookingCard => 'New booking';

  @override
  String get bookingDetailTitle => 'BOOKING';

  @override
  String get errorLoadBooking => 'Could not load booking';

  @override
  String get bookingNotFound => 'Booking not found';

  @override
  String detailHeaderTomorrow(Object dateStr) {
    return 'Tomorrow · $dateStr';
  }

  @override
  String get detailLabelDuration => 'Duration';

  @override
  String get detailDurationValue => '45 min';

  @override
  String get detailLabelPrice => 'Price';

  @override
  String get locationOpenInMaps => 'Open in maps';

  @override
  String get buttonRescheduleDetail => 'RESCHEDULE';

  @override
  String get buttonCancelBookingDetail => 'Cancel booking';

  @override
  String bookingCancelDialogBody(Object dateStr, Object timeStr) {
    return '$dateStr, $timeStr. The slot will open for other clients.';
  }

  @override
  String get cancelWarning =>
      'Cancellation less than 2 hours before counts as a no-show';

  @override
  String get buttonConfirmCancel => 'CANCEL BOOKING';

  @override
  String get buttonKeepBooking => 'Keep it';

  @override
  String get shopTitle => 'SHOP';

  @override
  String get shopLoadError => 'Could not load shop';

  @override
  String get shopComingSoon => 'Products coming soon';

  @override
  String get productsTitle => 'Products';

  @override
  String get productsLoadError => 'Error loading products';

  @override
  String get categoryEmpty => 'No products in this category yet';

  @override
  String get addMoreToCart => '+ MORE';

  @override
  String get addToCart => 'ADD TO CART';

  @override
  String get outOfStock => 'OUT OF STOCK';

  @override
  String get productLoadError => 'Could not load product';

  @override
  String get productNotFound => 'Product not found';

  @override
  String inStockCount(Object count) {
    return 'In stock: $count pcs.';
  }

  @override
  String get outOfStockLabel => 'Out of stock';

  @override
  String get addMoreToCartFull => 'Add more';

  @override
  String get addToCartFull => 'Add to cart';

  @override
  String get cartTitle => 'Cart';

  @override
  String get clearCartDialogTitle => 'Clear cart?';

  @override
  String get clearCart => 'Clear';

  @override
  String get cartEmpty => 'Cart is empty';

  @override
  String get goToShop => 'Go to shop';

  @override
  String get cartTotal => 'Total';

  @override
  String get checkout => 'Checkout';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get yourOrder => 'Your order';

  @override
  String get checkoutTotal => 'Total';

  @override
  String get contactDetails => 'Contact details';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get phoneHint => '+37499000000';

  @override
  String get phoneValidationError => 'Enter phone number';

  @override
  String get commentLabel => 'Comment (optional)';

  @override
  String get commentHint => 'Any requests...';

  @override
  String get confirmOrder => 'Confirm order';

  @override
  String get orderErrorTitle => 'Error';

  @override
  String get orderErrorMessage => 'Could not place order. Please try again.';

  @override
  String get orderAccepted => 'ORDER\nACCEPTED';

  @override
  String get orderNumber => 'Number';

  @override
  String get orderCollectNotice =>
      'We\'ll let you know when your order is ready';

  @override
  String get myOrders => 'MY ORDERS';

  @override
  String get continueShopping => 'Continue shopping';

  @override
  String get myOrdersTitle => 'My orders';

  @override
  String get ordersLoadError => 'Could not load orders';

  @override
  String get noOrdersYet => 'No orders yet';

  @override
  String get orderTilePrefix => 'Order #';

  @override
  String get orderDetailTitle => 'Order details';

  @override
  String get orderLoadError => 'Could not load order';

  @override
  String get orderNotFound => 'Order not found';

  @override
  String get orderDetailPrefix => 'Order #';

  @override
  String get orderComposition => 'Order contents';

  @override
  String get noItems => 'No items';

  @override
  String get orderDetailTotal => 'Total';

  @override
  String get bonusesTitle => 'BONUSES';

  @override
  String get bonusesInfoTitle => 'Bonuses';

  @override
  String get bonusesInfoContent =>
      '1 point = 1 ֏ discount on a haircut. Bonuses are credited after an admin confirms your visit.';

  @override
  String get bonusesLoadError => 'Error loading';

  @override
  String get allLevels => 'All programme levels';

  @override
  String get transactionHistory => 'TRANSACTION HISTORY';

  @override
  String get transactionHistoryLoadError => 'Could not load history';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get noTransactionsHint =>
      'Bonuses arrive after your first visit —\nonce the admin confirms it';

  @override
  String get bookAppointment => 'BOOK NOW';

  @override
  String get bonusRatePerVisit => '% per visit';

  @override
  String get bonusEquivalent => '1 point = 1 ֏ discount on a haircut';

  @override
  String get tiersTitle => 'TIERS';

  @override
  String get tiersDescription =>
      'The more visits, the higher the cashback rate. Tier is recalculated automatically.';

  @override
  String get tiersLoadError => 'Could not load tiers';

  @override
  String get tiersInfoNote =>
      '1 point = 1 ֏ discount on a haircut. Redeem at the checkout by telling the admin the amount.';

  @override
  String get thisMonth => 'this month';

  @override
  String get fromFirstVisit => 'From first visit';

  @override
  String fromVisitsCount(Object count) {
    return 'from $count visits';
  }

  @override
  String get yourTierBadge => 'Yours';

  @override
  String get profileTitle => 'PROFILE';

  @override
  String get bonusesLabel => 'bonuses';

  @override
  String get myBookingsNavLabel => 'My bookings';

  @override
  String get myOrdersNavLabel => 'My orders';

  @override
  String get ordersReadyBadgeSingular => 'ready';

  @override
  String get ordersReadyBadgePlural => 'ready';

  @override
  String get bonusesNavLabel => 'Bonuses';

  @override
  String get salonNavLabel => 'Salon';

  @override
  String get settingsNavLabel => 'Settings';

  @override
  String get notificationsNavLabel => 'Notifications';

  @override
  String get adminPanelTitle => 'Admin panel';

  @override
  String get adminPanelSubtitle => 'Visible to Administrators only';

  @override
  String get signOutButton => 'Sign out';

  @override
  String get editProfileTitle => 'PROFILE';

  @override
  String get fullNameFieldLabel => 'Full name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get ageFieldLabel => 'Age';

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get emailChangeHint =>
      'Email is changed by an admin — contact the salon';

  @override
  String get saveButton => 'SAVE';

  @override
  String get changePasswordTitle => 'PASSWORD';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get newPasswordHint => 'At least 8 characters, letters and numbers';

  @override
  String get confirmPasswordLabel => 'Confirm new password';

  @override
  String get passwordChangeInfoNote =>
      'After changing your password you will be signed out on other devices.';

  @override
  String get settingsTitle => 'SETTINGS';

  @override
  String get languageSectionHeader => 'LANGUAGE';

  @override
  String get languageArmenian => 'Armenian';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNotifHint =>
      'Notifications will also come in this language';

  @override
  String get themeSectionHeader => 'APPEARANCE';

  @override
  String get themeLightOption => 'Light';

  @override
  String get themeDarkOption => 'Dark';

  @override
  String get themeSystemOption => 'System default';

  @override
  String get notificationsSectionHeader => 'NOTIFICATIONS';

  @override
  String get notifBookingTitle => 'Bookings';

  @override
  String get notifBookingSubtitle => 'Reminders before visits';

  @override
  String get notifPromoTitle => 'Promotional notifications';

  @override
  String get notifPromoSubtitle => 'Offers and promotions from Dude’s Barber';

  @override
  String get notifOrdersTitle => 'Orders';

  @override
  String get notifOrdersSubtitle => 'Status updates';

  @override
  String get notifBonusTitle => 'Bonuses';

  @override
  String get notifBonusSubtitle => 'Credits and expiry';

  @override
  String get privacyPolicyLink => 'Privacy policy';

  @override
  String get termsOfUseLink => 'Terms of use';

  @override
  String get notificationCenterTitle => 'NOTIFICATIONS';

  @override
  String get markAllReadButton => 'Mark all as read';

  @override
  String get notificationsLoadError => 'Could not load notifications';

  @override
  String get emptyNotificationsTitle => 'Empty';

  @override
  String get emptyNotificationsBody =>
      'Notifications will appear after\nyour first booking or order';

  @override
  String get adminTitle => 'ADMIN';

  @override
  String get visitsTodayLabel => 'Visits today';

  @override
  String get newClientsMobAppLabel => 'New clients';

  @override
  String get ordersWaitingLabel => 'Orders waiting';

  @override
  String get bonusesThisMonthLabel => 'Bonuses this month';

  @override
  String get resolveOrdersButton => 'Process orders';

  @override
  String get sectionsSectionHeader => 'SECTIONS';

  @override
  String get navVisitConfirmation => 'Visit confirmation';

  @override
  String get navClients => 'Clients';

  @override
  String get navVisitsHistory => 'Visit history';

  @override
  String get navOrders => 'Orders';

  @override
  String get navProductsAndCategories => 'Products & categories';

  @override
  String get navCampaigns => 'Campaigns';

  @override
  String get navBookingReminders => 'Booking reminders';

  @override
  String get navLoyaltyLevels => 'Loyalty tiers';

  @override
  String get navSalons => 'Salons';

  @override
  String get navGeneralSettings => 'General settings';

  @override
  String get clientsTitle => 'CLIENTS';

  @override
  String get searchHintNamePhoneEmail => 'Name, phone or email';

  @override
  String get clientsNotFound => 'No clients found';

  @override
  String get loadClientsError => 'Could not load clients';

  @override
  String broadcastToFiltered(Object count) {
    return 'Broadcast to $count';
  }

  @override
  String get tierVip => 'VIP';

  @override
  String get tierHandsome => 'Handsome';

  @override
  String get tierRegular => 'Regular';

  @override
  String get tierNewcomer => 'Newcomer';

  @override
  String get clientTitle => 'CLIENT';

  @override
  String get clientNotFound => 'Client not found';

  @override
  String clientSinceDate(Object since) {
    return 'Since $since';
  }

  @override
  String get tierLevelHeader => 'TIER';

  @override
  String get bonusesHeader => 'BONUSES';

  @override
  String get totalVisitsLabel => 'Total visits';

  @override
  String get tabVisits => 'Visits';

  @override
  String get visitsFromAltegioNote => 'Visit data from Altegio';

  @override
  String get txTypeAccrual => 'Credit';

  @override
  String get txTypeDeduction => 'Debit';

  @override
  String get adjustBonusesButton => 'Adjust bonuses';

  @override
  String get clientBonusesTitle => 'CLIENT BONUSES';

  @override
  String clientBalanceLabel(Object balance) {
    return 'Balance $balance';
  }

  @override
  String get accrueSegment => 'Credit';

  @override
  String get deductSegment => 'Debit';

  @override
  String get howManyPointsLabel => 'How many points';

  @override
  String get reasonLabel => 'Reason · required';

  @override
  String get reasonHint => 'e.g. Apology for barber delay';

  @override
  String get reasonVisibilityNote => 'Visible in client history and admin log';

  @override
  String get invalidAmountError => 'Enter a valid amount';

  @override
  String get emptyReasonError => 'Enter a reason';

  @override
  String get wasBalanceLabel => 'BEFORE';

  @override
  String get willBeBalanceLabel => 'AFTER';

  @override
  String get applyButton => 'Apply';

  @override
  String get visitTitle => 'VISIT';

  @override
  String get todayBookingsLabel => 'Today\'s bookings';

  @override
  String get noBookingsToday => 'No bookings today';

  @override
  String get visitAmountLabel => 'Visit amount';

  @override
  String get deductBonusesLabel => 'Deduct bonuses';

  @override
  String get cashToPayLabel => 'Cash to pay';

  @override
  String get confirmVisitButton => 'Confirm visit';

  @override
  String get clientNoShowButton => 'Client no-show';

  @override
  String get visitsTitle => 'VISITS';

  @override
  String get noConfirmedVisits => 'No confirmed visits';

  @override
  String get adminOrdersTitle => 'ORDERS';

  @override
  String get orderStatusPending => 'Pending';

  @override
  String get orderStatusConfirmed => 'Confirmed';

  @override
  String get orderStatusReady => 'Ready';

  @override
  String get orderStatusIssued => 'Issued';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get filterLabelPending => 'Pending';

  @override
  String get filterLabelConfirmed => 'Confirmed';

  @override
  String get filterLabelReady => 'Ready';

  @override
  String get filterLabelIssued => 'Issued';

  @override
  String get filterLabelCancelled => 'Cancelled';

  @override
  String get noOrders => 'No orders';

  @override
  String get confirmOrderButton => 'Confirm';

  @override
  String get openOrderButton => 'Open';

  @override
  String get adminOrderDetailTitle => 'ORDER';

  @override
  String get nextActionConfirmOrder => 'Confirm order';

  @override
  String get nextActionReadyForPickup => 'Ready for pickup';

  @override
  String get nextActionIssuedToClient => 'Issued to client';

  @override
  String get nextActionAlreadyIssued => 'Issued';

  @override
  String get cancelOrderDialogTitle => 'Cancel order?';

  @override
  String get cancelOrderDialogContent => 'The order will be cancelled.';

  @override
  String get cancelOrderDialogBack => 'Back';

  @override
  String get cancelOrderDialogConfirm => 'Cancel';

  @override
  String get orderTotalLabel => 'Total';

  @override
  String get paymentLabel => 'Payment';

  @override
  String get paymentValue => 'On site';

  @override
  String get pickupLabel => 'Pickup';

  @override
  String get createdLabel => 'Created';

  @override
  String get statusSectionHeader => 'STATUS';

  @override
  String get pushNoteText =>
      'The client gets a push notification in their language on every status change.';

  @override
  String get cancelOrderButton => 'Cancel order';

  @override
  String get orderCancelledStatus => 'Order cancelled';

  @override
  String get orderIssuedStatus => 'Order issued to client';

  @override
  String get adminProductsTitle => 'PRODUCTS';

  @override
  String get categoriesNavLink => 'Categories';

  @override
  String get searchByNameHint => 'Search by name';

  @override
  String get filterChipAll => 'All';

  @override
  String get syncPromptEmpty => 'Tap «Sync» to load products from Altegio';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get noCategoryOption => 'No category';

  @override
  String get productVisibilityHint =>
      'Toggle shows/hides the product in the shop. Category defines the catalogue section.';

  @override
  String get syncInProgress => 'Syncing...';

  @override
  String get syncFromAltegioButton => 'Sync from Altegio';

  @override
  String syncResultSuccess(Object synced, Object total) {
    return 'Done: $synced of $total products';
  }

  @override
  String get syncErrorLabel => 'Sync error';

  @override
  String get categoriesTitle => 'CATEGORIES';

  @override
  String get noCategoriesEmpty => 'No categories';

  @override
  String get addFirstCategoryButton => 'Add first';

  @override
  String get reorderHint => 'Drag to change order in catalogue';

  @override
  String get cannotDeleteCategoryHasProducts =>
      'Cannot delete — category has products';

  @override
  String get deleteCategoryDialogTitle => 'Delete category?';

  @override
  String deleteCategoryName(Object name) {
    return '«$name» will be permanently deleted.';
  }

  @override
  String get cancelButton => 'Cancel';

  @override
  String get deleteButton => 'Delete';

  @override
  String get addCategoryButton => 'Add category';

  @override
  String get editCategorySheetTitle => 'Edit category';

  @override
  String get newCategorySheetTitle => 'New category';

  @override
  String get categoryPhotoLabel => 'Category photo (URL)';

  @override
  String get categoryNameLabel => 'Name';

  @override
  String get categoryNameHint => 'e.g. Styling products';

  @override
  String get emptyNameError => 'Enter a name';

  @override
  String get campaignsTitle => 'CAMPAIGNS';

  @override
  String get campaignStatusScheduled => 'Scheduled';

  @override
  String get campaignStatusDraft => 'Draft';

  @override
  String get campaignStatusSent => 'Sent';

  @override
  String get campaignStatusError => 'Error';

  @override
  String get campaignStatDelivered => 'Delivered';

  @override
  String get campaignStatOpened => 'Opened';

  @override
  String get campaignStatBooked => 'Booked';

  @override
  String get createCampaignButton => 'Create campaign';

  @override
  String get createCampaignTitle => 'CAMPAIGN';

  @override
  String get campaignInternalNameLabel => 'Internal name';

  @override
  String get titleFieldLabel => 'Title';

  @override
  String get bodyFieldLabel => 'Body';

  @override
  String get phonePreviewLabel => 'How it looks on phone';

  @override
  String get allClientsLabel => 'All clients';

  @override
  String get filterLangApp => 'App language';

  @override
  String get filterLoyaltyLevel => 'Loyalty tier';

  @override
  String get filterBonusBalance => 'Bonus balance';

  @override
  String get filterTotalVisits => 'Total visits';

  @override
  String get filterAge => 'Age';

  @override
  String get filterInactiveDays => 'Inactive longer than';

  @override
  String get whenLabel => 'When';

  @override
  String get sendNowOption => 'Now';

  @override
  String get scheduleOption => 'Schedule';

  @override
  String get scheduleDateLabel => 'Date';

  @override
  String get scheduleTimeLabel => 'Time';

  @override
  String get quietHoursNote => 'Quiet hours 22:00–10:00 — we don\'t disturb';

  @override
  String get selectAudienceButton => 'Select audience';

  @override
  String get saveDraftButton => 'Save draft';

  @override
  String get campaignStatsTitle => 'CAMPAIGN';

  @override
  String get statSent => 'Sent';

  @override
  String get statDelivered => 'Delivered';

  @override
  String get statOpened => 'Opened';

  @override
  String get statBooked => 'Booked';

  @override
  String get audienceAtSendLabel => 'Audience at send';

  @override
  String get audienceFilterLanguage => 'Language';

  @override
  String get textsLabel => 'Texts';

  @override
  String get repeatCampaignButton => 'Repeat campaign';

  @override
  String get remindersTitle => 'REMINDERS';

  @override
  String get remindersDescriptionNote =>
      'Sent to everyone with an upcoming booking. Order is calculated automatically, from furthest to nearest.';

  @override
  String get reminderDisabledBadge => 'off';

  @override
  String get reminderQuietHoursNote =>
      'A reminder in quiet hours will be sent at 10:00. If the visit is less than an hour away — it won\'t be sent.';

  @override
  String get addReminderButton => 'Add reminder';

  @override
  String get reminderFormTitle => 'REMINDER';

  @override
  String get offsetBeforeBookingLabel => 'Time before booking';

  @override
  String get offsetDaysLabel => 'Days';

  @override
  String get offsetHoursLabel => 'Hours';

  @override
  String get offsetMinutesLabel => 'Minutes';

  @override
  String get reminderTitleFieldLabel => 'Title';

  @override
  String get reminderBodyFieldLabel => 'Body';

  @override
  String get reminderPreviewLabel => 'Preview';

  @override
  String get reminderActiveLabel => 'Active';

  @override
  String get reminderActiveSubLabel =>
      'Disabled reminders are saved but not sent';

  @override
  String get saveReminderButton => 'Save';

  @override
  String get deleteReminderButton => 'Delete reminder';

  @override
  String get reminderSavedSnackbar => 'Reminder saved';

  @override
  String get reminderDeletedSnackbar => 'Reminder deleted';

  @override
  String get deleteReminderConfirm =>
      'Are you sure you want to delete this reminder?';

  @override
  String get errorGeneric => 'Error';

  @override
  String get locationsTitle => 'SALONS';

  @override
  String get locationActiveStatus => 'Active';

  @override
  String get locationInactiveStatus => 'Disabled';

  @override
  String get altegioIdNotSet => 'Altegio ID not set';

  @override
  String get addSalonButton => 'Add salon';

  @override
  String get locationFormTitle => 'SALON';

  @override
  String get locationFieldName => 'Name';

  @override
  String get locationFieldAddress => 'Address';

  @override
  String get locationFieldPhone => 'Phone';

  @override
  String get altegioIdFieldHint =>
      'Services, barbers, and slots come from this';

  @override
  String get workingHoursLabel => 'Working hours';

  @override
  String get locationPhotoLabel => 'Photo';

  @override
  String get locationActiveToggle => 'Active';

  @override
  String get saveLocationButton => 'Save';

  @override
  String get deleteLocationButton => 'Delete salon';

  @override
  String get deleteLocationDialogTitle => 'Delete salon?';

  @override
  String deleteLocationDialogContent(Object name) {
    return '$name. Bookings and orders will remain in history, but new ones won\'t be possible.';
  }

  @override
  String get cancelDialogButton => 'Cancel';

  @override
  String get deleteDialogButton => 'Delete';

  @override
  String get loyaltyTiersAdminTitle => 'TIERS';

  @override
  String get loyaltyBonusRuleNote =>
      '1 bonus point = 1 ֏ discount on a haircut. Tier is calculated by monthly spend.';

  @override
  String loyaltyTierVisitsFrom(Object count) {
    return 'from $count visits';
  }

  @override
  String get addLoyaltyTierButton => 'Add tier';

  @override
  String get loyaltyTierFormTitle => 'TIER';

  @override
  String get tierNameThreeLanguagesLabel => 'Name in three languages';

  @override
  String get tierNameRussianLabel => 'Russian';

  @override
  String get tierMonthlyThresholdLabel => 'Minimum monthly spend, ֏';

  @override
  String get tierBonusPercentLabel => 'Bonus percentage';

  @override
  String get tierActiveLabel => 'Active';

  @override
  String get saveTierButton => 'Save';

  @override
  String get deleteTierButton => 'Delete tier';

  @override
  String get adminSettingsTitle => 'SETTINGS';

  @override
  String get settingsSectionBonuses => 'Bonuses';

  @override
  String get settingsSectionBooking => 'Booking';

  @override
  String get settingsSectionQuietHours => 'Quiet hours';

  @override
  String get settingsSectionDocuments => 'Documents';

  @override
  String get bonusRateLabel => 'Point rate';

  @override
  String get bonusRateValue => '1 point = 1 ֏';

  @override
  String get maxBonusSpendLabel => 'Max spend per visit';

  @override
  String get cancelDeadlineLabel => 'Cancel/reschedule deadline';

  @override
  String get cancelDeadlineUnit => 'h';

  @override
  String get quietHoursPushNote => 'Pushes shift to morning';

  @override
  String get privacyPolicyNavLabel => 'Privacy policy';

  @override
  String get termsOfUseNavLabel => 'Terms of use';

  @override
  String get bonusProgramRulesNavLabel => 'Loyalty programme rules';

  @override
  String get appVersionLabel => 'App version';

  @override
  String get altegioConnectedStatus => 'Altegio connected';

  @override
  String get pushesWorkingStatus => 'Push notifications active';

  @override
  String get settingsSavedSnackbar => 'Settings saved';

  @override
  String get settingsSaveErrorSnackbar => 'Error saving settings';

  @override
  String get saveSettingsButton => 'Save';

  @override
  String get adminBadgeLabel => 'Admin';

  @override
  String get defaultClientName => 'Client';

  @override
  String errorWithDetails(Object details) {
    return 'Error: $details';
  }

  @override
  String get underConstruction => 'Under construction';

  @override
  String greetingHello(Object name) {
    return 'HEY, $name';
  }

  @override
  String loyaltyProgressText(Object visitCount, Object to, Object tier) {
    return '$visitCount of $to visits until «$tier»';
  }

  @override
  String get promoCard1Title => 'Beard −20%';

  @override
  String get promoCard1Subtitle => 'Weekdays until 15:00';

  @override
  String get promoCard2Title => 'Free pomade';

  @override
  String get promoCard2Subtitle => 'From 15,000 ֏';

  @override
  String get noSalonSelected => 'Not selected';

  @override
  String get selectServiceFirst => 'Select a service first';

  @override
  String step1Subtitle(String branchName) {
    return 'Step 1 of 3 · $branchName';
  }

  @override
  String step2SubtitleTemplate(Object service, Object duration) {
    return 'Step 2 of 3 · $service, $duration min';
  }

  @override
  String step3SubtitleTemplate(Object staffName) {
    return 'Step 3 of 3 · $staffName';
  }

  @override
  String get step3SubtitleAnyStaff => 'Step 3 of 3 · Any barber';

  @override
  String get anyAvailableStaff => 'Any available barber';

  @override
  String get anyStaffSubtitle => 'We\'ll match by time — usually faster';

  @override
  String get anyStaff => 'Any barber';

  @override
  String nextAvailableSlot(Object slot) {
    return 'Next slot $slot';
  }

  @override
  String get slotsLoadError => 'Could not load time slots';

  @override
  String get noSlotsForDay => 'No available slots for this day';

  @override
  String get periodMorning => 'Morning';

  @override
  String get periodDay => 'Afternoon';

  @override
  String get periodEvening => 'Evening';

  @override
  String get slotAvailable => 'available';

  @override
  String get slotOccupied => 'taken';

  @override
  String get bookingStepNextButton => 'NEXT';

  @override
  String get emptyResponse => 'Empty response';

  @override
  String durationMinutesValue(Object count) {
    return '$count min';
  }

  @override
  String get slotAlreadyTaken =>
      'This time slot is taken.\nChoose another slot.';

  @override
  String get noFreeStaffForTime =>
      'No barbers available at this time.\nChoose another time.';

  @override
  String get invalidPhoneFormat =>
      'Invalid phone number format.\nEnter in format +374XXXXXXXX.';

  @override
  String get bookingUnavailableForPhone =>
      'Booking unavailable for this phone number.';

  @override
  String get timeOverlap =>
      'Selected time overlaps with another booking.\nChoose another time.';

  @override
  String get authError => 'Authorization error. Try again later.';

  @override
  String get bookingCreateError =>
      'Could not create booking. Please try again.';

  @override
  String get bookingFailedTitle => 'Failed';

  @override
  String get chooseAnotherTime => 'Choose another time';

  @override
  String get understood => 'Got it';

  @override
  String get commentToMasterLabel => 'COMMENT TO BARBER · OPTIONAL';

  @override
  String get commentToMasterHint => 'e.g. sides shorter than last time';

  @override
  String get bonusWillBeEarned => 'You\'ll earn for this visit';

  @override
  String bonusEstimateText(Object estimate) {
    return '+$estimate bonuses';
  }

  @override
  String get rescheduleNote =>
      'Your existing appointment will move to the time you selected.';

  @override
  String get paymentAndCancelPolicy =>
      'Pay at salon. Cancel no later than 2 hours before your visit.';

  @override
  String get editBookingButton => 'CHANGE BOOKING';

  @override
  String get confirmBookingButton => 'CONFIRM BOOKING';

  @override
  String get phoneNotInProfile =>
      'Phone not set in your profile. Add it in Profile → Edit.';

  @override
  String get noConnectionError =>
      'No connection. Check your internet and try again.';

  @override
  String get cancelOldBookingError =>
      'Could not cancel old booking. Please try again.';

  @override
  String get oldCancelledNewFailed =>
      'Old booking cancelled, but new one could not be created...';

  @override
  String untilNextTierLabel(Object tier) {
    return 'UNTIL $tier';
  }

  @override
  String visitsRemainingCount(Object count) {
    return '$count visits';
  }

  @override
  String get bonusExchangeRateShort => '1 point = 1 ֏ off your haircut';

  @override
  String bonusPercentPerVisit(Object percent) {
    return '$percent% per visit';
  }

  @override
  String get allLoyaltyLevelsButton => 'All loyalty levels';

  @override
  String get updateStatusError => 'Error updating status';

  @override
  String get bonusesAccruedPushTitle => 'Bonuses credited';

  @override
  String bonusesAccruedPushBody(Object amount, Object reason) {
    return '$amount bonuses credited. Reason: $reason';
  }

  @override
  String get bonusesDeductedPushTitle => 'Bonuses deducted';

  @override
  String bonusesDeductedPushBody(Object amount, Object reason) {
    return '$amount bonuses deducted. Reason: $reason';
  }

  @override
  String visitsCountLabel(Object count) {
    return 'Visits: $count';
  }

  @override
  String totalVisitsAmount(Object amount) {
    return 'total $amount ֏';
  }

  @override
  String get visitAmountFromAltegio => '· from Altegio, editable';

  @override
  String availableBonusesForDeduction(Object available, Object max) {
    return 'Available $available · max $max ֏';
  }

  @override
  String get defaultVisitDescription => 'Barbershop visit';

  @override
  String outOfTotal(Object total) {
    return 'of $total';
  }

  @override
  String oldestOrderWaitingDays(Object days) {
    return 'Oldest waiting $days d.';
  }

  @override
  String oldestOrderWaitingHours(Object hours) {
    return 'Oldest waiting $hours h';
  }

  @override
  String get justReceived => 'Just received';

  @override
  String pendingOrdersAlertText(Object count) {
    return '$count orders unconfirmed';
  }

  @override
  String get productFormTitle => 'PRODUCT';

  @override
  String get productFormPhotosSection => 'PHOTOS';

  @override
  String get productFormNameLabel => 'Name';

  @override
  String get productFormDescriptionLabel => 'Description';

  @override
  String get productFormCategoryLabel => 'Category';

  @override
  String get productFormPriceLabel => 'Price, ֏';

  @override
  String get productFormAvailableToggle => 'In stock';

  @override
  String get productFormAvailableHint =>
      'Disabled product is visible but not orderable';

  @override
  String get productFormDeleteButton => 'Delete product';

  @override
  String productPriceStockFormat(Object price, Object stock) {
    return '$price ֏ · left: $stock';
  }

  @override
  String get categoryImageUrlHint => 'https://...';

  @override
  String get langLabelHy => 'Հայ';

  @override
  String get langLabelRu => 'Рус';

  @override
  String get langLabelEn => 'Eng';

  @override
  String get tierThresholdHint => 'Between «Regular» (20,000) and VIP (50,000)';

  @override
  String get tierBonusPreviewPrefix => 'Haircut 6,000 ֏ → ';

  @override
  String tierClientsCountHint(Object count) {
    return '$count clients at this tier now';
  }

  @override
  String get tierPercentChangeNote =>
      'Percentage change takes effect from next visit. Already credited points are not recalculated.';

  @override
  String get tierSaveError => 'Error saving';

  @override
  String get settingsBonusRateReadonlyNote => 'Reference only, changed in code';

  @override
  String get settingsMaxSpendSubtitle => 'How much can be spent per visit';

  @override
  String get settingsBurnLabel => 'Expiry';

  @override
  String settingsBurnValueFormat(Object months) {
    return 'No visits for $months mo';
  }

  @override
  String get settingsBurnMonthsUnit => 'mo';

  @override
  String get langNameHy => 'Armenian';

  @override
  String get langNameEn => 'English';

  @override
  String get ordersReadyBadge1 => '1 ready';

  @override
  String ordersReadyBadgeN(Object count) {
    return '$count ready';
  }

  @override
  String get bookingLoadFailed => 'Could not load booking';

  @override
  String get bookingCancelFailed => 'Could not cancel booking';

  @override
  String get rescheduleButton => 'RESCHEDULE';

  @override
  String campaignStepIndicator(Object step) {
    return 'Step $step of 2';
  }

  @override
  String get campaignStep1Header => 'Step 1 of 2 · Text';

  @override
  String get campaignNoEngWarning =>
      'Without English, the campaign will only reach users who use Armenian or Russian';

  @override
  String get campaignStep2Header => 'Step 2 of 2 · Audience';

  @override
  String get scheduleCampaignButton => 'SCHEDULE';

  @override
  String get campaignAudienceAtSendLabel => 'Audience at send time';

  @override
  String get campaignTextsLabel => 'Texts';

  @override
  String locationMissingAltegioIdWarning(Object name) {
    return '«$name» has no Altegio ID — schedule and bookings for it won\'t load.';
  }

  @override
  String locationDeleteConfirmContent(Object name) {
    return '$name. Bookings and orders will stay in history, but new ones can\'t be made.';
  }

  @override
  String locationActiveOrdersWarning(Object count) {
    return 'There are $count active pickup orders — close them first';
  }

  @override
  String clientsFoundText(Object found, Object total) {
    return 'Found $found of $total';
  }

  @override
  String get clearSearchButton => 'Clear';

  @override
  String sendCampaignToFilteredButton(Object count) {
    return 'Campaign for these $count';
  }

  @override
  String get okButton => 'OK';

  @override
  String get emptyCartMessage => 'Cart is empty';

  @override
  String get backToShopButton => 'To Shop';

  @override
  String orderNumberPrefix(Object id) {
    return 'Order #$id';
  }

  @override
  String get orderStatusUpdateError => 'Error updating status';

  @override
  String get firstNameHintExample => 'John';

  @override
  String get orderNoteLabel => 'Comment';

  @override
  String get pushOrderStatusTitle => 'Order status updated';

  @override
  String get pushBookingReminderTitle => 'Booking reminder';

  @override
  String get campaignDemoTitle => 'Come back to your barber';

  @override
  String campaignSentAt(Object dateTime) {
    return 'Sent $dateTime';
  }

  @override
  String get failedToLoadServices => 'Failed to load services';

  @override
  String get bookingBranchUnavailable =>
      'Online booking is currently unavailable at this branch';

  @override
  String get chooseBookingBranch => 'Choose a branch to book';

  @override
  String get resumeBookingPrompt => 'Continue your unfinished booking?';

  @override
  String get resumeBooking => 'Continue booking';

  @override
  String get startNewBooking => 'Start a new booking';

  @override
  String get orderStatusShipped => 'Shipped';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get filterLabelNotVisited => 'Not visited';

  @override
  String get filterLabelVisitsFrom => 'Visits from';

  @override
  String get filterLabelLanguage => 'Language';

  @override
  String get filterNotVisitedFor => 'Not visited for';

  @override
  String get campaignListTitle1 => 'Beard −20% until Jun 15';

  @override
  String get campaignListDate1 => 'Send Jun 6 · 11:00';

  @override
  String get campaignListAudience1 => 'Not visited 60d · Bonus >500';

  @override
  String get campaignListTitle2 => 'Birthday — 500 bonuses';

  @override
  String get campaignListAudience2 => 'Text only in RUS';

  @override
  String get campaignListDate3 => 'May 24 · 11:00';

  @override
  String get campaignListTitle4 => 'New clipper in store';

  @override
  String get campaignListDate4 => 'May 18 · 10:00';

  @override
  String get campaignListAudience4 => 'Not sent: empty ENG text for 54 clients';

  @override
  String get failedToLoadBarbers => 'Failed to load barbers';

  @override
  String get bonusTypeEarned => 'Earned';

  @override
  String get bonusTypeRedeemed => 'Redeemed';

  @override
  String get bonusTypeAdjustment => 'Adjustment';

  @override
  String get bonusTypeExpired => 'Expired';

  @override
  String get bookingStatusConfirmed => 'Confirmed';

  @override
  String get bookingStatusVisited => 'Visited';

  @override
  String get bookingStatusNoShow => 'No show';

  @override
  String get bookingStatusPending => 'Pending';

  @override
  String get productsFallbackTitle => 'Products';

  @override
  String get campaignRecipientsInfo =>
      'Recipients: push enabled for 128 of 154';

  @override
  String get reminderOffset1 => '1 day before';

  @override
  String get reminderPreview1 => 'Tomorrow at 14:30, Ashot is waiting';

  @override
  String get reminderSendsAt1 => 'sends Jun 4 at 14:30';

  @override
  String get reminderOffset2 => '3 hours before';

  @override
  String get reminderSendsAt2 => 'sends Jun 5 at 11:30';

  @override
  String get reminderOffset3 => '30 minutes before';

  @override
  String get reminderPreview3 => 'Come out, Ashot is setting up';

  @override
  String get reminderSendsAt3 => 'sends Jun 5 at 14:00';

  @override
  String get reminderOffset4 => '15 minutes before';

  @override
  String get reminderPreview4 => 'Ready and waiting';

  @override
  String get reminderSendsAt4 => 'disabled';

  @override
  String staffAndDurationFormat(Object staff, Object minutes) {
    return '$staff · $minutes min';
  }

  @override
  String get unitDays => 'd';

  @override
  String get unitHours => 'h';

  @override
  String get unitMinutes => 'min';

  @override
  String reminderSendPreview(Object offset) {
    return 'Send $offset before';
  }

  @override
  String get millionSuffix => 'M';

  @override
  String get thousandSuffix => 'K';

  @override
  String get workdaysMondayFriday => 'Mon–Fri';

  @override
  String get workdaySaturday => 'Sat';

  @override
  String get workdaySunday => 'Sun';

  @override
  String get langTabHay => 'ՀԱՅ';

  @override
  String get langTabRus => 'РУС';

  @override
  String get langTabEng => 'ENG';

  @override
  String get reminderDefaultTitle => 'In 30 minutes';

  @override
  String reminderDefaultBody(Object token) {
    return 'Head out, $token is getting the chair ready';
  }

  @override
  String get reminderNotificationSenderPreview => 'DUDE\'S  14:00';

  @override
  String get reminderSendExampleLine =>
      'Appointment Jun 5 at 14:30 sends at 14:00';

  @override
  String get reminderPreviewBarberSample => 'Ashot';

  @override
  String get campaignFilterLangValue => 'ՀԱՅ · РУС';

  @override
  String get campaignAudienceCountDemo => '1 482 people';

  @override
  String get campaignSentAtDemoArg => 'May 24 at 11:00';

  @override
  String get campaignAudienceLangDemo => 'РУС · ՀԱՅ';

  @override
  String get campaignDemoBodyHay => 'Your barber misses you';

  @override
  String get campaignDemoBodyRus => 'Мастер соскучился';

  @override
  String get campaignDemoBodyEng => 'Your barber misses you';

  @override
  String get campaignStatusSending => 'Sending';

  @override
  String get campaignAudienceLabel => 'Audience';

  @override
  String get campaignFilterLangAll => 'ALL';

  @override
  String get campaignMinVisitsLabel => 'Min. visits';

  @override
  String get campaignMinBonusLabel => 'Min. bonus';

  @override
  String campaignRecipientsPreview(int count) {
    return 'Recipients: $count';
  }

  @override
  String get campaignSendNowButton => 'Send now';

  @override
  String get campaignConfirmSendTitle => 'Confirm send';

  @override
  String campaignConfirmSendBody(int count) {
    return 'Send to $count recipients?';
  }

  @override
  String get campaignConfirmButton => 'Send';

  @override
  String get campaignCancelButton => 'Cancel';

  @override
  String get campaignDraftSavedSnack => 'Draft saved';

  @override
  String get campaignSentSnack => 'Campaign sent';

  @override
  String get campaignDeleteButton => 'Delete draft';

  @override
  String campaignSentAtInfo(Object dateTime) {
    return 'Sent $dateTime';
  }

  @override
  String get requestFailed => 'The request failed. Please try again.';

  @override
  String get fieldRequired => 'Required field';

  @override
  String get locationCityLabel => 'City';

  @override
  String get invalidHttpsUrl => 'Enter an https:// address';

  @override
  String get locationWeekdays => 'Mon–Fri';

  @override
  String get locationSaturday => 'Saturday';

  @override
  String get locationSunday => 'Sunday';

  @override
  String get invalidWorkingHours => 'Use the format 10:00–21:00';

  @override
  String get locationHasBookings =>
      'This branch has linked appointments. You can deactivate it.';

  @override
  String get saleStorageLabel => 'Altegio storage ID';

  @override
  String get bookingProviderAccessUnavailable =>
      'Appointment changes are currently unavailable in the app. Please contact the salon.';

  @override
  String get bookingRescheduleFailed =>
      'Could not move the booking. Contact the barbershop.';

  @override
  String get campaignMaxVisitsLabel => 'Maximum visits';

  @override
  String get campaignNoRecipients =>
      'There are no recipients who match these filters.';

  @override
  String get campaignStatsHeading => 'Campaign results';

  @override
  String get campaignStatsUnavailable => 'Delivery figures unavailable';

  @override
  String get campaignPushAcceptedBatches =>
      'Push batches accepted by OneSignal';

  @override
  String campaignMatchingClients(int count) {
    return 'Clients matching the filters: $count';
  }

  @override
  String campaignPushAudience(int count) {
    return 'Eligible for the campaign: $count';
  }

  @override
  String get campaignPromoOptInHint =>
      'Customers can turn on Promotional notifications in Profile → Settings → Notifications.';

  @override
  String get campaignAudienceUnavailable =>
      'Could not load the campaign audience.';
}
