// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'MedBat';

  @override
  String get homeTitle => 'Головна';

  @override
  String get profileTitle => 'Профіль';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get welcomeMessage => 'Ласкаво просимо до MedBat!';

  @override
  String get onboardingBack => 'Назад';

  @override
  String get onboardingGetStarted => 'Почати';

  @override
  String get onboardingNext => 'Далі';

  @override
  String get onboardingWelcomeTitle => 'твій медичний помічник!';

  @override
  String get onboardingWelcomeSubtitle =>
      '<link>MedBat</link> уже підключається до понад 100 000 медичних закладів у США, і ми розширюємося на нові країни.';

  @override
  String get onboardingWelcomeDescription =>
      'Додавайте записи від будь-якого постачальника медичних послуг, імпортуйте документи вручну або попросіть підтримку для вашої країни.';

  @override
  String get onboardingRecordsTitle => 'Ваше здоров\'я — завжди синхронізоване';

  @override
  String get onboardingRecordsSubtitle =>
      '<link>MedBat</link> пропонує гнучкі способи зібрати всю вашу медичну історію:';

  @override
  String get onboardingRecordsDescription =>
      '• Скануйте документи камерою телефона\n• Завантажуйте PDF, зображення чи лабораторні файли напряму\n• Імпортуйте записи, поділившись напряму з <link>MedBat</link> з будь-якого застосунку на смартфоні.\n• Скануйте QR-код Fasten Health OnPrem і отримайте всі записи з медичних систем США у свій гаманець.';

  @override
  String get onboardingRecordsContent =>
      '• Скануйте документи камерою телефона\n• Завантажуйте PDF, зображення чи лабораторні файли напряму\n• Імпортуйте записи, поділившись напряму з <link>MedBat</link> з будь-якого застосунку на смартфоні.\n• Скануйте QR-код <link>Fasten Health OnPrem</link> і отримайте всі записи з медичних систем США у свій гаманець.';

  @override
  String get onboardingRecordsBottom =>
      'Усе безпечно впорядковано на вашому пристрої.';

  @override
  String get onboardingRequestIntegration => 'Запросити інтеграцію';

  @override
  String get onboardingScanButton => 'Сканувати';

  @override
  String get onboardingSyncTitle => 'Безпека та конфіденційність';

  @override
  String get onboardingSyncSubtitle =>
      '<link>MedBat</link> створено з пріоритетом конфіденційності. Ваші медичні дані зашифровані та зберігаються лише на телефоні, ніколи на хмарних серверах.';

  @override
  String get onboardingSyncDescription =>
      'Переглядайте історію здоров\'я в режимі польоту, за кордоном чи без інтернету — ваші записи завжди з вами. Додайте додатковий рівень безпеки, увімкнувши біометричну автентифікацію.';

  @override
  String get onboardingBiometricText =>
      'Ви можете захистити MedBat біометричним захистом, як-от Face ID чи сканування відбитка пальця.';

  @override
  String get homeHi => 'Привіт, ';

  @override
  String get homeLastSynced => 'Остання синхронізація: ';

  @override
  String get homeNever => 'Ніколи';

  @override
  String get homeVitalSigns => 'Показники';

  @override
  String get homeOverview => 'Медичні записи';

  @override
  String get homeSource => 'Джерело:';

  @override
  String get homeAll => 'Усі';

  @override
  String get homeRecentRecords => 'Останні записи';

  @override
  String get homeViewAll => 'Переглянути всі';

  @override
  String get homeNA => 'Н/Д';

  @override
  String get bluetoothRequired =>
      'Увімкніть Bluetooth, щоб користуватися Спільним доступом поблизу';

  @override
  String get dashboardTitle => 'Панель';

  @override
  String get recordsTitle => 'Записи';

  @override
  String get goToRecords => 'Перейти до записів';

  @override
  String get syncTitle => 'Синхронізація';

  @override
  String get syncSuccessful => 'Синхронізацію завершено!';

  @override
  String get syncDataLoadedSuccessfully =>
      'Ваші медичні записи синхронізовано. Вас буде перенаправлено на головну сторінку.';

  @override
  String get cancelSyncTitle => 'Скасувати синхронізацію?';

  @override
  String get cancelSyncMessage =>
      'Ви впевнені, що хочете скасувати синхронізацію? Це зупинить поточний процес синхронізації.';

  @override
  String get yesCancel => 'Так, скасувати';

  @override
  String get continueSync => 'Продовжити синхронізацію';

  @override
  String get syncAgain => 'Синхронізувати знову';

  @override
  String get syncFailed => 'Не вдалося синхронізувати: ';

  @override
  String get tryAgain => 'Спробувати знову';

  @override
  String get syncedAt => 'Синхронізовано: ';

  @override
  String get pasteSyncData => 'Вставити дані синхронізації';

  @override
  String get submit => 'Надіслати';

  @override
  String get hideManualEntry => 'Приховати ручне введення';

  @override
  String get enterDataManually => 'Ввести дані вручну';

  @override
  String get medicalRecords => 'Медичні записи';

  @override
  String get searchRecordsHint => 'Пошук записів, лікарів, місць...';

  @override
  String get detailsFor => 'Деталі для ';

  @override
  String get patientId => 'НЗ: ';

  @override
  String get age => 'Вік';

  @override
  String get sex => 'Стать';

  @override
  String get bloodType => 'Група крові';

  @override
  String get lastSyncedProfile => 'Остання синхронізація: 2 години тому';

  @override
  String get syncLatestRecords =>
      'Синхронізуйте найновіші медичні записи від вашого постачальника медичних послуг.';

  @override
  String get scanToSync => 'Сканувати для синхронізації';

  @override
  String get theme => 'Тема';

  @override
  String get pleaseAuthenticate =>
      'Будь ласка, автентифікуйтеся, щоб продовжити';

  @override
  String get authenticate => 'Автентифікація';

  @override
  String get bypass => 'Пропустити';

  @override
  String get onboardingAuthTitle => 'Увімкнути біометричну автентифікацію';

  @override
  String get onboardingAuthDescription =>
      'Додайте додатковий рівень безпеки до вашого акаунта, увімкнувши біометричну автентифікацію.';

  @override
  String get onboardingAuthEnable => 'Увімкнути зараз';

  @override
  String get onboardingAuthSkip => 'Пропустити поки що';

  @override
  String get biometricAuthentication => 'Біометрична автентифікація';

  @override
  String get privacyPolicy => 'Політика конфіденційності';

  @override
  String get setupDeviceSecurity => 'Налаштуйте безпеку пристрою';

  @override
  String get deviceSecurityMessage =>
      'На вашому пристрої не налаштовано захист. Для вашої безпеки налаштуйте захист пристрою перед використанням цього застосунку:';

  @override
  String get deviceSettingsStep1 => 'Перейдіть до Налаштувань пристрою';

  @override
  String get deviceSettingsStep2 =>
      'Відкрийте розділ Безпека або Блокування екрана';

  @override
  String get deviceSettingsStep3 =>
      'Налаштуйте блокування екрана (PIN-код, графічний ключ або пароль)';

  @override
  String get deviceSettingsStep4 =>
      'За бажанням додайте розблокування відбитком пальця чи обличчям для зручності';

  @override
  String get deviceSecurityReturnMessage =>
      'Після налаштування захисту пристрою поверніться до цього застосунку та спробуйте знову.';

  @override
  String get cancel => 'Скасувати';

  @override
  String get openSettings => 'Відкрити налаштування';

  @override
  String get settingsNotAvailable => 'Налаштування недоступні';

  @override
  String get settingsNotAvailableMessage =>
      'Не вдалося автоматично відкрити налаштування пристрою. Будь ласка, вручну:\n\n1. Відкрийте Налаштування\n2. Перейдіть до Безпека → Біометрія\n3. Додайте розблокування відбитком пальця чи обличчям\n4. Поверніться до цього застосунку та спробуйте знову';

  @override
  String get ok => 'OK';

  @override
  String get scanCode => 'Сканувати код';

  @override
  String get or => 'або';

  @override
  String get manualSyncMessage => 'Необроблений QR-код';

  @override
  String get pasteSyncDataHint => 'Вставте необроблений QR-код';

  @override
  String get connect => 'Підключитися';

  @override
  String get scanNewQRCode => 'Сканувати новий QR-код';

  @override
  String get loadDemoData => 'Завантажити демо-дані';

  @override
  String get syncData => 'Синхронізувати дані';

  @override
  String get noMedicalRecordsYet => 'Медичних записів ще немає';

  @override
  String noRecordTypeYet(Object recordType) {
    return '$recordType ще немає';
  }

  @override
  String get loadDemoDataMessage =>
      'Завантажте демо-дані, щоб дослідити застосунок, або синхронізуйте свої реальні медичні записи';

  @override
  String syncDataMessage(Object recordType) {
    return 'Синхронізуйте чи оновіть дані, щоб переглянути записи $recordType';
  }

  @override
  String get retry => 'Повторити';

  @override
  String get pleaseEnterSourceName => 'Будь ласка, введіть назву джерела';

  @override
  String get selectBirthDate => 'Виберіть дату народження';

  @override
  String get years => 'років';

  @override
  String get male => 'Чоловіча';

  @override
  String get female => 'Жіноча';

  @override
  String get preferNotToSay => 'Не хочу вказувати';

  @override
  String get errorUpdatingSourceLabel => 'Помилка оновлення назви джерела';

  @override
  String get noChangesDetected => 'Змін не виявлено';

  @override
  String get pleaseSelectBirthDate => 'Будь ласка, виберіть дату народження';

  @override
  String get errorSavingPatientData => 'Помилка збереження даних пацієнта';

  @override
  String get walletHolder => 'Власник гаманця';

  @override
  String get walletHolderDescription =>
      'Цей пацієнт є основним власником цього медичного гаманця';

  @override
  String get getStarted => 'Почати';

  @override
  String get failedToUpdateDisplayName =>
      'Не вдалося оновити відображуване ім\'я';

  @override
  String get actionCannotBeUndone => 'Цю дію неможливо скасувати.';

  @override
  String get deleteRecordConfirm =>
      'Ви впевнені, що хочете видалити цей запис?';

  @override
  String get deleteNoteConfirm => 'Ви впевнені, що хочете видалити цю нотатку?';

  @override
  String get deleteAttachmentConfirm =>
      'Ви впевнені, що хочете видалити це вкладення?';

  @override
  String deleteRecordsConfirm(int count) {
    return 'Ви впевнені, що хочете видалити $count елементів?';
  }

  @override
  String confirmDeleteFile(Object filename) {
    return 'Ви впевнені, що хочете видалити \"$filename\"?';
  }

  @override
  String selectAtLeastOne(Object type) {
    return 'Виберіть принаймні один $type, щоб продовжити.';
  }

  @override
  String get editSourceLabel => 'Редагувати назву джерела';

  @override
  String get saveDetails => 'Зберегти деталі';

  @override
  String get editDetails => 'Редагувати деталі';

  @override
  String get done => 'Готово';

  @override
  String get page => 'Сторінка';

  @override
  String get reorderPages => 'Змінити порядок сторінок';

  @override
  String get attachments => 'Вкладення';

  @override
  String get noFilesAttached => 'До цього запису не додано файлів';

  @override
  String get attachFile => 'Прикріпити файл';

  @override
  String get overview => 'Огляд';

  @override
  String get recentRecords => 'Останні записи';

  @override
  String chooseToDisplay(Object type) {
    return 'Виберіть $type, які хочете бачити на панелі.';
  }

  @override
  String get displayName => 'Відображуване ім\'я';

  @override
  String get bloodTypeAPositive => 'A позитивна';

  @override
  String get bloodTypeANegative => 'A негативна';

  @override
  String get bloodTypeBPositive => 'B позитивна';

  @override
  String get bloodTypeBNegative => 'B негативна';

  @override
  String get bloodTypeABPositive => 'AB позитивна';

  @override
  String get bloodTypeABNegative => 'AB негативна';

  @override
  String get bloodTypeOPositive => 'O позитивна';

  @override
  String get bloodTypeONegative => 'O негативна';

  @override
  String get serverError => 'Щось пішло не так на сервері';

  @override
  String get serverTimeout => 'Час очікування сервера вичерпано';

  @override
  String get connectionError => 'Помилка з\'єднання';

  @override
  String get unknownSource => 'Невідоме джерело';

  @override
  String get synchronization => 'Синхронізація';

  @override
  String get syncMedicalRecords => 'Синхронізувати медичні записи';

  @override
  String get syncLatestMedicalRecords =>
      'Синхронізуйте найновіші медичні записи від постачальника медичних послуг за допомогою безпечного JWT-токена.';

  @override
  String get neverSynced => 'Ніколи не синхронізовано';

  @override
  String get lastSynced => 'Остання синхронізація';

  @override
  String get tapToSelectPatient => 'Торкніться, щоб вибрати пацієнта';

  @override
  String get preferences => 'Налаштування';

  @override
  String get version => 'Версія';

  @override
  String get preferencesTabProfile => 'Профіль і синхронізація';

  @override
  String get preferencesTabAi => 'ШІ та OCR';

  @override
  String get preferencesTabAgents => 'A2A агенти';

  @override
  String get preferencesTabSystem => 'Система';

  @override
  String get preferencesPlatformCapabilities => 'Можливості платформи';

  @override
  String get preferencesPlatformWeb => 'Веб';

  @override
  String get preferencesPlatformNative => 'Нативна';

  @override
  String get preferencesNativeAiNote =>
      'Нативні збірки використовують системний сканер ID-картки та локальні моделі ШІ на пристрої. Обробка через Gemini виконується лише після явної згоди.';

  @override
  String get preferencesWebAiNote =>
      'Веб-збірки використовують Tesseract OCR у браузері та локальний ШІ у браузері. Обробка через Gemini виконується лише після явної згоди.';

  @override
  String get preferencesA2aPlatformNote =>
      'Делегування A2A доступне у нативних і веб-збірках. Bearer-токени зберігаються в захищеному сховищі, а делеговані записи залишаються в ізольованому джерелі зовнішнього агента.';

  @override
  String get ocrSectionTitle => 'OCR і розпізнавання тексту';

  @override
  String get ocrEngineWeb => 'Tesseract OCR (браузер)';

  @override
  String get ocrEngineNative => 'Нативний OCR (на пристрої)';

  @override
  String get ocrEngineUnavailable => 'Недоступно на цій платформі';

  @override
  String get ocrLocalWebShort => 'Працює локально у вашому браузері';

  @override
  String get ocrLocalNativeShort => 'Працює на вашому пристрої';

  @override
  String get ocrGeminiShort => 'Хмарне розпізнавання через Gemini';

  @override
  String get ocrPlatformWebNote =>
      'Текст розпізнається локально у вашому браузері через Tesseract OCR. У хмарному режимі з наданою згодою розпізнавання й аналіз документів також можуть виконуватися через Gemini.';

  @override
  String get ocrPlatformNativeNote =>
      'Зображення й PDF перетворюються на текст нативним OCR-рушієм на пристрої. Обробка OCR не залишає пристрій.';

  @override
  String get aiLevelLocalTitle => 'Локальна модель (на пристрої)';

  @override
  String get aiLevelLocalMobileOnly => 'Лише на мобільних пристроях';

  @override
  String get aiLevelLocalWebHint =>
      'Доступна лише на Android і iOS. У Web використовуйте Tesseract OCR або Gemini.';

  @override
  String get aiLevelLocalNativeHint =>
      'Керується нижче в налаштуваннях вибраного ШІ.';

  @override
  String get aiLevelGeminiTitle => 'Gemini (хмарний ШІ)';

  @override
  String get aiLevelGeminiConsentGranted => 'Згоду надано';

  @override
  String get aiLevelGeminiConsentRequired => 'Потрібна згода';

  @override
  String get aiLevelA2aTitle => 'A2A агент (зовнішній)';

  @override
  String get aiLevelA2aEnabled => 'Увімкнено';

  @override
  String get aiLevelA2aDisabled => 'Вимкнено';

  @override
  String get aiLevelA2aConsentRequired => 'Потрібна згода';

  @override
  String get aiLevelA2aHint =>
      'Налаштуйте endpoint і згоду на вкладці A2A агентів.';

  @override
  String get aiLevelChecking => 'Перевірка...';

  @override
  String get activeAiSectionTitle => 'Активний ШІ';

  @override
  String get aiLevelNoneSelected =>
      'Активний ШІ не вибрано. Виберіть один варіант вище.';

  @override
  String get aiLevelOpenA2a => 'Відкрити налаштування A2A';

  @override
  String get statusActive => 'Активний';

  @override
  String get statusLabel => 'Статус';

  @override
  String get a2aEndpointLabel => 'Endpoint';

  @override
  String get a2aEndpointConfigured => 'Налаштовано';

  @override
  String get a2aEndpointMissing => 'Не налаштовано';

  @override
  String get a2aConsentLabel => 'Згода';

  @override
  String get a2aSettingsTitle => 'Делегування A2A (зовнішній агент)';

  @override
  String get a2aSettingsDescription =>
      'Делегування вимкнено за замовчуванням. Нічого не зберігається, доки ви не переглянете й явно не підтвердите підготовлений результат.';

  @override
  String get a2aEnableDelegation => 'Увімкнути делегування A2A';

  @override
  String get a2aConsentTitle =>
      'Я даю згоду на надсилання даних зовнішньому A2A-агенту';

  @override
  String get a2aConsentDescription =>
      'Ця згода окрема від згоди на хмарний ШІ.';

  @override
  String get a2aEndpointFieldLabel => 'A2A endpoint';

  @override
  String get a2aEndpointHint => 'https://host.example/a2a';

  @override
  String get a2aTimeoutFieldLabel => 'Тайм-аут (секунди)';

  @override
  String get a2aAllowInsecureLocalhost =>
      'Дозволити незахищений HTTP для localhost (127.0.0.1)';

  @override
  String get a2aBearerTokenLabel => 'Bearer-токен';

  @override
  String get a2aTokenAlreadyStored => 'Токен уже збережено';

  @override
  String get a2aTokenOptionalHint =>
      'Необов\'язково для локальних тестових агентів';

  @override
  String get a2aSaveToken => 'Зберегти токен';

  @override
  String get a2aRemoveToken => 'Видалити токен';

  @override
  String get a2aSaveSettings => 'Зберегти налаштування';

  @override
  String get a2aOpenDelegationReview => 'Відкрити перегляд делегування';

  @override
  String get a2aStatusSaved => 'Збережено.';

  @override
  String get a2aStatusInvalidEndpoint =>
      'Endpoint має бути коректною URL-адресою з хостом.';

  @override
  String get a2aStatusEnterToken => 'Спочатку введіть токен.';

  @override
  String get a2aStatusTokenStored => 'Токен збережено в захищеному сховищі.';

  @override
  String get a2aStatusTokenStoreFailed => 'Не вдалося зберегти токен.';

  @override
  String get a2aStatusTokenRemoved => 'Токен видалено із захищеного сховища.';

  @override
  String get a2aStatusTokenRemoveFailed => 'Не вдалося видалити токен.';

  @override
  String get a2aSecurityNote =>
      'Токен A2A зберігається лише в flutter_secure_storage. Записи від агента використовують ізольоване джерело \"a2a-external-agent\" і ніколи не змішуються з ручними записами гаманця.';

  @override
  String get on => 'УВІМК.';

  @override
  String get off => 'ВИМК.';

  @override
  String get confirmDisableBiometric =>
      'Ви впевнені, що хочете вимкнути біометричну автентифікацію (FaceID / код-пароль)?';

  @override
  String get disable => 'Вимкнути';

  @override
  String get continueButton => 'Продовжити';

  @override
  String get enableBiometricAuth =>
      'Увімкнути біометричну автентифікацію (FaceID / код-пароль)';

  @override
  String get disableBiometricAuth =>
      'Вимкнути біометричну автентифікацію (FaceID / код-пароль)';

  @override
  String get patient => 'Пацієнт';

  @override
  String get noPatientsFound => 'Пацієнтів не знайдено';

  @override
  String get id => 'ID';

  @override
  String get gender => 'Стать';

  @override
  String get loading => 'Завантаження...';

  @override
  String get source => 'Джерело';

  @override
  String get showAll => 'Показати всі';

  @override
  String get records => 'Записи';

  @override
  String get vitals => 'Показники';

  @override
  String get selectAll => 'Вибрати все';

  @override
  String get clearAll => 'Очистити все';

  @override
  String get save => 'Зберегти';

  @override
  String get noRecordsFound => 'Записів не знайдено';

  @override
  String get noRecords => 'Немає записів';

  @override
  String get tryDifferentKeywords =>
      'Спробуйте пошукати з іншими ключовими словами';

  @override
  String get clearAllFilters => 'Очистити все';

  @override
  String get syncingData => 'Синхронізація даних';

  @override
  String get syncingMessage =>
      'Це може зайняти деякий час. Будь ласка, зачекайте.';

  @override
  String get scanQRMessage =>
      'Відскануйте QR-код із вашого сервера Fasten Health, щоб створити нове з\'єднання для синхронізації.';

  @override
  String get viewAll => 'Переглянути всі';

  @override
  String get vitalSigns => 'Показники життєдіяльності';

  @override
  String get longPressToReorder =>
      'Утримуйте, щоб переміщати та змінювати порядок карток, або відфільтруйте, які з них показувати на панелі.';

  @override
  String get finishProcessing => 'Завершити обробку';

  @override
  String get finishProcessingMessage =>
      'Ви впевнені, що хочете завершити цей сеанс обробки?';

  @override
  String get finishProcessingWarning => 'Це очистить поточний сеанс.';

  @override
  String get fieldCannotBeEmpty => 'Це поле не може бути порожнім';

  @override
  String get selectDate => 'Виберіть дату';

  @override
  String get attachToEncounter => 'Прикріпити до візиту';

  @override
  String get continueProcessing => 'Продовжити обробку';

  @override
  String get recordsSavedTitle => 'Успішно збережено';

  @override
  String get recordsSavedMessage => 'Ваші медичні записи успішно збережено.';

  @override
  String get whatNextQuestion => 'Що б ви хотіли зробити далі?';

  @override
  String get continueScanning => 'Продовжити сканування';

  @override
  String get effectiveDate => 'Дата набрання чинності';

  @override
  String get privacyIntro => 'Ваша конфіденційність — наш найвищий пріоритет.';

  @override
  String get privacyDescription =>
      '— це простий і безпечний інструмент, створений, щоб допомогти вам легко впорядковувати медичні записи безпосередньо на вашому пристрої. Ця політика пояснює наше зобов\'язання щодо вашої конфіденційності: ми не збираємо ваші дані та не відстежуємо вас. Ви повністю контролюєте ситуацію.';

  @override
  String get corePrinciple =>
      'Наш основний принцип: ваші дані залишаються на вашому пристрої';

  @override
  String get whatInformationHandled => 'Яка інформація обробляється?';

  @override
  String get informationWeDoNotCollect =>
      'Інформація, яку ми не збираємо та до якої не маємо доступу';

  @override
  String get informationYouManage => 'Інформація, якою ви керуєте';

  @override
  String get importingDocuments => 'Імпорт документів із вашого пристрою';

  @override
  String get connectingFastenHealth => 'Підключення до FastenHealth OnPrem';

  @override
  String get howInformationUsed => 'Як використовується ваша інформація';

  @override
  String get dataStorageSecurity => 'Зберігання, безпека та обмін даними';

  @override
  String get childrensPrivacy => 'Конфіденційність дітей';

  @override
  String get changesToPolicy => 'Зміни до цієї Політики конфіденційності';

  @override
  String get contactUs => 'Зв\'яжіться з нами';

  @override
  String get builtWithLove => 'Створено з любов\'ю командою Life Value!';

  @override
  String get sourceName => 'Назва джерела';

  @override
  String get provideCustomLabel => 'Надайте власну назву для:';

  @override
  String get success => 'Успішно';

  @override
  String get demoDataLoadedSuccessfully =>
      'Демо-дані успішно завантажено. Вас буде перенаправлено на головну сторінку.';

  @override
  String get documentScanTitle => 'Сканувати';

  @override
  String get onboardingAiModelTitle => 'Увімкнути AI-модель';

  @override
  String get onboardingAiModelDescription =>
      'Завантажте безпечну AI-модель на пристрої, щоб автоматично аналізувати та впорядковувати ваші медичні записи. Виберіть один із двох варіантів залежно від ваших потреб і можливостей пристрою. Це одноразове налаштування.\n\n**Ваші дані залишаються приватними на вашому пристрої.**';

  @override
  String get onboardingAiModelSubtitle => 'Відкрийте сканування на базі ШІ';

  @override
  String get aiModelReady => 'ШІ готовий! Ви можете почати сканування.';

  @override
  String get aiModelDownloading => 'Завантаження...';

  @override
  String get aiModelEnableDownload => 'Вибрати й завантажити';

  @override
  String get aiModelError => 'Не вдалося перевірити. Спробуйте знову.';

  @override
  String get aiModelMissing => 'Не завантажено.';

  @override
  String get aiModelTitle => 'Завантажити AI-модель';

  @override
  String get aiModelUnlockTitle => 'Відкрийте сканування на базі ШІ';

  @override
  String get aiModelUnlockDescription =>
      'Щоб автоматично читати та впорядковувати ваші медичні документи, ця функція використовує безпечну AI-модель на пристрої.\n\n**Ваші дані залишаються приватними на вашому пристрої.**';

  @override
  String get aiModelDownloadInfo =>
      'Щоб почати, виберіть і завантажте один із двох доступних AI-варіантів. Це одноразове налаштування.';

  @override
  String get setup => 'Налаштування';

  @override
  String get patientSetupTitle => 'Налаштуйте свій профіль';

  @override
  String get patientSetupSubtitle =>
      'Персоналізуйте свій медичний гаманець своєю інформацією';

  @override
  String get onboardingSetupTitle => 'Налаштувати мій медичний гаманець';

  @override
  String get onboardingSetupBody =>
      'Створіть свій особистий медичний профіль, щоб почати користуватися MedBat';

  @override
  String get onboardingDemoTitle => 'Спробувати демо-дані';

  @override
  String get onboardingDemoBody =>
      'Дослідіть застосунок на прикладі медичних записів, щоб побачити, як він працює';

  @override
  String get onboardingSyncTitle2 => 'Синхронізуйте свої записи';

  @override
  String get onboardingSyncBody =>
      'Підключіться до своїх постачальників медичних послуг, щоб імпортувати реальні медичні записи';

  @override
  String get givenName => 'Ім\'я';

  @override
  String get familyName => 'Прізвище';

  @override
  String get skipForNow => 'Пропустити поки що';

  @override
  String get setUpProfile => 'Налаштувати';

  @override
  String get useDefaults => 'За замовчуванням';

  @override
  String get syncPlaceholderTutorialStep1 =>
      'Заповніть свій профіль, щоб відкрити всі функції.';

  @override
  String get syncPlaceholderTutorialStep2 =>
      'Не готові до імпорту? Завантажте демо-дані, щоб побачити застосунок у дії.';

  @override
  String get syncPlaceholderTutorialStep3 =>
      'Тримайте настільний і мобільний гаманець актуальними.';

  @override
  String get tapToContinue => 'Торкніться, щоб продовжити';

  @override
  String get homeOnboardingReorderMessage =>
      'Утримуйте, щоб змінити їхній порядок на власний розсуд.';

  @override
  String get processing => 'Обробка';

  @override
  String get sessionNotFound => 'Сеанс не знайдено!';

  @override
  String get preparingPreview => 'Підготовка попереднього перегляду...';

  @override
  String get processingFailed => 'Не вдалося обробити';

  @override
  String get processingCancelled => 'Обробку скасовано';

  @override
  String get processingBasicDetails => 'Обробка основних даних...';

  @override
  String get processingPages => 'Обробка сторінок...';

  @override
  String get extractingPatientInfo =>
      'Вилучення інформації про пацієнта та візит.';

  @override
  String get pleaseWait => 'Це може зайняти деякий час. Будь ласка, зачекайте.';

  @override
  String get focusMode => 'Режим фокусування';

  @override
  String get onlyOneSessionAtTime =>
      'Одночасно може виконуватися лише один сеанс обробки';

  @override
  String get aiModelNotAvailable => 'Розумне сканування недоступне';

  @override
  String get addResources => 'Додати ресурси';

  @override
  String get addResourcesTitle => 'Додати ресурси';

  @override
  String get chooseResourcesDescription =>
      'Виберіть ресурси, які хочете додати для обробки.';

  @override
  String get add => 'Додати';

  @override
  String get allergyIntolerance => 'Алергічна непереносимість';

  @override
  String get condition => 'Стан здоров\'я';

  @override
  String get diagnosticReport => 'Діагностичний звіт';

  @override
  String get medicationStatement => 'Запис про ліки';

  @override
  String get observation => 'Спостереження';

  @override
  String get organization => 'Організація';

  @override
  String get practitioner => 'Лікар';

  @override
  String get procedure => 'Процедура';

  @override
  String get tapToViewProgress => 'Торкніться будь-де, щоб переглянути прогрес';

  @override
  String screenWillDarkenInSeconds(int remainingSeconds) {
    return 'Екран потемніє через $remainingSeconds секунд.';
  }

  @override
  String get screenWillDarkenInZeroSeconds => 'Екран потемніє через 0 секунд.';

  @override
  String get whileDocumentsProcessed => 'Поки ваші документи обробляються:';

  @override
  String get doNotLockScreen =>
      'Не блокуйте екран і не виходьте із застосунку.';

  @override
  String get plugInCharger => 'Підключіть зарядний пристрій.';

  @override
  String get exitFocusMode => 'Вийти з режиму фокусування';

  @override
  String get chargerPluggedIn => 'Зарядний пристрій підключено.';

  @override
  String get plugInChargerEllipsis => 'Підключіть зарядний пристрій...';

  @override
  String get processingFailedCapacity =>
      'Документ завеликий для поточного розміру AI-контексту.';

  @override
  String get processingFailedCapacitySuggestion =>
      'Торкніться іконки налаштувань вище та збільште розмір контексту до 2048 або більше, потім повторіть спробу.';

  @override
  String get increaseAiModelCapacity => 'Збільшити AI-потужність';

  @override
  String get goBack => 'Назад';

  @override
  String get aiModelManage => 'Керувати AI-варіантами';

  @override
  String get aiModelNotSelected => 'Варіант не вибрано';

  @override
  String get aiModelSelect => 'Вибрати варіант';

  @override
  String get aiSettings => 'Налаштування ШІ';

  @override
  String get aiSettingsDescription =>
      'Налаштуйте продуктивність ШІ для вашого пристрою. Рекомендовані значення попередньо вибрано.';

  @override
  String get setAiTokensUsage => 'Налаштувати використання AI-токенів';

  @override
  String get tokenUsageDescription =>
      'Керуйте тим, скільки обчислювальних ресурсів може використовувати ШІ. Вища потужність дозволяє більші файли та складніші завдання, але використовує більше ресурсів і триває довше.';

  @override
  String get tokenUsageCloudDescription =>
      'Цей ліміт виводу застосовується до активного провайдера ШІ, зокрема Gemini, коли вибрано хмарний ШІ.';

  @override
  String get gpuLayersLabel => 'GPU-шари';

  @override
  String get gpuLayersDescription =>
      'Перенесіть шари моделі на GPU для швидшої обробки зображень. Більше шарів = швидше, але більше пам\'яті. Встановіть 0, якщо застосунок аварійно завершується.';

  @override
  String get threadsLabel => 'Потоки CPU';

  @override
  String get threadsDescription =>
      'Кількість потоків CPU для обчислень. Більше потоків = швидше, але більше витрата батареї.';

  @override
  String get recommended => 'Рекомендовано';

  @override
  String get tokenPresetLow => 'Низький';

  @override
  String get tokenPresetLowDescription =>
      'Найкраще для малих файлів і швидких завдань.\nВикористовує найменше ресурсів і обробляє найшвидше.';

  @override
  String get tokenPresetMedium => 'Середній';

  @override
  String get tokenPresetMediumDescription =>
      'Добре для більшості випадків.\nБалансує розмір файлу, час обробки та використання ресурсів.';

  @override
  String get tokenPresetHigh => 'Високий';

  @override
  String get tokenPresetHighDescription =>
      'Найкраще для великих файлів і складної обробки.\nВикористовує більше ресурсів і батареї та триває довше.';

  @override
  String get tokenPresetCustom => 'Власний';

  @override
  String get tokenPresetCustomDescription =>
      'Встановіть власну кількість токенів для використання.';

  @override
  String get setTokens => 'Встановити';

  @override
  String get tokens => 'токенів';

  @override
  String get contextSizeLabel => 'Розмір контексту';

  @override
  String get contextSizeDescription =>
      'Обсяг тексту, який ШІ може обробити за раз. Більший контекст обробляє більші документи, але використовує більше пам\'яті.';

  @override
  String get useVisionLabel => 'Глибоке сканування';

  @override
  String get useVisionDescription =>
      'Читає зображення для глибшого аналізу (напр., рукописний текст). Використовує більше пам\'яті та потребує продуктивнішого пристрою.';

  @override
  String get aiModelNotAvailableForDevice => 'Недоступно для цього телефона';

  @override
  String get aiModelNotAvailableForDeviceDescription =>
      'На жаль, на вашому пристрої недостатньо пам\'яті для запуску AI-моделі. Ви все ще можете користуватися застосунком без розумного сканування.';

  @override
  String get noInternetConnectionTitle => 'Немає підключення до інтернету';

  @override
  String get noInternetConnectionDescription =>
      'Перевірте підключення до інтернету та спробуйте знову.';

  @override
  String get processingStep2NotAvailableTitle =>
      'Глибоке сканування недоступне на цьому пристрої';

  @override
  String get processingStep2NotEnoughRam =>
      'На цьому пристрої недостатньо пам\'яті для глибокого сканування. Обробка на основі тексту все ще доступна і добре працює для більшості документів.';

  @override
  String get emergencyContact => 'Екстрений телефонний контакт';

  @override
  String get emergencyContactHint => 'Номер телефону';

  @override
  String get searchCountry => 'Пошук країни...';

  @override
  String get rotatePage => 'Повернути';

  @override
  String get deletePage => 'Видалити';

  @override
  String get deletePageConfirmTitle => 'Видалити сторінку';

  @override
  String get deletePageConfirmMessage =>
      'Цю сторінку буде видалено з документа.';

  @override
  String get cannotDeleteLastPage => 'Неможливо видалити останню сторінку';

  @override
  String get pageRotated => 'Сторінку повернено';

  @override
  String get regionAndUnits => 'Мова та одиниці';

  @override
  String get country => 'Країна';

  @override
  String get patientModifiedNewWillBeCreated =>
      'Змінено — буде створено нового пацієнта';

  @override
  String patientModifiedUpdating(String name) {
    return 'Зміна існуючого пацієнта: $name';
  }

  @override
  String patientSavingModified(String name) {
    return 'Збереження зміненого пацієнта: $name';
  }

  @override
  String get dropModificationsTitle => 'Скасувати зміни?';

  @override
  String get dropModificationsMessage =>
      'Ваші зміни в полях пацієнта буде відхилено.';

  @override
  String get modifyPatientTitle => 'Змінити пацієнта?';

  @override
  String get modifyPatientMessage =>
      'Це оновить наявний запис пацієнта вашими змінами.';

  @override
  String get scanIdCard => 'Сканувати ID-картку або паспорт';

  @override
  String get scanIdCardDescription =>
      'Автозаповнення з вашого документа. Дані залишаються на вашому пристрої.';

  @override
  String get newLabel => 'Нове';

  @override
  String get newPatient => 'Новий пацієнт';

  @override
  String patientChangedTo(String name) {
    return 'Змінено на: $name';
  }

  @override
  String patientMatchFound(String name) {
    return 'Наявний пацієнт: $name';
  }

  @override
  String get language => 'Мова';

  @override
  String get systemDefault => 'Системна';

  @override
  String get regionUS => 'США';

  @override
  String get regionEurope => 'Європа';

  @override
  String get regionUK => 'Велика Британія';

  @override
  String get medGemmaIncompatibleDevice =>
      'Ця модель потребує більше пам\'яті, ніж доступно на вашому пристрої. Використовуйте натомість стандартну модель.';

  @override
  String get deepScanDownloadTitle => 'Завантажити модель зору';

  @override
  String deepScanDownloadMessage(int size) {
    return 'Глибоке сканування потребує додаткового завантаження (~$size МБ). Завантажити зараз?';
  }

  @override
  String get downloadingVisionModel => 'Завантаження моделі зору...';

  @override
  String get shareUnknownDevice => 'Невідомий пристрій';

  @override
  String get shareViewOnlyBanner =>
      'ТІЛЬКИ ПЕРЕГЛЯД — дані буде видалено, коли ви закриєте сеанс або залишите зону поблизу';

  @override
  String get shareViewOnlyBannerViewing =>
      'ТІЛЬКИ ПЕРЕГЛЯД — дані буде видалено після виходу';

  @override
  String get shareInfoBannerMessage =>
      'Спільні записи доступні лише для перегляду. Усі дані автоматично видаляються після завершення сеансу або закінчення ліміту часу.';

  @override
  String get shareTitle => 'Поділитися';

  @override
  String get shareFindDevices => 'Знайти пристрої';

  @override
  String get shareWaiting => 'Очікування...';

  @override
  String get shareConnectingTitle => 'Підключення';

  @override
  String get shareSending => 'Надсилання';

  @override
  String get shareReceiving => 'Отримання';

  @override
  String get shareSessionActive => 'Сеанс активний';

  @override
  String get shareViewingRecords => 'Перегляд записів';

  @override
  String get shareComplete => 'Завершено';

  @override
  String get shareError => 'Помилка';

  @override
  String get sharePermissionsRequired => 'Потрібні дозволи';

  @override
  String get shareHealthWalletDevice => 'Пристрій MedBat';

  @override
  String get shareInvitationDeclined => 'Запрошення відхилено';

  @override
  String get shareSessionComplete => 'Сеанс завершено';

  @override
  String get shareInvitationDeclinedMessage =>
      'Отримувач відхилив ваше запрошення переглянути записи.';

  @override
  String get shareSessionCompleteMessage =>
      'Усі спільні дані безпечно видалено з цього пристрою';

  @override
  String get shareBackHome => 'На головну';

  @override
  String get shareConnectionFailed => 'Не вдалося підключитися';

  @override
  String get shareUnableToConnect =>
      'Не вдалося підключитися. Спробуйте знову.';

  @override
  String get shareNoDataReceived => 'Дані не отримано';

  @override
  String get shareSearchRecords => 'Пошук записів';

  @override
  String get shareNoRecordsMatchFilters => 'Жоден запис не відповідає фільтрам';

  @override
  String get shareNoRecordsAvailable => 'Немає доступних записів';

  @override
  String get shareReceiverViewingRecords => 'Отримувач переглядає записи';

  @override
  String get shareSessionAutoExpire =>
      'Сеанс автоматично завершиться, коли таймер досягне нуля';

  @override
  String get shareRecordsDelivered => 'Записи успішно доставлено';

  @override
  String get shareConnecting => 'Підключення...';

  @override
  String get shareConnectionInterrupted =>
      'З\'єднання перервано, повторне підключення';

  @override
  String get shareSendingRecords => 'Надсилання записів...';

  @override
  String get shareReceivingRecords => 'Отримання записів...';

  @override
  String get shareConfirmExit => 'Підтвердити вихід';

  @override
  String get shareDeleteSharedRecords => 'Видалити спільні записи?';

  @override
  String get shareDeleteWarning =>
      'Спільний запис буде назавжди видалено з цього пристрою. Дію неможливо скасувати';

  @override
  String get shareDeleteAndExit => 'Видалити й вийти';

  @override
  String get shareIncomingTransfer => 'Вхідне передавання';

  @override
  String get shareViewOnlyWarning =>
      'Записи будуть лише для перегляду та автоматично видаляться після виходу';

  @override
  String get shareDecline => 'Відхилити';

  @override
  String get shareAccept => 'Прийняти';

  @override
  String get shareSearchingForDevices => 'Пошук пристроїв поблизу...';

  @override
  String get shareSearchForDevices => 'Пошук пристроїв...';

  @override
  String get shareNoDevicesFound => 'Пристроїв не знайдено';

  @override
  String get shareConnectionIssue => 'Проблема зі з\'єднанням';

  @override
  String get shareWifiDirectUnresponsive =>
      'WiFi Direct не відповідає на цьому пристрої.';

  @override
  String get shareWifiToggleHint =>
      'WiFi Direct не відповідає. Вимкніть і знову увімкніть WiFi, потім торкніться Повторити.';

  @override
  String get shareDiscoveryHint =>
      'Переконайтеся, що на іншому пристрої відкрито застосунок MedBat';

  @override
  String get shareProximityHint =>
      'Щоб пристрій-отримувач був видимим, у його налаштуваннях має бути увімкнено Спільний доступ поблизу.';

  @override
  String get shareNoRecordsMatchSelectedFilters =>
      'Жоден запис не відповідає вибраним фільтрам';

  @override
  String get shareNoRecordsForAppliedFilters =>
      'Записів для застосованих фільтрів не знайдено';

  @override
  String get shareTryClearingFilters => 'Спробуйте очистити деякі фільтри';

  @override
  String get shareRecordsPageFiltersNoResults =>
      'Фільтри сторінки записів не дали результатів';

  @override
  String get shareImportOrSyncRecords =>
      'Імпортуйте або синхронізуйте записи, щоб поділитися ними';

  @override
  String get shareSessionTime => 'Час сеансу';

  @override
  String get shareSetAsDefault => 'Встановити за замовчуванням';

  @override
  String get shareRecordsButton => 'Поділитися записами';

  @override
  String get shareSelectRecordsToShare =>
      'Виберіть записи для спільного доступу';

  @override
  String get shareEndSession => 'Завершити сеанс';

  @override
  String get shareRequestTenMin => 'Запросити +10 хв';

  @override
  String get shareWaitingForResponse => 'Очікування відповіді...';

  @override
  String get shareAddMoreTime => 'Додати більше часу';

  @override
  String get shareSessionExpiresIn => 'Сеанс завершиться через';

  @override
  String get shareExtensionRequestedTitle => 'Запитано продовження';

  @override
  String get shareHoursLabel => 'год';

  @override
  String get shareMinLabel => 'хв';

  @override
  String shareSelectedCount(int count) {
    return 'Вибрано $count';
  }

  @override
  String shareRecordCount(int recordCount) {
    return '$recordCount запис(ів)';
  }

  @override
  String shareSharedFrom(String source) {
    return 'поділено з $source';
  }

  @override
  String shareFoundDevices(int count) {
    return 'Знайдено $count пристрій(ів)';
  }

  @override
  String shareRetryingCount(int retryCount) {
    return 'Повторна спроба ($retryCount/3)...';
  }

  @override
  String shareDeviceWantsToShare(String deviceName) {
    return '$deviceName хоче поділитися з вами записами';
  }

  @override
  String shareExtensionsUsed(int used, int max) {
    return 'Використано $used/$max продовжень';
  }

  @override
  String shareDurationHoursMinutes(int hours, int minutes) {
    return '$hours год $minutes хв';
  }

  @override
  String shareDurationHours(int hours) {
    return '$hours год';
  }

  @override
  String shareDurationMinutes(int minutes) {
    return '$minutes хв';
  }

  @override
  String shareTimerHoursMinutesSeconds(int hours, int minutes, int seconds) {
    return '$hours год $minutes хв $seconds с';
  }

  @override
  String shareTimerMinutesSeconds(int minutes, int seconds) {
    return '$minutes хв $seconds с';
  }

  @override
  String shareTimerSeconds(int seconds) {
    return '$seconds с';
  }

  @override
  String shareMinuteCount(int minutes) {
    return '$minutes хв';
  }

  @override
  String shareSecondsCount(int seconds) {
    return '$seconds с';
  }

  @override
  String shareExtensionRequestMessage(String peerRole, String duration) {
    return '$peerRole хоче продовжити сеанс на $duration';
  }

  @override
  String shareExtensionDurationRequested(String duration) {
    return 'Запитано $duration';
  }

  @override
  String get aiProviderSectionTitle => 'Провайдер ШІ';

  @override
  String get aiProviderSectionDescription =>
      'Оберіть, як оброблятимуться медичні документи. Хмарний ШІ надсилає дані документів до Google Vertex AI (Gemini). Локальний ШІ залишає все на вашому пристрої.';

  @override
  String get aiProviderAuto => 'Авто';

  @override
  String get aiProviderAutoDescription =>
      'Використовувати хмарний ШІ, коли доступний, інакше — локальний.';

  @override
  String get aiProviderOnDevice => 'На пристрої';

  @override
  String get aiProviderOnDeviceDescription =>
      'Обробляти документи локально завантаженою моделлю.';

  @override
  String get aiProviderCloud => 'Хмара';

  @override
  String get aiProviderCloudDescription =>
      'Обробляти документи через Google Vertex AI (Gemini).';

  @override
  String get aiCloudConsentTitle => 'Дозволити хмарну обробку медичних даних';

  @override
  String get aiCloudConsentDescription =>
      'Зображення та текст документів буде надіслано до Google Vertex AI для обробки. Ці дані можуть залишити ваш пристрій і підпадають під умови Google. Увімкніть, лише якщо ви надаєте згоду.';

  @override
  String get aiCloudConsentRequired =>
      'Для використання хмарного ШІ потрібна згода.';

  @override
  String get aiCloudFallbackTitle => 'Повертатися до локального ШІ';

  @override
  String get aiCloudFallbackDescription =>
      'Якщо хмарний запит не вдасться, повторіть на телефоні (потрібна завантажена модель).';

  @override
  String get aiCloudActiveTitle => 'Хмарний ШІ активний';

  @override
  String get aiCloudActiveDescription =>
      'Документи оброблятимуться в хмарі. Локальна модель не потрібна.';

  @override
  String get aiCloudModelLabel => 'Хмарна модель';

  @override
  String get aiLocalSettingsCloudInfo =>
      'Локальні параметри продуктивності приховані, поки активний хмарний ШІ.';

  @override
  String get showLess => 'Показати менше';

  @override
  String get importLabel => 'Імпорт';

  @override
  String get heartRate => 'Пульс';

  @override
  String get bloodPressure => 'Кров\'яний тиск';

  @override
  String get temperature => 'Температура';

  @override
  String get bloodOxygen => 'Кисень у крові';

  @override
  String get respiratoryRate => 'Частота дихання';

  @override
  String get weight => 'Вага';

  @override
  String get height => 'Зріст';

  @override
  String get bmi => 'ІМТ';

  @override
  String get bloodGlucose => 'Глюкоза крові';

  @override
  String get systolicBloodPressure => 'Систолічний тиск';

  @override
  String get diastolicBloodPressure => 'Діастолічний тиск';

  @override
  String get allergies => 'Алергії';

  @override
  String get medications => 'Ліки';

  @override
  String get healthIssues => 'Стан здоров\'я';

  @override
  String get immunizations => 'Щеплення';

  @override
  String get careTeam => 'Команда лікарів';

  @override
  String get clinicalNotes => 'Клінічні нотатки';

  @override
  String get files => 'Файли';

  @override
  String get labResults => 'Результати аналізів';

  @override
  String get facilities => 'Заклади';

  @override
  String get healthGoals => 'Цілі здоров\'я';

  @override
  String get demographics => 'Демографічні дані';

  @override
  String get procedures => 'Процедури';

  @override
  String get healthInsurance => 'Медичне страхування';

  @override
  String get noRecordsSelected => 'Записи не вибрано';

  @override
  String get select => 'Вибрати';

  @override
  String selectedRecordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вибрано $count записів',
      many: 'Вибрано $count записів',
      few: 'Вибрано $count записи',
      one: 'Вибрано 1 запис',
    );
    return '$_temp0';
  }

  @override
  String get recordDetails => 'Деталі запису';

  @override
  String get encounterDetails => 'Деталі візиту';

  @override
  String get relatedResources => 'Пов\'язані ресурси';

  @override
  String get viewDocument => 'Переглянути документ';

  @override
  String get basicInformation => 'Основна інформація';

  @override
  String get contactInformation => 'Контактна інформація';

  @override
  String get additionalInformation => 'Додаткова інформація';

  @override
  String get status => 'Статус';

  @override
  String get dateOfBirth => 'Дата народження';

  @override
  String get birthSex => 'Стать при народженні';

  @override
  String get maritalStatus => 'Сімейний стан';

  @override
  String get race => 'Раса';

  @override
  String get ethnicity => 'Етнічна приналежність';

  @override
  String get address => 'Адреса';

  @override
  String get phone => 'Телефон';

  @override
  String get email => 'Електронна пошта';

  @override
  String get multipleBirth => 'Багатоплідна вагітність';

  @override
  String get mothersMaidenName => 'Дівоче прізвище матері';

  @override
  String get birthPlace => 'Місце народження';

  @override
  String get identifiers => 'Ідентифікатори';

  @override
  String get medicalRecordNumber => 'Номер медичної картки';

  @override
  String get driversLicenseNumber => 'Номер водійського посвідчення';

  @override
  String get passportNumber => 'Номер паспорта';

  @override
  String get generalPractitioner => 'Сімейний лікар';

  @override
  String get managingOrganization => 'Організація-управитель';

  @override
  String get birthDate => 'Дата народження';

  @override
  String get relationship => 'Відносини';

  @override
  String get qualification => 'Кваліфікація';

  @override
  String get languages => 'Мови';

  @override
  String get fax => 'Факс';

  @override
  String get period => 'Період';

  @override
  String get lastUpdated => 'Останнє оновлення';

  @override
  String get category => 'Категорія';

  @override
  String get members => 'Учасники';

  @override
  String get reason => 'Причина';

  @override
  String get notes => 'Нотатки';

  @override
  String get unknown => 'Невідомо';

  @override
  String get active => 'Активний';

  @override
  String get inactive => 'Неактивний';

  @override
  String get yes => 'Так';

  @override
  String get no => 'Ні';

  @override
  String birthOrder(int index) {
    return 'Так (порядок народження: $index)';
  }

  @override
  String get adverseEvent => 'Небажана подія';

  @override
  String get binary => 'Двійковий файл';

  @override
  String get claim => 'Претензія';

  @override
  String get coverage => 'Покриття';

  @override
  String get documentReference => 'Документ';

  @override
  String get encounter => 'Візит';

  @override
  String get explanationOfBenefit => 'Пояснення виплат';

  @override
  String get goal => 'Ціль';

  @override
  String get immunization => 'Щеплення';

  @override
  String get location => 'Місце';

  @override
  String get media => 'Медіа';

  @override
  String get medication => 'Ліки';

  @override
  String get medicationAdministration => 'Введення ліків';

  @override
  String get medicationDispense => 'Видача ліків';

  @override
  String get medicationRequest => 'Призначення ліків';

  @override
  String get practitionerRole => 'Роль лікаря';

  @override
  String get relatedPerson => 'Пов\'язана особа';

  @override
  String get serviceRequest => 'Запит на послугу';

  @override
  String get specimen => 'Зразок';

  @override
  String get generalResource => 'Ресурс';

  @override
  String get documentImportUnavailableWeb =>
      'Імпорт документів поки недоступний у вебверсії. Скористайтеся мобільним або настільним застосунком.';

  @override
  String get imageImportUnavailableWeb =>
      'Імпорт зображень поки недоступний у вебверсії. Скористайтеся мобільним або настільним застосунком.';

  @override
  String get failedToImportDocuments =>
      'Не вдалося імпортувати документи. Спробуйте ще раз.';

  @override
  String get failedToImportImages =>
      'Не вдалося імпортувати зображення. Спробуйте ще раз.';

  @override
  String get selectRecordsBeforeSharing => 'Виберіть записи\nперед надсиланням';

  @override
  String deleteResourceType(String type) {
    return 'Видалити: $type';
  }

  @override
  String deleteRelatedSuffix(int count) {
    return '+ $count пов\'язаних';
  }

  @override
  String get viewRelated => 'Показати пов\'язані';

  @override
  String get hideRelated => 'Приховати пов\'язані';

  @override
  String get loadingRelatedResources => 'Завантаження пов\'язаних ресурсів...';

  @override
  String get noRelatedResourcesFound => 'Пов\'язаних ресурсів не знайдено';

  @override
  String get noRelatedResourcesFoundForEncounter =>
      'Для цього візиту не знайдено пов\'язаних ресурсів';

  @override
  String get filters => 'Фільтри';

  @override
  String get timeRange => 'Діапазон часу';

  @override
  String get applyFilters => 'Застосувати фільтри';

  @override
  String get recordType => 'Тип запису';

  @override
  String get selectedRange => 'Вибраний діапазон';

  @override
  String get noRangeSelected => 'Діапазон не вибрано';

  @override
  String get startDate => 'Початок';

  @override
  String get endDate => 'Кінець';

  @override
  String get day => 'День';

  @override
  String get month => 'Місяць';

  @override
  String get year => 'Рік';

  @override
  String get clearDateRange => 'Очистити діапазон дат';

  @override
  String get dateFromPrefix => 'Від';

  @override
  String get dateUntilPrefix => 'До';

  @override
  String get dateLabel => 'Дата';

  @override
  String get endDateAfterStartDate =>
      'Кінцева дата має бути пізніше початкової';

  @override
  String get mediaInfo => 'Інформація про медіа';

  @override
  String get linkToEncounter => 'Прив\'язати до візиту';

  @override
  String get noPdfDataAvailable => 'Дані PDF недоступні';

  @override
  String errorLoadingPdf(String error) {
    return 'Помилка завантаження PDF: $error';
  }

  @override
  String errorOnPage(String page, String error) {
    return 'Помилка на сторінці $page: $error';
  }

  @override
  String get failedToLoadPdfDocument => 'Не вдалося завантажити PDF-документ';

  @override
  String get mediaInformation => 'Інформація про медіа';

  @override
  String get titleLabel => 'Назва:';

  @override
  String get typeLabel => 'Тип:';

  @override
  String get fileSizeLabel => 'Розмір файлу:';

  @override
  String get createdLabel => 'Створено:';

  @override
  String get resourceIdLabel => 'Ідентифікатор ресурсу:';

  @override
  String get close => 'Закрити';

  @override
  String get linkMediaToEncounterDescription =>
      'Прив\'яжіть цей медіаресурс до візиту:';

  @override
  String get encounterIdLabel => 'Ідентифікатор візиту';

  @override
  String get encounterIdHint => 'напр., encounter-123';

  @override
  String get mediaLinkedToEncounterSuccessfully =>
      'Медіа успішно прив\'язано до візиту';

  @override
  String failedToLinkMedia(String error) {
    return 'Не вдалося прив\'язати медіа: $error';
  }

  @override
  String get link => 'Прив\'язати';

  @override
  String get webAttachUnavailable =>
      'Прикріплення файлів поки недоступне у вебверсії. Скористайтеся мобільним або настільним застосунком.';

  @override
  String get couldNotReadSelectedFile =>
      'Не вдалося прочитати вибраний файл. Спробуйте ще раз.';

  @override
  String get failedToAttachFile =>
      'Не вдалося прикріпити файл. Спробуйте ще раз.';

  @override
  String couldNotOpenFile(String message) {
    return 'Не вдалося відкрити файл: $message';
  }

  @override
  String errorOpeningFile(String error) {
    return 'Помилка відкриття файлу: $error';
  }

  @override
  String get failedToLoadImage => 'Не вдалося завантажити зображення';

  @override
  String get timeJustNow => 'Щойно';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count хвилин тому',
      one: '1 хвилину тому',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count годин тому',
      one: '1 годину тому',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count днів тому',
      one: '1 день тому',
    );
    return '$_temp0';
  }

  @override
  String get chooseRecordsForDashboard =>
      'Виберіть записи, які хочете бачити на своїй панелі.';

  @override
  String get selectAtLeastOneRecordType =>
      'Виберіть принаймні один тип запису, щоб продовжити.';

  @override
  String get chooseVitalsForDashboard =>
      'Виберіть показники здоров\'я, які хочете бачити на своїй панелі.';

  @override
  String get selectAtLeastOneVital =>
      'Виберіть принаймні один показник здоров\'я, щоб продовжити.';

  @override
  String get exportIpsPdf => 'Експортувати IPS (PDF)';

  @override
  String get addIpsToAppleWallet => 'Додати IPS до Apple Wallet';

  @override
  String get addIpsToGoogleWallet => 'Додати IPS до Google Wallet';

  @override
  String get gotIt => 'Зрозуміло';

  @override
  String get userFallback => 'Користувач';

  @override
  String get sources => 'Джерела';

  @override
  String get allSources => 'Усі джерела';

  @override
  String uploadedOn(String date) {
    return 'Завантажено $date';
  }

  @override
  String deleteSourceConfirm(String name) {
    return 'Ви впевнені, що хочете видалити\n«$name»?';
  }

  @override
  String get notifications => 'Сповіщення';

  @override
  String get noNotifications => 'Немає сповіщень';

  @override
  String get processingDone => 'Обробку завершено';

  @override
  String downloadingProgress(String progress) {
    return 'Завантаження... $progress%';
  }

  @override
  String get cancelDownload => 'Скасувати завантаження';

  @override
  String get cancelDownloadConfirm =>
      'Ви впевнені, що хочете скасувати завантаження AI-моделі? Ви можете відновити його пізніше.';

  @override
  String get continueLabel => 'Продовжити';

  @override
  String get emergencyMedicalId => 'Екстрена медична картка';

  @override
  String get emergencyPhone => 'Екстрений телефон';

  @override
  String get medicalConditions => 'Медичні стани';

  @override
  String get importFile => 'Імпортувати файл';

  @override
  String get importDocument => 'Імпортувати документ';

  @override
  String get pickImageFromGallery => 'Вибрати зображення з галереї';

  @override
  String get scanDocument => 'Сканувати документ';

  @override
  String get activeImportSessions => 'Активні сесії імпорту:';

  @override
  String get activeScanSessions => 'Активні сесії сканування:';

  @override
  String get noImportsYet => 'Ще немає імпортів';

  @override
  String get noScansYet => 'Ще немає сканувань';

  @override
  String get importOrScanDocuments =>
      'Імпортуйте або скануйте документи, щоб почати';

  @override
  String get scanOrImportDocuments =>
      'Скануйте або імпортуйте документи, щоб почати';

  @override
  String get noReadableFilesSelected =>
      'Не вибрано жодного читабельного файлу.';

  @override
  String get openingScanner => 'Відкриття сканера...';

  @override
  String get deleteResources => 'Видалити ресурси';

  @override
  String get switchToDiagnosticReport => 'Перемкнути на діагностичний звіт';

  @override
  String get switchToEncounter => 'Перемкнути на візит';

  @override
  String get continueWithoutAiBackground =>
      'Продовжити без AI (завантаження у фоні)';

  @override
  String get continueUsingApp => 'Продовжити користування застосунком';

  @override
  String get attachDocumentWithoutProcessing =>
      'Я хочу прикріпити документ без обробки';

  @override
  String get downloadInBackgroundHint =>
      'Можна перейти на інший екран — завантаження продовжиться у фоні.\nПеревіряйте прогрес у сповіщеннях.';

  @override
  String get documentPreview => 'Перегляд документа';

  @override
  String get fileNotFound => 'Файл не знайдено';

  @override
  String get fileIsEmpty => 'Файл порожній';

  @override
  String filePathLabel(String path) {
    return 'Шлях: $path';
  }

  @override
  String get previewDocument => 'Переглянути документ';

  @override
  String get summaryTitle => 'Підсумок';

  @override
  String totalPagesAvailable(int count) {
    return 'Усього: доступно $count сторінок для обробки';
  }

  @override
  String get download => 'Завантажити';

  @override
  String get tapToSelect => 'Торкніться, щоб вибрати';

  @override
  String get logsTitle => 'Журнали';

  @override
  String get fileLabel => 'Файл';

  @override
  String get logsCopied => 'Журнали скопійовано';

  @override
  String get waitingForLogs => 'Очікування журналів...';

  @override
  String get cameraPermissionRequiredTitle => 'Потрібен дозвіл на камеру';

  @override
  String get cameraPermissionRequiredMessage =>
      'Застосунку потрібен доступ до камери для сканування. Надайте дозвіл, щоб продовжити.';

  @override
  String get cameraPermissionDeniedTitle => 'Доступ до камери заборонено';

  @override
  String get cameraPermissionDeniedMessage =>
      'Доступ до камери остаточно заборонено. Увімкніть його в налаштуваннях, щоб користуватися сканером.';

  @override
  String attachedDocumentsToEncounter(int count) {
    return 'Успішно прикріплено документів до візиту: $count.';
  }

  @override
  String get viewRecords => 'Переглянути записи';

  @override
  String get errorTitle => 'Помилка';

  @override
  String get somethingWentWrong => 'Щось пішло не так';

  @override
  String get canceling => 'Скасування...';

  @override
  String get waitingForAi => 'Очікування завершення AI...';

  @override
  String get deleteSessionTitle => 'Видалити сесію';

  @override
  String get deleteSessionMessage =>
      'Ви впевнені, що хочете видалити цю сесію?';

  @override
  String get delete => 'Видалити';

  @override
  String get create => 'Створити';

  @override
  String get currentPatientSource => 'Поточний пацієнт і джерело';

  @override
  String get patientSourceInformation => 'Інформація про пацієнта та джерело';

  @override
  String get noPatientsAvailable => 'Немає доступних пацієнтів';

  @override
  String get selectPatient => 'Вибрати пацієнта';

  @override
  String get searchEncounters => 'Пошук візитів...';

  @override
  String get noEncountersFound => 'Візитів не знайдено';

  @override
  String get createEncounterFirstHint =>
      'Спочатку створіть новий візит або виберіть іншого пацієнта.';

  @override
  String get createEncounter => 'Створити візит';

  @override
  String newEncounterWithName(String name) {
    return 'Новий візит: $name';
  }

  @override
  String get encounterName => 'Назва візиту';

  @override
  String get pleaseEnterEncounterName => 'Введіть назву візиту';

  @override
  String get enterEncounterName => 'Введіть назву візиту';

  @override
  String get statusPending => 'Очікує';

  @override
  String get statusProcessingPatient => 'Обробка пацієнта';

  @override
  String get statusPatientExtracted => 'Пацієнта вилучено';

  @override
  String get statusDraft => 'Чернетка';

  @override
  String get statusCancelled => 'Скасовано';

  @override
  String get mediumConfidence => 'Середня впевненість';

  @override
  String get lowConfidence => 'Низька впевненість';

  @override
  String get mappingOrganizationName => 'Назва організації';

  @override
  String get mappingConditionName => 'Назва стану';

  @override
  String get mappingOnsetDate => 'Дата початку';

  @override
  String get mappingClinicalStatus => 'Клінічний статус';

  @override
  String get mappingMedicationName => 'Назва ліків';

  @override
  String get mappingDosage => 'Дозування';

  @override
  String get mappingObservationName => 'Назва спостереження';

  @override
  String get mappingValue => 'Значення';

  @override
  String get mappingUnit => 'Одиниця';

  @override
  String get mappingReferenceRange => 'Референсний діапазон';

  @override
  String get mappingReportName => 'Назва звіту';

  @override
  String get mappingConclusion => 'Висновок';

  @override
  String get mappingIssuedDate => 'Дата видачі';

  @override
  String get mappingSubstance => 'Речовина';

  @override
  String get mappingManifestation => 'Прояв';

  @override
  String get mappingPractitionerName => 'Ім\'я лікаря';

  @override
  String get mappingSpecialty => 'Спеціальність';

  @override
  String get mappingIdentifier => 'Ідентифікатор';

  @override
  String get mappingProcedureName => 'Назва процедури';

  @override
  String get mappingPerformedDate => 'Дата виконання';

  @override
  String get mappingStartDate => 'Дата початку';

  @override
  String get bloodPressurePanel => 'Панель артеріального тиску';

  @override
  String get noPatientsAvailableYet =>
      'Ще немає доступних пацієнтів. Спочатку створіть пацієнта.';

  @override
  String get unableToLoadPatients =>
      'Не вдалося завантажити пацієнтів. Спробуйте ще раз.';

  @override
  String get chooseJsonFileWithFhir => 'Виберіть файл .json із ресурсами FHIR.';

  @override
  String get selectedFileNotFound => 'Не вдалося знайти вибраний файл.';

  @override
  String get selectedFileCouldNotBeRead =>
      'Не вдалося прочитати вибраний файл.';

  @override
  String get selectedFileTooLarge =>
      'Вибраний файл завеликий. Максимальний розмір — 25 МБ.';

  @override
  String get selectedFileNotUtf8 =>
      'Вибраний файл не є коректним текстом UTF-8.';

  @override
  String get failedToReadSelectedFile => 'Не вдалося прочитати вибраний файл.';

  @override
  String get selectPatientBeforeImport => 'Виберіть пацієнта перед імпортом.';

  @override
  String get chooseJsonFileBeforeImport =>
      'Виберіть файл .json перед імпортом.';

  @override
  String get importFailedCheckFile =>
      'Не вдалося імпортувати. Перевірте файл і спробуйте ще раз.';

  @override
  String get importCompleted => 'Імпорт завершено';

  @override
  String importedResourcesForPatient(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Імпортовано $count ресурсів для $name.',
      one: 'Імпортовано 1 ресурс для $name.',
    );
    return '$_temp0';
  }

  @override
  String skippedPatientResources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ресурсів Patient із файлу прив\'язано до вибраного пацієнта замість створення дублікатів.',
      one:
          '1 ресурс Patient із файлу прив\'язано до вибраного пацієнта замість створення дубліката.',
    );
    return '$_temp0';
  }

  @override
  String get importFhirFile => 'Імпортувати файл FHIR';

  @override
  String get chooseJsonFileHint =>
      'Виберіть файл .json із ресурсами FHIR і пацієнта, якому належать ці ресурси.';

  @override
  String get loadingPatients => 'Завантаження пацієнтів...';

  @override
  String get openingFilePicker => 'Відкриття вибору файлів...';

  @override
  String get chooseJsonFile => 'Вибрати файл .json';

  @override
  String get chooseAnotherFile => 'Вибрати інший файл';

  @override
  String get scanQrCodeTitle => 'Сканувати QR-код';

  @override
  String get scanQrCodeDescription =>
      'Скануйте QR-код із сервера Fasten, щоб встановити захищене з\'єднання.';

  @override
  String get serverConnection => 'Підключення до сервера';

  @override
  String get serverLabel => 'Сервер';

  @override
  String get expiresLabel => 'Спливає';

  @override
  String get syncingEllipsis => 'Синхронізація...';

  @override
  String get syncSuccessMessage => 'Дані успішно синхронізовано!';

  @override
  String get syncErrorConnection =>
      'Не вдалося підключитися. Перевірте мережу та спробуйте ще раз.';

  @override
  String get syncErrorEndpoint =>
      'Кінцеву точку синхронізації не знайдено. Перевірте конфігурацію сервера.';

  @override
  String get syncErrorAuth => 'Помилка автентифікації. Перевірте токен.';

  @override
  String get syncErrorFormat => 'Невірний формат даних синхронізації';

  @override
  String syncErrorGeneric(String error) {
    return 'Помилка синхронізації даних: $error';
  }

  @override
  String get cameraAccessHttps =>
      'Доступ до камери потребує HTTPS або localhost.';

  @override
  String get cameraPreviewInitFailed =>
      'Не вдалося ініціалізувати попередній перегляд камери.';

  @override
  String get cameraNoFrames =>
      'Камера не почала передавати кадри. Спробуйте ще раз.';

  @override
  String get cameraPreviewNotReady =>
      'Попередній перегляд камери ще не готовий. Спробуйте ще раз.';

  @override
  String get failedToCapturePhoto =>
      'Не вдалося зробити фото. Спробуйте ще раз.';

  @override
  String get cameraAccessDeniedBrowser =>
      'Доступ до камери заборонено. Дозвольте доступ у браузері та спробуйте ще раз.';

  @override
  String get noCameraFound => 'На цьому пристрої камеру не знайдено.';

  @override
  String get cameraInUse => 'Камера вже використовується іншим застосунком.';

  @override
  String get unableToAccessCameraRetry =>
      'Не вдалося отримати доступ до камери. Спробуйте ще раз.';

  @override
  String get switchCamera => 'Перемкнути камеру';

  @override
  String get takePhoto => 'Зробити фото';

  @override
  String failedToCreateEncounter(String error) {
    return 'Не вдалося створити візит: $error';
  }

  @override
  String get unknownPatient => 'Невідомий пацієнт';

  @override
  String get attachedDocuments => 'Прикріплені документи';

  @override
  String failedToAttachDocuments(String error) {
    return 'Не вдалося прикріпити документи: $error';
  }

  @override
  String get scanNotSupported =>
      'Сканування документів не підтримується на цій платформі.';

  @override
  String get failedToSavePdf => 'Не вдалося зберегти PDF';

  @override
  String scannerError(String message) {
    return 'Помилка сканера: $message';
  }

  @override
  String get unknownErrorOccurred => 'Сталася невідома помилка';

  @override
  String get scanCancelled => 'Сканування документа скасовано';

  @override
  String get scannerNotAvailable =>
      'Сканер документів недоступний на цьому пристрої';

  @override
  String get cameraPermissionRequired =>
      'Потрібен дозвіл на камеру. Надайте доступ до камери у запиті.';

  @override
  String get cameraPermissionRequiredShort =>
      'Потрібен дозвіл на камеру. Надайте доступ до камери.';

  @override
  String get unableToAccessCamera =>
      'Не вдалося отримати доступ до камери. Переконайтеся, що камера працює.';

  @override
  String get failedToScan => 'Не вдалося відсканувати. Спробуйте ще раз.';

  @override
  String get noImagesGenerated =>
      'Під час сканування не створено зображень. Спробуйте відсканувати ще раз.';

  @override
  String get cloudAiUnavailable =>
      'Хмарний AI недоступний. Увійдіть і ввімкніть хмарну обробку в налаштуваннях.';

  @override
  String get noValidFilesFound => 'Не знайдено валідних файлів';

  @override
  String get noReadableFilesFound => 'Не знайдено читабельних файлів';

  @override
  String failedToImportDocument(String error) {
    return 'Не вдалося імпортувати документ: $error';
  }

  @override
  String patientInfoExtracted(String source) {
    return 'Дані пацієнта ($source) вилучено';
  }

  @override
  String get documentLabel => 'Документ';

  @override
  String get modelCheckError =>
      'Під час перевірки наявності моделі сталася помилка';

  @override
  String downloadingModel(String name) {
    return 'Завантаження $name';
  }

  @override
  String get startingDownload => 'Початок завантаження...';

  @override
  String modelReady(String name) {
    return '$name готово';
  }

  @override
  String modelDownloaded(String name) {
    return '$name успішно завантажено.';
  }

  @override
  String get downloadFailed => 'Помилка завантаження';

  @override
  String get downloadFailedTitle => 'Не вдалося завантажити';

  @override
  String get downloadFailedDescription =>
      'Не вдалося завантажити AI-модель. Перевірте з\'єднання та спробуйте ще раз.';

  @override
  String get downloadCancelled => 'Завантаження скасовано';

  @override
  String get downloadInterrupted => 'Завантаження перервано. Спробуйте ще раз.';

  @override
  String get aiModelDownloadCancelled => 'Завантаження AI-моделі скасовано';

  @override
  String pageOfTotal(int current, int total) {
    return '$current з $total';
  }

  @override
  String get copy => 'Копіювати';

  @override
  String get clear => 'Очистити';

  @override
  String get shareStatusReady => 'Готово до надсилання';

  @override
  String get shareStatusEnablePermissions =>
      'Увімкніть дозволи в налаштуваннях';

  @override
  String get shareStatusSelectionRequired => 'Виберіть принаймні один запис';

  @override
  String get shareStatusScanningDevices => 'Пошук пристроїв...';

  @override
  String get shareStatusLookingForDevices => 'Пошук пристроїв поблизу...';

  @override
  String get shareStatusPreparingRecords => 'Підготовка записів...';

  @override
  String get shareStatusFailedPrepareFiles =>
      'Не вдалося підготувати файли до надсилання';

  @override
  String shareStatusConnectingTo(String name) {
    return 'Підключення до $name...';
  }

  @override
  String shareStatusTransferring(int percent) {
    return 'Передача $percent%';
  }

  @override
  String get shareStatusMonitoringViewing =>
      'Отримувач переглядає записи — сеанс monitored';

  @override
  String get shareStatusWaitingForAccept =>
      'Записи надіслано — очікування підтвердження отримувача';

  @override
  String get shareStatusTransferFailed => 'Помилка передачі';

  @override
  String get shareStatusTransferCancelled => 'Передачу скасовано';

  @override
  String get shareStatusInvitationRejected => 'Запрошення відхилено';

  @override
  String get shareStatusFailedParseData => 'Не вдалося обробити отримані дані';

  @override
  String get shareStatusProcessingReceived => 'Обробка отриманих записів...';

  @override
  String get shareStatusFailedParseFile => 'Не вдалося обробити отриманий файл';

  @override
  String shareStatusViewingRecordsFrom(int count, String name) {
    return 'Перегляд записів ($count) від $name';
  }

  @override
  String shareStatusViewingRecordsCount(int count) {
    return 'Перегляд записів: $count';
  }

  @override
  String get shareStatusExitConfirm =>
      'Ви впевнені, що хочете вийти? Дані буде видалено.';

  @override
  String get shareStatusDataDeleted => 'Дані безпечно видалено';

  @override
  String get shareStatusSessionExpired => 'Сеанс завершився';

  @override
  String get shareStatusTerminatingRemote => 'Завершення віддаленого сеансу...';

  @override
  String get shareStatusSessionTerminated => 'Сеанс завершено';

  @override
  String get shareStatusRemoteSessionTerminated => 'Віддалений сеанс завершено';

  @override
  String get shareStatusExtensionDeclined => 'Запит на продовження відхилено';

  @override
  String get shareStatusReceiverDeclined => 'Отримувач відхилив запрошення';

  @override
  String get shareStatusNoData => 'Немає доступних даних';

  @override
  String get shareIncomingHealthRecords => 'Вхідні медичні записи';

  @override
  String shareWantsToShareHealthRecords(String deviceName) {
    return '$deviceName хоче поділитися з вами медичними записами';
  }

  @override
  String get sharePermissionExplanationIos =>
      'Щоб ділитися записами з пристроями поблизу, MedBat потрібен доступ до:\n\n• Bluetooth — для виявлення та підключення до пристроїв поблизу\n\nЦе дає змогу безпечно ділитися медичними записами з іншими пристроями поблизу.';

  @override
  String get sharePermissionExplanationAndroid =>
      'Щоб ділитися записами з пристроями поблизу, MedBat потрібен доступ до:\n\n• Bluetooth — для виявлення та підключення до пристроїв поблизу\n• Геолокація/пристрої поблизу — потрібно Android для пошуку Bluetooth- і WiFi Direct-пристроїв\n\nВаше місцезнаходження ніколи не зберігається й не передається.';

  @override
  String get sharePermissionDeniedMessage =>
      'Надайте всі дозволи, щоб ділитися записами з пристроями поблизу.';

  @override
  String get sharePermissionPermanentlyDeniedMessage =>
      'Деякі дозволи відхилено. Увімкніть їх у налаштуваннях, щоб користуватися цією функцією.';

  @override
  String get shareProximity => 'Спільний доступ поблизу';

  @override
  String get shareProximityAdvertise => 'Рекламувати для пристроїв поблизу';

  @override
  String get allow => 'Дозволити';

  @override
  String get sendFeedback => 'Надішліть нам відгук';

  @override
  String get aiModelDownloadBackground => 'Завантаження продовжується у фоні';

  @override
  String get verifyScanDetails =>
      'Перевірте правильність даних. За потреби повторіть сканування.';

  @override
  String get scanSomeFieldsUnreadable =>
      'Деякі поля не вдалося прочитати. Спробуйте чіткіше фото.';

  @override
  String get scanDocumentUnreadable =>
      'Не вдалося прочитати документ. Перефотографуйте з кращим освітленням.';

  @override
  String get aiModelAdvancedName => 'Розширена медична';

  @override
  String get aiModelStandardName => 'Стандартна';

  @override
  String get aiModelAdvancedDescription =>
      'Вища точність, більше завантаження (~2,5 ГБ)';

  @override
  String get aiModelStandardDescription => 'Швидка й легка (~1,1 ГБ)';

  @override
  String get areYouSure => 'Ви впевнені?';

  @override
  String get selectAtLeastOneItem =>
      'Виберіть принаймні один елемент, щоб продовжити.';

  @override
  String couldNotOpenPdf(String message) {
    return 'Не вдалося відкрити PDF: $message';
  }

  @override
  String errorOpeningPdf(String error) {
    return 'Помилка відкриття PDF: $error';
  }

  @override
  String get notViewableFile => 'Цей ресурс не є переглядовим файлом';

  @override
  String get noFilePathFound => 'Не знайдено шлях до файлу';

  @override
  String get countryAustria => 'Австрія';

  @override
  String get countryFrance => 'Франція';

  @override
  String get countryGermany => 'Німеччина';

  @override
  String get countryItaly => 'Італія';

  @override
  String get countryNetherlands => 'Нідерланди';

  @override
  String get countryPoland => 'Польща';

  @override
  String get countryRomania => 'Румунія';

  @override
  String get countrySpain => 'Іспанія';

  @override
  String get countrySweden => 'Швеція';

  @override
  String get countrySwitzerland => 'Швейцарія';

  @override
  String get countryUnitedKingdom => 'Велика Британія';

  @override
  String get countryUnitedStates => 'США';

  @override
  String get privacyEffectiveDateValue => '1 вересня 2025 р.';

  @override
  String get privacyCorePrincipleIntroBefore =>
      'Найважливіше, що варто знати: ми, розробники ';

  @override
  String get privacyCorePrincipleIntroAfter =>
      ', не збираємо, не зберігаємо та не маємо доступу до вашої особистої чи медичної інформації. Наш застосунок повністю працює на вашому пристрої.';

  @override
  String get privacyNoCloudProcessing =>
      '✅ Без хмарної обробки: усі обчислення, впорядкування даних та інші функції виконуються локально на вашому телефоні чи планшеті.';

  @override
  String get privacyNoDeveloperAccess =>
      '✅ Без доступу розробників: ми не можемо бачити, отримувати доступ або експортувати ваші дані. Вони ніколи не надсилаються на наші сервери.';

  @override
  String get privacyYouAreInControl =>
      '✅ Ви контролюєте: ваша інформація зберігається в захищеному приватному сховищі застосунку на вашому пристрої, доступ до якого маєте лише ви.';

  @override
  String get privacyNotCollectIntroBefore =>
      'Щоб було цілком зрозуміло: наш застосунок навмисно створений так, щоб не отримувати доступ до ваших особистих даних. Ми ';

  @override
  String get privacyDoNot => 'не ';

  @override
  String get privacyNotCollectIntroAfter =>
      ' збираємо, не зберігаємо, не пов’язуємо та не обробляємо жодної інформації, яку можна пов’язати з вами.';

  @override
  String get privacyPersonalIdentifiers =>
      'Особисті ідентифікатори: ми не отримуємо доступ і не зберігаємо ваше ім’я, електронну пошту, номер телефону, контакти чи будь-яку іншу інформацію про особистий обліковий запис з вашого пристрою.';

  @override
  String get privacyHealthInformation =>
      'Медична інформація: будь-які медичні записи, стани, ліки чи інші дані, які ви імпортуєте, належать лише вам. Ми не маємо до них доступу.';

  @override
  String get privacyNoCrossReferencingBefore =>
      'Без перехресних посилань: застосунок працює ізольовано. Він ';

  @override
  String get privacyDoesNot => 'не ';

  @override
  String get privacyNoCrossReferencingAfter =>
      ' сканує, індексує чи зіставляє ваші медичні дані з будь-якою іншою особистою інформацією на телефоні (наприклад, контактами, ім’ям чи номером телефону). Його єдина задача — упорядковувати надані вами записи.';

  @override
  String get privacyUsageAnalytics =>
      'Аналітика використання: ми не відстежуємо, як ви користуєтеся застосунком, які кнопки натискаєте чи скільки часу проводите на певних екранах.';

  @override
  String get privacyOnlyDataProcessedBefore =>
      'Єдині дані, які обробляє застосунок, — це медична інформація, ';

  @override
  String get privacyYouChooseToImport => 'яку ви вирішите імпортувати';

  @override
  String get privacyOnlyDataProcessedAfter =>
      ' до неї. Це можна зробити такими способами:';

  @override
  String get privacyAddDocuments =>
      'Ви можете додавати медичні документи (наприклад, PDF-файли результатів аналізів або виписок) безпосередньо в застосунок за допомогою стандартних функцій мобільної ОС:';

  @override
  String get privacyScanningBullet =>
      'Сканування: використання камери пристрою для сканування фізичного документа в застосунку.';

  @override
  String get privacyShareActionBefore =>
      'Меню «Поділитися»: вибір файлу з іншого застосунку (наприклад, пошти, фото чи файлового менеджера) і «надсилання» його безпосередньо до ';

  @override
  String get privacyShareActionAfter => '.';

  @override
  String get privacyLocalProcessingBefore =>
      'Після імпорту документа застосунок обробляє його локально на вашому пристрої у фоновому режимі. Він структурує інформацію відповідно до ';

  @override
  String get privacyLocalProcessingAfter =>
      ' стандарту, щоб зробити її корисною та впорядкованою. Увесь процес відбувається на вашому пристрої; документ і структуровані дані ніколи його не залишають.';

  @override
  String get privacyFastenIntroBefore =>
      'Наш застосунок дає змогу об’єднати медичні записи, підключившись до ';

  @override
  String get privacyFastenIntroAfter =>
      ', прозорої платформи з відкритим кодом.';

  @override
  String get privacyFastenOpenSource =>
      'Відкритий код і локальне розгортання: FastenHealth OnPrem — це програмне забезпечення з відкритим кодом, яке контролюєте ви або довірена особа. Це забезпечує винятковий рівень приватності.';

  @override
  String get privacyFastenDownloadBefore =>
      'Завантаження безпосередньо на пристрій: коли ви авторизуєте підключення, ваші медичні записи завантажуються ';

  @override
  String get privacyFastenDownloadBold =>
      'безпосередньо з вашого екземпляра FastenHealth OnPrem на ваш пристрій';

  @override
  String get privacyFastenDownloadAfter =>
      '. Наш застосунок — лише посередник; ваші дані ніколи не проходять через наші сервери.';

  @override
  String get privacyDataUseIntro =>
      'Оскільки всі ваші дані зберігаються на пристрої, застосунок «використовує» їх лише для допомоги в упорядкуванні та перегляді записів. Це включає:';

  @override
  String get privacyProcessBullet =>
      'Обробка та структурування імпортованих або сканованих документів.';

  @override
  String get privacyDisplayBullet =>
      'Відображення ваших медичних записів, результатів аналізів та історії ліків.';

  @override
  String get privacyNoAdvertising =>
      'Ми не використовуємо вашу інформацію для реклами, досліджень чи будь-яких інших цілей.';

  @override
  String get privacyStorageBullet =>
      'Зберігання: усі ваші дані зберігаються в захищеному ізольованому сховищі застосунку на вашому пристрої. Вони настільки захищені, наскільки захищений сам пристрій. Ми наполегливо рекомендуємо захистити пристрій кодом доступу, Face ID або іншою біометрією.';

  @override
  String get privacySharingBullet =>
      'Поширення: ми не поширюємо і не можемо поширювати ваші дані, бо не маємо їх. Якщо ви вирішите експортувати чи поширити дані із застосунку, ви повністю контролюєте, куди вони потраплять.';

  @override
  String get privacyDeletionBullet =>
      'Видалення: ви можете видалити свою інформацію будь-коли із застосунку. Видалення застосунку з пристрою також назавжди видалить усі збережені ним дані.';

  @override
  String get privacyChildrensContent =>
      'Наш сервіс не призначений для осіб віком до 16 років відповідно до Загального регламенту захисту даних (GDPR), що застосовується в Румунії та на території ЄС. Ми свідомо не збираємо особисту інформацію дітей. Якщо вам стало відомо, що дитина надала нам особисту інформацію, зв’яжіться з нами.';

  @override
  String get privacyChangesContent =>
      'Ми можемо час від часу оновлювати цю політику. Якщо ми внесемо суттєві зміни, ми повідомимо вас через застосунок або іншим способом, щоб ви могли ознайомитися зі змінами до їх набрання чинності.';

  @override
  String get privacyContactIntro =>
      'Якщо у вас є запитання або занепокоєння щодо цієї Політики конфіденційності, зв’яжіться з нами за адресою:';

  @override
  String get shareStatusWaitingForSender => 'Очікування відправника...';

  @override
  String shareStatusReceivingFrom(String name) {
    return 'Отримання записів від $name...';
  }

  @override
  String optionalFieldLabel(String label) {
    return '$label (необов’язково)';
  }

  @override
  String get fieldRangeAppliesTo => 'Діапазон застосовується до';

  @override
  String get fieldServicePeriod => 'Період обслуговування';

  @override
  String get fieldEducationProvided => 'Надано навчання';

  @override
  String get fieldVisitType => 'Тип візиту';

  @override
  String get fieldEmergency => 'Невідкладний випадок';

  @override
  String get fieldContainerAdditive => 'Добавка контейнера';

  @override
  String get fieldFocalDevice => 'Цільовий пристрій';

  @override
  String get fieldReceivedAtLab => 'Отримано в лабораторії';

  @override
  String get fieldStatusDate => 'Дата статусу';

  @override
  String get fieldDoseQuantity => 'Кількість дози';

  @override
  String get fieldAsserter => 'Той, хто засвідчив';

  @override
  String get fieldUse => 'Використання';

  @override
  String get fieldFundingSource => 'Джерело фінансування';

  @override
  String get fieldAccessionNumber => 'Номер зразка';

  @override
  String get fieldStage => 'Стадія';

  @override
  String get fieldExpiration => 'Термін дії';

  @override
  String get fieldSupplies => 'Витратні матеріали';

  @override
  String get fieldFormat => 'Формат';

  @override
  String get fieldFastingStatus => 'Стан натщесерце';

  @override
  String get fieldDuration => 'Тривалість';

  @override
  String get fieldPrepared => 'Підготовлено';

  @override
  String get fieldEffective => 'Діє з';

  @override
  String get fieldReportedBy => 'Повідомлено';

  @override
  String get fieldCourseOfTherapy => 'Курс терапії';

  @override
  String get fieldDischargeTo => 'Виписано до';

  @override
  String get fieldParentSpecimen => 'Батьківський зразок';

  @override
  String get fieldInterpreter => 'Перекладач';

  @override
  String get fieldIntent => 'Намір';

  @override
  String get fieldProcedureCode => 'Код процедури';

  @override
  String get fieldContactPhone => 'Контактний телефон';

  @override
  String get fieldCriticality => 'Критичність';

  @override
  String get fieldFollowUp => 'Подальше спостереження';

  @override
  String get fieldMode => 'Режим';

  @override
  String get fieldReport => 'Звіт';

  @override
  String get fieldSpecimenType => 'Тип зразка';

  @override
  String get fieldOrderedBy => 'Замовлено';

  @override
  String get fieldItemsUsed => 'Використані предмети';

  @override
  String get fieldCustodian => 'Розпорядник';

  @override
  String get fieldLifecycleStatus => 'Статус життєвого циклу';

  @override
  String get fieldProvider => 'Постачальник';

  @override
  String get fieldProgramEligibility => 'Право на програму';

  @override
  String get fieldAvailabilityExceptions => 'Винятки доступності';

  @override
  String get fieldRelatedCondition => 'Пов\'язаний стан';

  @override
  String get fieldRefills => 'Повтори';

  @override
  String get fieldPrescribed => 'Призначено';

  @override
  String get fieldReactions => 'Реакції';

  @override
  String get fieldView => 'Вигляд';

  @override
  String get fieldSize => 'Розмір';

  @override
  String get fieldAlsoKnownAs => 'Також відомий як';

  @override
  String get fieldDataAbsentReason => 'Причина відсутності даних';

  @override
  String get fieldCollectionPeriod => 'Період збору';

  @override
  String get fieldSubscriber => 'Абонент';

  @override
  String get fieldGPSCoordinates => 'GPS-координати';

  @override
  String get fieldConclusionCode => 'Код висновку';

  @override
  String get fieldSubpotent => 'Знижена ефективність';

  @override
  String get fieldComplicationDetails => 'Деталі ускладнення';

  @override
  String get fieldExpirationDate => 'Дата завершення';

  @override
  String get fieldDateGiven => 'Дата введення';

  @override
  String get fieldType => 'Тип';

  @override
  String get fieldContentType => 'Тип вмісту';

  @override
  String get fieldLastOccurrence => 'Останній випадок';

  @override
  String get fieldReasonForVisit => 'Причина візиту';

  @override
  String get fieldSpecimens => 'Зразки';

  @override
  String get fieldDocumentStatus => 'Статус документа';

  @override
  String get fieldSeverity => 'Ступінь тяжкості';

  @override
  String get fieldRecorder => 'Той, хто записав';

  @override
  String get fieldHealthcareService => 'Медична послуга';

  @override
  String get fieldPanelComponents => 'Компоненти панелі';

  @override
  String get fieldDependent => 'Утриманець';

  @override
  String get fieldFacility => 'Заклад';

  @override
  String get fieldDimensions => 'Розміри';

  @override
  String get fieldDetected => 'Виявлено';

  @override
  String get fieldReAdmission => 'Повторна госпіталізація';

  @override
  String get fieldPrimarySource => 'Першоджерело';

  @override
  String get fieldSubstitution => 'Заміна';

  @override
  String get fieldVerifiedBy => 'Перевірено';

  @override
  String get fieldLotNumber => 'Номер партії';

  @override
  String get fieldCollectedBy => 'Ким зібрано';

  @override
  String get fieldSubrogation => 'Суброгація';

  @override
  String get fieldRangeNotes => 'Примітки до діапазону';

  @override
  String get fieldEpisodeOfCare => 'Епізод догляду';

  @override
  String get fieldQuantity => 'Кількість';

  @override
  String get fieldContainerType => 'Тип контейнера';

  @override
  String get fieldResultDate => 'Дата результату';

  @override
  String get fieldTarget => 'Ціль';

  @override
  String get fieldAttachmentTitle => 'Назва вкладення';

  @override
  String get fieldWebsite => 'Вебсайт';

  @override
  String get fieldBasedOn => 'На основі';

  @override
  String get fieldReaction => 'Реакція';

  @override
  String get fieldRelatedDocument => 'Пов\'язаний документ';

  @override
  String get fieldRecorded => 'Записано';

  @override
  String get fieldDocumentID => 'ID документа';

  @override
  String get fieldPerformerType => 'Тип виконавця';

  @override
  String get fieldEndpoints => 'Кінцеві точки';

  @override
  String get fieldOutcome => 'Результат';

  @override
  String get fieldForm => 'Форма';

  @override
  String get fieldComplications => 'Ускладнення';

  @override
  String get fieldManufacturer => 'Виробник';

  @override
  String get fieldAdministeredBy => 'Ким введено';

  @override
  String get fieldOperator => 'Оператор';

  @override
  String get fieldInsurer => 'Страховик';

  @override
  String get fieldEncounterType => 'Тип візиту';

  @override
  String get fieldDietPreference => 'Харчові вподобання';

  @override
  String get fieldMemberID => 'ID члена';

  @override
  String get fieldInstructions => 'Інструкції';

  @override
  String get fieldPlanName => 'Назва плану';

  @override
  String get fieldRequester => 'Запитувач';

  @override
  String get fieldPolicyHolder => 'Страхувальник';

  @override
  String get fieldDatePerformed => 'Дата виконання';

  @override
  String get fieldPhysicalType => 'Фізичний тип';

  @override
  String get fieldCollectionDuration => 'Тривалість збору';

  @override
  String get fieldSecurityClassification => 'Класифікація безпеки';

  @override
  String get fieldAddresses => 'Адреси';

  @override
  String get fieldGroupNumber => 'Номер групи';

  @override
  String get fieldCreated => 'Створено';

  @override
  String get fieldPerformedBy => 'Виконано';

  @override
  String get fieldPrescribedBy => 'Призначено';

  @override
  String get fieldSeriousness => 'Серйозність';

  @override
  String get fieldContract => 'Договір';

  @override
  String get fieldMethod => 'Метод';

  @override
  String get fieldContactPerson => 'Контактна особа';

  @override
  String get fieldCollectionMethod => 'Метод збору';

  @override
  String get fieldContainerCapacity => 'Ємність контейнера';

  @override
  String get fieldVerification => 'Верифікація';

  @override
  String get fieldPracticeSetting => 'Умови практики';

  @override
  String get fieldModality => 'Модальність';

  @override
  String get fieldQuantityCollected => 'Зібрана кількість';

  @override
  String get fieldCostSharing => 'Розподіл витрат';

  @override
  String get fieldRequestedBy => 'Запитано';

  @override
  String get fieldNetwork => 'Мережа';

  @override
  String get fieldDose => 'Доза';

  @override
  String get fieldNextDose => 'Наступна доза';

  @override
  String get fieldTestDate => 'Дата тесту';

  @override
  String get fieldResults => 'Результати';

  @override
  String get fieldServiceType => 'Тип послуги';

  @override
  String get fieldDiagnoses => 'Діагнози';

  @override
  String get fieldPartOf => 'Частина';

  @override
  String get fieldContainers => 'Контейнери';

  @override
  String get fieldRelatedAppointment => 'Пов\'язаний прийом';

  @override
  String get fieldOccurrence => 'Випадок';

  @override
  String get fieldBeneficiary => 'Отримувач';

  @override
  String get fieldOnset => 'Початок';

  @override
  String get fieldStatusReason => 'Причина статусу';

  @override
  String get fieldDaysSupply => 'Запас на дні';

  @override
  String get fieldDerivedFrom => 'Походить з';

  @override
  String get fieldTimePeriod => 'Період часу';

  @override
  String get fieldAvailabilityNotes => 'Примітки щодо доступності';

  @override
  String get fieldInsuranceCompany => 'Страхова компанія';

  @override
  String get fieldAdmissionSource => 'Джерело госпіталізації';

  @override
  String get fieldAchievementStatus => 'Статус досягнення';

  @override
  String get fieldSetBy => 'Встановлено';

  @override
  String get fieldPerformer => 'Виконавець';

  @override
  String get fieldResolved => 'Вирішено';

  @override
  String get fieldSeries => 'Серія';

  @override
  String get fieldCoverageClass => 'Клас страхування';

  @override
  String get fieldOutcomeMeasurements => 'Показники результату';

  @override
  String get fieldIngredients => 'Інгредієнти';

  @override
  String get fieldRelationshipToSubscriber => 'Відношення до страхувальника';

  @override
  String get fieldContactEmail => 'Контактний email';

  @override
  String get fieldRole => 'Роль';

  @override
  String get fieldSite => 'Ділянка';

  @override
  String get fieldAlert => 'Попередження';

  @override
  String get fieldVaccine => 'Вакцина';

  @override
  String get fieldStrength => 'Концентрація';

  @override
  String get fieldTotal => 'Разом';

  @override
  String get fieldDescription => 'Опис';

  @override
  String get fieldPlanType => 'Тип плану';

  @override
  String get fieldContext => 'Контекст';

  @override
  String get fieldHandedOver => 'Передано';

  @override
  String get fieldOperationalStatus => 'Операційний статус';

  @override
  String get fieldBodySite => 'Ділянка тіла';

  @override
  String get fieldEffectiveDates => 'Дати дії';

  @override
  String get fieldAuthenticatedBy => 'Автентифіковано';

  @override
  String get fieldAuthor => 'Автор';

  @override
  String get fieldCollectionDate => 'Дата збору';

  @override
  String get fieldActuality => 'Фактичність';

  @override
  String get fieldProgressNotes => 'Нотатки про прогрес';

  @override
  String get fieldSpecialArrangements => 'Особливі умови';

  @override
  String get fieldDischargeDisposition => 'Обставини виписки';

  @override
  String get fieldDisposition => 'Розпорядження';

  @override
  String get fieldInformationSource => 'Джерело інформації';

  @override
  String get fieldOrder => 'Замовлення';

  @override
  String get fieldFacilityType => 'Тип закладу';

  @override
  String get fieldPriority => 'Пріоритет';

  @override
  String get fieldBillablePeriod => 'Період оплати';

  @override
  String get fieldSpecimenQuantity => 'Кількість зразка';

  @override
  String get fieldStatusHistory => 'Історія статусів';

  @override
  String get fieldRoute => 'Шлях введення';

  @override
  String get fieldDevice => 'Пристрій';

  @override
  String get fieldHealthcareFacility => 'Медичний заклад';

  @override
  String get sectionOrganizationDetails => 'Дані організації';

  @override
  String get sectionProfessionalInformation => 'Професійна інформація';

  @override
  String get sectionFacilityDetails => 'Дані закладу';

  @override
  String get sectionAllergyDetails => 'Дані алергії';

  @override
  String get sectionDocumentDetails => 'Дані документа';

  @override
  String get sectionVisitDetails => 'Дані візиту';

  @override
  String get sectionLocationAndProvider => 'Локація та постачальник';

  @override
  String get sectionVaccinationDetails => 'Дані вакцинації';

  @override
  String get sectionProcedureDetails => 'Дані процедури';

  @override
  String get sectionHowToTake => 'Як приймати';

  @override
  String get sectionSpecimenDetails => 'Дані зразка';

  @override
  String get sectionCollectionInformation => 'Інформація про збір';

  @override
  String get sectionProcessingAndStorage => 'Обробка та зберігання';

  @override
  String get sectionMedicationDetails => 'Дані ліків';

  @override
  String get sectionCoverageDetails => 'Дані страхування';

  @override
  String get sectionResult => 'Результат';

  @override
  String get sectionGoalDetails => 'Дані цілі';

  @override
  String get statusCompleted => 'Завершено';

  @override
  String get statusFinal => 'Остаточний';

  @override
  String get statusEnteredInProgress => 'Введено, виконується';

  @override
  String get statusEnteredInError => 'Помилково введено';

  @override
  String get statusPreliminary => 'Попередній';

  @override
  String get statusRegistered => 'Зареєстровано';

  @override
  String get statusPartial => 'Частковий';

  @override
  String get statusAmended => 'Виправлено';

  @override
  String get statusCorrected => 'Скориговано';

  @override
  String get statusAppended => 'Доповнено';

  @override
  String get statusStopped => 'Зупинено';

  @override
  String get statusOnHold => 'Призупинено';

  @override
  String get statusFinished => 'Завершено';

  @override
  String get interpretationNormal => 'Норма';

  @override
  String get interpretationHigh => 'Високий';

  @override
  String get interpretationLow => 'Низький';

  @override
  String get interpretationAbnormal => 'Аномальний';

  @override
  String get interpretationElevated => 'Підвищений';

  @override
  String get interpretationOptimal => 'Оптимальний';

  @override
  String get interpretationCriticallyHigh => 'Критично високий';

  @override
  String get interpretationCriticallyLow => 'Критично низький';

  @override
  String get interpretationCriticallyAbnormal => 'Критично аномальний';

  @override
  String get interpretationUncertain => 'Невизначений';

  @override
  String get interpretationIntermediate => 'Проміжний';

  @override
  String get interpretationResistant => 'Резистентний';

  @override
  String get interpretationSusceptible => 'Чутливий';

  @override
  String get interpretationModeratelySusceptible => 'Помірно чутливий';

  @override
  String get interpretationVerySusceptible => 'Дуже чутливий';

  @override
  String fieldProcessing(int index) {
    return 'Обробка $index';
  }

  @override
  String fromValue(String value) {
    return 'Від $value';
  }

  @override
  String untilValue(String value) {
    return 'До $value';
  }

  @override
  String get notAvailable => 'Недоступно';

  @override
  String get unknownResource => 'Невідомий ресурс';

  @override
  String get unknownOrganization => 'Невідома організація';

  @override
  String get medicalDocument => 'Медичний документ';

  @override
  String get scannedDocuments => 'Скановані документи';

  @override
  String scannedDocumentsPages(int count) {
    return 'Скановані документи ($count стор.)';
  }

  @override
  String pdfTitle(String fileName) {
    return 'PDF: $fileName';
  }

  @override
  String get recognitionModeTitle => 'Режим розпізнавання';

  @override
  String get recognitionModeDescription =>
      'Виберіть, як розпізнавати зображення та документи. Ручне редагування залишається доступним перед збереженням.';

  @override
  String get recognitionModeAuto => 'Авто';

  @override
  String get recognitionModeAutoDescription =>
      'Спочатку OCR-текст, за потреби — автоматичний перехід на Vision.';

  @override
  String get recognitionModeVisionOnly => 'Лише Vision';

  @override
  String get recognitionModeVisionOnlyDescription =>
      'Пропустити OCR і одразу надіслати зображення у Vision.';

  @override
  String get recognitionModeOcrOnly => 'Лише OCR';

  @override
  String get recognitionModeOcrOnlyDescription =>
      'Використовувати лише OCR-текст. Без автоматичного переходу на Vision.';

  @override
  String get visionRecognitionTitle => 'Повторно розпізнати через Vision?';

  @override
  String get visionRecognitionMessage =>
      'Поточні розпізнані дані пацієнта та медичні ресурси буде замінено новими результатами Vision.';

  @override
  String get visionRecognitionWarning =>
      'Ручні зміни в цій сесії можуть бути перезаписані.';

  @override
  String get visionRecognitionConfirm => 'Запустити Vision';
}
