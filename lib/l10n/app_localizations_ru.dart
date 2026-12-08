// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get tabHome => 'Главная';

  @override
  String get tabBooking => 'Запись';

  @override
  String get tabShop => 'Магазин';

  @override
  String get tabBonuses => 'Бонусы';

  @override
  String get tabProfile => 'Профиль';

  @override
  String get ok => 'ОК';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get retry => 'Повторить';

  @override
  String get loading => 'Загрузка...';

  @override
  String get close => 'Закрыть';

  @override
  String get back => 'Назад';

  @override
  String get create => 'Создать';

  @override
  String get add => 'Добавить';

  @override
  String get edit => 'Редактировать';

  @override
  String get splashTagline => 'BARBER & SHOP · ЕРЕВАН';

  @override
  String get onboardingSlide1Title => 'Запись\nза полминуты';

  @override
  String get onboardingSlide1Body =>
      'Выберите услугу, мастера и свободное время. Расписание — прямо из салона, занятое время сразу видно.';

  @override
  String get onboardingSlide2Title => 'Бонусы\nс каждого визита';

  @override
  String get onboardingSlide2Body =>
      'Накапливайте баллы при каждом посещении. Чем чаще — тем выше уровень и больше скидка.';

  @override
  String get onboardingSlide3Title => 'Уход\nиз магазина';

  @override
  String get onboardingSlide3Body =>
      'Помады, масла и машинки — те же, что в кресле у мастера. Заказ собирают в салоне, оплата на месте.';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingButtonNext => 'ДАЛЕЕ';

  @override
  String get onboardingButtonStart => 'НАЧАТЬ';

  @override
  String get loginHeading => 'С ВОЗВРАЩЕНИЕМ';

  @override
  String get loginFieldEmail => 'Email';

  @override
  String get loginEmailHint => 'name@mail.com';

  @override
  String get loginEmailError => 'Введите корректный email';

  @override
  String get loginFieldPassword => 'Пароль';

  @override
  String get loginPasswordError => 'Введите пароль';

  @override
  String get loginForgotPassword => 'Забыли пароль?';

  @override
  String get loginButton => 'ВОЙТИ';

  @override
  String get loginNoAccount => 'Нет аккаунта?';

  @override
  String get loginRegisterLink => 'Зарегистрироваться';

  @override
  String get registerTitle => 'РЕГИСТРАЦИЯ';

  @override
  String get registerFieldFullName => 'Фамилия, имя, отчество';

  @override
  String get registerFullNameError => 'Введите ФИО';

  @override
  String get registerFieldEmail => 'Email';

  @override
  String get registerEmailError => 'Введите корректный email';

  @override
  String get registerFieldPhone => 'Телефон';

  @override
  String get registerPhoneError => 'Введите 8 цифр номера телефона';

  @override
  String get registerFieldAge => 'Возраст';

  @override
  String get registerFieldPassword => 'Пароль';

  @override
  String get registerPasswordHelper => 'Минимум 8 знаков, буквы и цифры';

  @override
  String get registerPasswordError => 'Минимум 8 символов';

  @override
  String get registerFieldConfirmPassword => 'Подтверждение пароля';

  @override
  String get registerPasswordMismatchError => 'Пароли не совпадают';

  @override
  String get registerTermsConsent =>
      'Согласен на обработку данных и уведомления о записи';

  @override
  String get registerTermsError => 'Нужно согласие на обработку данных';

  @override
  String get registerButton => 'СОЗДАТЬ АККАУНТ';

  @override
  String get emailVerificationHeading => 'ПРОВЕРЬТЕ ПОЧТУ';

  @override
  String get emailVerificationBody1 => 'Письмо ушло на ';

  @override
  String get emailVerificationBody2 =>
      '. Перейдите по ссылке в письме — и аккаунт готов.';

  @override
  String get emailVerificationSpamHint =>
      'Письма нет? Загляните в «Промоакции» и «Спам» — иногда оно там.';

  @override
  String get emailVerificationResendCountdown => 'Отправить повторно через';

  @override
  String get emailVerificationResendButton => 'ОТПРАВИТЬ ПОВТОРНО';

  @override
  String get emailVerificationAlreadyConfirmed => 'Уже подтвердил — войти';

  @override
  String get forgotPasswordTitle => 'ПАРОЛЬ';

  @override
  String get forgotPasswordHeading => 'ВОССТАНОВИМ\nДОСТУП';

  @override
  String get forgotPasswordBody =>
      'Укажите почту, на которую регистрировались. Пришлём ссылку для нового пароля.';

  @override
  String get forgotPasswordFieldEmail => 'Email';

  @override
  String get forgotPasswordEmailHint => 'name@mail.com';

  @override
  String get forgotPasswordEmailError => 'Введите корректный email';

  @override
  String get forgotPasswordSendButton => 'ОТПРАВИТЬ ССЫЛКУ';

  @override
  String get forgotPasswordSuccessHeading => 'ПИСЬМО\nОТПРАВЛЕНО';

  @override
  String get forgotPasswordSuccessBody =>
      'Ссылка действует час. Если не пришло — проверьте адрес и попробуйте снова.';

  @override
  String get forgotPasswordBackToLogin => 'ВЕРНУТЬСЯ КО ВХОДУ';

  @override
  String get forgotPasswordSendAgain => 'Отправить ещё раз';

  @override
  String get defaultTierName => 'Новичок';

  @override
  String get homeLoyaltyCardLabel => 'БОНУСЫ';

  @override
  String get homeLoyaltyMaxLevel => 'Максимальный уровень!';

  @override
  String get homeLoyaltyFirstVisit => 'Первый визит откроет уровень «Свой»';

  @override
  String homeBonusPercent(Object percent) {
    return '$percent% с визита';
  }

  @override
  String get homeNearestBookingLabel => 'БЛИЖАЙШАЯ ЗАПИСЬ';

  @override
  String homeBookingDateToday(Object date) {
    return 'Сегодня · $date';
  }

  @override
  String homeBookingDateTomorrow(Object date) {
    return 'Завтра · $date';
  }

  @override
  String get homeBookingDetailsButton => 'ПОДРОБНЕЕ';

  @override
  String get homeBookButton => 'ЗАПИСАТЬСЯ';

  @override
  String get homeEmptyBookingHeading => 'ЗАПИСЕЙ ПОКА НЕТ';

  @override
  String get homeEmptyBookingBody =>
      'Выберите услугу и мастера —\nзаймёт полминуты';

  @override
  String get homeShopLinkTitle => 'Магазин ухода';

  @override
  String get homeShopLinkSubtitle => 'Средства по уходу';

  @override
  String get homePromoSectionLabel => 'АКЦИИ';

  @override
  String get homePromoSeeAll => 'Все';

  @override
  String get homeServiceFallback => 'Услуга';

  @override
  String get locationPickerTitle => 'САЛОН';

  @override
  String get locationPickerLoadError => 'Не удалось загрузить список салонов';

  @override
  String get locationPickerRetryButton => 'ПОВТОРИТЬ';

  @override
  String get locationPickerDescription =>
      'Расписание, мастера и самовывоз заказов — из выбранного салона.';

  @override
  String get locationPickerSelectedBadge => 'Выбран';

  @override
  String get stepTitleService => 'УСЛУГА';

  @override
  String get stepTitleBarber => 'МАСТЕР';

  @override
  String get stepTitleTime => 'ВРЕМЯ';

  @override
  String get stepTitleReschedule => 'ИЗМЕНИТЬ ЗАПИСЬ';

  @override
  String get stepTitleConfirm => 'ПРОВЕРЬТЕ ЗАПИСЬ';

  @override
  String get barberSelectionTitle => 'Выбор барбера';

  @override
  String get dateTimePickerTitle => 'Дата и время';

  @override
  String get bookingConfirmationTitle => 'Подтверждение записи';

  @override
  String get bookingCreatedHeading => 'ЗАПИСЬ\nСОЗДАНА';

  @override
  String get detailLabelWhen => 'Когда';

  @override
  String get detailLabelBarber => 'Мастер';

  @override
  String get detailLabelService => 'Услуга';

  @override
  String get detailLabelSalon => 'Салон';

  @override
  String get detailLabelPayOnSite => 'К оплате на месте';

  @override
  String get detailLabelBonusCredit => 'Начислим бонусов';

  @override
  String get bookingReminderHint =>
      'Напомним за день, за 3 часа и за 30 минут до визита';

  @override
  String get buttonMyBookings => 'МОИ ЗАПИСИ';

  @override
  String get buttonGoHome => 'На главную';

  @override
  String get myBookingsTitle => 'МОИ ЗАПИСИ';

  @override
  String get errorLoadBookings => 'Не удалось загрузить записи';

  @override
  String get tabUpcoming => 'Предстоящие';

  @override
  String get tabHistory => 'История';

  @override
  String get groupLabelTomorrow => 'Завтра';

  @override
  String get statusConfirmed => 'Подтверждена';

  @override
  String get statusCame => 'Пришёл';

  @override
  String get statusNoShow => 'Не пришёл';

  @override
  String get statusWaiting => 'Ожидает';

  @override
  String get cancelBookingDialogTitle => 'Отменить запись?';

  @override
  String cancelBookingDialogBody(Object timeStr) {
    return 'Запись на $timeStr будет отменена.';
  }

  @override
  String get cancelDialogButtonBack => 'Назад';

  @override
  String get cancelDialogButtonConfirm => 'Отменить запись';

  @override
  String get snackbarCancelFailed => 'Не удалось отменить запись';

  @override
  String get snackbarConnectionError => 'Ошибка соединения';

  @override
  String get buttonReschedule => 'Перенести';

  @override
  String get buttonCancel => 'Отменить';

  @override
  String modifyUnavailableHint(Object hours) {
    return 'Изменение недоступно: менее $hours ч до записи';
  }

  @override
  String visitConfirmedWithBonus(Object bonus) {
    return 'Визит подтверждён · $bonus';
  }

  @override
  String get noShowNoBonuses => 'Не пришёл · без бонусов';

  @override
  String get emptyBookingsLabel => 'Записей пока нет';

  @override
  String get newBookingCard => 'Новая запись';

  @override
  String get bookingDetailTitle => 'ЗАПИСЬ';

  @override
  String get errorLoadBooking => 'Не удалось загрузить запись';

  @override
  String get bookingNotFound => 'Запись не найдена';

  @override
  String detailHeaderTomorrow(Object dateStr) {
    return 'Завтра · $dateStr';
  }

  @override
  String get detailLabelDuration => 'Длительность';

  @override
  String get detailDurationValue => '45 мин';

  @override
  String get detailLabelPrice => 'Цена';

  @override
  String get locationOpenInMaps => 'Открыть в картах';

  @override
  String get buttonRescheduleDetail => 'ПЕРЕНЕСТИ';

  @override
  String get buttonCancelBookingDetail => 'Отменить запись';

  @override
  String bookingCancelDialogBody(Object dateStr, Object timeStr) {
    return '$dateStr, $timeStr. Время освободится для других клиентов.';
  }

  @override
  String get cancelWarning =>
      'Отмена позже чем за 2 часа засчитывается как пропуск';

  @override
  String get buttonConfirmCancel => 'ОТМЕНИТЬ ЗАПИСЬ';

  @override
  String get buttonKeepBooking => 'Оставить';

  @override
  String get shopTitle => 'МАГАЗИН';

  @override
  String get shopLoadError => 'Не удалось загрузить магазин';

  @override
  String get shopComingSoon => 'Товары скоро появятся';

  @override
  String get productsTitle => 'Товары';

  @override
  String get productsLoadError => 'Ошибка загрузки товаров';

  @override
  String get categoryEmpty => 'В этой категории пока нет товаров';

  @override
  String get addMoreToCart => '+ ЕЩЁ';

  @override
  String get addToCart => 'В КОРЗИНУ';

  @override
  String get outOfStock => 'НЕТ В НАЛИЧИИ';

  @override
  String get productLoadError => 'Не удалось загрузить товар';

  @override
  String get productNotFound => 'Товар не найден';

  @override
  String inStockCount(Object count) {
    return 'В наличии: $count шт.';
  }

  @override
  String get outOfStockLabel => 'Нет в наличии';

  @override
  String get addMoreToCartFull => 'Добавить ещё';

  @override
  String get addToCartFull => 'В корзину';

  @override
  String get cartTitle => 'Корзина';

  @override
  String get clearCartDialogTitle => 'Очистить корзину?';

  @override
  String get clearCart => 'Очистить';

  @override
  String get cartEmpty => 'Корзина пуста';

  @override
  String get goToShop => 'Перейти в магазин';

  @override
  String get cartTotal => 'Итого';

  @override
  String get checkout => 'Оформить заказ';

  @override
  String get checkoutTitle => 'Оформление заказа';

  @override
  String get yourOrder => 'Ваш заказ';

  @override
  String get checkoutTotal => 'Итого';

  @override
  String get contactDetails => 'Контактные данные';

  @override
  String get phoneLabel => 'Телефон';

  @override
  String get phoneHint => '+37499000000';

  @override
  String get phoneValidationError => 'Введите номер телефона';

  @override
  String get commentLabel => 'Комментарий (необязательно)';

  @override
  String get commentHint => 'Любые пожелания...';

  @override
  String get confirmOrder => 'Подтвердить заказ';

  @override
  String get orderErrorTitle => 'Ошибка';

  @override
  String get orderErrorMessage =>
      'Не удалось оформить заказ. Попробуйте ещё раз.';

  @override
  String get orderAccepted => 'ЗАКАЗ\nПРИНЯТ';

  @override
  String get orderNumber => 'Номер';

  @override
  String get orderCollectNotice => 'Напишем, когда заказ соберут';

  @override
  String get myOrders => 'МОИ ЗАКАЗЫ';

  @override
  String get continueShopping => 'Продолжить покупки';

  @override
  String get myOrdersTitle => 'Мои заказы';

  @override
  String get ordersLoadError => 'Не удалось загрузить заказы';

  @override
  String get noOrdersYet => 'Заказов ещё нет';

  @override
  String get orderTilePrefix => 'Заказ #';

  @override
  String get orderDetailTitle => 'Детали заказа';

  @override
  String get orderLoadError => 'Не удалось загрузить заказ';

  @override
  String get orderNotFound => 'Заказ не найден';

  @override
  String get orderDetailPrefix => 'Заказ #';

  @override
  String get orderComposition => 'Состав заказа';

  @override
  String get noItems => 'Нет товаров';

  @override
  String get orderDetailTotal => 'Итого';

  @override
  String get bonusesTitle => 'БОНУСЫ';

  @override
  String get bonusesInfoTitle => 'Бонусы';

  @override
  String get bonusesInfoContent =>
      '1 балл = 1 ֏ скидки на стрижку. Бонусы начисляются после подтверждения визита администратором.';

  @override
  String get bonusesLoadError => 'Ошибка загрузки';

  @override
  String get allLevels => 'Все уровни программы';

  @override
  String get transactionHistory => 'ИСТОРИЯ ОПЕРАЦИЙ';

  @override
  String get transactionHistoryLoadError => 'Не удалось загрузить историю';

  @override
  String get noTransactions => 'Операций пока нет';

  @override
  String get noTransactionsHint =>
      'Бонусы придут после первого визита —\nкогда администратор его подтвердит';

  @override
  String get bookAppointment => 'ЗАПИСАТЬСЯ';

  @override
  String get bonusRatePerVisit => '% с визита';

  @override
  String get bonusEquivalent => '1 балл = 1 ֏ скидки на стрижку';

  @override
  String get tiersTitle => 'УРОВНИ';

  @override
  String get tiersDescription =>
      'Чем больше визитов, тем выше процент возврата. Уровень пересчитывается автоматически.';

  @override
  String get tiersLoadError => 'Не удалось загрузить уровни';

  @override
  String get tiersInfoNote =>
      '1 балл = 1 ֏ скидки на стрижку. Списать можно на кассе, сказав администратору сумму.';

  @override
  String get thisMonth => 'в этом месяце';

  @override
  String get fromFirstVisit => 'С первого визита';

  @override
  String fromVisitsCount(Object count) {
    return 'от $count визитов';
  }

  @override
  String get yourTierBadge => 'Ваш';

  @override
  String get profileTitle => 'ПРОФИЛЬ';

  @override
  String get bonusesLabel => 'бонусов';

  @override
  String get myBookingsNavLabel => 'Мои записи';

  @override
  String get myOrdersNavLabel => 'Мои заказы';

  @override
  String get ordersReadyBadgeSingular => 'готов';

  @override
  String get ordersReadyBadgePlural => 'готовы';

  @override
  String get bonusesNavLabel => 'Бонусы';

  @override
  String get salonNavLabel => 'Салон';

  @override
  String get settingsNavLabel => 'Настройки';

  @override
  String get notificationsNavLabel => 'Уведомления';

  @override
  String get adminPanelTitle => 'Панель администратора';

  @override
  String get adminPanelSubtitle => 'Видна только роли «Администратор»';

  @override
  String get signOutButton => 'Выйти из аккаунта';

  @override
  String get editProfileTitle => 'ПРОФИЛЬ';

  @override
  String get fullNameFieldLabel => 'Фамилия, имя, отчество';

  @override
  String get fullNameHint => 'Введите ФИО';

  @override
  String get ageFieldLabel => 'Возраст';

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get emailChangeHint => 'Почту меняет администратор — напишите в салон';

  @override
  String get saveButton => 'СОХРАНИТЬ';

  @override
  String get changePasswordTitle => 'ПАРОЛЬ';

  @override
  String get currentPasswordLabel => 'Текущий пароль';

  @override
  String get newPasswordLabel => 'Новый пароль';

  @override
  String get newPasswordHint => 'Минимум 8 знаков, буквы и цифры';

  @override
  String get confirmPasswordLabel => 'Повторите новый';

  @override
  String get passwordChangeInfoNote =>
      'После смены пароля выйдет из аккаунта на других устройствах.';

  @override
  String get settingsTitle => 'НАСТРОЙКИ';

  @override
  String get languageSectionHeader => 'ЯЗЫК';

  @override
  String get languageArmenian => 'Армянский';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'Английский';

  @override
  String get languageNotifHint => 'На этом языке приходят и уведомления';

  @override
  String get themeSectionHeader => 'ОФОРМЛЕНИЕ';

  @override
  String get themeLightOption => 'Светлая';

  @override
  String get themeDarkOption => 'Тёмная';

  @override
  String get themeSystemOption => 'Как в системе';

  @override
  String get notificationsSectionHeader => 'УВЕДОМЛЕНИЯ';

  @override
  String get notifBookingTitle => 'О записи';

  @override
  String get notifBookingSubtitle => 'Напоминания до визита';

  @override
  String get notifPromoTitle => 'Рекламные уведомления';

  @override
  String get notifPromoSubtitle => 'Акции и предложения от Dude’s Barber';

  @override
  String get notifOrdersTitle => 'Заказы';

  @override
  String get notifOrdersSubtitle => 'Смена статуса';

  @override
  String get notifBonusTitle => 'Бонусы';

  @override
  String get notifBonusSubtitle => 'Начисление и сгорание';

  @override
  String get privacyPolicyLink => 'Политика конфиденциальности';

  @override
  String get termsOfUseLink => 'Условия использования';

  @override
  String get notificationCenterTitle => 'УВЕДОМЛЕНИЯ';

  @override
  String get markAllReadButton => 'Прочитать все';

  @override
  String get notificationsLoadError => 'Не удалось загрузить уведомления';

  @override
  String get emptyNotificationsTitle => 'Пустой список';

  @override
  String get emptyNotificationsBody =>
      'Уведомления появятся после\nпервой записи или заказа';

  @override
  String get adminTitle => 'АДМИНКА';

  @override
  String get visitsTodayLabel => 'Визиты сегодня';

  @override
  String get newClientsMobAppLabel => 'Новые клиенты';

  @override
  String get ordersWaitingLabel => 'Заказы ждут';

  @override
  String get bonusesThisMonthLabel => 'Бонусов за месяц';

  @override
  String get resolveOrdersButton => 'Разобрать заказы';

  @override
  String get sectionsSectionHeader => 'РАЗДЕЛЫ';

  @override
  String get navVisitConfirmation => 'Подтверждение визита';

  @override
  String get navClients => 'Клиенты';

  @override
  String get navVisitsHistory => 'История визитов';

  @override
  String get navOrders => 'Заказы';

  @override
  String get navProductsAndCategories => 'Товары и категории';

  @override
  String get navCampaigns => 'Рассылки';

  @override
  String get navBookingReminders => 'Напоминания о записи';

  @override
  String get navLoyaltyLevels => 'Уровни лояльности';

  @override
  String get navSalons => 'Салоны';

  @override
  String get navGeneralSettings => 'Общие настройки';

  @override
  String get clientsTitle => 'КЛИЕНТЫ';

  @override
  String get searchHintNamePhoneEmail => 'Имя, телефон или email';

  @override
  String get clientsNotFound => 'Клиентов не найдено';

  @override
  String get loadClientsError => 'Не удалось загрузить клиентов';

  @override
  String broadcastToFiltered(Object count) {
    return 'Рассылка этим $count';
  }

  @override
  String get tierVip => 'VIP';

  @override
  String get tierHandsome => 'Красавчик';

  @override
  String get tierRegular => 'Свой';

  @override
  String get tierNewcomer => 'Новичок';

  @override
  String get clientTitle => 'КЛИЕНТ';

  @override
  String get clientNotFound => 'Клиент не найден';

  @override
  String clientSinceDate(Object since) {
    return 'С $since';
  }

  @override
  String get tierLevelHeader => 'УРОВЕНЬ';

  @override
  String get bonusesHeader => 'БОНУСЫ';

  @override
  String get totalVisitsLabel => 'Визитов всего';

  @override
  String get tabVisits => 'Визиты';

  @override
  String get visitsFromAltegioNote => 'Данные визитов из Altegio';

  @override
  String get txTypeAccrual => 'Начисление';

  @override
  String get txTypeDeduction => 'Списание';

  @override
  String get adjustBonusesButton => 'Скорректировать бонусы';

  @override
  String get clientBonusesTitle => 'БОНУСЫ КЛИЕНТА';

  @override
  String clientBalanceLabel(Object balance) {
    return 'Баланс $balance';
  }

  @override
  String get accrueSegment => 'Начислить';

  @override
  String get deductSegment => 'Списать';

  @override
  String get howManyPointsLabel => 'Сколько баллов';

  @override
  String get reasonLabel => 'Причина · обязательно';

  @override
  String get reasonHint => 'Например: извинения за задержку мастера';

  @override
  String get reasonVisibilityNote =>
      'Видно в истории клиента и в журнале админа';

  @override
  String get invalidAmountError => 'Введите корректную сумму';

  @override
  String get emptyReasonError => 'Введите причину';

  @override
  String get wasBalanceLabel => 'БЫЛО';

  @override
  String get willBeBalanceLabel => 'СТАНЕТ';

  @override
  String get applyButton => 'Применить';

  @override
  String get visitTitle => 'ВИЗИТ';

  @override
  String get todayBookingsLabel => 'Записи на сегодня';

  @override
  String get noBookingsToday => 'Записей на сегодня нет';

  @override
  String get visitAmountLabel => 'Сумма визита';

  @override
  String get deductBonusesLabel => 'Списать бонусы';

  @override
  String get cashToPayLabel => 'К оплате наличными';

  @override
  String get confirmVisitButton => 'Подтвердить визит';

  @override
  String get clientNoShowButton => 'Клиент не пришёл';

  @override
  String get visitsTitle => 'ВИЗИТЫ';

  @override
  String get noConfirmedVisits => 'Нет подтверждённых визитов';

  @override
  String get adminOrdersTitle => 'ЗАКАЗЫ';

  @override
  String get orderStatusPending => 'Ожидает';

  @override
  String get orderStatusConfirmed => 'Подтверждён';

  @override
  String get orderStatusReady => 'Готов';

  @override
  String get orderStatusIssued => 'Выдан';

  @override
  String get orderStatusCancelled => 'Отменён';

  @override
  String get filterLabelPending => 'Ожидают';

  @override
  String get filterLabelConfirmed => 'Подтверждены';

  @override
  String get filterLabelReady => 'Готовы';

  @override
  String get filterLabelIssued => 'Выданы';

  @override
  String get filterLabelCancelled => 'Отменены';

  @override
  String get noOrders => 'Нет заказов';

  @override
  String get confirmOrderButton => 'Подтвердить';

  @override
  String get openOrderButton => 'Открыть';

  @override
  String get adminOrderDetailTitle => 'ЗАКАЗ';

  @override
  String get nextActionConfirmOrder => 'Подтвердить заказ';

  @override
  String get nextActionReadyForPickup => 'Готов к выдаче';

  @override
  String get nextActionIssuedToClient => 'Выдан клиенту';

  @override
  String get nextActionAlreadyIssued => 'Выдан';

  @override
  String get cancelOrderDialogTitle => 'Отменить заказ?';

  @override
  String get cancelOrderDialogContent => 'Заказ будет отменён.';

  @override
  String get cancelOrderDialogBack => 'Назад';

  @override
  String get cancelOrderDialogConfirm => 'Отменить';

  @override
  String get orderTotalLabel => 'Итого';

  @override
  String get paymentLabel => 'Оплата';

  @override
  String get paymentValue => 'На месте';

  @override
  String get pickupLabel => 'Выдача';

  @override
  String get createdLabel => 'Создан';

  @override
  String get statusSectionHeader => 'СТАТУС';

  @override
  String get pushNoteText =>
      'На каждое изменение статуса клиенту уходит пуш на его языке.';

  @override
  String get cancelOrderButton => 'Отменить заказ';

  @override
  String get orderCancelledStatus => 'Заказ отменён';

  @override
  String get orderIssuedStatus => 'Заказ выдан клиенту';

  @override
  String get adminProductsTitle => 'ТОВАРЫ';

  @override
  String get categoriesNavLink => 'Категории';

  @override
  String get searchByNameHint => 'Поиск по названию';

  @override
  String get filterChipAll => 'Все';

  @override
  String get syncPromptEmpty =>
      'Нажмите «Синхронизировать» чтобы загрузить товары из Altegio';

  @override
  String get nothingFound => 'Ничего не найдено';

  @override
  String get noCategoryOption => 'Без категории';

  @override
  String get productVisibilityHint =>
      'Переключатель скрывает/показывает товар в магазине. Категория определяет рубрику в каталоге.';

  @override
  String get syncInProgress => 'Синхронизация...';

  @override
  String get syncFromAltegioButton => 'Синхронизировать из Altegio';

  @override
  String syncResultSuccess(Object synced, Object total) {
    return 'Готово: $synced товаров из $total';
  }

  @override
  String get syncErrorLabel => 'Ошибка синхронизации';

  @override
  String get categoriesTitle => 'КАТЕГОРИИ';

  @override
  String get noCategoriesEmpty => 'Нет категорий';

  @override
  String get addFirstCategoryButton => 'Добавить первую';

  @override
  String get reorderHint => 'Перетащите чтобы изменить порядок в каталоге';

  @override
  String get cannotDeleteCategoryHasProducts =>
      'Нельзя удалить — в категории есть товары';

  @override
  String get deleteCategoryDialogTitle => 'Удалить категорию?';

  @override
  String deleteCategoryName(Object name) {
    return '«$name» будет удалена без возможности восстановления.';
  }

  @override
  String get cancelButton => 'Отмена';

  @override
  String get deleteButton => 'Удалить';

  @override
  String get addCategoryButton => 'Добавить категорию';

  @override
  String get editCategorySheetTitle => 'Редактировать категорию';

  @override
  String get newCategorySheetTitle => 'Новая категория';

  @override
  String get categoryPhotoLabel => 'Фото категории (URL)';

  @override
  String get categoryNameLabel => 'Название';

  @override
  String get categoryNameHint => 'Например: Средства для укладки';

  @override
  String get emptyNameError => 'Введите название';

  @override
  String get campaignsTitle => 'РАССЫЛКИ';

  @override
  String get campaignStatusScheduled => 'Запланирована';

  @override
  String get campaignStatusDraft => 'Черновик';

  @override
  String get campaignStatusSent => 'Отправлена';

  @override
  String get campaignStatusError => 'Ошибка';

  @override
  String get campaignStatDelivered => 'Доставлено';

  @override
  String get campaignStatOpened => 'Открыли';

  @override
  String get campaignStatBooked => 'Записались';

  @override
  String get createCampaignButton => 'Создать рассылку';

  @override
  String get createCampaignTitle => 'РАССЫЛКА';

  @override
  String get campaignInternalNameLabel => 'Название для себя';

  @override
  String get titleFieldLabel => 'Заголовок';

  @override
  String get bodyFieldLabel => 'Текст';

  @override
  String get phonePreviewLabel => 'Как придёт на телефон';

  @override
  String get allClientsLabel => 'Все клиенты';

  @override
  String get filterLangApp => 'Язык приложения';

  @override
  String get filterLoyaltyLevel => 'Уровень лояльности';

  @override
  String get filterBonusBalance => 'Баланс бонусов';

  @override
  String get filterTotalVisits => 'Визитов всего';

  @override
  String get filterAge => 'Возраст';

  @override
  String get filterInactiveDays => 'Не приходил дольше';

  @override
  String get whenLabel => 'Когда';

  @override
  String get sendNowOption => 'Сейчас';

  @override
  String get scheduleOption => 'Запланировать';

  @override
  String get scheduleDateLabel => 'Дата';

  @override
  String get scheduleTimeLabel => 'Время';

  @override
  String get quietHoursNote => 'Тихие часы 22:00–10:00 — не беспокоим';

  @override
  String get selectAudienceButton => 'Выбрать аудиторию';

  @override
  String get saveDraftButton => 'Сохранить черновик';

  @override
  String get campaignStatsTitle => 'РАССЫЛКА';

  @override
  String get statSent => 'Отправлено';

  @override
  String get statDelivered => 'Доставлено';

  @override
  String get statOpened => 'Открыли';

  @override
  String get statBooked => 'Записались';

  @override
  String get audienceAtSendLabel => 'Аудитория при отправке';

  @override
  String get audienceFilterLanguage => 'Язык';

  @override
  String get textsLabel => 'Тексты';

  @override
  String get repeatCampaignButton => 'Повторить рассылку';

  @override
  String get remindersTitle => 'НАПОМИНАНИЯ';

  @override
  String get remindersDescriptionNote =>
      'Уходят всем, у кого есть предстоящая запись. Порядок — от дальнего к ближнему, он считается сам.';

  @override
  String get reminderDisabledBadge => 'выкл';

  @override
  String get reminderQuietHoursNote =>
      'Напоминание, попавшее в тихие часы, уйдёт в 10:00. Если до визита меньше часа — не уйдёт совсем.';

  @override
  String get addReminderButton => 'Добавить напоминание';

  @override
  String get reminderFormTitle => 'НАПОМИНАНИЕ';

  @override
  String get offsetBeforeBookingLabel => 'За сколько до записи';

  @override
  String get offsetDaysLabel => 'Дней';

  @override
  String get offsetHoursLabel => 'Часов';

  @override
  String get offsetMinutesLabel => 'Минут';

  @override
  String get reminderTitleFieldLabel => 'Заголовок';

  @override
  String get reminderBodyFieldLabel => 'Текст';

  @override
  String get reminderPreviewLabel => 'Как придёт';

  @override
  String get reminderActiveLabel => 'Активно';

  @override
  String get reminderActiveSubLabel => 'Выключенное не уходит, но сохраняется';

  @override
  String get saveReminderButton => 'Сохранить';

  @override
  String get deleteReminderButton => 'Удалить напоминание';

  @override
  String get reminderSavedSnackbar => 'Напоминание сохранено';

  @override
  String get reminderDeletedSnackbar => 'Напоминание удалено';

  @override
  String get deleteReminderConfirm => 'Удалить это напоминание?';

  @override
  String get errorGeneric => 'Ошибка';

  @override
  String get locationsTitle => 'САЛОНЫ';

  @override
  String get locationActiveStatus => 'Активен';

  @override
  String get locationInactiveStatus => 'Выключен';

  @override
  String get altegioIdNotSet => 'Altegio ID не указан';

  @override
  String get addSalonButton => 'Добавить салон';

  @override
  String get locationFormTitle => 'САЛОН';

  @override
  String get locationFieldName => 'Название';

  @override
  String get locationFieldAddress => 'Адрес';

  @override
  String get locationFieldPhone => 'Телефон';

  @override
  String get altegioIdFieldHint =>
      'Из него тянутся услуги, мастера и свободные слоты';

  @override
  String get workingHoursLabel => 'Часы работы';

  @override
  String get locationPhotoLabel => 'Фото';

  @override
  String get locationActiveToggle => 'Активен';

  @override
  String get saveLocationButton => 'Сохранить';

  @override
  String get deleteLocationButton => 'Удалить салон';

  @override
  String get deleteLocationDialogTitle => 'Удалить салон?';

  @override
  String deleteLocationDialogContent(Object name) {
    return '$name. Записи и заказы останутся в истории, но новые сделать будет нельзя.';
  }

  @override
  String get cancelDialogButton => 'Отмена';

  @override
  String get deleteDialogButton => 'Удалить';

  @override
  String get loyaltyTiersAdminTitle => 'УРОВНИ';

  @override
  String get loyaltyBonusRuleNote =>
      '1 бонусный балл = 1 ֏ скидки на стрижку. Уровень считается по чеку за календарный месяц.';

  @override
  String loyaltyTierVisitsFrom(Object count) {
    return 'от $count визитов';
  }

  @override
  String get addLoyaltyTierButton => 'Добавить уровень';

  @override
  String get loyaltyTierFormTitle => 'УРОВЕНЬ';

  @override
  String get tierNameThreeLanguagesLabel => 'Название на трёх языках';

  @override
  String get tierNameRussianLabel => 'Русский';

  @override
  String get tierMonthlyThresholdLabel => 'Минимальный чек за месяц, ֏';

  @override
  String get tierBonusPercentLabel => 'Процент начисления';

  @override
  String get tierActiveLabel => 'Активен';

  @override
  String get saveTierButton => 'Сохранить';

  @override
  String get deleteTierButton => 'Удалить уровень';

  @override
  String get adminSettingsTitle => 'НАСТРОЙКИ';

  @override
  String get settingsSectionBonuses => 'Бонусы';

  @override
  String get settingsSectionBooking => 'Запись';

  @override
  String get settingsSectionQuietHours => 'Тихие часы';

  @override
  String get settingsSectionDocuments => 'Документы';

  @override
  String get bonusRateLabel => 'Курс балла';

  @override
  String get bonusRateValue => '1 балл = 1 ֏';

  @override
  String get maxBonusSpendLabel => 'Максимум от чека';

  @override
  String get cancelDeadlineLabel => 'Отмена/перенос не позже чем за';

  @override
  String get cancelDeadlineUnit => 'ч';

  @override
  String get quietHoursPushNote => 'Пуши сдвигаются на утро';

  @override
  String get privacyPolicyNavLabel => 'Политика конфиденциальности';

  @override
  String get termsOfUseNavLabel => 'Условия использования';

  @override
  String get bonusProgramRulesNavLabel => 'Правила бонусной программы';

  @override
  String get appVersionLabel => 'Версия приложения';

  @override
  String get altegioConnectedStatus => 'Altegio подключено';

  @override
  String get pushesWorkingStatus => 'Пуши работают';

  @override
  String get settingsSavedSnackbar => 'Настройки сохранены';

  @override
  String get settingsSaveErrorSnackbar => 'Ошибка сохранения';

  @override
  String get saveSettingsButton => 'Сохранить';

  @override
  String get adminBadgeLabel => 'Admin';

  @override
  String get defaultClientName => 'Клиент';

  @override
  String errorWithDetails(Object details) {
    return 'Ошибка: $details';
  }

  @override
  String get underConstruction => 'В разработке';

  @override
  String greetingHello(Object name) {
    return 'ПРИВЕТ, $name';
  }

  @override
  String loyaltyProgressText(Object visitCount, Object to, Object tier) {
    return '$visitCount из $to визитов до «$tier»';
  }

  @override
  String get promoCard1Title => 'Борода −20%';

  @override
  String get promoCard1Subtitle => 'Будни до 15:00';

  @override
  String get promoCard2Title => 'Помада в подарок';

  @override
  String get promoCard2Subtitle => 'От 15 000 ֏';

  @override
  String get noSalonSelected => 'Не выбран';

  @override
  String get selectServiceFirst => 'Сначала выберите услугу';

  @override
  String step1Subtitle(String branchName) {
    return 'Шаг 1 из 3 · $branchName';
  }

  @override
  String step2SubtitleTemplate(Object service, Object duration) {
    return 'Шаг 2 из 3 · $service, $duration мин';
  }

  @override
  String step3SubtitleTemplate(Object staffName) {
    return 'Шаг 3 из 3 · $staffName';
  }

  @override
  String get step3SubtitleAnyStaff => 'Шаг 3 из 3 · Любой мастер';

  @override
  String get anyAvailableStaff => 'Любой свободный мастер';

  @override
  String get anyStaffSubtitle => 'Подберём по времени — обычно быстрее';

  @override
  String get anyStaff => 'Любой мастер';

  @override
  String nextAvailableSlot(Object slot) {
    return 'Ближайшее окно $slot';
  }

  @override
  String get slotsLoadError => 'Не удалось загрузить время';

  @override
  String get noSlotsForDay => 'На этот день нет свободного времени';

  @override
  String get periodMorning => 'Утро';

  @override
  String get periodDay => 'День';

  @override
  String get periodEvening => 'Вечер';

  @override
  String get slotAvailable => 'свободно';

  @override
  String get slotOccupied => 'занято';

  @override
  String get bookingStepNextButton => 'ДАЛЕЕ';

  @override
  String get emptyResponse => 'Пустой ответ';

  @override
  String durationMinutesValue(Object count) {
    return '$count мин';
  }

  @override
  String get slotAlreadyTaken => 'Это время уже занято.\nВыберите другой слот.';

  @override
  String get noFreeStaffForTime =>
      'Нет свободных мастеров на это время.\nВыберите другое время.';

  @override
  String get invalidPhoneFormat =>
      'Неверный формат номера телефона.\nВведите в формате +374XXXXXXXX.';

  @override
  String get bookingUnavailableForPhone =>
      'Бронирование недоступно для этого номера телефона.';

  @override
  String get timeOverlap =>
      'Выбранное время пересекается с другой записью.\nВыберите другое время.';

  @override
  String get authError => 'Ошибка авторизации. Попробуйте позже.';

  @override
  String get bookingCreateError =>
      'Не удалось создать запись. Попробуйте ещё раз.';

  @override
  String get bookingFailedTitle => 'Не получилось';

  @override
  String get chooseAnotherTime => 'Выбрать другое время';

  @override
  String get understood => 'Понятно';

  @override
  String get commentToMasterLabel => 'КОММЕНТАРИЙ МАСТЕРУ · НЕОБЯЗАТЕЛЬНО';

  @override
  String get commentToMasterHint => 'Например: виски короче, чем в прошлый раз';

  @override
  String get bonusWillBeEarned => 'За этот визит начислим';

  @override
  String bonusEstimateText(Object estimate) {
    return '+$estimate бонусов';
  }

  @override
  String get rescheduleNote =>
      'Время существующей записи изменится после подтверждения.';

  @override
  String get paymentAndCancelPolicy =>
      'Оплата на месте. Отмена — не позже чем за 2 часа до визита.';

  @override
  String get editBookingButton => 'ИЗМЕНИТЬ ЗАПИСЬ';

  @override
  String get confirmBookingButton => 'ПОДТВЕРДИТЬ ЗАПИСЬ';

  @override
  String get phoneNotInProfile =>
      'Телефон не указан в профиле. Добавьте его в Профиле → Редактировать.';

  @override
  String get noConnectionError =>
      'Нет соединения. Проверьте интернет и попробуйте снова.';

  @override
  String get cancelOldBookingError =>
      'Не удалось отменить старую запись. Попробуйте ещё раз.';

  @override
  String get oldCancelledNewFailed =>
      'Старая запись отменена, но создать новую не удалось...';

  @override
  String untilNextTierLabel(Object tier) {
    return 'ДО $tier ОСТАЛОСЬ';
  }

  @override
  String visitsRemainingCount(Object count) {
    return '$count визитов';
  }

  @override
  String get bonusExchangeRateShort => '1 балл = 1 ֏ скидки на стрижку';

  @override
  String bonusPercentPerVisit(Object percent) {
    return '$percent% с визита';
  }

  @override
  String get allLoyaltyLevelsButton => 'Все уровни программы';

  @override
  String get updateStatusError => 'Ошибка обновления статуса';

  @override
  String get bonusesAccruedPushTitle => 'Бонусы начислены';

  @override
  String bonusesAccruedPushBody(Object amount, Object reason) {
    return 'Вам начислено $amount бонусов. Причина: $reason';
  }

  @override
  String get bonusesDeductedPushTitle => 'Бонусы списаны';

  @override
  String bonusesDeductedPushBody(Object amount, Object reason) {
    return 'Списано $amount бонусов. Причина: $reason';
  }

  @override
  String visitsCountLabel(Object count) {
    return 'Визитов $count';
  }

  @override
  String totalVisitsAmount(Object amount) {
    return 'на $amount ֏';
  }

  @override
  String get visitAmountFromAltegio => '· из Altegio, можно поправить';

  @override
  String availableBonusesForDeduction(Object available, Object max) {
    return 'Доступно $available · максимум $max ֏';
  }

  @override
  String get defaultVisitDescription => 'Визит в барбершоп';

  @override
  String outOfTotal(Object total) {
    return 'из $total';
  }

  @override
  String oldestOrderWaitingDays(Object days) {
    return 'Самый старый ждёт $days дн.';
  }

  @override
  String oldestOrderWaitingHours(Object hours) {
    return 'Самый старый ждёт $hours ч';
  }

  @override
  String get justReceived => 'Только что поступил';

  @override
  String pendingOrdersAlertText(Object count) {
    return '$count заказов без подтверждения';
  }

  @override
  String get productFormTitle => 'ТОВАР';

  @override
  String get productFormPhotosSection => 'ФОТО';

  @override
  String get productFormNameLabel => 'Название';

  @override
  String get productFormDescriptionLabel => 'Описание';

  @override
  String get productFormCategoryLabel => 'Категория';

  @override
  String get productFormPriceLabel => 'Цена, ֏';

  @override
  String get productFormAvailableToggle => 'В наличии';

  @override
  String get productFormAvailableHint =>
      'Выключенный товар виден, но не заказывается';

  @override
  String get productFormDeleteButton => 'Удалить товар';

  @override
  String productPriceStockFormat(Object price, Object stock) {
    return '$price ֏ · остаток: $stock';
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
  String get tierThresholdHint => 'Между «Свой» (20 000) и VIP (50 000)';

  @override
  String get tierBonusPreviewPrefix => 'Стрижка 6 000 ֏ → ';

  @override
  String tierClientsCountHint(Object count) {
    return 'Сейчас на уровне $count клиентов';
  }

  @override
  String get tierPercentChangeNote =>
      'Изменение процента действует со следующего визита. Уже начисленные баллы не пересчитываются.';

  @override
  String get tierSaveError => 'Ошибка сохранения';

  @override
  String get settingsBonusRateReadonlyNote => 'Справочно, меняется в коде';

  @override
  String get settingsMaxSpendSubtitle => 'Сколько можно списать за визит';

  @override
  String get settingsBurnLabel => 'Сгорание';

  @override
  String settingsBurnValueFormat(Object months) {
    return 'Без визитов $months мес';
  }

  @override
  String get settingsBurnMonthsUnit => 'мес';

  @override
  String get langNameHy => 'Հայerեн';

  @override
  String get langNameEn => 'English';

  @override
  String get ordersReadyBadge1 => '1 готов';

  @override
  String ordersReadyBadgeN(Object count) {
    return '$count готовы';
  }

  @override
  String get bookingLoadFailed => 'Не удалось загрузить запись';

  @override
  String get bookingCancelFailed => 'Не удалось отменить запись';

  @override
  String get rescheduleButton => 'ПЕРЕНЕСТИ';

  @override
  String campaignStepIndicator(Object step) {
    return 'Шаг $step из 2';
  }

  @override
  String get campaignStep1Header => 'Шаг 1 из 2 · Текст';

  @override
  String get campaignNoEngWarning =>
      'Без английского рассылка уйдёт только тем, кто использует армянский или русский';

  @override
  String get campaignStep2Header => 'Шаг 2 из 2 · Аудитория';

  @override
  String get scheduleCampaignButton => 'ЗАПЛАНИРОВАТЬ';

  @override
  String get campaignAudienceAtSendLabel => 'Аудитория при отправке';

  @override
  String get campaignTextsLabel => 'Тексты';

  @override
  String locationMissingAltegioIdWarning(Object name) {
    return 'У «$name» не указан Altegio ID — расписание и записи для него не загрузятся.';
  }

  @override
  String locationDeleteConfirmContent(Object name) {
    return '$name. Записи и заказы останутся в истории, но новые сделать будет нельзя.';
  }

  @override
  String locationActiveOrdersWarning(Object count) {
    return 'Сейчас $count активных заказа на самовывоз — сначала закройте их';
  }

  @override
  String clientsFoundText(Object found, Object total) {
    return 'Найдено $found из $total';
  }

  @override
  String get clearSearchButton => 'Сбросить';

  @override
  String sendCampaignToFilteredButton(Object count) {
    return 'Рассылка этим $count';
  }

  @override
  String get okButton => 'OK';

  @override
  String get emptyCartMessage => 'Корзина пуста';

  @override
  String get backToShopButton => 'В магазин';

  @override
  String orderNumberPrefix(Object id) {
    return 'Заказ #$id';
  }

  @override
  String get orderStatusUpdateError => 'Ошибка обновления статуса';

  @override
  String get firstNameHintExample => 'Тигран';

  @override
  String get orderNoteLabel => 'Комментарий';

  @override
  String get pushOrderStatusTitle => 'Статус заказа обновлён';

  @override
  String get pushBookingReminderTitle => 'Напоминание о записи';

  @override
  String get campaignDemoTitle => 'Вернись к своему мастеру';

  @override
  String campaignSentAt(Object dateTime) {
    return 'Отправлена $dateTime';
  }

  @override
  String get failedToLoadServices => 'Не удалось загрузить услуги';

  @override
  String get bookingBranchUnavailable =>
      'Онлайн-запись в этот филиал пока недоступна';

  @override
  String get chooseBookingBranch => 'Выберите филиал для записи';

  @override
  String get resumeBookingPrompt => 'Продолжить незавершённую запись?';

  @override
  String get resumeBooking => 'Продолжить запись';

  @override
  String get startNewBooking => 'Создать новую';

  @override
  String get orderStatusShipped => 'В пути';

  @override
  String get orderStatusDelivered => 'Доставлен';

  @override
  String get filterLabelNotVisited => 'Не приходил';

  @override
  String get filterLabelVisitsFrom => 'Визитов от';

  @override
  String get filterLabelLanguage => 'Язык';

  @override
  String get filterNotVisitedFor => 'Не приходил дольше';

  @override
  String get campaignListTitle1 => 'Борода −20% до 15 июня';

  @override
  String get campaignListDate1 => 'Отправка 6 июня · 11:00';

  @override
  String get campaignListAudience1 => 'Не был 60 дн · Бонусов >500';

  @override
  String get campaignListTitle2 => 'День рождения — 500 бонусов';

  @override
  String get campaignListAudience2 => 'Текст есть только на РУС';

  @override
  String get campaignListDate3 => '24 мая · 11:00';

  @override
  String get campaignListTitle4 => 'Новая машинка в продаже';

  @override
  String get campaignListDate4 => '18 мая · 10:00';

  @override
  String get campaignListAudience4 =>
      'Не отправлена: пустой текст для ENG у 54 клиентов';

  @override
  String get failedToLoadBarbers => 'Не удалось загрузить мастеров';

  @override
  String get bonusTypeEarned => 'Начислено';

  @override
  String get bonusTypeRedeemed => 'Списано';

  @override
  String get bonusTypeAdjustment => 'Корректировка';

  @override
  String get bonusTypeExpired => 'Сгорело';

  @override
  String get bookingStatusConfirmed => 'Подтверждена';

  @override
  String get bookingStatusVisited => 'Пришёл';

  @override
  String get bookingStatusNoShow => 'Не пришёл';

  @override
  String get bookingStatusPending => 'Ожидает';

  @override
  String get productsFallbackTitle => 'Товары';

  @override
  String get campaignRecipientsInfo =>
      'Получателей: пуши разрешены у 128 из 154';

  @override
  String get reminderOffset1 => 'За 1 день';

  @override
  String get reminderPreview1 => 'Завтра в 14:30 ждём у Ашота';

  @override
  String get reminderSendsAt1 => 'уйдёт 4 июня в 14:30';

  @override
  String get reminderOffset2 => 'За 3 часа';

  @override
  String get reminderSendsAt2 => 'уйдёт 5 июня в 11:30';

  @override
  String get reminderOffset3 => 'За 30 минут';

  @override
  String get reminderPreview3 => 'Выходите, Ашот готовит кресло';

  @override
  String get reminderSendsAt3 => 'уйдёт 5 июня в 14:00';

  @override
  String get reminderOffset4 => 'За 15 минут';

  @override
  String get reminderPreview4 => 'Мы готовы, ждём вас';

  @override
  String get reminderSendsAt4 => 'выключено';

  @override
  String staffAndDurationFormat(Object staff, Object minutes) {
    return '$staff · $minutes мин';
  }

  @override
  String get unitDays => 'дн';

  @override
  String get unitHours => 'ч';

  @override
  String get unitMinutes => 'мин';

  @override
  String reminderSendPreview(Object offset) {
    return 'Отправить за $offset';
  }

  @override
  String get millionSuffix => 'М';

  @override
  String get thousandSuffix => 'К';

  @override
  String get workdaysMondayFriday => 'Пн–Пт';

  @override
  String get workdaySaturday => 'Сб';

  @override
  String get workdaySunday => 'Вс';

  @override
  String get langTabHay => 'ՀԱՅ';

  @override
  String get langTabRus => 'РУС';

  @override
  String get langTabEng => 'ENG';

  @override
  String get reminderDefaultTitle => 'Через 30 минут';

  @override
  String reminderDefaultBody(Object token) {
    return 'Выходите, $token готовит кресло';
  }

  @override
  String get reminderNotificationSenderPreview => 'DUDE\'S  14:00';

  @override
  String get reminderSendExampleLine => 'Запись 5 июня в 14:30 уйдёт в 14:00';

  @override
  String get reminderPreviewBarberSample => 'Ашот';

  @override
  String get campaignFilterLangValue => 'ՀԱՅ · РУС';

  @override
  String get campaignAudienceCountDemo => '1 482 человека';

  @override
  String get campaignSentAtDemoArg => '24 мая в 11:00';

  @override
  String get campaignAudienceLangDemo => 'РУС · ՀԱՅ';

  @override
  String get campaignDemoBodyHay => 'Мастер соскучился';

  @override
  String get campaignDemoBodyRus => 'Мастер соскучился';

  @override
  String get campaignDemoBodyEng => 'Your barber misses you';

  @override
  String get campaignStatusSending => 'Отправляется';

  @override
  String get campaignAudienceLabel => 'Аудитория';

  @override
  String get campaignFilterLangAll => 'ВСЕ';

  @override
  String get campaignMinVisitsLabel => 'Мин. визитов';

  @override
  String get campaignMinBonusLabel => 'Мин. бонусов';

  @override
  String campaignRecipientsPreview(int count) {
    return 'Получателей: $count';
  }

  @override
  String get campaignSendNowButton => 'Отправить сейчас';

  @override
  String get campaignConfirmSendTitle => 'Подтвердить отправку';

  @override
  String campaignConfirmSendBody(int count) {
    return 'Отправить $count получателям?';
  }

  @override
  String get campaignConfirmButton => 'Отправить';

  @override
  String get campaignCancelButton => 'Отмена';

  @override
  String get campaignDraftSavedSnack => 'Черновик сохранён';

  @override
  String get campaignSentSnack => 'Рассылка отправлена';

  @override
  String get campaignDeleteButton => 'Удалить черновик';

  @override
  String campaignSentAtInfo(Object dateTime) {
    return 'Отправлено $dateTime';
  }

  @override
  String get requestFailed =>
      'Не удалось выполнить запрос. Попробуйте ещё раз.';

  @override
  String get fieldRequired => 'Обязательное поле';

  @override
  String get locationCityLabel => 'Город';

  @override
  String get invalidHttpsUrl => 'Введите адрес с https://';

  @override
  String get locationWeekdays => 'Пн–Пт';

  @override
  String get locationSaturday => 'Суббота';

  @override
  String get locationSunday => 'Воскресенье';

  @override
  String get invalidWorkingHours => 'Укажите часы в формате 10:00–21:00';

  @override
  String get locationHasBookings =>
      'У филиала есть связанные записи. Его можно выключить.';

  @override
  String get saleStorageLabel => 'ID склада Altegio';

  @override
  String get bookingProviderAccessUnavailable =>
      'Изменение записи через приложение сейчас недоступно. Свяжитесь с салоном.';

  @override
  String get bookingRescheduleFailed =>
      'Не удалось перенести запись. Свяжитесь с салоном.';

  @override
  String get campaignMaxVisitsLabel => 'Максимум визитов';

  @override
  String get campaignNoRecipients =>
      'Нет получателей, подходящих под эти фильтры.';

  @override
  String get campaignStatsHeading => 'Результаты рассылки';

  @override
  String get campaignStatsUnavailable => 'Нет данных об отправке';

  @override
  String get campaignPushAcceptedBatches =>
      'Пакетов уведомлений принято OneSignal';

  @override
  String campaignMatchingClients(int count) {
    return 'Клиентов по фильтрам: $count';
  }

  @override
  String campaignPushAudience(int count) {
    return 'Получателей рассылки: $count';
  }

  @override
  String get campaignPromoOptInHint =>
      'Клиенты могут включить «Рекламные уведомления» в разделе «Профиль» → «Настройки» → «Уведомления».';

  @override
  String get campaignAudienceUnavailable =>
      'Не удалось загрузить аудиторию рассылки.';
}
