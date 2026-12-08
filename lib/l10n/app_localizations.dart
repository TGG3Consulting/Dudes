import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hy.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hy'),
    Locale('ru')
  ];

  /// No description provided for @tabHome.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get tabHome;

  /// No description provided for @tabBooking.
  ///
  /// In ru, this message translates to:
  /// **'Запись'**
  String get tabBooking;

  /// No description provided for @tabShop.
  ///
  /// In ru, this message translates to:
  /// **'Магазин'**
  String get tabShop;

  /// No description provided for @tabBonuses.
  ///
  /// In ru, this message translates to:
  /// **'Бонусы'**
  String get tabBonuses;

  /// No description provided for @tabProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get tabProfile;

  /// No description provided for @ok.
  ///
  /// In ru, this message translates to:
  /// **'ОК'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка...'**
  String get loading;

  /// No description provided for @close.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get close;

  /// No description provided for @back.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get back;

  /// No description provided for @create.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get create;

  /// No description provided for @add.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать'**
  String get edit;

  /// No description provided for @splashTagline.
  ///
  /// In ru, this message translates to:
  /// **'BARBER & SHOP · ЕРЕВАН'**
  String get splashTagline;

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In ru, this message translates to:
  /// **'Запись\nза полминуты'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Body.
  ///
  /// In ru, this message translates to:
  /// **'Выберите услугу, мастера и свободное время. Расписание — прямо из салона, занятое время сразу видно.'**
  String get onboardingSlide1Body;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In ru, this message translates to:
  /// **'Бонусы\nс каждого визита'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Body.
  ///
  /// In ru, this message translates to:
  /// **'Накапливайте баллы при каждом посещении. Чем чаще — тем выше уровень и больше скидка.'**
  String get onboardingSlide2Body;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In ru, this message translates to:
  /// **'Уход\nиз магазина'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Body.
  ///
  /// In ru, this message translates to:
  /// **'Помады, масла и машинки — те же, что в кресле у мастера. Заказ собирают в салоне, оплата на месте.'**
  String get onboardingSlide3Body;

  /// No description provided for @onboardingSkip.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get onboardingSkip;

  /// No description provided for @onboardingButtonNext.
  ///
  /// In ru, this message translates to:
  /// **'ДАЛЕЕ'**
  String get onboardingButtonNext;

  /// No description provided for @onboardingButtonStart.
  ///
  /// In ru, this message translates to:
  /// **'НАЧАТЬ'**
  String get onboardingButtonStart;

  /// No description provided for @loginHeading.
  ///
  /// In ru, this message translates to:
  /// **'С ВОЗВРАЩЕНИЕМ'**
  String get loginHeading;

  /// No description provided for @loginFieldEmail.
  ///
  /// In ru, this message translates to:
  /// **'Email'**
  String get loginFieldEmail;

  /// No description provided for @loginEmailHint.
  ///
  /// In ru, this message translates to:
  /// **'name@mail.com'**
  String get loginEmailHint;

  /// No description provided for @loginEmailError.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректный email'**
  String get loginEmailError;

  /// No description provided for @loginFieldPassword.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get loginFieldPassword;

  /// No description provided for @loginPasswordError.
  ///
  /// In ru, this message translates to:
  /// **'Введите пароль'**
  String get loginPasswordError;

  /// No description provided for @loginForgotPassword.
  ///
  /// In ru, this message translates to:
  /// **'Забыли пароль?'**
  String get loginForgotPassword;

  /// No description provided for @loginButton.
  ///
  /// In ru, this message translates to:
  /// **'ВОЙТИ'**
  String get loginButton;

  /// No description provided for @loginNoAccount.
  ///
  /// In ru, this message translates to:
  /// **'Нет аккаунта?'**
  String get loginNoAccount;

  /// No description provided for @loginRegisterLink.
  ///
  /// In ru, this message translates to:
  /// **'Зарегистрироваться'**
  String get loginRegisterLink;

  /// No description provided for @registerTitle.
  ///
  /// In ru, this message translates to:
  /// **'РЕГИСТРАЦИЯ'**
  String get registerTitle;

  /// No description provided for @registerFieldFullName.
  ///
  /// In ru, this message translates to:
  /// **'Фамилия, имя, отчество'**
  String get registerFieldFullName;

  /// No description provided for @registerFullNameError.
  ///
  /// In ru, this message translates to:
  /// **'Введите ФИО'**
  String get registerFullNameError;

  /// No description provided for @registerFieldEmail.
  ///
  /// In ru, this message translates to:
  /// **'Email'**
  String get registerFieldEmail;

  /// No description provided for @registerEmailError.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректный email'**
  String get registerEmailError;

  /// No description provided for @registerFieldPhone.
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get registerFieldPhone;

  /// No description provided for @registerPhoneError.
  ///
  /// In ru, this message translates to:
  /// **'Введите 8 цифр номера телефона'**
  String get registerPhoneError;

  /// No description provided for @registerFieldAge.
  ///
  /// In ru, this message translates to:
  /// **'Возраст'**
  String get registerFieldAge;

  /// No description provided for @registerFieldPassword.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get registerFieldPassword;

  /// No description provided for @registerPasswordHelper.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 8 знаков, буквы и цифры'**
  String get registerPasswordHelper;

  /// No description provided for @registerPasswordError.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 8 символов'**
  String get registerPasswordError;

  /// No description provided for @registerFieldConfirmPassword.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждение пароля'**
  String get registerFieldConfirmPassword;

  /// No description provided for @registerPasswordMismatchError.
  ///
  /// In ru, this message translates to:
  /// **'Пароли не совпадают'**
  String get registerPasswordMismatchError;

  /// No description provided for @registerTermsConsent.
  ///
  /// In ru, this message translates to:
  /// **'Согласен на обработку данных и уведомления о записи'**
  String get registerTermsConsent;

  /// No description provided for @registerTermsError.
  ///
  /// In ru, this message translates to:
  /// **'Нужно согласие на обработку данных'**
  String get registerTermsError;

  /// No description provided for @registerButton.
  ///
  /// In ru, this message translates to:
  /// **'СОЗДАТЬ АККАУНТ'**
  String get registerButton;

  /// No description provided for @emailVerificationHeading.
  ///
  /// In ru, this message translates to:
  /// **'ПРОВЕРЬТЕ ПОЧТУ'**
  String get emailVerificationHeading;

  /// No description provided for @emailVerificationBody1.
  ///
  /// In ru, this message translates to:
  /// **'Письмо ушло на '**
  String get emailVerificationBody1;

  /// No description provided for @emailVerificationBody2.
  ///
  /// In ru, this message translates to:
  /// **'. Перейдите по ссылке в письме — и аккаунт готов.'**
  String get emailVerificationBody2;

  /// No description provided for @emailVerificationSpamHint.
  ///
  /// In ru, this message translates to:
  /// **'Письма нет? Загляните в «Промоакции» и «Спам» — иногда оно там.'**
  String get emailVerificationSpamHint;

  /// No description provided for @emailVerificationResendCountdown.
  ///
  /// In ru, this message translates to:
  /// **'Отправить повторно через'**
  String get emailVerificationResendCountdown;

  /// No description provided for @emailVerificationResendButton.
  ///
  /// In ru, this message translates to:
  /// **'ОТПРАВИТЬ ПОВТОРНО'**
  String get emailVerificationResendButton;

  /// No description provided for @emailVerificationAlreadyConfirmed.
  ///
  /// In ru, this message translates to:
  /// **'Уже подтвердил — войти'**
  String get emailVerificationAlreadyConfirmed;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In ru, this message translates to:
  /// **'ПАРОЛЬ'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordHeading.
  ///
  /// In ru, this message translates to:
  /// **'ВОССТАНОВИМ\nДОСТУП'**
  String get forgotPasswordHeading;

  /// No description provided for @forgotPasswordBody.
  ///
  /// In ru, this message translates to:
  /// **'Укажите почту, на которую регистрировались. Пришлём ссылку для нового пароля.'**
  String get forgotPasswordBody;

  /// No description provided for @forgotPasswordFieldEmail.
  ///
  /// In ru, this message translates to:
  /// **'Email'**
  String get forgotPasswordFieldEmail;

  /// No description provided for @forgotPasswordEmailHint.
  ///
  /// In ru, this message translates to:
  /// **'name@mail.com'**
  String get forgotPasswordEmailHint;

  /// No description provided for @forgotPasswordEmailError.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректный email'**
  String get forgotPasswordEmailError;

  /// No description provided for @forgotPasswordSendButton.
  ///
  /// In ru, this message translates to:
  /// **'ОТПРАВИТЬ ССЫЛКУ'**
  String get forgotPasswordSendButton;

  /// No description provided for @forgotPasswordSuccessHeading.
  ///
  /// In ru, this message translates to:
  /// **'ПИСЬМО\nОТПРАВЛЕНО'**
  String get forgotPasswordSuccessHeading;

  /// No description provided for @forgotPasswordSuccessBody.
  ///
  /// In ru, this message translates to:
  /// **'Ссылка действует час. Если не пришло — проверьте адрес и попробуйте снова.'**
  String get forgotPasswordSuccessBody;

  /// No description provided for @forgotPasswordBackToLogin.
  ///
  /// In ru, this message translates to:
  /// **'ВЕРНУТЬСЯ КО ВХОДУ'**
  String get forgotPasswordBackToLogin;

  /// No description provided for @forgotPasswordSendAgain.
  ///
  /// In ru, this message translates to:
  /// **'Отправить ещё раз'**
  String get forgotPasswordSendAgain;

  /// No description provided for @defaultTierName.
  ///
  /// In ru, this message translates to:
  /// **'Новичок'**
  String get defaultTierName;

  /// No description provided for @homeLoyaltyCardLabel.
  ///
  /// In ru, this message translates to:
  /// **'БОНУСЫ'**
  String get homeLoyaltyCardLabel;

  /// No description provided for @homeLoyaltyMaxLevel.
  ///
  /// In ru, this message translates to:
  /// **'Максимальный уровень!'**
  String get homeLoyaltyMaxLevel;

  /// No description provided for @homeLoyaltyFirstVisit.
  ///
  /// In ru, this message translates to:
  /// **'Первый визит откроет уровень «Свой»'**
  String get homeLoyaltyFirstVisit;

  /// No description provided for @homeBonusPercent.
  ///
  /// In ru, this message translates to:
  /// **'{percent}% с визита'**
  String homeBonusPercent(Object percent);

  /// No description provided for @homeNearestBookingLabel.
  ///
  /// In ru, this message translates to:
  /// **'БЛИЖАЙШАЯ ЗАПИСЬ'**
  String get homeNearestBookingLabel;

  /// No description provided for @homeBookingDateToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня · {date}'**
  String homeBookingDateToday(Object date);

  /// No description provided for @homeBookingDateTomorrow.
  ///
  /// In ru, this message translates to:
  /// **'Завтра · {date}'**
  String homeBookingDateTomorrow(Object date);

  /// No description provided for @homeBookingDetailsButton.
  ///
  /// In ru, this message translates to:
  /// **'ПОДРОБНЕЕ'**
  String get homeBookingDetailsButton;

  /// No description provided for @homeBookButton.
  ///
  /// In ru, this message translates to:
  /// **'ЗАПИСАТЬСЯ'**
  String get homeBookButton;

  /// No description provided for @homeEmptyBookingHeading.
  ///
  /// In ru, this message translates to:
  /// **'ЗАПИСЕЙ ПОКА НЕТ'**
  String get homeEmptyBookingHeading;

  /// No description provided for @homeEmptyBookingBody.
  ///
  /// In ru, this message translates to:
  /// **'Выберите услугу и мастера —\nзаймёт полминуты'**
  String get homeEmptyBookingBody;

  /// No description provided for @homeShopLinkTitle.
  ///
  /// In ru, this message translates to:
  /// **'Магазин ухода'**
  String get homeShopLinkTitle;

  /// No description provided for @homeShopLinkSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Средства по уходу'**
  String get homeShopLinkSubtitle;

  /// No description provided for @homePromoSectionLabel.
  ///
  /// In ru, this message translates to:
  /// **'АКЦИИ'**
  String get homePromoSectionLabel;

  /// No description provided for @homePromoSeeAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get homePromoSeeAll;

  /// No description provided for @homeServiceFallback.
  ///
  /// In ru, this message translates to:
  /// **'Услуга'**
  String get homeServiceFallback;

  /// No description provided for @locationPickerTitle.
  ///
  /// In ru, this message translates to:
  /// **'САЛОН'**
  String get locationPickerTitle;

  /// No description provided for @locationPickerLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить список салонов'**
  String get locationPickerLoadError;

  /// No description provided for @locationPickerRetryButton.
  ///
  /// In ru, this message translates to:
  /// **'ПОВТОРИТЬ'**
  String get locationPickerRetryButton;

  /// No description provided for @locationPickerDescription.
  ///
  /// In ru, this message translates to:
  /// **'Расписание, мастера и самовывоз заказов — из выбранного салона.'**
  String get locationPickerDescription;

  /// No description provided for @locationPickerSelectedBadge.
  ///
  /// In ru, this message translates to:
  /// **'Выбран'**
  String get locationPickerSelectedBadge;

  /// No description provided for @stepTitleService.
  ///
  /// In ru, this message translates to:
  /// **'УСЛУГА'**
  String get stepTitleService;

  /// No description provided for @stepTitleBarber.
  ///
  /// In ru, this message translates to:
  /// **'МАСТЕР'**
  String get stepTitleBarber;

  /// No description provided for @stepTitleTime.
  ///
  /// In ru, this message translates to:
  /// **'ВРЕМЯ'**
  String get stepTitleTime;

  /// No description provided for @stepTitleReschedule.
  ///
  /// In ru, this message translates to:
  /// **'ИЗМЕНИТЬ ЗАПИСЬ'**
  String get stepTitleReschedule;

  /// No description provided for @stepTitleConfirm.
  ///
  /// In ru, this message translates to:
  /// **'ПРОВЕРЬТЕ ЗАПИСЬ'**
  String get stepTitleConfirm;

  /// No description provided for @barberSelectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выбор барбера'**
  String get barberSelectionTitle;

  /// No description provided for @dateTimePickerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Дата и время'**
  String get dateTimePickerTitle;

  /// No description provided for @bookingConfirmationTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждение записи'**
  String get bookingConfirmationTitle;

  /// No description provided for @bookingCreatedHeading.
  ///
  /// In ru, this message translates to:
  /// **'ЗАПИСЬ\nСОЗДАНА'**
  String get bookingCreatedHeading;

  /// No description provided for @detailLabelWhen.
  ///
  /// In ru, this message translates to:
  /// **'Когда'**
  String get detailLabelWhen;

  /// No description provided for @detailLabelBarber.
  ///
  /// In ru, this message translates to:
  /// **'Мастер'**
  String get detailLabelBarber;

  /// No description provided for @detailLabelService.
  ///
  /// In ru, this message translates to:
  /// **'Услуга'**
  String get detailLabelService;

  /// No description provided for @detailLabelSalon.
  ///
  /// In ru, this message translates to:
  /// **'Салон'**
  String get detailLabelSalon;

  /// No description provided for @detailLabelPayOnSite.
  ///
  /// In ru, this message translates to:
  /// **'К оплате на месте'**
  String get detailLabelPayOnSite;

  /// No description provided for @detailLabelBonusCredit.
  ///
  /// In ru, this message translates to:
  /// **'Начислим бонусов'**
  String get detailLabelBonusCredit;

  /// No description provided for @bookingReminderHint.
  ///
  /// In ru, this message translates to:
  /// **'Напомним за день, за 3 часа и за 30 минут до визита'**
  String get bookingReminderHint;

  /// No description provided for @buttonMyBookings.
  ///
  /// In ru, this message translates to:
  /// **'МОИ ЗАПИСИ'**
  String get buttonMyBookings;

  /// No description provided for @buttonGoHome.
  ///
  /// In ru, this message translates to:
  /// **'На главную'**
  String get buttonGoHome;

  /// No description provided for @myBookingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'МОИ ЗАПИСИ'**
  String get myBookingsTitle;

  /// No description provided for @errorLoadBookings.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить записи'**
  String get errorLoadBookings;

  /// No description provided for @tabUpcoming.
  ///
  /// In ru, this message translates to:
  /// **'Предстоящие'**
  String get tabUpcoming;

  /// No description provided for @tabHistory.
  ///
  /// In ru, this message translates to:
  /// **'История'**
  String get tabHistory;

  /// No description provided for @groupLabelTomorrow.
  ///
  /// In ru, this message translates to:
  /// **'Завтра'**
  String get groupLabelTomorrow;

  /// No description provided for @statusConfirmed.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждена'**
  String get statusConfirmed;

  /// No description provided for @statusCame.
  ///
  /// In ru, this message translates to:
  /// **'Пришёл'**
  String get statusCame;

  /// No description provided for @statusNoShow.
  ///
  /// In ru, this message translates to:
  /// **'Не пришёл'**
  String get statusNoShow;

  /// No description provided for @statusWaiting.
  ///
  /// In ru, this message translates to:
  /// **'Ожидает'**
  String get statusWaiting;

  /// No description provided for @cancelBookingDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Отменить запись?'**
  String get cancelBookingDialogTitle;

  /// No description provided for @cancelBookingDialogBody.
  ///
  /// In ru, this message translates to:
  /// **'Запись на {timeStr} будет отменена.'**
  String cancelBookingDialogBody(Object timeStr);

  /// No description provided for @cancelDialogButtonBack.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get cancelDialogButtonBack;

  /// No description provided for @cancelDialogButtonConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Отменить запись'**
  String get cancelDialogButtonConfirm;

  /// No description provided for @snackbarCancelFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отменить запись'**
  String get snackbarCancelFailed;

  /// No description provided for @snackbarConnectionError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка соединения'**
  String get snackbarConnectionError;

  /// No description provided for @buttonReschedule.
  ///
  /// In ru, this message translates to:
  /// **'Перенести'**
  String get buttonReschedule;

  /// No description provided for @buttonCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get buttonCancel;

  /// No description provided for @modifyUnavailableHint.
  ///
  /// In ru, this message translates to:
  /// **'Изменение недоступно: менее {hours} ч до записи'**
  String modifyUnavailableHint(Object hours);

  /// No description provided for @visitConfirmedWithBonus.
  ///
  /// In ru, this message translates to:
  /// **'Визит подтверждён · {bonus}'**
  String visitConfirmedWithBonus(Object bonus);

  /// No description provided for @noShowNoBonuses.
  ///
  /// In ru, this message translates to:
  /// **'Не пришёл · без бонусов'**
  String get noShowNoBonuses;

  /// No description provided for @emptyBookingsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Записей пока нет'**
  String get emptyBookingsLabel;

  /// No description provided for @newBookingCard.
  ///
  /// In ru, this message translates to:
  /// **'Новая запись'**
  String get newBookingCard;

  /// No description provided for @bookingDetailTitle.
  ///
  /// In ru, this message translates to:
  /// **'ЗАПИСЬ'**
  String get bookingDetailTitle;

  /// No description provided for @errorLoadBooking.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить запись'**
  String get errorLoadBooking;

  /// No description provided for @bookingNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Запись не найдена'**
  String get bookingNotFound;

  /// No description provided for @detailHeaderTomorrow.
  ///
  /// In ru, this message translates to:
  /// **'Завтра · {dateStr}'**
  String detailHeaderTomorrow(Object dateStr);

  /// No description provided for @detailLabelDuration.
  ///
  /// In ru, this message translates to:
  /// **'Длительность'**
  String get detailLabelDuration;

  /// No description provided for @detailDurationValue.
  ///
  /// In ru, this message translates to:
  /// **'45 мин'**
  String get detailDurationValue;

  /// No description provided for @detailLabelPrice.
  ///
  /// In ru, this message translates to:
  /// **'Цена'**
  String get detailLabelPrice;

  /// No description provided for @locationOpenInMaps.
  ///
  /// In ru, this message translates to:
  /// **'Открыть в картах'**
  String get locationOpenInMaps;

  /// No description provided for @buttonRescheduleDetail.
  ///
  /// In ru, this message translates to:
  /// **'ПЕРЕНЕСТИ'**
  String get buttonRescheduleDetail;

  /// No description provided for @buttonCancelBookingDetail.
  ///
  /// In ru, this message translates to:
  /// **'Отменить запись'**
  String get buttonCancelBookingDetail;

  /// No description provided for @bookingCancelDialogBody.
  ///
  /// In ru, this message translates to:
  /// **'{dateStr}, {timeStr}. Время освободится для других клиентов.'**
  String bookingCancelDialogBody(Object dateStr, Object timeStr);

  /// No description provided for @cancelWarning.
  ///
  /// In ru, this message translates to:
  /// **'Отмена позже чем за 2 часа засчитывается как пропуск'**
  String get cancelWarning;

  /// No description provided for @buttonConfirmCancel.
  ///
  /// In ru, this message translates to:
  /// **'ОТМЕНИТЬ ЗАПИСЬ'**
  String get buttonConfirmCancel;

  /// No description provided for @buttonKeepBooking.
  ///
  /// In ru, this message translates to:
  /// **'Оставить'**
  String get buttonKeepBooking;

  /// No description provided for @shopTitle.
  ///
  /// In ru, this message translates to:
  /// **'МАГАЗИН'**
  String get shopTitle;

  /// No description provided for @shopLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить магазин'**
  String get shopLoadError;

  /// No description provided for @shopComingSoon.
  ///
  /// In ru, this message translates to:
  /// **'Товары скоро появятся'**
  String get shopComingSoon;

  /// No description provided for @productsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Товары'**
  String get productsTitle;

  /// No description provided for @productsLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка загрузки товаров'**
  String get productsLoadError;

  /// No description provided for @categoryEmpty.
  ///
  /// In ru, this message translates to:
  /// **'В этой категории пока нет товаров'**
  String get categoryEmpty;

  /// No description provided for @addMoreToCart.
  ///
  /// In ru, this message translates to:
  /// **'+ ЕЩЁ'**
  String get addMoreToCart;

  /// No description provided for @addToCart.
  ///
  /// In ru, this message translates to:
  /// **'В КОРЗИНУ'**
  String get addToCart;

  /// No description provided for @outOfStock.
  ///
  /// In ru, this message translates to:
  /// **'НЕТ В НАЛИЧИИ'**
  String get outOfStock;

  /// No description provided for @productLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить товар'**
  String get productLoadError;

  /// No description provided for @productNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Товар не найден'**
  String get productNotFound;

  /// No description provided for @inStockCount.
  ///
  /// In ru, this message translates to:
  /// **'В наличии: {count} шт.'**
  String inStockCount(Object count);

  /// No description provided for @outOfStockLabel.
  ///
  /// In ru, this message translates to:
  /// **'Нет в наличии'**
  String get outOfStockLabel;

  /// No description provided for @addMoreToCartFull.
  ///
  /// In ru, this message translates to:
  /// **'Добавить ещё'**
  String get addMoreToCartFull;

  /// No description provided for @addToCartFull.
  ///
  /// In ru, this message translates to:
  /// **'В корзину'**
  String get addToCartFull;

  /// No description provided for @cartTitle.
  ///
  /// In ru, this message translates to:
  /// **'Корзина'**
  String get cartTitle;

  /// No description provided for @clearCartDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Очистить корзину?'**
  String get clearCartDialogTitle;

  /// No description provided for @clearCart.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get clearCart;

  /// No description provided for @cartEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Корзина пуста'**
  String get cartEmpty;

  /// No description provided for @goToShop.
  ///
  /// In ru, this message translates to:
  /// **'Перейти в магазин'**
  String get goToShop;

  /// No description provided for @cartTotal.
  ///
  /// In ru, this message translates to:
  /// **'Итого'**
  String get cartTotal;

  /// No description provided for @checkout.
  ///
  /// In ru, this message translates to:
  /// **'Оформить заказ'**
  String get checkout;

  /// No description provided for @checkoutTitle.
  ///
  /// In ru, this message translates to:
  /// **'Оформление заказа'**
  String get checkoutTitle;

  /// No description provided for @yourOrder.
  ///
  /// In ru, this message translates to:
  /// **'Ваш заказ'**
  String get yourOrder;

  /// No description provided for @checkoutTotal.
  ///
  /// In ru, this message translates to:
  /// **'Итого'**
  String get checkoutTotal;

  /// No description provided for @contactDetails.
  ///
  /// In ru, this message translates to:
  /// **'Контактные данные'**
  String get contactDetails;

  /// No description provided for @phoneLabel.
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In ru, this message translates to:
  /// **'+37499000000'**
  String get phoneHint;

  /// No description provided for @phoneValidationError.
  ///
  /// In ru, this message translates to:
  /// **'Введите номер телефона'**
  String get phoneValidationError;

  /// No description provided for @commentLabel.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий (необязательно)'**
  String get commentLabel;

  /// No description provided for @commentHint.
  ///
  /// In ru, this message translates to:
  /// **'Любые пожелания...'**
  String get commentHint;

  /// No description provided for @confirmOrder.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить заказ'**
  String get confirmOrder;

  /// No description provided for @orderErrorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка'**
  String get orderErrorTitle;

  /// No description provided for @orderErrorMessage.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось оформить заказ. Попробуйте ещё раз.'**
  String get orderErrorMessage;

  /// No description provided for @orderAccepted.
  ///
  /// In ru, this message translates to:
  /// **'ЗАКАЗ\nПРИНЯТ'**
  String get orderAccepted;

  /// No description provided for @orderNumber.
  ///
  /// In ru, this message translates to:
  /// **'Номер'**
  String get orderNumber;

  /// No description provided for @orderCollectNotice.
  ///
  /// In ru, this message translates to:
  /// **'Напишем, когда заказ соберут'**
  String get orderCollectNotice;

  /// No description provided for @myOrders.
  ///
  /// In ru, this message translates to:
  /// **'МОИ ЗАКАЗЫ'**
  String get myOrders;

  /// No description provided for @continueShopping.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить покупки'**
  String get continueShopping;

  /// No description provided for @myOrdersTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мои заказы'**
  String get myOrdersTitle;

  /// No description provided for @ordersLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить заказы'**
  String get ordersLoadError;

  /// No description provided for @noOrdersYet.
  ///
  /// In ru, this message translates to:
  /// **'Заказов ещё нет'**
  String get noOrdersYet;

  /// No description provided for @orderTilePrefix.
  ///
  /// In ru, this message translates to:
  /// **'Заказ #'**
  String get orderTilePrefix;

  /// No description provided for @orderDetailTitle.
  ///
  /// In ru, this message translates to:
  /// **'Детали заказа'**
  String get orderDetailTitle;

  /// No description provided for @orderLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить заказ'**
  String get orderLoadError;

  /// No description provided for @orderNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Заказ не найден'**
  String get orderNotFound;

  /// No description provided for @orderDetailPrefix.
  ///
  /// In ru, this message translates to:
  /// **'Заказ #'**
  String get orderDetailPrefix;

  /// No description provided for @orderComposition.
  ///
  /// In ru, this message translates to:
  /// **'Состав заказа'**
  String get orderComposition;

  /// No description provided for @noItems.
  ///
  /// In ru, this message translates to:
  /// **'Нет товаров'**
  String get noItems;

  /// No description provided for @orderDetailTotal.
  ///
  /// In ru, this message translates to:
  /// **'Итого'**
  String get orderDetailTotal;

  /// No description provided for @bonusesTitle.
  ///
  /// In ru, this message translates to:
  /// **'БОНУСЫ'**
  String get bonusesTitle;

  /// No description provided for @bonusesInfoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Бонусы'**
  String get bonusesInfoTitle;

  /// No description provided for @bonusesInfoContent.
  ///
  /// In ru, this message translates to:
  /// **'1 балл = 1 ֏ скидки на стрижку. Бонусы начисляются после подтверждения визита администратором.'**
  String get bonusesInfoContent;

  /// No description provided for @bonusesLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка загрузки'**
  String get bonusesLoadError;

  /// No description provided for @allLevels.
  ///
  /// In ru, this message translates to:
  /// **'Все уровни программы'**
  String get allLevels;

  /// No description provided for @transactionHistory.
  ///
  /// In ru, this message translates to:
  /// **'ИСТОРИЯ ОПЕРАЦИЙ'**
  String get transactionHistory;

  /// No description provided for @transactionHistoryLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить историю'**
  String get transactionHistoryLoadError;

  /// No description provided for @noTransactions.
  ///
  /// In ru, this message translates to:
  /// **'Операций пока нет'**
  String get noTransactions;

  /// No description provided for @noTransactionsHint.
  ///
  /// In ru, this message translates to:
  /// **'Бонусы придут после первого визита —\nкогда администратор его подтвердит'**
  String get noTransactionsHint;

  /// No description provided for @bookAppointment.
  ///
  /// In ru, this message translates to:
  /// **'ЗАПИСАТЬСЯ'**
  String get bookAppointment;

  /// No description provided for @bonusRatePerVisit.
  ///
  /// In ru, this message translates to:
  /// **'% с визита'**
  String get bonusRatePerVisit;

  /// No description provided for @bonusEquivalent.
  ///
  /// In ru, this message translates to:
  /// **'1 балл = 1 ֏ скидки на стрижку'**
  String get bonusEquivalent;

  /// No description provided for @tiersTitle.
  ///
  /// In ru, this message translates to:
  /// **'УРОВНИ'**
  String get tiersTitle;

  /// No description provided for @tiersDescription.
  ///
  /// In ru, this message translates to:
  /// **'Чем больше визитов, тем выше процент возврата. Уровень пересчитывается автоматически.'**
  String get tiersDescription;

  /// No description provided for @tiersLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить уровни'**
  String get tiersLoadError;

  /// No description provided for @tiersInfoNote.
  ///
  /// In ru, this message translates to:
  /// **'1 балл = 1 ֏ скидки на стрижку. Списать можно на кассе, сказав администратору сумму.'**
  String get tiersInfoNote;

  /// No description provided for @thisMonth.
  ///
  /// In ru, this message translates to:
  /// **'в этом месяце'**
  String get thisMonth;

  /// No description provided for @fromFirstVisit.
  ///
  /// In ru, this message translates to:
  /// **'С первого визита'**
  String get fromFirstVisit;

  /// No description provided for @fromVisitsCount.
  ///
  /// In ru, this message translates to:
  /// **'от {count} визитов'**
  String fromVisitsCount(Object count);

  /// No description provided for @yourTierBadge.
  ///
  /// In ru, this message translates to:
  /// **'Ваш'**
  String get yourTierBadge;

  /// No description provided for @profileTitle.
  ///
  /// In ru, this message translates to:
  /// **'ПРОФИЛЬ'**
  String get profileTitle;

  /// No description provided for @bonusesLabel.
  ///
  /// In ru, this message translates to:
  /// **'бонусов'**
  String get bonusesLabel;

  /// No description provided for @myBookingsNavLabel.
  ///
  /// In ru, this message translates to:
  /// **'Мои записи'**
  String get myBookingsNavLabel;

  /// No description provided for @myOrdersNavLabel.
  ///
  /// In ru, this message translates to:
  /// **'Мои заказы'**
  String get myOrdersNavLabel;

  /// No description provided for @ordersReadyBadgeSingular.
  ///
  /// In ru, this message translates to:
  /// **'готов'**
  String get ordersReadyBadgeSingular;

  /// No description provided for @ordersReadyBadgePlural.
  ///
  /// In ru, this message translates to:
  /// **'готовы'**
  String get ordersReadyBadgePlural;

  /// No description provided for @bonusesNavLabel.
  ///
  /// In ru, this message translates to:
  /// **'Бонусы'**
  String get bonusesNavLabel;

  /// No description provided for @salonNavLabel.
  ///
  /// In ru, this message translates to:
  /// **'Салон'**
  String get salonNavLabel;

  /// No description provided for @settingsNavLabel.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsNavLabel;

  /// No description provided for @notificationsNavLabel.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notificationsNavLabel;

  /// No description provided for @adminPanelTitle.
  ///
  /// In ru, this message translates to:
  /// **'Панель администратора'**
  String get adminPanelTitle;

  /// No description provided for @adminPanelSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Видна только роли «Администратор»'**
  String get adminPanelSubtitle;

  /// No description provided for @signOutButton.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта'**
  String get signOutButton;

  /// No description provided for @editProfileTitle.
  ///
  /// In ru, this message translates to:
  /// **'ПРОФИЛЬ'**
  String get editProfileTitle;

  /// No description provided for @fullNameFieldLabel.
  ///
  /// In ru, this message translates to:
  /// **'Фамилия, имя, отчество'**
  String get fullNameFieldLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите ФИО'**
  String get fullNameHint;

  /// No description provided for @ageFieldLabel.
  ///
  /// In ru, this message translates to:
  /// **'Возраст'**
  String get ageFieldLabel;

  /// No description provided for @emailFieldLabel.
  ///
  /// In ru, this message translates to:
  /// **'Email'**
  String get emailFieldLabel;

  /// No description provided for @emailChangeHint.
  ///
  /// In ru, this message translates to:
  /// **'Почту меняет администратор — напишите в салон'**
  String get emailChangeHint;

  /// No description provided for @saveButton.
  ///
  /// In ru, this message translates to:
  /// **'СОХРАНИТЬ'**
  String get saveButton;

  /// No description provided for @changePasswordTitle.
  ///
  /// In ru, this message translates to:
  /// **'ПАРОЛЬ'**
  String get changePasswordTitle;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текущий пароль'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Новый пароль'**
  String get newPasswordLabel;

  /// No description provided for @newPasswordHint.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 8 знаков, буквы и цифры'**
  String get newPasswordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Повторите новый'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordChangeInfoNote.
  ///
  /// In ru, this message translates to:
  /// **'После смены пароля выйдет из аккаунта на других устройствах.'**
  String get passwordChangeInfoNote;

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'НАСТРОЙКИ'**
  String get settingsTitle;

  /// No description provided for @languageSectionHeader.
  ///
  /// In ru, this message translates to:
  /// **'ЯЗЫК'**
  String get languageSectionHeader;

  /// No description provided for @languageArmenian.
  ///
  /// In ru, this message translates to:
  /// **'Армянский'**
  String get languageArmenian;

  /// No description provided for @languageRussian.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In ru, this message translates to:
  /// **'Английский'**
  String get languageEnglish;

  /// No description provided for @languageNotifHint.
  ///
  /// In ru, this message translates to:
  /// **'На этом языке приходят и уведомления'**
  String get languageNotifHint;

  /// No description provided for @themeSectionHeader.
  ///
  /// In ru, this message translates to:
  /// **'ОФОРМЛЕНИЕ'**
  String get themeSectionHeader;

  /// No description provided for @themeLightOption.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get themeLightOption;

  /// No description provided for @themeDarkOption.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get themeDarkOption;

  /// No description provided for @themeSystemOption.
  ///
  /// In ru, this message translates to:
  /// **'Как в системе'**
  String get themeSystemOption;

  /// No description provided for @notificationsSectionHeader.
  ///
  /// In ru, this message translates to:
  /// **'УВЕДОМЛЕНИЯ'**
  String get notificationsSectionHeader;

  /// No description provided for @notifBookingTitle.
  ///
  /// In ru, this message translates to:
  /// **'О записи'**
  String get notifBookingTitle;

  /// No description provided for @notifBookingSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания до визита'**
  String get notifBookingSubtitle;

  /// No description provided for @notifPromoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Рекламные уведомления'**
  String get notifPromoTitle;

  /// No description provided for @notifPromoSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Акции и предложения от Dude’s Barber'**
  String get notifPromoSubtitle;

  /// No description provided for @notifOrdersTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заказы'**
  String get notifOrdersTitle;

  /// No description provided for @notifOrdersSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Смена статуса'**
  String get notifOrdersSubtitle;

  /// No description provided for @notifBonusTitle.
  ///
  /// In ru, this message translates to:
  /// **'Бонусы'**
  String get notifBonusTitle;

  /// No description provided for @notifBonusSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Начисление и сгорание'**
  String get notifBonusSubtitle;

  /// No description provided for @privacyPolicyLink.
  ///
  /// In ru, this message translates to:
  /// **'Политика конфиденциальности'**
  String get privacyPolicyLink;

  /// No description provided for @termsOfUseLink.
  ///
  /// In ru, this message translates to:
  /// **'Условия использования'**
  String get termsOfUseLink;

  /// No description provided for @notificationCenterTitle.
  ///
  /// In ru, this message translates to:
  /// **'УВЕДОМЛЕНИЯ'**
  String get notificationCenterTitle;

  /// No description provided for @markAllReadButton.
  ///
  /// In ru, this message translates to:
  /// **'Прочитать все'**
  String get markAllReadButton;

  /// No description provided for @notificationsLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить уведомления'**
  String get notificationsLoadError;

  /// No description provided for @emptyNotificationsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пустой список'**
  String get emptyNotificationsTitle;

  /// No description provided for @emptyNotificationsBody.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления появятся после\nпервой записи или заказа'**
  String get emptyNotificationsBody;

  /// No description provided for @adminTitle.
  ///
  /// In ru, this message translates to:
  /// **'АДМИНКА'**
  String get adminTitle;

  /// No description provided for @visitsTodayLabel.
  ///
  /// In ru, this message translates to:
  /// **'Визиты сегодня'**
  String get visitsTodayLabel;

  /// No description provided for @newClientsMobAppLabel.
  ///
  /// In ru, this message translates to:
  /// **'Новые клиенты'**
  String get newClientsMobAppLabel;

  /// No description provided for @ordersWaitingLabel.
  ///
  /// In ru, this message translates to:
  /// **'Заказы ждут'**
  String get ordersWaitingLabel;

  /// No description provided for @bonusesThisMonthLabel.
  ///
  /// In ru, this message translates to:
  /// **'Бонусов за месяц'**
  String get bonusesThisMonthLabel;

  /// No description provided for @resolveOrdersButton.
  ///
  /// In ru, this message translates to:
  /// **'Разобрать заказы'**
  String get resolveOrdersButton;

  /// No description provided for @sectionsSectionHeader.
  ///
  /// In ru, this message translates to:
  /// **'РАЗДЕЛЫ'**
  String get sectionsSectionHeader;

  /// No description provided for @navVisitConfirmation.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждение визита'**
  String get navVisitConfirmation;

  /// No description provided for @navClients.
  ///
  /// In ru, this message translates to:
  /// **'Клиенты'**
  String get navClients;

  /// No description provided for @navVisitsHistory.
  ///
  /// In ru, this message translates to:
  /// **'История визитов'**
  String get navVisitsHistory;

  /// No description provided for @navOrders.
  ///
  /// In ru, this message translates to:
  /// **'Заказы'**
  String get navOrders;

  /// No description provided for @navProductsAndCategories.
  ///
  /// In ru, this message translates to:
  /// **'Товары и категории'**
  String get navProductsAndCategories;

  /// No description provided for @navCampaigns.
  ///
  /// In ru, this message translates to:
  /// **'Рассылки'**
  String get navCampaigns;

  /// No description provided for @navBookingReminders.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания о записи'**
  String get navBookingReminders;

  /// No description provided for @navLoyaltyLevels.
  ///
  /// In ru, this message translates to:
  /// **'Уровни лояльности'**
  String get navLoyaltyLevels;

  /// No description provided for @navSalons.
  ///
  /// In ru, this message translates to:
  /// **'Салоны'**
  String get navSalons;

  /// No description provided for @navGeneralSettings.
  ///
  /// In ru, this message translates to:
  /// **'Общие настройки'**
  String get navGeneralSettings;

  /// No description provided for @clientsTitle.
  ///
  /// In ru, this message translates to:
  /// **'КЛИЕНТЫ'**
  String get clientsTitle;

  /// No description provided for @searchHintNamePhoneEmail.
  ///
  /// In ru, this message translates to:
  /// **'Имя, телефон или email'**
  String get searchHintNamePhoneEmail;

  /// No description provided for @clientsNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Клиентов не найдено'**
  String get clientsNotFound;

  /// No description provided for @loadClientsError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить клиентов'**
  String get loadClientsError;

  /// No description provided for @broadcastToFiltered.
  ///
  /// In ru, this message translates to:
  /// **'Рассылка этим {count}'**
  String broadcastToFiltered(Object count);

  /// No description provided for @tierVip.
  ///
  /// In ru, this message translates to:
  /// **'VIP'**
  String get tierVip;

  /// No description provided for @tierHandsome.
  ///
  /// In ru, this message translates to:
  /// **'Красавчик'**
  String get tierHandsome;

  /// No description provided for @tierRegular.
  ///
  /// In ru, this message translates to:
  /// **'Свой'**
  String get tierRegular;

  /// No description provided for @tierNewcomer.
  ///
  /// In ru, this message translates to:
  /// **'Новичок'**
  String get tierNewcomer;

  /// No description provided for @clientTitle.
  ///
  /// In ru, this message translates to:
  /// **'КЛИЕНТ'**
  String get clientTitle;

  /// No description provided for @clientNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Клиент не найден'**
  String get clientNotFound;

  /// No description provided for @clientSinceDate.
  ///
  /// In ru, this message translates to:
  /// **'С {since}'**
  String clientSinceDate(Object since);

  /// No description provided for @tierLevelHeader.
  ///
  /// In ru, this message translates to:
  /// **'УРОВЕНЬ'**
  String get tierLevelHeader;

  /// No description provided for @bonusesHeader.
  ///
  /// In ru, this message translates to:
  /// **'БОНУСЫ'**
  String get bonusesHeader;

  /// No description provided for @totalVisitsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Визитов всего'**
  String get totalVisitsLabel;

  /// No description provided for @tabVisits.
  ///
  /// In ru, this message translates to:
  /// **'Визиты'**
  String get tabVisits;

  /// No description provided for @visitsFromAltegioNote.
  ///
  /// In ru, this message translates to:
  /// **'Данные визитов из Altegio'**
  String get visitsFromAltegioNote;

  /// No description provided for @txTypeAccrual.
  ///
  /// In ru, this message translates to:
  /// **'Начисление'**
  String get txTypeAccrual;

  /// No description provided for @txTypeDeduction.
  ///
  /// In ru, this message translates to:
  /// **'Списание'**
  String get txTypeDeduction;

  /// No description provided for @adjustBonusesButton.
  ///
  /// In ru, this message translates to:
  /// **'Скорректировать бонусы'**
  String get adjustBonusesButton;

  /// No description provided for @clientBonusesTitle.
  ///
  /// In ru, this message translates to:
  /// **'БОНУСЫ КЛИЕНТА'**
  String get clientBonusesTitle;

  /// No description provided for @clientBalanceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Баланс {balance}'**
  String clientBalanceLabel(Object balance);

  /// No description provided for @accrueSegment.
  ///
  /// In ru, this message translates to:
  /// **'Начислить'**
  String get accrueSegment;

  /// No description provided for @deductSegment.
  ///
  /// In ru, this message translates to:
  /// **'Списать'**
  String get deductSegment;

  /// No description provided for @howManyPointsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Сколько баллов'**
  String get howManyPointsLabel;

  /// No description provided for @reasonLabel.
  ///
  /// In ru, this message translates to:
  /// **'Причина · обязательно'**
  String get reasonLabel;

  /// No description provided for @reasonHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: извинения за задержку мастера'**
  String get reasonHint;

  /// No description provided for @reasonVisibilityNote.
  ///
  /// In ru, this message translates to:
  /// **'Видно в истории клиента и в журнале админа'**
  String get reasonVisibilityNote;

  /// No description provided for @invalidAmountError.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректную сумму'**
  String get invalidAmountError;

  /// No description provided for @emptyReasonError.
  ///
  /// In ru, this message translates to:
  /// **'Введите причину'**
  String get emptyReasonError;

  /// No description provided for @wasBalanceLabel.
  ///
  /// In ru, this message translates to:
  /// **'БЫЛО'**
  String get wasBalanceLabel;

  /// No description provided for @willBeBalanceLabel.
  ///
  /// In ru, this message translates to:
  /// **'СТАНЕТ'**
  String get willBeBalanceLabel;

  /// No description provided for @applyButton.
  ///
  /// In ru, this message translates to:
  /// **'Применить'**
  String get applyButton;

  /// No description provided for @visitTitle.
  ///
  /// In ru, this message translates to:
  /// **'ВИЗИТ'**
  String get visitTitle;

  /// No description provided for @todayBookingsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Записи на сегодня'**
  String get todayBookingsLabel;

  /// No description provided for @noBookingsToday.
  ///
  /// In ru, this message translates to:
  /// **'Записей на сегодня нет'**
  String get noBookingsToday;

  /// No description provided for @visitAmountLabel.
  ///
  /// In ru, this message translates to:
  /// **'Сумма визита'**
  String get visitAmountLabel;

  /// No description provided for @deductBonusesLabel.
  ///
  /// In ru, this message translates to:
  /// **'Списать бонусы'**
  String get deductBonusesLabel;

  /// No description provided for @cashToPayLabel.
  ///
  /// In ru, this message translates to:
  /// **'К оплате наличными'**
  String get cashToPayLabel;

  /// No description provided for @confirmVisitButton.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить визит'**
  String get confirmVisitButton;

  /// No description provided for @clientNoShowButton.
  ///
  /// In ru, this message translates to:
  /// **'Клиент не пришёл'**
  String get clientNoShowButton;

  /// No description provided for @visitsTitle.
  ///
  /// In ru, this message translates to:
  /// **'ВИЗИТЫ'**
  String get visitsTitle;

  /// No description provided for @noConfirmedVisits.
  ///
  /// In ru, this message translates to:
  /// **'Нет подтверждённых визитов'**
  String get noConfirmedVisits;

  /// No description provided for @adminOrdersTitle.
  ///
  /// In ru, this message translates to:
  /// **'ЗАКАЗЫ'**
  String get adminOrdersTitle;

  /// No description provided for @orderStatusPending.
  ///
  /// In ru, this message translates to:
  /// **'Ожидает'**
  String get orderStatusPending;

  /// No description provided for @orderStatusConfirmed.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждён'**
  String get orderStatusConfirmed;

  /// No description provided for @orderStatusReady.
  ///
  /// In ru, this message translates to:
  /// **'Готов'**
  String get orderStatusReady;

  /// No description provided for @orderStatusIssued.
  ///
  /// In ru, this message translates to:
  /// **'Выдан'**
  String get orderStatusIssued;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Отменён'**
  String get orderStatusCancelled;

  /// No description provided for @filterLabelPending.
  ///
  /// In ru, this message translates to:
  /// **'Ожидают'**
  String get filterLabelPending;

  /// No description provided for @filterLabelConfirmed.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждены'**
  String get filterLabelConfirmed;

  /// No description provided for @filterLabelReady.
  ///
  /// In ru, this message translates to:
  /// **'Готовы'**
  String get filterLabelReady;

  /// No description provided for @filterLabelIssued.
  ///
  /// In ru, this message translates to:
  /// **'Выданы'**
  String get filterLabelIssued;

  /// No description provided for @filterLabelCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Отменены'**
  String get filterLabelCancelled;

  /// No description provided for @noOrders.
  ///
  /// In ru, this message translates to:
  /// **'Нет заказов'**
  String get noOrders;

  /// No description provided for @confirmOrderButton.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get confirmOrderButton;

  /// No description provided for @openOrderButton.
  ///
  /// In ru, this message translates to:
  /// **'Открыть'**
  String get openOrderButton;

  /// No description provided for @adminOrderDetailTitle.
  ///
  /// In ru, this message translates to:
  /// **'ЗАКАЗ'**
  String get adminOrderDetailTitle;

  /// No description provided for @nextActionConfirmOrder.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить заказ'**
  String get nextActionConfirmOrder;

  /// No description provided for @nextActionReadyForPickup.
  ///
  /// In ru, this message translates to:
  /// **'Готов к выдаче'**
  String get nextActionReadyForPickup;

  /// No description provided for @nextActionIssuedToClient.
  ///
  /// In ru, this message translates to:
  /// **'Выдан клиенту'**
  String get nextActionIssuedToClient;

  /// No description provided for @nextActionAlreadyIssued.
  ///
  /// In ru, this message translates to:
  /// **'Выдан'**
  String get nextActionAlreadyIssued;

  /// No description provided for @cancelOrderDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Отменить заказ?'**
  String get cancelOrderDialogTitle;

  /// No description provided for @cancelOrderDialogContent.
  ///
  /// In ru, this message translates to:
  /// **'Заказ будет отменён.'**
  String get cancelOrderDialogContent;

  /// No description provided for @cancelOrderDialogBack.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get cancelOrderDialogBack;

  /// No description provided for @cancelOrderDialogConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get cancelOrderDialogConfirm;

  /// No description provided for @orderTotalLabel.
  ///
  /// In ru, this message translates to:
  /// **'Итого'**
  String get orderTotalLabel;

  /// No description provided for @paymentLabel.
  ///
  /// In ru, this message translates to:
  /// **'Оплата'**
  String get paymentLabel;

  /// No description provided for @paymentValue.
  ///
  /// In ru, this message translates to:
  /// **'На месте'**
  String get paymentValue;

  /// No description provided for @pickupLabel.
  ///
  /// In ru, this message translates to:
  /// **'Выдача'**
  String get pickupLabel;

  /// No description provided for @createdLabel.
  ///
  /// In ru, this message translates to:
  /// **'Создан'**
  String get createdLabel;

  /// No description provided for @statusSectionHeader.
  ///
  /// In ru, this message translates to:
  /// **'СТАТУС'**
  String get statusSectionHeader;

  /// No description provided for @pushNoteText.
  ///
  /// In ru, this message translates to:
  /// **'На каждое изменение статуса клиенту уходит пуш на его языке.'**
  String get pushNoteText;

  /// No description provided for @cancelOrderButton.
  ///
  /// In ru, this message translates to:
  /// **'Отменить заказ'**
  String get cancelOrderButton;

  /// No description provided for @orderCancelledStatus.
  ///
  /// In ru, this message translates to:
  /// **'Заказ отменён'**
  String get orderCancelledStatus;

  /// No description provided for @orderIssuedStatus.
  ///
  /// In ru, this message translates to:
  /// **'Заказ выдан клиенту'**
  String get orderIssuedStatus;

  /// No description provided for @adminProductsTitle.
  ///
  /// In ru, this message translates to:
  /// **'ТОВАРЫ'**
  String get adminProductsTitle;

  /// No description provided for @categoriesNavLink.
  ///
  /// In ru, this message translates to:
  /// **'Категории'**
  String get categoriesNavLink;

  /// No description provided for @searchByNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по названию'**
  String get searchByNameHint;

  /// No description provided for @filterChipAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get filterChipAll;

  /// No description provided for @syncPromptEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите «Синхронизировать» чтобы загрузить товары из Altegio'**
  String get syncPromptEmpty;

  /// No description provided for @nothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get nothingFound;

  /// No description provided for @noCategoryOption.
  ///
  /// In ru, this message translates to:
  /// **'Без категории'**
  String get noCategoryOption;

  /// No description provided for @productVisibilityHint.
  ///
  /// In ru, this message translates to:
  /// **'Переключатель скрывает/показывает товар в магазине. Категория определяет рубрику в каталоге.'**
  String get productVisibilityHint;

  /// No description provided for @syncInProgress.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация...'**
  String get syncInProgress;

  /// No description provided for @syncFromAltegioButton.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизировать из Altegio'**
  String get syncFromAltegioButton;

  /// No description provided for @syncResultSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Готово: {synced} товаров из {total}'**
  String syncResultSuccess(Object synced, Object total);

  /// No description provided for @syncErrorLabel.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка синхронизации'**
  String get syncErrorLabel;

  /// No description provided for @categoriesTitle.
  ///
  /// In ru, this message translates to:
  /// **'КАТЕГОРИИ'**
  String get categoriesTitle;

  /// No description provided for @noCategoriesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Нет категорий'**
  String get noCategoriesEmpty;

  /// No description provided for @addFirstCategoryButton.
  ///
  /// In ru, this message translates to:
  /// **'Добавить первую'**
  String get addFirstCategoryButton;

  /// No description provided for @reorderHint.
  ///
  /// In ru, this message translates to:
  /// **'Перетащите чтобы изменить порядок в каталоге'**
  String get reorderHint;

  /// No description provided for @cannotDeleteCategoryHasProducts.
  ///
  /// In ru, this message translates to:
  /// **'Нельзя удалить — в категории есть товары'**
  String get cannotDeleteCategoryHasProducts;

  /// No description provided for @deleteCategoryDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить категорию?'**
  String get deleteCategoryDialogTitle;

  /// No description provided for @deleteCategoryName.
  ///
  /// In ru, this message translates to:
  /// **'«{name}» будет удалена без возможности восстановления.'**
  String deleteCategoryName(Object name);

  /// No description provided for @cancelButton.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancelButton;

  /// No description provided for @deleteButton.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get deleteButton;

  /// No description provided for @addCategoryButton.
  ///
  /// In ru, this message translates to:
  /// **'Добавить категорию'**
  String get addCategoryButton;

  /// No description provided for @editCategorySheetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать категорию'**
  String get editCategorySheetTitle;

  /// No description provided for @newCategorySheetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новая категория'**
  String get newCategorySheetTitle;

  /// No description provided for @categoryPhotoLabel.
  ///
  /// In ru, this message translates to:
  /// **'Фото категории (URL)'**
  String get categoryPhotoLabel;

  /// No description provided for @categoryNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get categoryNameLabel;

  /// No description provided for @categoryNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: Средства для укладки'**
  String get categoryNameHint;

  /// No description provided for @emptyNameError.
  ///
  /// In ru, this message translates to:
  /// **'Введите название'**
  String get emptyNameError;

  /// No description provided for @campaignsTitle.
  ///
  /// In ru, this message translates to:
  /// **'РАССЫЛКИ'**
  String get campaignsTitle;

  /// No description provided for @campaignStatusScheduled.
  ///
  /// In ru, this message translates to:
  /// **'Запланирована'**
  String get campaignStatusScheduled;

  /// No description provided for @campaignStatusDraft.
  ///
  /// In ru, this message translates to:
  /// **'Черновик'**
  String get campaignStatusDraft;

  /// No description provided for @campaignStatusSent.
  ///
  /// In ru, this message translates to:
  /// **'Отправлена'**
  String get campaignStatusSent;

  /// No description provided for @campaignStatusError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка'**
  String get campaignStatusError;

  /// No description provided for @campaignStatDelivered.
  ///
  /// In ru, this message translates to:
  /// **'Доставлено'**
  String get campaignStatDelivered;

  /// No description provided for @campaignStatOpened.
  ///
  /// In ru, this message translates to:
  /// **'Открыли'**
  String get campaignStatOpened;

  /// No description provided for @campaignStatBooked.
  ///
  /// In ru, this message translates to:
  /// **'Записались'**
  String get campaignStatBooked;

  /// No description provided for @createCampaignButton.
  ///
  /// In ru, this message translates to:
  /// **'Создать рассылку'**
  String get createCampaignButton;

  /// No description provided for @createCampaignTitle.
  ///
  /// In ru, this message translates to:
  /// **'РАССЫЛКА'**
  String get createCampaignTitle;

  /// No description provided for @campaignInternalNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название для себя'**
  String get campaignInternalNameLabel;

  /// No description provided for @titleFieldLabel.
  ///
  /// In ru, this message translates to:
  /// **'Заголовок'**
  String get titleFieldLabel;

  /// No description provided for @bodyFieldLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текст'**
  String get bodyFieldLabel;

  /// No description provided for @phonePreviewLabel.
  ///
  /// In ru, this message translates to:
  /// **'Как придёт на телефон'**
  String get phonePreviewLabel;

  /// No description provided for @allClientsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Все клиенты'**
  String get allClientsLabel;

  /// No description provided for @filterLangApp.
  ///
  /// In ru, this message translates to:
  /// **'Язык приложения'**
  String get filterLangApp;

  /// No description provided for @filterLoyaltyLevel.
  ///
  /// In ru, this message translates to:
  /// **'Уровень лояльности'**
  String get filterLoyaltyLevel;

  /// No description provided for @filterBonusBalance.
  ///
  /// In ru, this message translates to:
  /// **'Баланс бонусов'**
  String get filterBonusBalance;

  /// No description provided for @filterTotalVisits.
  ///
  /// In ru, this message translates to:
  /// **'Визитов всего'**
  String get filterTotalVisits;

  /// No description provided for @filterAge.
  ///
  /// In ru, this message translates to:
  /// **'Возраст'**
  String get filterAge;

  /// No description provided for @filterInactiveDays.
  ///
  /// In ru, this message translates to:
  /// **'Не приходил дольше'**
  String get filterInactiveDays;

  /// No description provided for @whenLabel.
  ///
  /// In ru, this message translates to:
  /// **'Когда'**
  String get whenLabel;

  /// No description provided for @sendNowOption.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас'**
  String get sendNowOption;

  /// No description provided for @scheduleOption.
  ///
  /// In ru, this message translates to:
  /// **'Запланировать'**
  String get scheduleOption;

  /// No description provided for @scheduleDateLabel.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get scheduleDateLabel;

  /// No description provided for @scheduleTimeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get scheduleTimeLabel;

  /// No description provided for @quietHoursNote.
  ///
  /// In ru, this message translates to:
  /// **'Тихие часы 22:00–10:00 — не беспокоим'**
  String get quietHoursNote;

  /// No description provided for @selectAudienceButton.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать аудиторию'**
  String get selectAudienceButton;

  /// No description provided for @saveDraftButton.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить черновик'**
  String get saveDraftButton;

  /// No description provided for @campaignStatsTitle.
  ///
  /// In ru, this message translates to:
  /// **'РАССЫЛКА'**
  String get campaignStatsTitle;

  /// No description provided for @statSent.
  ///
  /// In ru, this message translates to:
  /// **'Отправлено'**
  String get statSent;

  /// No description provided for @statDelivered.
  ///
  /// In ru, this message translates to:
  /// **'Доставлено'**
  String get statDelivered;

  /// No description provided for @statOpened.
  ///
  /// In ru, this message translates to:
  /// **'Открыли'**
  String get statOpened;

  /// No description provided for @statBooked.
  ///
  /// In ru, this message translates to:
  /// **'Записались'**
  String get statBooked;

  /// No description provided for @audienceAtSendLabel.
  ///
  /// In ru, this message translates to:
  /// **'Аудитория при отправке'**
  String get audienceAtSendLabel;

  /// No description provided for @audienceFilterLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get audienceFilterLanguage;

  /// No description provided for @textsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Тексты'**
  String get textsLabel;

  /// No description provided for @repeatCampaignButton.
  ///
  /// In ru, this message translates to:
  /// **'Повторить рассылку'**
  String get repeatCampaignButton;

  /// No description provided for @remindersTitle.
  ///
  /// In ru, this message translates to:
  /// **'НАПОМИНАНИЯ'**
  String get remindersTitle;

  /// No description provided for @remindersDescriptionNote.
  ///
  /// In ru, this message translates to:
  /// **'Уходят всем, у кого есть предстоящая запись. Порядок — от дальнего к ближнему, он считается сам.'**
  String get remindersDescriptionNote;

  /// No description provided for @reminderDisabledBadge.
  ///
  /// In ru, this message translates to:
  /// **'выкл'**
  String get reminderDisabledBadge;

  /// No description provided for @reminderQuietHoursNote.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание, попавшее в тихие часы, уйдёт в 10:00. Если до визита меньше часа — не уйдёт совсем.'**
  String get reminderQuietHoursNote;

  /// No description provided for @addReminderButton.
  ///
  /// In ru, this message translates to:
  /// **'Добавить напоминание'**
  String get addReminderButton;

  /// No description provided for @reminderFormTitle.
  ///
  /// In ru, this message translates to:
  /// **'НАПОМИНАНИЕ'**
  String get reminderFormTitle;

  /// No description provided for @offsetBeforeBookingLabel.
  ///
  /// In ru, this message translates to:
  /// **'За сколько до записи'**
  String get offsetBeforeBookingLabel;

  /// No description provided for @offsetDaysLabel.
  ///
  /// In ru, this message translates to:
  /// **'Дней'**
  String get offsetDaysLabel;

  /// No description provided for @offsetHoursLabel.
  ///
  /// In ru, this message translates to:
  /// **'Часов'**
  String get offsetHoursLabel;

  /// No description provided for @offsetMinutesLabel.
  ///
  /// In ru, this message translates to:
  /// **'Минут'**
  String get offsetMinutesLabel;

  /// No description provided for @reminderTitleFieldLabel.
  ///
  /// In ru, this message translates to:
  /// **'Заголовок'**
  String get reminderTitleFieldLabel;

  /// No description provided for @reminderBodyFieldLabel.
  ///
  /// In ru, this message translates to:
  /// **'Текст'**
  String get reminderBodyFieldLabel;

  /// No description provided for @reminderPreviewLabel.
  ///
  /// In ru, this message translates to:
  /// **'Как придёт'**
  String get reminderPreviewLabel;

  /// No description provided for @reminderActiveLabel.
  ///
  /// In ru, this message translates to:
  /// **'Активно'**
  String get reminderActiveLabel;

  /// No description provided for @reminderActiveSubLabel.
  ///
  /// In ru, this message translates to:
  /// **'Выключенное не уходит, но сохраняется'**
  String get reminderActiveSubLabel;

  /// No description provided for @saveReminderButton.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get saveReminderButton;

  /// No description provided for @deleteReminderButton.
  ///
  /// In ru, this message translates to:
  /// **'Удалить напоминание'**
  String get deleteReminderButton;

  /// No description provided for @reminderSavedSnackbar.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание сохранено'**
  String get reminderSavedSnackbar;

  /// No description provided for @reminderDeletedSnackbar.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание удалено'**
  String get reminderDeletedSnackbar;

  /// No description provided for @deleteReminderConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить это напоминание?'**
  String get deleteReminderConfirm;

  /// No description provided for @errorGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка'**
  String get errorGeneric;

  /// No description provided for @locationsTitle.
  ///
  /// In ru, this message translates to:
  /// **'САЛОНЫ'**
  String get locationsTitle;

  /// No description provided for @locationActiveStatus.
  ///
  /// In ru, this message translates to:
  /// **'Активен'**
  String get locationActiveStatus;

  /// No description provided for @locationInactiveStatus.
  ///
  /// In ru, this message translates to:
  /// **'Выключен'**
  String get locationInactiveStatus;

  /// No description provided for @altegioIdNotSet.
  ///
  /// In ru, this message translates to:
  /// **'Altegio ID не указан'**
  String get altegioIdNotSet;

  /// No description provided for @addSalonButton.
  ///
  /// In ru, this message translates to:
  /// **'Добавить салон'**
  String get addSalonButton;

  /// No description provided for @locationFormTitle.
  ///
  /// In ru, this message translates to:
  /// **'САЛОН'**
  String get locationFormTitle;

  /// No description provided for @locationFieldName.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get locationFieldName;

  /// No description provided for @locationFieldAddress.
  ///
  /// In ru, this message translates to:
  /// **'Адрес'**
  String get locationFieldAddress;

  /// No description provided for @locationFieldPhone.
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get locationFieldPhone;

  /// No description provided for @altegioIdFieldHint.
  ///
  /// In ru, this message translates to:
  /// **'Из него тянутся услуги, мастера и свободные слоты'**
  String get altegioIdFieldHint;

  /// No description provided for @workingHoursLabel.
  ///
  /// In ru, this message translates to:
  /// **'Часы работы'**
  String get workingHoursLabel;

  /// No description provided for @locationPhotoLabel.
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get locationPhotoLabel;

  /// No description provided for @locationActiveToggle.
  ///
  /// In ru, this message translates to:
  /// **'Активен'**
  String get locationActiveToggle;

  /// No description provided for @saveLocationButton.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get saveLocationButton;

  /// No description provided for @deleteLocationButton.
  ///
  /// In ru, this message translates to:
  /// **'Удалить салон'**
  String get deleteLocationButton;

  /// No description provided for @deleteLocationDialogTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить салон?'**
  String get deleteLocationDialogTitle;

  /// No description provided for @deleteLocationDialogContent.
  ///
  /// In ru, this message translates to:
  /// **'{name}. Записи и заказы останутся в истории, но новые сделать будет нельзя.'**
  String deleteLocationDialogContent(Object name);

  /// No description provided for @cancelDialogButton.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancelDialogButton;

  /// No description provided for @deleteDialogButton.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get deleteDialogButton;

  /// No description provided for @loyaltyTiersAdminTitle.
  ///
  /// In ru, this message translates to:
  /// **'УРОВНИ'**
  String get loyaltyTiersAdminTitle;

  /// No description provided for @loyaltyBonusRuleNote.
  ///
  /// In ru, this message translates to:
  /// **'1 бонусный балл = 1 ֏ скидки на стрижку. Уровень считается по чеку за календарный месяц.'**
  String get loyaltyBonusRuleNote;

  /// No description provided for @loyaltyTierVisitsFrom.
  ///
  /// In ru, this message translates to:
  /// **'от {count} визитов'**
  String loyaltyTierVisitsFrom(Object count);

  /// No description provided for @addLoyaltyTierButton.
  ///
  /// In ru, this message translates to:
  /// **'Добавить уровень'**
  String get addLoyaltyTierButton;

  /// No description provided for @loyaltyTierFormTitle.
  ///
  /// In ru, this message translates to:
  /// **'УРОВЕНЬ'**
  String get loyaltyTierFormTitle;

  /// No description provided for @tierNameThreeLanguagesLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название на трёх языках'**
  String get tierNameThreeLanguagesLabel;

  /// No description provided for @tierNameRussianLabel.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get tierNameRussianLabel;

  /// No description provided for @tierMonthlyThresholdLabel.
  ///
  /// In ru, this message translates to:
  /// **'Минимальный чек за месяц, ֏'**
  String get tierMonthlyThresholdLabel;

  /// No description provided for @tierBonusPercentLabel.
  ///
  /// In ru, this message translates to:
  /// **'Процент начисления'**
  String get tierBonusPercentLabel;

  /// No description provided for @tierActiveLabel.
  ///
  /// In ru, this message translates to:
  /// **'Активен'**
  String get tierActiveLabel;

  /// No description provided for @saveTierButton.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get saveTierButton;

  /// No description provided for @deleteTierButton.
  ///
  /// In ru, this message translates to:
  /// **'Удалить уровень'**
  String get deleteTierButton;

  /// No description provided for @adminSettingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'НАСТРОЙКИ'**
  String get adminSettingsTitle;

  /// No description provided for @settingsSectionBonuses.
  ///
  /// In ru, this message translates to:
  /// **'Бонусы'**
  String get settingsSectionBonuses;

  /// No description provided for @settingsSectionBooking.
  ///
  /// In ru, this message translates to:
  /// **'Запись'**
  String get settingsSectionBooking;

  /// No description provided for @settingsSectionQuietHours.
  ///
  /// In ru, this message translates to:
  /// **'Тихие часы'**
  String get settingsSectionQuietHours;

  /// No description provided for @settingsSectionDocuments.
  ///
  /// In ru, this message translates to:
  /// **'Документы'**
  String get settingsSectionDocuments;

  /// No description provided for @bonusRateLabel.
  ///
  /// In ru, this message translates to:
  /// **'Курс балла'**
  String get bonusRateLabel;

  /// No description provided for @bonusRateValue.
  ///
  /// In ru, this message translates to:
  /// **'1 балл = 1 ֏'**
  String get bonusRateValue;

  /// No description provided for @maxBonusSpendLabel.
  ///
  /// In ru, this message translates to:
  /// **'Максимум от чека'**
  String get maxBonusSpendLabel;

  /// No description provided for @cancelDeadlineLabel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена/перенос не позже чем за'**
  String get cancelDeadlineLabel;

  /// No description provided for @cancelDeadlineUnit.
  ///
  /// In ru, this message translates to:
  /// **'ч'**
  String get cancelDeadlineUnit;

  /// No description provided for @quietHoursPushNote.
  ///
  /// In ru, this message translates to:
  /// **'Пуши сдвигаются на утро'**
  String get quietHoursPushNote;

  /// No description provided for @privacyPolicyNavLabel.
  ///
  /// In ru, this message translates to:
  /// **'Политика конфиденциальности'**
  String get privacyPolicyNavLabel;

  /// No description provided for @termsOfUseNavLabel.
  ///
  /// In ru, this message translates to:
  /// **'Условия использования'**
  String get termsOfUseNavLabel;

  /// No description provided for @bonusProgramRulesNavLabel.
  ///
  /// In ru, this message translates to:
  /// **'Правила бонусной программы'**
  String get bonusProgramRulesNavLabel;

  /// No description provided for @appVersionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Версия приложения'**
  String get appVersionLabel;

  /// No description provided for @altegioConnectedStatus.
  ///
  /// In ru, this message translates to:
  /// **'Altegio подключено'**
  String get altegioConnectedStatus;

  /// No description provided for @pushesWorkingStatus.
  ///
  /// In ru, this message translates to:
  /// **'Пуши работают'**
  String get pushesWorkingStatus;

  /// No description provided for @settingsSavedSnackbar.
  ///
  /// In ru, this message translates to:
  /// **'Настройки сохранены'**
  String get settingsSavedSnackbar;

  /// No description provided for @settingsSaveErrorSnackbar.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка сохранения'**
  String get settingsSaveErrorSnackbar;

  /// No description provided for @saveSettingsButton.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get saveSettingsButton;

  /// No description provided for @adminBadgeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Admin'**
  String get adminBadgeLabel;

  /// No description provided for @defaultClientName.
  ///
  /// In ru, this message translates to:
  /// **'Клиент'**
  String get defaultClientName;

  /// No description provided for @errorWithDetails.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка: {details}'**
  String errorWithDetails(Object details);

  /// No description provided for @underConstruction.
  ///
  /// In ru, this message translates to:
  /// **'В разработке'**
  String get underConstruction;

  /// No description provided for @greetingHello.
  ///
  /// In ru, this message translates to:
  /// **'ПРИВЕТ, {name}'**
  String greetingHello(Object name);

  /// No description provided for @loyaltyProgressText.
  ///
  /// In ru, this message translates to:
  /// **'{visitCount} из {to} визитов до «{tier}»'**
  String loyaltyProgressText(Object visitCount, Object to, Object tier);

  /// No description provided for @promoCard1Title.
  ///
  /// In ru, this message translates to:
  /// **'Борода −20%'**
  String get promoCard1Title;

  /// No description provided for @promoCard1Subtitle.
  ///
  /// In ru, this message translates to:
  /// **'Будни до 15:00'**
  String get promoCard1Subtitle;

  /// No description provided for @promoCard2Title.
  ///
  /// In ru, this message translates to:
  /// **'Помада в подарок'**
  String get promoCard2Title;

  /// No description provided for @promoCard2Subtitle.
  ///
  /// In ru, this message translates to:
  /// **'От 15 000 ֏'**
  String get promoCard2Subtitle;

  /// No description provided for @noSalonSelected.
  ///
  /// In ru, this message translates to:
  /// **'Не выбран'**
  String get noSalonSelected;

  /// No description provided for @selectServiceFirst.
  ///
  /// In ru, this message translates to:
  /// **'Сначала выберите услугу'**
  String get selectServiceFirst;

  /// No description provided for @step1Subtitle.
  ///
  /// In ru, this message translates to:
  /// **'Шаг 1 из 3 · {branchName}'**
  String step1Subtitle(String branchName);

  /// No description provided for @step2SubtitleTemplate.
  ///
  /// In ru, this message translates to:
  /// **'Шаг 2 из 3 · {service}, {duration} мин'**
  String step2SubtitleTemplate(Object service, Object duration);

  /// No description provided for @step3SubtitleTemplate.
  ///
  /// In ru, this message translates to:
  /// **'Шаг 3 из 3 · {staffName}'**
  String step3SubtitleTemplate(Object staffName);

  /// No description provided for @step3SubtitleAnyStaff.
  ///
  /// In ru, this message translates to:
  /// **'Шаг 3 из 3 · Любой мастер'**
  String get step3SubtitleAnyStaff;

  /// No description provided for @anyAvailableStaff.
  ///
  /// In ru, this message translates to:
  /// **'Любой свободный мастер'**
  String get anyAvailableStaff;

  /// No description provided for @anyStaffSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Подберём по времени — обычно быстрее'**
  String get anyStaffSubtitle;

  /// No description provided for @anyStaff.
  ///
  /// In ru, this message translates to:
  /// **'Любой мастер'**
  String get anyStaff;

  /// No description provided for @nextAvailableSlot.
  ///
  /// In ru, this message translates to:
  /// **'Ближайшее окно {slot}'**
  String nextAvailableSlot(Object slot);

  /// No description provided for @slotsLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить время'**
  String get slotsLoadError;

  /// No description provided for @noSlotsForDay.
  ///
  /// In ru, this message translates to:
  /// **'На этот день нет свободного времени'**
  String get noSlotsForDay;

  /// No description provided for @periodMorning.
  ///
  /// In ru, this message translates to:
  /// **'Утро'**
  String get periodMorning;

  /// No description provided for @periodDay.
  ///
  /// In ru, this message translates to:
  /// **'День'**
  String get periodDay;

  /// No description provided for @periodEvening.
  ///
  /// In ru, this message translates to:
  /// **'Вечер'**
  String get periodEvening;

  /// No description provided for @slotAvailable.
  ///
  /// In ru, this message translates to:
  /// **'свободно'**
  String get slotAvailable;

  /// No description provided for @slotOccupied.
  ///
  /// In ru, this message translates to:
  /// **'занято'**
  String get slotOccupied;

  /// No description provided for @bookingStepNextButton.
  ///
  /// In ru, this message translates to:
  /// **'ДАЛЕЕ'**
  String get bookingStepNextButton;

  /// No description provided for @emptyResponse.
  ///
  /// In ru, this message translates to:
  /// **'Пустой ответ'**
  String get emptyResponse;

  /// No description provided for @durationMinutesValue.
  ///
  /// In ru, this message translates to:
  /// **'{count} мин'**
  String durationMinutesValue(Object count);

  /// No description provided for @slotAlreadyTaken.
  ///
  /// In ru, this message translates to:
  /// **'Это время уже занято.\nВыберите другой слот.'**
  String get slotAlreadyTaken;

  /// No description provided for @noFreeStaffForTime.
  ///
  /// In ru, this message translates to:
  /// **'Нет свободных мастеров на это время.\nВыберите другое время.'**
  String get noFreeStaffForTime;

  /// No description provided for @invalidPhoneFormat.
  ///
  /// In ru, this message translates to:
  /// **'Неверный формат номера телефона.\nВведите в формате +374XXXXXXXX.'**
  String get invalidPhoneFormat;

  /// No description provided for @bookingUnavailableForPhone.
  ///
  /// In ru, this message translates to:
  /// **'Бронирование недоступно для этого номера телефона.'**
  String get bookingUnavailableForPhone;

  /// No description provided for @timeOverlap.
  ///
  /// In ru, this message translates to:
  /// **'Выбранное время пересекается с другой записью.\nВыберите другое время.'**
  String get timeOverlap;

  /// No description provided for @authError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка авторизации. Попробуйте позже.'**
  String get authError;

  /// No description provided for @bookingCreateError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось создать запись. Попробуйте ещё раз.'**
  String get bookingCreateError;

  /// No description provided for @bookingFailedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не получилось'**
  String get bookingFailedTitle;

  /// No description provided for @chooseAnotherTime.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать другое время'**
  String get chooseAnotherTime;

  /// No description provided for @understood.
  ///
  /// In ru, this message translates to:
  /// **'Понятно'**
  String get understood;

  /// No description provided for @commentToMasterLabel.
  ///
  /// In ru, this message translates to:
  /// **'КОММЕНТАРИЙ МАСТЕРУ · НЕОБЯЗАТЕЛЬНО'**
  String get commentToMasterLabel;

  /// No description provided for @commentToMasterHint.
  ///
  /// In ru, this message translates to:
  /// **'Например: виски короче, чем в прошлый раз'**
  String get commentToMasterHint;

  /// No description provided for @bonusWillBeEarned.
  ///
  /// In ru, this message translates to:
  /// **'За этот визит начислим'**
  String get bonusWillBeEarned;

  /// No description provided for @bonusEstimateText.
  ///
  /// In ru, this message translates to:
  /// **'+{estimate} бонусов'**
  String bonusEstimateText(Object estimate);

  /// No description provided for @rescheduleNote.
  ///
  /// In ru, this message translates to:
  /// **'Время существующей записи изменится после подтверждения.'**
  String get rescheduleNote;

  /// No description provided for @paymentAndCancelPolicy.
  ///
  /// In ru, this message translates to:
  /// **'Оплата на месте. Отмена — не позже чем за 2 часа до визита.'**
  String get paymentAndCancelPolicy;

  /// No description provided for @editBookingButton.
  ///
  /// In ru, this message translates to:
  /// **'ИЗМЕНИТЬ ЗАПИСЬ'**
  String get editBookingButton;

  /// No description provided for @confirmBookingButton.
  ///
  /// In ru, this message translates to:
  /// **'ПОДТВЕРДИТЬ ЗАПИСЬ'**
  String get confirmBookingButton;

  /// No description provided for @phoneNotInProfile.
  ///
  /// In ru, this message translates to:
  /// **'Телефон не указан в профиле. Добавьте его в Профиле → Редактировать.'**
  String get phoneNotInProfile;

  /// No description provided for @noConnectionError.
  ///
  /// In ru, this message translates to:
  /// **'Нет соединения. Проверьте интернет и попробуйте снова.'**
  String get noConnectionError;

  /// No description provided for @cancelOldBookingError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отменить старую запись. Попробуйте ещё раз.'**
  String get cancelOldBookingError;

  /// No description provided for @oldCancelledNewFailed.
  ///
  /// In ru, this message translates to:
  /// **'Старая запись отменена, но создать новую не удалось...'**
  String get oldCancelledNewFailed;

  /// No description provided for @untilNextTierLabel.
  ///
  /// In ru, this message translates to:
  /// **'ДО {tier} ОСТАЛОСЬ'**
  String untilNextTierLabel(Object tier);

  /// No description provided for @visitsRemainingCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} визитов'**
  String visitsRemainingCount(Object count);

  /// No description provided for @bonusExchangeRateShort.
  ///
  /// In ru, this message translates to:
  /// **'1 балл = 1 ֏ скидки на стрижку'**
  String get bonusExchangeRateShort;

  /// No description provided for @bonusPercentPerVisit.
  ///
  /// In ru, this message translates to:
  /// **'{percent}% с визита'**
  String bonusPercentPerVisit(Object percent);

  /// No description provided for @allLoyaltyLevelsButton.
  ///
  /// In ru, this message translates to:
  /// **'Все уровни программы'**
  String get allLoyaltyLevelsButton;

  /// No description provided for @updateStatusError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка обновления статуса'**
  String get updateStatusError;

  /// No description provided for @bonusesAccruedPushTitle.
  ///
  /// In ru, this message translates to:
  /// **'Бонусы начислены'**
  String get bonusesAccruedPushTitle;

  /// No description provided for @bonusesAccruedPushBody.
  ///
  /// In ru, this message translates to:
  /// **'Вам начислено {amount} бонусов. Причина: {reason}'**
  String bonusesAccruedPushBody(Object amount, Object reason);

  /// No description provided for @bonusesDeductedPushTitle.
  ///
  /// In ru, this message translates to:
  /// **'Бонусы списаны'**
  String get bonusesDeductedPushTitle;

  /// No description provided for @bonusesDeductedPushBody.
  ///
  /// In ru, this message translates to:
  /// **'Списано {amount} бонусов. Причина: {reason}'**
  String bonusesDeductedPushBody(Object amount, Object reason);

  /// No description provided for @visitsCountLabel.
  ///
  /// In ru, this message translates to:
  /// **'Визитов {count}'**
  String visitsCountLabel(Object count);

  /// No description provided for @totalVisitsAmount.
  ///
  /// In ru, this message translates to:
  /// **'на {amount} ֏'**
  String totalVisitsAmount(Object amount);

  /// No description provided for @visitAmountFromAltegio.
  ///
  /// In ru, this message translates to:
  /// **'· из Altegio, можно поправить'**
  String get visitAmountFromAltegio;

  /// No description provided for @availableBonusesForDeduction.
  ///
  /// In ru, this message translates to:
  /// **'Доступно {available} · максимум {max} ֏'**
  String availableBonusesForDeduction(Object available, Object max);

  /// No description provided for @defaultVisitDescription.
  ///
  /// In ru, this message translates to:
  /// **'Визит в барбершоп'**
  String get defaultVisitDescription;

  /// No description provided for @outOfTotal.
  ///
  /// In ru, this message translates to:
  /// **'из {total}'**
  String outOfTotal(Object total);

  /// No description provided for @oldestOrderWaitingDays.
  ///
  /// In ru, this message translates to:
  /// **'Самый старый ждёт {days} дн.'**
  String oldestOrderWaitingDays(Object days);

  /// No description provided for @oldestOrderWaitingHours.
  ///
  /// In ru, this message translates to:
  /// **'Самый старый ждёт {hours} ч'**
  String oldestOrderWaitingHours(Object hours);

  /// No description provided for @justReceived.
  ///
  /// In ru, this message translates to:
  /// **'Только что поступил'**
  String get justReceived;

  /// No description provided for @pendingOrdersAlertText.
  ///
  /// In ru, this message translates to:
  /// **'{count} заказов без подтверждения'**
  String pendingOrdersAlertText(Object count);

  /// No description provided for @productFormTitle.
  ///
  /// In ru, this message translates to:
  /// **'ТОВАР'**
  String get productFormTitle;

  /// No description provided for @productFormPhotosSection.
  ///
  /// In ru, this message translates to:
  /// **'ФОТО'**
  String get productFormPhotosSection;

  /// No description provided for @productFormNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get productFormNameLabel;

  /// No description provided for @productFormDescriptionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Описание'**
  String get productFormDescriptionLabel;

  /// No description provided for @productFormCategoryLabel.
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get productFormCategoryLabel;

  /// No description provided for @productFormPriceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Цена, ֏'**
  String get productFormPriceLabel;

  /// No description provided for @productFormAvailableToggle.
  ///
  /// In ru, this message translates to:
  /// **'В наличии'**
  String get productFormAvailableToggle;

  /// No description provided for @productFormAvailableHint.
  ///
  /// In ru, this message translates to:
  /// **'Выключенный товар виден, но не заказывается'**
  String get productFormAvailableHint;

  /// No description provided for @productFormDeleteButton.
  ///
  /// In ru, this message translates to:
  /// **'Удалить товар'**
  String get productFormDeleteButton;

  /// No description provided for @productPriceStockFormat.
  ///
  /// In ru, this message translates to:
  /// **'{price} ֏ · остаток: {stock}'**
  String productPriceStockFormat(Object price, Object stock);

  /// No description provided for @categoryImageUrlHint.
  ///
  /// In ru, this message translates to:
  /// **'https://...'**
  String get categoryImageUrlHint;

  /// No description provided for @langLabelHy.
  ///
  /// In ru, this message translates to:
  /// **'Հայ'**
  String get langLabelHy;

  /// No description provided for @langLabelRu.
  ///
  /// In ru, this message translates to:
  /// **'Рус'**
  String get langLabelRu;

  /// No description provided for @langLabelEn.
  ///
  /// In ru, this message translates to:
  /// **'Eng'**
  String get langLabelEn;

  /// No description provided for @tierThresholdHint.
  ///
  /// In ru, this message translates to:
  /// **'Между «Свой» (20 000) и VIP (50 000)'**
  String get tierThresholdHint;

  /// No description provided for @tierBonusPreviewPrefix.
  ///
  /// In ru, this message translates to:
  /// **'Стрижка 6 000 ֏ → '**
  String get tierBonusPreviewPrefix;

  /// No description provided for @tierClientsCountHint.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас на уровне {count} клиентов'**
  String tierClientsCountHint(Object count);

  /// No description provided for @tierPercentChangeNote.
  ///
  /// In ru, this message translates to:
  /// **'Изменение процента действует со следующего визита. Уже начисленные баллы не пересчитываются.'**
  String get tierPercentChangeNote;

  /// No description provided for @tierSaveError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка сохранения'**
  String get tierSaveError;

  /// No description provided for @settingsBonusRateReadonlyNote.
  ///
  /// In ru, this message translates to:
  /// **'Справочно, меняется в коде'**
  String get settingsBonusRateReadonlyNote;

  /// No description provided for @settingsMaxSpendSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Сколько можно списать за визит'**
  String get settingsMaxSpendSubtitle;

  /// No description provided for @settingsBurnLabel.
  ///
  /// In ru, this message translates to:
  /// **'Сгорание'**
  String get settingsBurnLabel;

  /// No description provided for @settingsBurnValueFormat.
  ///
  /// In ru, this message translates to:
  /// **'Без визитов {months} мес'**
  String settingsBurnValueFormat(Object months);

  /// No description provided for @settingsBurnMonthsUnit.
  ///
  /// In ru, this message translates to:
  /// **'мес'**
  String get settingsBurnMonthsUnit;

  /// No description provided for @langNameHy.
  ///
  /// In ru, this message translates to:
  /// **'Հայerեн'**
  String get langNameHy;

  /// No description provided for @langNameEn.
  ///
  /// In ru, this message translates to:
  /// **'English'**
  String get langNameEn;

  /// No description provided for @ordersReadyBadge1.
  ///
  /// In ru, this message translates to:
  /// **'1 готов'**
  String get ordersReadyBadge1;

  /// No description provided for @ordersReadyBadgeN.
  ///
  /// In ru, this message translates to:
  /// **'{count} готовы'**
  String ordersReadyBadgeN(Object count);

  /// No description provided for @bookingLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить запись'**
  String get bookingLoadFailed;

  /// No description provided for @bookingCancelFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отменить запись'**
  String get bookingCancelFailed;

  /// No description provided for @rescheduleButton.
  ///
  /// In ru, this message translates to:
  /// **'ПЕРЕНЕСТИ'**
  String get rescheduleButton;

  /// No description provided for @campaignStepIndicator.
  ///
  /// In ru, this message translates to:
  /// **'Шаг {step} из 2'**
  String campaignStepIndicator(Object step);

  /// No description provided for @campaignStep1Header.
  ///
  /// In ru, this message translates to:
  /// **'Шаг 1 из 2 · Текст'**
  String get campaignStep1Header;

  /// No description provided for @campaignNoEngWarning.
  ///
  /// In ru, this message translates to:
  /// **'Без английского рассылка уйдёт только тем, кто использует армянский или русский'**
  String get campaignNoEngWarning;

  /// No description provided for @campaignStep2Header.
  ///
  /// In ru, this message translates to:
  /// **'Шаг 2 из 2 · Аудитория'**
  String get campaignStep2Header;

  /// No description provided for @scheduleCampaignButton.
  ///
  /// In ru, this message translates to:
  /// **'ЗАПЛАНИРОВАТЬ'**
  String get scheduleCampaignButton;

  /// No description provided for @campaignAudienceAtSendLabel.
  ///
  /// In ru, this message translates to:
  /// **'Аудитория при отправке'**
  String get campaignAudienceAtSendLabel;

  /// No description provided for @campaignTextsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Тексты'**
  String get campaignTextsLabel;

  /// No description provided for @locationMissingAltegioIdWarning.
  ///
  /// In ru, this message translates to:
  /// **'У «{name}» не указан Altegio ID — расписание и записи для него не загрузятся.'**
  String locationMissingAltegioIdWarning(Object name);

  /// No description provided for @locationDeleteConfirmContent.
  ///
  /// In ru, this message translates to:
  /// **'{name}. Записи и заказы останутся в истории, но новые сделать будет нельзя.'**
  String locationDeleteConfirmContent(Object name);

  /// No description provided for @locationActiveOrdersWarning.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас {count} активных заказа на самовывоз — сначала закройте их'**
  String locationActiveOrdersWarning(Object count);

  /// No description provided for @clientsFoundText.
  ///
  /// In ru, this message translates to:
  /// **'Найдено {found} из {total}'**
  String clientsFoundText(Object found, Object total);

  /// No description provided for @clearSearchButton.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить'**
  String get clearSearchButton;

  /// No description provided for @sendCampaignToFilteredButton.
  ///
  /// In ru, this message translates to:
  /// **'Рассылка этим {count}'**
  String sendCampaignToFilteredButton(Object count);

  /// No description provided for @okButton.
  ///
  /// In ru, this message translates to:
  /// **'OK'**
  String get okButton;

  /// No description provided for @emptyCartMessage.
  ///
  /// In ru, this message translates to:
  /// **'Корзина пуста'**
  String get emptyCartMessage;

  /// No description provided for @backToShopButton.
  ///
  /// In ru, this message translates to:
  /// **'В магазин'**
  String get backToShopButton;

  /// No description provided for @orderNumberPrefix.
  ///
  /// In ru, this message translates to:
  /// **'Заказ #{id}'**
  String orderNumberPrefix(Object id);

  /// No description provided for @orderStatusUpdateError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка обновления статуса'**
  String get orderStatusUpdateError;

  /// No description provided for @firstNameHintExample.
  ///
  /// In ru, this message translates to:
  /// **'Тигран'**
  String get firstNameHintExample;

  /// No description provided for @orderNoteLabel.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий'**
  String get orderNoteLabel;

  /// No description provided for @pushOrderStatusTitle.
  ///
  /// In ru, this message translates to:
  /// **'Статус заказа обновлён'**
  String get pushOrderStatusTitle;

  /// No description provided for @pushBookingReminderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание о записи'**
  String get pushBookingReminderTitle;

  /// No description provided for @campaignDemoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вернись к своему мастеру'**
  String get campaignDemoTitle;

  /// No description provided for @campaignSentAt.
  ///
  /// In ru, this message translates to:
  /// **'Отправлена {dateTime}'**
  String campaignSentAt(Object dateTime);

  /// No description provided for @failedToLoadServices.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить услуги'**
  String get failedToLoadServices;

  /// No description provided for @bookingBranchUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Онлайн-запись в этот филиал пока недоступна'**
  String get bookingBranchUnavailable;

  /// No description provided for @chooseBookingBranch.
  ///
  /// In ru, this message translates to:
  /// **'Выберите филиал для записи'**
  String get chooseBookingBranch;

  /// No description provided for @resumeBookingPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить незавершённую запись?'**
  String get resumeBookingPrompt;

  /// No description provided for @resumeBooking.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить запись'**
  String get resumeBooking;

  /// No description provided for @startNewBooking.
  ///
  /// In ru, this message translates to:
  /// **'Создать новую'**
  String get startNewBooking;

  /// No description provided for @orderStatusShipped.
  ///
  /// In ru, this message translates to:
  /// **'В пути'**
  String get orderStatusShipped;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In ru, this message translates to:
  /// **'Доставлен'**
  String get orderStatusDelivered;

  /// No description provided for @filterLabelNotVisited.
  ///
  /// In ru, this message translates to:
  /// **'Не приходил'**
  String get filterLabelNotVisited;

  /// No description provided for @filterLabelVisitsFrom.
  ///
  /// In ru, this message translates to:
  /// **'Визитов от'**
  String get filterLabelVisitsFrom;

  /// No description provided for @filterLabelLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get filterLabelLanguage;

  /// No description provided for @filterNotVisitedFor.
  ///
  /// In ru, this message translates to:
  /// **'Не приходил дольше'**
  String get filterNotVisitedFor;

  /// No description provided for @campaignListTitle1.
  ///
  /// In ru, this message translates to:
  /// **'Борода −20% до 15 июня'**
  String get campaignListTitle1;

  /// No description provided for @campaignListDate1.
  ///
  /// In ru, this message translates to:
  /// **'Отправка 6 июня · 11:00'**
  String get campaignListDate1;

  /// No description provided for @campaignListAudience1.
  ///
  /// In ru, this message translates to:
  /// **'Не был 60 дн · Бонусов >500'**
  String get campaignListAudience1;

  /// No description provided for @campaignListTitle2.
  ///
  /// In ru, this message translates to:
  /// **'День рождения — 500 бонусов'**
  String get campaignListTitle2;

  /// No description provided for @campaignListAudience2.
  ///
  /// In ru, this message translates to:
  /// **'Текст есть только на РУС'**
  String get campaignListAudience2;

  /// No description provided for @campaignListDate3.
  ///
  /// In ru, this message translates to:
  /// **'24 мая · 11:00'**
  String get campaignListDate3;

  /// No description provided for @campaignListTitle4.
  ///
  /// In ru, this message translates to:
  /// **'Новая машинка в продаже'**
  String get campaignListTitle4;

  /// No description provided for @campaignListDate4.
  ///
  /// In ru, this message translates to:
  /// **'18 мая · 10:00'**
  String get campaignListDate4;

  /// No description provided for @campaignListAudience4.
  ///
  /// In ru, this message translates to:
  /// **'Не отправлена: пустой текст для ENG у 54 клиентов'**
  String get campaignListAudience4;

  /// No description provided for @failedToLoadBarbers.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить мастеров'**
  String get failedToLoadBarbers;

  /// No description provided for @bonusTypeEarned.
  ///
  /// In ru, this message translates to:
  /// **'Начислено'**
  String get bonusTypeEarned;

  /// No description provided for @bonusTypeRedeemed.
  ///
  /// In ru, this message translates to:
  /// **'Списано'**
  String get bonusTypeRedeemed;

  /// No description provided for @bonusTypeAdjustment.
  ///
  /// In ru, this message translates to:
  /// **'Корректировка'**
  String get bonusTypeAdjustment;

  /// No description provided for @bonusTypeExpired.
  ///
  /// In ru, this message translates to:
  /// **'Сгорело'**
  String get bonusTypeExpired;

  /// No description provided for @bookingStatusConfirmed.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждена'**
  String get bookingStatusConfirmed;

  /// No description provided for @bookingStatusVisited.
  ///
  /// In ru, this message translates to:
  /// **'Пришёл'**
  String get bookingStatusVisited;

  /// No description provided for @bookingStatusNoShow.
  ///
  /// In ru, this message translates to:
  /// **'Не пришёл'**
  String get bookingStatusNoShow;

  /// No description provided for @bookingStatusPending.
  ///
  /// In ru, this message translates to:
  /// **'Ожидает'**
  String get bookingStatusPending;

  /// No description provided for @productsFallbackTitle.
  ///
  /// In ru, this message translates to:
  /// **'Товары'**
  String get productsFallbackTitle;

  /// No description provided for @campaignRecipientsInfo.
  ///
  /// In ru, this message translates to:
  /// **'Получателей: пуши разрешены у 128 из 154'**
  String get campaignRecipientsInfo;

  /// No description provided for @reminderOffset1.
  ///
  /// In ru, this message translates to:
  /// **'За 1 день'**
  String get reminderOffset1;

  /// No description provided for @reminderPreview1.
  ///
  /// In ru, this message translates to:
  /// **'Завтра в 14:30 ждём у Ашота'**
  String get reminderPreview1;

  /// No description provided for @reminderSendsAt1.
  ///
  /// In ru, this message translates to:
  /// **'уйдёт 4 июня в 14:30'**
  String get reminderSendsAt1;

  /// No description provided for @reminderOffset2.
  ///
  /// In ru, this message translates to:
  /// **'За 3 часа'**
  String get reminderOffset2;

  /// No description provided for @reminderSendsAt2.
  ///
  /// In ru, this message translates to:
  /// **'уйдёт 5 июня в 11:30'**
  String get reminderSendsAt2;

  /// No description provided for @reminderOffset3.
  ///
  /// In ru, this message translates to:
  /// **'За 30 минут'**
  String get reminderOffset3;

  /// No description provided for @reminderPreview3.
  ///
  /// In ru, this message translates to:
  /// **'Выходите, Ашот готовит кресло'**
  String get reminderPreview3;

  /// No description provided for @reminderSendsAt3.
  ///
  /// In ru, this message translates to:
  /// **'уйдёт 5 июня в 14:00'**
  String get reminderSendsAt3;

  /// No description provided for @reminderOffset4.
  ///
  /// In ru, this message translates to:
  /// **'За 15 минут'**
  String get reminderOffset4;

  /// No description provided for @reminderPreview4.
  ///
  /// In ru, this message translates to:
  /// **'Мы готовы, ждём вас'**
  String get reminderPreview4;

  /// No description provided for @reminderSendsAt4.
  ///
  /// In ru, this message translates to:
  /// **'выключено'**
  String get reminderSendsAt4;

  /// No description provided for @staffAndDurationFormat.
  ///
  /// In ru, this message translates to:
  /// **'{staff} · {minutes} мин'**
  String staffAndDurationFormat(Object staff, Object minutes);

  /// No description provided for @unitDays.
  ///
  /// In ru, this message translates to:
  /// **'дн'**
  String get unitDays;

  /// No description provided for @unitHours.
  ///
  /// In ru, this message translates to:
  /// **'ч'**
  String get unitHours;

  /// No description provided for @unitMinutes.
  ///
  /// In ru, this message translates to:
  /// **'мин'**
  String get unitMinutes;

  /// No description provided for @reminderSendPreview.
  ///
  /// In ru, this message translates to:
  /// **'Отправить за {offset}'**
  String reminderSendPreview(Object offset);

  /// No description provided for @millionSuffix.
  ///
  /// In ru, this message translates to:
  /// **'М'**
  String get millionSuffix;

  /// No description provided for @thousandSuffix.
  ///
  /// In ru, this message translates to:
  /// **'К'**
  String get thousandSuffix;

  /// No description provided for @workdaysMondayFriday.
  ///
  /// In ru, this message translates to:
  /// **'Пн–Пт'**
  String get workdaysMondayFriday;

  /// No description provided for @workdaySaturday.
  ///
  /// In ru, this message translates to:
  /// **'Сб'**
  String get workdaySaturday;

  /// No description provided for @workdaySunday.
  ///
  /// In ru, this message translates to:
  /// **'Вс'**
  String get workdaySunday;

  /// No description provided for @langTabHay.
  ///
  /// In ru, this message translates to:
  /// **'ՀԱՅ'**
  String get langTabHay;

  /// No description provided for @langTabRus.
  ///
  /// In ru, this message translates to:
  /// **'РУС'**
  String get langTabRus;

  /// No description provided for @langTabEng.
  ///
  /// In ru, this message translates to:
  /// **'ENG'**
  String get langTabEng;

  /// No description provided for @reminderDefaultTitle.
  ///
  /// In ru, this message translates to:
  /// **'Через 30 минут'**
  String get reminderDefaultTitle;

  /// No description provided for @reminderDefaultBody.
  ///
  /// In ru, this message translates to:
  /// **'Выходите, {token} готовит кресло'**
  String reminderDefaultBody(Object token);

  /// No description provided for @reminderNotificationSenderPreview.
  ///
  /// In ru, this message translates to:
  /// **'DUDE\'S  14:00'**
  String get reminderNotificationSenderPreview;

  /// No description provided for @reminderSendExampleLine.
  ///
  /// In ru, this message translates to:
  /// **'Запись 5 июня в 14:30 уйдёт в 14:00'**
  String get reminderSendExampleLine;

  /// No description provided for @reminderPreviewBarberSample.
  ///
  /// In ru, this message translates to:
  /// **'Ашот'**
  String get reminderPreviewBarberSample;

  /// No description provided for @campaignFilterLangValue.
  ///
  /// In ru, this message translates to:
  /// **'ՀԱՅ · РУС'**
  String get campaignFilterLangValue;

  /// No description provided for @campaignAudienceCountDemo.
  ///
  /// In ru, this message translates to:
  /// **'1 482 человека'**
  String get campaignAudienceCountDemo;

  /// No description provided for @campaignSentAtDemoArg.
  ///
  /// In ru, this message translates to:
  /// **'24 мая в 11:00'**
  String get campaignSentAtDemoArg;

  /// No description provided for @campaignAudienceLangDemo.
  ///
  /// In ru, this message translates to:
  /// **'РУС · ՀԱՅ'**
  String get campaignAudienceLangDemo;

  /// No description provided for @campaignDemoBodyHay.
  ///
  /// In ru, this message translates to:
  /// **'Мастер соскучился'**
  String get campaignDemoBodyHay;

  /// No description provided for @campaignDemoBodyRus.
  ///
  /// In ru, this message translates to:
  /// **'Мастер соскучился'**
  String get campaignDemoBodyRus;

  /// No description provided for @campaignDemoBodyEng.
  ///
  /// In ru, this message translates to:
  /// **'Your barber misses you'**
  String get campaignDemoBodyEng;

  /// No description provided for @campaignStatusSending.
  ///
  /// In ru, this message translates to:
  /// **'Отправляется'**
  String get campaignStatusSending;

  /// No description provided for @campaignAudienceLabel.
  ///
  /// In ru, this message translates to:
  /// **'Аудитория'**
  String get campaignAudienceLabel;

  /// No description provided for @campaignFilterLangAll.
  ///
  /// In ru, this message translates to:
  /// **'ВСЕ'**
  String get campaignFilterLangAll;

  /// No description provided for @campaignMinVisitsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Мин. визитов'**
  String get campaignMinVisitsLabel;

  /// No description provided for @campaignMinBonusLabel.
  ///
  /// In ru, this message translates to:
  /// **'Мин. бонусов'**
  String get campaignMinBonusLabel;

  /// No description provided for @campaignRecipientsPreview.
  ///
  /// In ru, this message translates to:
  /// **'Получателей: {count}'**
  String campaignRecipientsPreview(int count);

  /// No description provided for @campaignSendNowButton.
  ///
  /// In ru, this message translates to:
  /// **'Отправить сейчас'**
  String get campaignSendNowButton;

  /// No description provided for @campaignConfirmSendTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить отправку'**
  String get campaignConfirmSendTitle;

  /// No description provided for @campaignConfirmSendBody.
  ///
  /// In ru, this message translates to:
  /// **'Отправить {count} получателям?'**
  String campaignConfirmSendBody(int count);

  /// No description provided for @campaignConfirmButton.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get campaignConfirmButton;

  /// No description provided for @campaignCancelButton.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get campaignCancelButton;

  /// No description provided for @campaignDraftSavedSnack.
  ///
  /// In ru, this message translates to:
  /// **'Черновик сохранён'**
  String get campaignDraftSavedSnack;

  /// No description provided for @campaignSentSnack.
  ///
  /// In ru, this message translates to:
  /// **'Рассылка отправлена'**
  String get campaignSentSnack;

  /// No description provided for @campaignDeleteButton.
  ///
  /// In ru, this message translates to:
  /// **'Удалить черновик'**
  String get campaignDeleteButton;

  /// No description provided for @campaignSentAtInfo.
  ///
  /// In ru, this message translates to:
  /// **'Отправлено {dateTime}'**
  String campaignSentAtInfo(Object dateTime);

  /// No description provided for @requestFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выполнить запрос. Попробуйте ещё раз.'**
  String get requestFailed;

  /// No description provided for @fieldRequired.
  ///
  /// In ru, this message translates to:
  /// **'Обязательное поле'**
  String get fieldRequired;

  /// No description provided for @locationCityLabel.
  ///
  /// In ru, this message translates to:
  /// **'Город'**
  String get locationCityLabel;

  /// No description provided for @invalidHttpsUrl.
  ///
  /// In ru, this message translates to:
  /// **'Введите адрес с https://'**
  String get invalidHttpsUrl;

  /// No description provided for @locationWeekdays.
  ///
  /// In ru, this message translates to:
  /// **'Пн–Пт'**
  String get locationWeekdays;

  /// No description provided for @locationSaturday.
  ///
  /// In ru, this message translates to:
  /// **'Суббота'**
  String get locationSaturday;

  /// No description provided for @locationSunday.
  ///
  /// In ru, this message translates to:
  /// **'Воскресенье'**
  String get locationSunday;

  /// No description provided for @invalidWorkingHours.
  ///
  /// In ru, this message translates to:
  /// **'Укажите часы в формате 10:00–21:00'**
  String get invalidWorkingHours;

  /// No description provided for @locationHasBookings.
  ///
  /// In ru, this message translates to:
  /// **'У филиала есть связанные записи. Его можно выключить.'**
  String get locationHasBookings;

  /// No description provided for @saleStorageLabel.
  ///
  /// In ru, this message translates to:
  /// **'ID склада Altegio'**
  String get saleStorageLabel;

  /// No description provided for @bookingProviderAccessUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Изменение записи через приложение сейчас недоступно. Свяжитесь с салоном.'**
  String get bookingProviderAccessUnavailable;

  /// No description provided for @bookingRescheduleFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось перенести запись. Свяжитесь с салоном.'**
  String get bookingRescheduleFailed;

  /// No description provided for @campaignMaxVisitsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Максимум визитов'**
  String get campaignMaxVisitsLabel;

  /// No description provided for @campaignNoRecipients.
  ///
  /// In ru, this message translates to:
  /// **'Нет получателей, подходящих под эти фильтры.'**
  String get campaignNoRecipients;

  /// No description provided for @campaignStatsHeading.
  ///
  /// In ru, this message translates to:
  /// **'Результаты рассылки'**
  String get campaignStatsHeading;

  /// No description provided for @campaignStatsUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Нет данных об отправке'**
  String get campaignStatsUnavailable;

  /// No description provided for @campaignPushAcceptedBatches.
  ///
  /// In ru, this message translates to:
  /// **'Пакетов уведомлений принято OneSignal'**
  String get campaignPushAcceptedBatches;

  /// No description provided for @campaignMatchingClients.
  ///
  /// In ru, this message translates to:
  /// **'Клиентов по фильтрам: {count}'**
  String campaignMatchingClients(int count);

  /// No description provided for @campaignPushAudience.
  ///
  /// In ru, this message translates to:
  /// **'Получателей рассылки: {count}'**
  String campaignPushAudience(int count);

  /// No description provided for @campaignPromoOptInHint.
  ///
  /// In ru, this message translates to:
  /// **'Клиенты могут включить «Рекламные уведомления» в разделе «Профиль» → «Настройки» → «Уведомления».'**
  String get campaignPromoOptInHint;

  /// No description provided for @campaignAudienceUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить аудиторию рассылки.'**
  String get campaignAudienceUnavailable;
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
      <String>['en', 'hy', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hy':
      return AppLocalizationsHy();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
