import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'arb/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('es'),
    Locale('de'),
    Locale('uk'),
    Locale('ro'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'MedBat'**
  String get appTitle;

  /// The title of the home screen
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// The title of the profile screen
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// The title of the settings screen
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// The welcome message shown to users
  ///
  /// In en, this message translates to:
  /// **'Welcome to MedBat!'**
  String get welcomeMessage;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'a Health Wallet for You!'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'<link>MedBat</link> already connects to 100,000+ US healthcare providers, and we\'re expanding to new countries.'**
  String get onboardingWelcomeSubtitle;

  /// No description provided for @onboardingWelcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Add records from any provider, import documents manually, or request support for your country.'**
  String get onboardingWelcomeDescription;

  /// No description provided for @onboardingRecordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Health, Always in Sync'**
  String get onboardingRecordsTitle;

  /// No description provided for @onboardingRecordsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'<link>MedBat</link> gives you flexible ways to bring all your medical history together:'**
  String get onboardingRecordsSubtitle;

  /// No description provided for @onboardingRecordsDescription.
  ///
  /// In en, this message translates to:
  /// **'• Scan documents with your phone\'s camera\n• Upload PDFs, images, or lab files directly\n• Import records by sharing directly with <link>MedBat</link> from any app in your smartphone.\n• Scan the QR Code of Fasten Health OnPrem and get all your US healthcare systems records to your wallet.'**
  String get onboardingRecordsDescription;

  /// No description provided for @onboardingRecordsContent.
  ///
  /// In en, this message translates to:
  /// **'• Scan documents with your phone\'s camera\n• Upload PDFs, images, or lab files directly\n• Import records by sharing directly with <link>MedBat</link> from any app in your smartphone.\n• Scan the QR Code of <link>Fasten Health OnPrem</link> and get all your US healthcare systems records to your wallet.'**
  String get onboardingRecordsContent;

  /// No description provided for @onboardingRecordsBottom.
  ///
  /// In en, this message translates to:
  /// **'Everything is organized securely on your device.'**
  String get onboardingRecordsBottom;

  /// No description provided for @onboardingRequestIntegration.
  ///
  /// In en, this message translates to:
  /// **'Request an integration'**
  String get onboardingRequestIntegration;

  /// No description provided for @onboardingScanButton.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get onboardingScanButton;

  /// No description provided for @onboardingSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Security & Privacy'**
  String get onboardingSyncTitle;

  /// No description provided for @onboardingSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'<link>MedBat</link> is built with privacy at its core. Your medical data is encrypted and stored only on your phone, never on cloud servers.'**
  String get onboardingSyncSubtitle;

  /// No description provided for @onboardingSyncDescription.
  ///
  /// In en, this message translates to:
  /// **'View your health history in airplane mode, abroad, or without internet, your records stay with you wherever you go. Add an extra layer of security by enabling biometric authentication.'**
  String get onboardingSyncDescription;

  /// No description provided for @onboardingBiometricText.
  ///
  /// In en, this message translates to:
  /// **'You can lock your MedBat with biometric security like Face ID or a fingerprint scan.'**
  String get onboardingBiometricText;

  /// No description provided for @homeHi.
  ///
  /// In en, this message translates to:
  /// **'Hi, '**
  String get homeHi;

  /// No description provided for @homeLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced: '**
  String get homeLastSynced;

  /// No description provided for @homeNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get homeNever;

  /// No description provided for @homeVitalSigns.
  ///
  /// In en, this message translates to:
  /// **'Vitals'**
  String get homeVitalSigns;

  /// No description provided for @homeOverview.
  ///
  /// In en, this message translates to:
  /// **'Medical Records'**
  String get homeOverview;

  /// No description provided for @homeSource.
  ///
  /// In en, this message translates to:
  /// **'Source:'**
  String get homeSource;

  /// No description provided for @homeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeAll;

  /// No description provided for @homeRecentRecords.
  ///
  /// In en, this message translates to:
  /// **'Recent Records'**
  String get homeRecentRecords;

  /// No description provided for @homeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get homeViewAll;

  /// No description provided for @homeNA.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get homeNA;

  /// No description provided for @bluetoothRequired.
  ///
  /// In en, this message translates to:
  /// **'Please turn on Bluetooth to use Share Proximity'**
  String get bluetoothRequired;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @recordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get recordsTitle;

  /// No description provided for @goToRecords.
  ///
  /// In en, this message translates to:
  /// **'Go to Records'**
  String get goToRecords;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Sync successful!'**
  String get syncSuccessful;

  /// No description provided for @syncDataLoadedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Your medical records have been synchronized. You will be redirected to the home page.'**
  String get syncDataLoadedSuccessfully;

  /// No description provided for @cancelSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Sync?'**
  String get cancelSyncTitle;

  /// No description provided for @cancelSyncMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel the synchronization? This will stop the current sync process.'**
  String get cancelSyncMessage;

  /// No description provided for @yesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, Cancel'**
  String get yesCancel;

  /// No description provided for @continueSync.
  ///
  /// In en, this message translates to:
  /// **'Continue Sync'**
  String get continueSync;

  /// No description provided for @syncAgain.
  ///
  /// In en, this message translates to:
  /// **'Sync Again'**
  String get syncAgain;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: '**
  String get syncFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @syncedAt.
  ///
  /// In en, this message translates to:
  /// **'Synced at: '**
  String get syncedAt;

  /// No description provided for @pasteSyncData.
  ///
  /// In en, this message translates to:
  /// **'Paste Sync Data'**
  String get pasteSyncData;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @hideManualEntry.
  ///
  /// In en, this message translates to:
  /// **'Hide Manual Entry'**
  String get hideManualEntry;

  /// No description provided for @enterDataManually.
  ///
  /// In en, this message translates to:
  /// **'Enter data manually'**
  String get enterDataManually;

  /// No description provided for @medicalRecords.
  ///
  /// In en, this message translates to:
  /// **'Medical Records'**
  String get medicalRecords;

  /// No description provided for @searchRecordsHint.
  ///
  /// In en, this message translates to:
  /// **'Search records, doctors, locations...'**
  String get searchRecordsHint;

  /// No description provided for @detailsFor.
  ///
  /// In en, this message translates to:
  /// **'Details for '**
  String get detailsFor;

  /// No description provided for @patientId.
  ///
  /// In en, this message translates to:
  /// **'MRN: '**
  String get patientId;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @sex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get sex;

  /// No description provided for @bloodType.
  ///
  /// In en, this message translates to:
  /// **'Blood Type'**
  String get bloodType;

  /// No description provided for @lastSyncedProfile.
  ///
  /// In en, this message translates to:
  /// **'Last synced: 2 hours ago'**
  String get lastSyncedProfile;

  /// No description provided for @syncLatestRecords.
  ///
  /// In en, this message translates to:
  /// **'Sync your latest medical records from your healthcare provider.'**
  String get syncLatestRecords;

  /// No description provided for @scanToSync.
  ///
  /// In en, this message translates to:
  /// **'Scan to Sync'**
  String get scanToSync;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @pleaseAuthenticate.
  ///
  /// In en, this message translates to:
  /// **'Please authenticate to continue'**
  String get pleaseAuthenticate;

  /// No description provided for @authenticate.
  ///
  /// In en, this message translates to:
  /// **'Authenticate'**
  String get authenticate;

  /// No description provided for @bypass.
  ///
  /// In en, this message translates to:
  /// **'Bypass'**
  String get bypass;

  /// No description provided for @onboardingAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable Biometric Authentication'**
  String get onboardingAuthTitle;

  /// No description provided for @onboardingAuthDescription.
  ///
  /// In en, this message translates to:
  /// **'Add an extra layer of security to your account by enabling biometric authentication.'**
  String get onboardingAuthDescription;

  /// No description provided for @onboardingAuthEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable Now'**
  String get onboardingAuthEnable;

  /// No description provided for @onboardingAuthSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for Now'**
  String get onboardingAuthSkip;

  /// No description provided for @biometricAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Biometric Authentication'**
  String get biometricAuthentication;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @setupDeviceSecurity.
  ///
  /// In en, this message translates to:
  /// **'Set Up Device Security'**
  String get setupDeviceSecurity;

  /// No description provided for @deviceSecurityMessage.
  ///
  /// In en, this message translates to:
  /// **'Your device has no security setup. For your safety, please set up device security before using this app:'**
  String get deviceSecurityMessage;

  /// No description provided for @deviceSettingsStep1.
  ///
  /// In en, this message translates to:
  /// **'Go to your device Settings'**
  String get deviceSettingsStep1;

  /// No description provided for @deviceSettingsStep2.
  ///
  /// In en, this message translates to:
  /// **'Navigate to Security or Lock screen'**
  String get deviceSettingsStep2;

  /// No description provided for @deviceSettingsStep3.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock (PIN, pattern, or password)'**
  String get deviceSettingsStep3;

  /// No description provided for @deviceSettingsStep4.
  ///
  /// In en, this message translates to:
  /// **'Optionally add fingerprint or face unlock for convenience'**
  String get deviceSettingsStep4;

  /// No description provided for @deviceSecurityReturnMessage.
  ///
  /// In en, this message translates to:
  /// **'After setting up device security, return to this app and try again.'**
  String get deviceSecurityReturnMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @settingsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Settings Not Available'**
  String get settingsNotAvailable;

  /// No description provided for @settingsNotAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not open device settings automatically. Please manually:\n\n1. Open Settings\n2. Go to Security → Biometrics\n3. Add fingerprint or face unlock\n4. Return to this app and try again'**
  String get settingsNotAvailableMessage;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @scanCode.
  ///
  /// In en, this message translates to:
  /// **'Scan code'**
  String get scanCode;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @manualSyncMessage.
  ///
  /// In en, this message translates to:
  /// **'Raw QR Code'**
  String get manualSyncMessage;

  /// No description provided for @pasteSyncDataHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the raw QR code'**
  String get pasteSyncDataHint;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @scanNewQRCode.
  ///
  /// In en, this message translates to:
  /// **'Scan New QR Code'**
  String get scanNewQRCode;

  /// No description provided for @loadDemoData.
  ///
  /// In en, this message translates to:
  /// **'Load Demo Data'**
  String get loadDemoData;

  /// No description provided for @syncData.
  ///
  /// In en, this message translates to:
  /// **'Sync Data'**
  String get syncData;

  /// No description provided for @noMedicalRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No medical records yet'**
  String get noMedicalRecordsYet;

  /// No description provided for @noRecordTypeYet.
  ///
  /// In en, this message translates to:
  /// **'No {recordType} yet'**
  String noRecordTypeYet(Object recordType);

  /// No description provided for @loadDemoDataMessage.
  ///
  /// In en, this message translates to:
  /// **'Load demo data to explore the app or sync your real medical records'**
  String get loadDemoDataMessage;

  /// No description provided for @syncDataMessage.
  ///
  /// In en, this message translates to:
  /// **'Sync or update your data to view {recordType} records'**
  String syncDataMessage(Object recordType);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @pleaseEnterSourceName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a source name'**
  String get pleaseEnterSourceName;

  /// No description provided for @selectBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Select birth date'**
  String get selectBirthDate;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get years;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @preferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get preferNotToSay;

  /// No description provided for @errorUpdatingSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Error updating source label'**
  String get errorUpdatingSourceLabel;

  /// No description provided for @noChangesDetected.
  ///
  /// In en, this message translates to:
  /// **'No changes detected'**
  String get noChangesDetected;

  /// No description provided for @pleaseSelectBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a birth date'**
  String get pleaseSelectBirthDate;

  /// No description provided for @errorSavingPatientData.
  ///
  /// In en, this message translates to:
  /// **'Error saving patient data'**
  String get errorSavingPatientData;

  /// No description provided for @walletHolder.
  ///
  /// In en, this message translates to:
  /// **'Wallet Holder'**
  String get walletHolder;

  /// No description provided for @walletHolderDescription.
  ///
  /// In en, this message translates to:
  /// **'This patient is the primary owner of this health wallet'**
  String get walletHolderDescription;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @failedToUpdateDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Failed to update display name'**
  String get failedToUpdateDisplayName;

  /// No description provided for @actionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get actionCannotBeUndone;

  /// No description provided for @deleteRecordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this record?'**
  String get deleteRecordConfirm;

  /// No description provided for @deleteNoteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this note?'**
  String get deleteNoteConfirm;

  /// No description provided for @deleteAttachmentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this attachment?'**
  String get deleteAttachmentConfirm;

  /// No description provided for @deleteRecordsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {count} items?'**
  String deleteRecordsConfirm(int count);

  /// No description provided for @confirmDeleteFile.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{filename}\"?'**
  String confirmDeleteFile(Object filename);

  /// No description provided for @selectAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Select at least one {type} to continue.'**
  String selectAtLeastOne(Object type);

  /// No description provided for @editSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit source label'**
  String get editSourceLabel;

  /// No description provided for @saveDetails.
  ///
  /// In en, this message translates to:
  /// **'Save details'**
  String get saveDetails;

  /// No description provided for @editDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get editDetails;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get page;

  /// No description provided for @reorderPages.
  ///
  /// In en, this message translates to:
  /// **'Reorder Pages'**
  String get reorderPages;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @noFilesAttached.
  ///
  /// In en, this message translates to:
  /// **'This record has no files attached'**
  String get noFilesAttached;

  /// No description provided for @attachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach file'**
  String get attachFile;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @recentRecords.
  ///
  /// In en, this message translates to:
  /// **'Recent records'**
  String get recentRecords;

  /// No description provided for @chooseToDisplay.
  ///
  /// In en, this message translates to:
  /// **'Choose the {type} you want to see on your dashboard.'**
  String chooseToDisplay(Object type);

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @bloodTypeAPositive.
  ///
  /// In en, this message translates to:
  /// **'A positive'**
  String get bloodTypeAPositive;

  /// No description provided for @bloodTypeANegative.
  ///
  /// In en, this message translates to:
  /// **'A negative'**
  String get bloodTypeANegative;

  /// No description provided for @bloodTypeBPositive.
  ///
  /// In en, this message translates to:
  /// **'B positive'**
  String get bloodTypeBPositive;

  /// No description provided for @bloodTypeBNegative.
  ///
  /// In en, this message translates to:
  /// **'B negative'**
  String get bloodTypeBNegative;

  /// No description provided for @bloodTypeABPositive.
  ///
  /// In en, this message translates to:
  /// **'AB positive'**
  String get bloodTypeABPositive;

  /// No description provided for @bloodTypeABNegative.
  ///
  /// In en, this message translates to:
  /// **'AB negative'**
  String get bloodTypeABNegative;

  /// No description provided for @bloodTypeOPositive.
  ///
  /// In en, this message translates to:
  /// **'O positive'**
  String get bloodTypeOPositive;

  /// No description provided for @bloodTypeONegative.
  ///
  /// In en, this message translates to:
  /// **'O negative'**
  String get bloodTypeONegative;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server'**
  String get serverError;

  /// No description provided for @serverTimeout.
  ///
  /// In en, this message translates to:
  /// **'Server timeout'**
  String get serverTimeout;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error'**
  String get connectionError;

  /// No description provided for @unknownSource.
  ///
  /// In en, this message translates to:
  /// **'Unknown Source'**
  String get unknownSource;

  /// No description provided for @synchronization.
  ///
  /// In en, this message translates to:
  /// **'Synchronization'**
  String get synchronization;

  /// No description provided for @syncMedicalRecords.
  ///
  /// In en, this message translates to:
  /// **'Sync Medical records'**
  String get syncMedicalRecords;

  /// No description provided for @syncLatestMedicalRecords.
  ///
  /// In en, this message translates to:
  /// **'Sync your latest medical records from your healthcare provider using a secure JWT token.'**
  String get syncLatestMedicalRecords;

  /// No description provided for @neverSynced.
  ///
  /// In en, this message translates to:
  /// **'Never synced'**
  String get neverSynced;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced'**
  String get lastSynced;

  /// No description provided for @tapToSelectPatient.
  ///
  /// In en, this message translates to:
  /// **'Tap to select patient'**
  String get tapToSelectPatient;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @preferencesTabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile & Sync'**
  String get preferencesTabProfile;

  /// No description provided for @preferencesTabAi.
  ///
  /// In en, this message translates to:
  /// **'AI & OCR'**
  String get preferencesTabAi;

  /// No description provided for @preferencesTabAgents.
  ///
  /// In en, this message translates to:
  /// **'A2A Agents'**
  String get preferencesTabAgents;

  /// No description provided for @preferencesTabSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get preferencesTabSystem;

  /// No description provided for @preferencesPlatformCapabilities.
  ///
  /// In en, this message translates to:
  /// **'Platform capabilities'**
  String get preferencesPlatformCapabilities;

  /// No description provided for @preferencesPlatformWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get preferencesPlatformWeb;

  /// No description provided for @preferencesPlatformNative.
  ///
  /// In en, this message translates to:
  /// **'Native'**
  String get preferencesPlatformNative;

  /// No description provided for @preferencesNativeAiNote.
  ///
  /// In en, this message translates to:
  /// **'Native builds use the platform ID-card scanner and local on-device AI models. Gemini cloud processing is used only after explicit consent.'**
  String get preferencesNativeAiNote;

  /// No description provided for @preferencesWebAiNote.
  ///
  /// In en, this message translates to:
  /// **'Web builds use Tesseract OCR in your browser with in-browser local AI. Gemini cloud processing is used only after explicit consent.'**
  String get preferencesWebAiNote;

  /// No description provided for @preferencesA2aPlatformNote.
  ///
  /// In en, this message translates to:
  /// **'A2A delegation is available on native and Web builds. Bearer tokens are stored in secure storage, and delegated records stay in the isolated external-agent source.'**
  String get preferencesA2aPlatformNote;

  /// No description provided for @ocrSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'OCR & text recognition'**
  String get ocrSectionTitle;

  /// No description provided for @ocrEngineWeb.
  ///
  /// In en, this message translates to:
  /// **'Tesseract OCR (browser)'**
  String get ocrEngineWeb;

  /// No description provided for @ocrEngineNative.
  ///
  /// In en, this message translates to:
  /// **'Native OCR (on-device)'**
  String get ocrEngineNative;

  /// No description provided for @ocrEngineUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable on this platform'**
  String get ocrEngineUnavailable;

  /// No description provided for @ocrLocalWebShort.
  ///
  /// In en, this message translates to:
  /// **'Runs locally in your browser'**
  String get ocrLocalWebShort;

  /// No description provided for @ocrLocalNativeShort.
  ///
  /// In en, this message translates to:
  /// **'Runs on your device'**
  String get ocrLocalNativeShort;

  /// No description provided for @ocrGeminiShort.
  ///
  /// In en, this message translates to:
  /// **'Cloud recognition through Gemini'**
  String get ocrGeminiShort;

  /// No description provided for @ocrPlatformWebNote.
  ///
  /// In en, this message translates to:
  /// **'Text is extracted locally in your browser with Tesseract OCR. With cloud mode and consent enabled, document recognition and analysis can also run through Gemini.'**
  String get ocrPlatformWebNote;

  /// No description provided for @ocrPlatformNativeNote.
  ///
  /// In en, this message translates to:
  /// **'Images and PDFs are converted to text with the native on-device OCR engine. OCR processing stays on this device.'**
  String get ocrPlatformNativeNote;

  /// No description provided for @aiLevelLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Local model (on-device)'**
  String get aiLevelLocalTitle;

  /// No description provided for @aiLevelLocalMobileOnly.
  ///
  /// In en, this message translates to:
  /// **'Mobile only'**
  String get aiLevelLocalMobileOnly;

  /// No description provided for @aiLevelLocalWebHint.
  ///
  /// In en, this message translates to:
  /// **'Available only on Android and iOS. On Web, use Tesseract OCR or Gemini.'**
  String get aiLevelLocalWebHint;

  /// No description provided for @aiLevelLocalNativeHint.
  ///
  /// In en, this message translates to:
  /// **'Managed below in the selected AI settings.'**
  String get aiLevelLocalNativeHint;

  /// No description provided for @aiLevelGeminiTitle.
  ///
  /// In en, this message translates to:
  /// **'Gemini (cloud AI)'**
  String get aiLevelGeminiTitle;

  /// No description provided for @aiLevelGeminiConsentGranted.
  ///
  /// In en, this message translates to:
  /// **'Consent granted'**
  String get aiLevelGeminiConsentGranted;

  /// No description provided for @aiLevelGeminiConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Consent required'**
  String get aiLevelGeminiConsentRequired;

  /// No description provided for @aiLevelA2aTitle.
  ///
  /// In en, this message translates to:
  /// **'A2A agent (external)'**
  String get aiLevelA2aTitle;

  /// No description provided for @aiLevelA2aEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get aiLevelA2aEnabled;

  /// No description provided for @aiLevelA2aDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get aiLevelA2aDisabled;

  /// No description provided for @aiLevelA2aConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Consent required'**
  String get aiLevelA2aConsentRequired;

  /// No description provided for @aiLevelA2aHint.
  ///
  /// In en, this message translates to:
  /// **'Configure endpoints and consent on the A2A agents tab.'**
  String get aiLevelA2aHint;

  /// No description provided for @aiLevelChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get aiLevelChecking;

  /// No description provided for @activeAiSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Active AI'**
  String get activeAiSectionTitle;

  /// No description provided for @aiLevelNoneSelected.
  ///
  /// In en, this message translates to:
  /// **'No active AI selected. Choose one option above.'**
  String get aiLevelNoneSelected;

  /// No description provided for @aiLevelOpenA2a.
  ///
  /// In en, this message translates to:
  /// **'Open A2A settings'**
  String get aiLevelOpenA2a;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @a2aEndpointLabel.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get a2aEndpointLabel;

  /// No description provided for @a2aEndpointConfigured.
  ///
  /// In en, this message translates to:
  /// **'Configured'**
  String get a2aEndpointConfigured;

  /// No description provided for @a2aEndpointMissing.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get a2aEndpointMissing;

  /// No description provided for @a2aConsentLabel.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get a2aConsentLabel;

  /// No description provided for @a2aSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'A2A delegation (external agent)'**
  String get a2aSettingsTitle;

  /// No description provided for @a2aSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Delegation is disabled by default. Nothing is saved until you review and explicitly confirm a staged result.'**
  String get a2aSettingsDescription;

  /// No description provided for @a2aEnableDelegation.
  ///
  /// In en, this message translates to:
  /// **'Enable A2A delegation'**
  String get a2aEnableDelegation;

  /// No description provided for @a2aConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'I consent to send data to an external A2A agent'**
  String get a2aConsentTitle;

  /// No description provided for @a2aConsentDescription.
  ///
  /// In en, this message translates to:
  /// **'This consent is separate from cloud AI consent.'**
  String get a2aConsentDescription;

  /// No description provided for @a2aEndpointFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'A2A endpoint'**
  String get a2aEndpointFieldLabel;

  /// No description provided for @a2aEndpointHint.
  ///
  /// In en, this message translates to:
  /// **'https://host.example/a2a'**
  String get a2aEndpointHint;

  /// No description provided for @a2aTimeoutFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Timeout (seconds)'**
  String get a2aTimeoutFieldLabel;

  /// No description provided for @a2aAllowInsecureLocalhost.
  ///
  /// In en, this message translates to:
  /// **'Allow insecure HTTP for localhost (127.0.0.1)'**
  String get a2aAllowInsecureLocalhost;

  /// No description provided for @a2aBearerTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Bearer token'**
  String get a2aBearerTokenLabel;

  /// No description provided for @a2aTokenAlreadyStored.
  ///
  /// In en, this message translates to:
  /// **'A token is already stored'**
  String get a2aTokenAlreadyStored;

  /// No description provided for @a2aTokenOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional for local test agents'**
  String get a2aTokenOptionalHint;

  /// No description provided for @a2aSaveToken.
  ///
  /// In en, this message translates to:
  /// **'Save token'**
  String get a2aSaveToken;

  /// No description provided for @a2aRemoveToken.
  ///
  /// In en, this message translates to:
  /// **'Remove token'**
  String get a2aRemoveToken;

  /// No description provided for @a2aSaveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save settings'**
  String get a2aSaveSettings;

  /// No description provided for @a2aOpenDelegationReview.
  ///
  /// In en, this message translates to:
  /// **'Open delegation review'**
  String get a2aOpenDelegationReview;

  /// No description provided for @a2aStatusSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get a2aStatusSaved;

  /// No description provided for @a2aStatusInvalidEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint must be a valid URL with a host.'**
  String get a2aStatusInvalidEndpoint;

  /// No description provided for @a2aStatusEnterToken.
  ///
  /// In en, this message translates to:
  /// **'Enter a token first.'**
  String get a2aStatusEnterToken;

  /// No description provided for @a2aStatusTokenStored.
  ///
  /// In en, this message translates to:
  /// **'Token stored in secure storage.'**
  String get a2aStatusTokenStored;

  /// No description provided for @a2aStatusTokenStoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Token could not be stored.'**
  String get a2aStatusTokenStoreFailed;

  /// No description provided for @a2aStatusTokenRemoved.
  ///
  /// In en, this message translates to:
  /// **'Token removed from secure storage.'**
  String get a2aStatusTokenRemoved;

  /// No description provided for @a2aStatusTokenRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Token could not be removed.'**
  String get a2aStatusTokenRemoveFailed;

  /// No description provided for @a2aSecurityNote.
  ///
  /// In en, this message translates to:
  /// **'The A2A token is stored only in flutter_secure_storage. Records from the agent use the isolated \"a2a-external-agent\" source and never mix with manual wallet records.'**
  String get a2aSecurityNote;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'ON'**
  String get on;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get off;

  /// No description provided for @confirmDisableBiometric.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you would like to disable the Biometric Auth (FaceID / Passcode)?'**
  String get confirmDisableBiometric;

  /// No description provided for @disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disable;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @enableBiometricAuth.
  ///
  /// In en, this message translates to:
  /// **'Enable Biometric Auth (FaceID / Passcode)'**
  String get enableBiometricAuth;

  /// No description provided for @disableBiometricAuth.
  ///
  /// In en, this message translates to:
  /// **'Disable Biometric Auth (FaceID / Passcode)'**
  String get disableBiometricAuth;

  /// No description provided for @patient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get patient;

  /// No description provided for @noPatientsFound.
  ///
  /// In en, this message translates to:
  /// **'No patients found'**
  String get noPatientsFound;

  /// No description provided for @id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show All'**
  String get showAll;

  /// No description provided for @records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// No description provided for @vitals.
  ///
  /// In en, this message translates to:
  /// **'Vitals'**
  String get vitals;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @noRecordsFound.
  ///
  /// In en, this message translates to:
  /// **'No records found'**
  String get noRecordsFound;

  /// No description provided for @noRecords.
  ///
  /// In en, this message translates to:
  /// **'No records'**
  String get noRecords;

  /// No description provided for @tryDifferentKeywords.
  ///
  /// In en, this message translates to:
  /// **'Try searching with different keywords'**
  String get tryDifferentKeywords;

  /// No description provided for @clearAllFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAllFilters;

  /// No description provided for @syncingData.
  ///
  /// In en, this message translates to:
  /// **'Syncing data'**
  String get syncingData;

  /// No description provided for @syncingMessage.
  ///
  /// In en, this message translates to:
  /// **'It might take a while. Please wait.'**
  String get syncingMessage;

  /// No description provided for @scanQRMessage.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code from your Fasten Health server to create a new sync connection.'**
  String get scanQRMessage;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @vitalSigns.
  ///
  /// In en, this message translates to:
  /// **'Vital Signs'**
  String get vitalSigns;

  /// No description provided for @longPressToReorder.
  ///
  /// In en, this message translates to:
  /// **'Long press to move & reorder cards, or filter to select which ones appear on your dashboard.'**
  String get longPressToReorder;

  /// No description provided for @finishProcessing.
  ///
  /// In en, this message translates to:
  /// **'Finish Processing'**
  String get finishProcessing;

  /// No description provided for @finishProcessingMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to finish this processing session?'**
  String get finishProcessingMessage;

  /// No description provided for @finishProcessingWarning.
  ///
  /// In en, this message translates to:
  /// **'This will clear the current session.'**
  String get finishProcessingWarning;

  /// No description provided for @fieldCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'This field cannot be empty'**
  String get fieldCannotBeEmpty;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @attachToEncounter.
  ///
  /// In en, this message translates to:
  /// **'Attach to Encounter'**
  String get attachToEncounter;

  /// No description provided for @continueProcessing.
  ///
  /// In en, this message translates to:
  /// **'Continue Processing'**
  String get continueProcessing;

  /// No description provided for @recordsSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Successfully Saved'**
  String get recordsSavedTitle;

  /// No description provided for @recordsSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your health records have been saved successfully.'**
  String get recordsSavedMessage;

  /// No description provided for @whatNextQuestion.
  ///
  /// In en, this message translates to:
  /// **'What would you like to do next?'**
  String get whatNextQuestion;

  /// No description provided for @continueScanning.
  ///
  /// In en, this message translates to:
  /// **'Continue Scanning'**
  String get continueScanning;

  /// No description provided for @effectiveDate.
  ///
  /// In en, this message translates to:
  /// **'Effective Date'**
  String get effectiveDate;

  /// No description provided for @privacyIntro.
  ///
  /// In en, this message translates to:
  /// **'Your privacy is our highest priority.'**
  String get privacyIntro;

  /// No description provided for @privacyDescription.
  ///
  /// In en, this message translates to:
  /// **'is a simple, secure tool designed to help you organize your health records at ease, directly on your device. This policy explains our commitment to your privacy: we do not collect your data, and we do not track you. You are in complete control.'**
  String get privacyDescription;

  /// No description provided for @corePrinciple.
  ///
  /// In en, this message translates to:
  /// **'Our Core Principle: Your Data Stays on Your Device'**
  String get corePrinciple;

  /// No description provided for @whatInformationHandled.
  ///
  /// In en, this message translates to:
  /// **'What Information is Handled?'**
  String get whatInformationHandled;

  /// No description provided for @informationWeDoNotCollect.
  ///
  /// In en, this message translates to:
  /// **'Information We Do Not Collect or Access'**
  String get informationWeDoNotCollect;

  /// No description provided for @informationYouManage.
  ///
  /// In en, this message translates to:
  /// **'Information You Manage'**
  String get informationYouManage;

  /// No description provided for @importingDocuments.
  ///
  /// In en, this message translates to:
  /// **'Importing Documents from Your Device'**
  String get importingDocuments;

  /// No description provided for @connectingFastenHealth.
  ///
  /// In en, this message translates to:
  /// **'Connecting to FastenHealth OnPrem'**
  String get connectingFastenHealth;

  /// No description provided for @howInformationUsed.
  ///
  /// In en, this message translates to:
  /// **'How Your Information is Used'**
  String get howInformationUsed;

  /// No description provided for @dataStorageSecurity.
  ///
  /// In en, this message translates to:
  /// **'Data Storage, Security, and Sharing'**
  String get dataStorageSecurity;

  /// No description provided for @childrensPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Children\'s Privacy'**
  String get childrensPrivacy;

  /// No description provided for @changesToPolicy.
  ///
  /// In en, this message translates to:
  /// **'Changes to This Privacy Policy'**
  String get changesToPolicy;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @builtWithLove.
  ///
  /// In en, this message translates to:
  /// **'Built with love by Life Value!'**
  String get builtWithLove;

  /// No description provided for @sourceName.
  ///
  /// In en, this message translates to:
  /// **'Source name'**
  String get sourceName;

  /// No description provided for @provideCustomLabel.
  ///
  /// In en, this message translates to:
  /// **'Provide a custom label for:'**
  String get provideCustomLabel;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @demoDataLoadedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Demo data has been loaded successfully. You will be redirected to the home page.'**
  String get demoDataLoadedSuccessfully;

  /// No description provided for @documentScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get documentScanTitle;

  /// No description provided for @onboardingAiModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable AI Model'**
  String get onboardingAiModelTitle;

  /// No description provided for @onboardingAiModelDescription.
  ///
  /// In en, this message translates to:
  /// **'Download a secure, on-device AI model to automatically analyze and organize your health records. Choose between two options depending on your needs and device capability. This is a one-time setup.\n\n**Your data stays private on your device.**'**
  String get onboardingAiModelDescription;

  /// No description provided for @onboardingAiModelSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock AI-powered scanning'**
  String get onboardingAiModelSubtitle;

  /// No description provided for @aiModelReady.
  ///
  /// In en, this message translates to:
  /// **'AI ready! You can start scanning.'**
  String get aiModelReady;

  /// No description provided for @aiModelDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get aiModelDownloading;

  /// No description provided for @aiModelEnableDownload.
  ///
  /// In en, this message translates to:
  /// **'Choose & Download'**
  String get aiModelEnableDownload;

  /// No description provided for @aiModelError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t verify. Try again.'**
  String get aiModelError;

  /// No description provided for @aiModelMissing.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded.'**
  String get aiModelMissing;

  /// No description provided for @aiModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Load AI Model'**
  String get aiModelTitle;

  /// No description provided for @aiModelUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock AI-Powered Scanning'**
  String get aiModelUnlockTitle;

  /// No description provided for @aiModelUnlockDescription.
  ///
  /// In en, this message translates to:
  /// **'To automatically read and organize your medical documents, this feature uses a secure, on-device AI model.\n\n**Your data stays private on your device.**'**
  String get aiModelUnlockDescription;

  /// No description provided for @aiModelDownloadInfo.
  ///
  /// In en, this message translates to:
  /// **'To get started, choose and download one of two available AI options. This is a one-time setup.'**
  String get aiModelDownloadInfo;

  /// No description provided for @setup.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get setup;

  /// No description provided for @patientSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Up Your Profile'**
  String get patientSetupTitle;

  /// No description provided for @patientSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personalize your health wallet with your information'**
  String get patientSetupSubtitle;

  /// No description provided for @onboardingSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Up my Health Wallet'**
  String get onboardingSetupTitle;

  /// No description provided for @onboardingSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Create your personal health profile to get started with MedBat'**
  String get onboardingSetupBody;

  /// No description provided for @onboardingDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Try Demo Data'**
  String get onboardingDemoTitle;

  /// No description provided for @onboardingDemoBody.
  ///
  /// In en, this message translates to:
  /// **'Explore the app with sample medical records to see how it works'**
  String get onboardingDemoBody;

  /// No description provided for @onboardingSyncTitle2.
  ///
  /// In en, this message translates to:
  /// **'Sync Your Records'**
  String get onboardingSyncTitle2;

  /// No description provided for @onboardingSyncBody.
  ///
  /// In en, this message translates to:
  /// **'Connect to your healthcare providers to import your real medical records'**
  String get onboardingSyncBody;

  /// No description provided for @givenName.
  ///
  /// In en, this message translates to:
  /// **'Given Name'**
  String get givenName;

  /// No description provided for @familyName.
  ///
  /// In en, this message translates to:
  /// **'Family Name'**
  String get familyName;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @setUpProfile.
  ///
  /// In en, this message translates to:
  /// **'Set Up'**
  String get setUpProfile;

  /// No description provided for @useDefaults.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get useDefaults;

  /// No description provided for @syncPlaceholderTutorialStep1.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile to unlock full features.'**
  String get syncPlaceholderTutorialStep1;

  /// No description provided for @syncPlaceholderTutorialStep2.
  ///
  /// In en, this message translates to:
  /// **'Not ready to import? Load demo data to see how the app looks in action.'**
  String get syncPlaceholderTutorialStep2;

  /// No description provided for @syncPlaceholderTutorialStep3.
  ///
  /// In en, this message translates to:
  /// **'Keep your desktop and mobile wallet up to date.'**
  String get syncPlaceholderTutorialStep3;

  /// No description provided for @tapToContinue.
  ///
  /// In en, this message translates to:
  /// **'Tap to continue'**
  String get tapToContinue;

  /// No description provided for @homeOnboardingReorderMessage.
  ///
  /// In en, this message translates to:
  /// **'Long press to reorder them according to your preference.'**
  String get homeOnboardingReorderMessage;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @sessionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Session not found!'**
  String get sessionNotFound;

  /// No description provided for @preparingPreview.
  ///
  /// In en, this message translates to:
  /// **'Preparing preview...'**
  String get preparingPreview;

  /// No description provided for @processingFailed.
  ///
  /// In en, this message translates to:
  /// **'Processing failed'**
  String get processingFailed;

  /// No description provided for @processingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Processing was cancelled'**
  String get processingCancelled;

  /// No description provided for @processingBasicDetails.
  ///
  /// In en, this message translates to:
  /// **'Processing basic details...'**
  String get processingBasicDetails;

  /// No description provided for @processingPages.
  ///
  /// In en, this message translates to:
  /// **'Processing pages...'**
  String get processingPages;

  /// No description provided for @extractingPatientInfo.
  ///
  /// In en, this message translates to:
  /// **'Extracting patient and encounter info.'**
  String get extractingPatientInfo;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'It might take a while. Please wait.'**
  String get pleaseWait;

  /// No description provided for @focusMode.
  ///
  /// In en, this message translates to:
  /// **'Focus Mode'**
  String get focusMode;

  /// No description provided for @onlyOneSessionAtTime.
  ///
  /// In en, this message translates to:
  /// **'Only one processing session can run at a time'**
  String get onlyOneSessionAtTime;

  /// No description provided for @aiModelNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Smart scanning is not available'**
  String get aiModelNotAvailable;

  /// No description provided for @addResources.
  ///
  /// In en, this message translates to:
  /// **'Add resources'**
  String get addResources;

  /// No description provided for @addResourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Resources'**
  String get addResourcesTitle;

  /// No description provided for @chooseResourcesDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the resources you want to add for processing.'**
  String get chooseResourcesDescription;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @allergyIntolerance.
  ///
  /// In en, this message translates to:
  /// **'Allergy Intolerance'**
  String get allergyIntolerance;

  /// No description provided for @condition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get condition;

  /// No description provided for @diagnosticReport.
  ///
  /// In en, this message translates to:
  /// **'Diagnostic Report'**
  String get diagnosticReport;

  /// No description provided for @medicationStatement.
  ///
  /// In en, this message translates to:
  /// **'Medication Statement'**
  String get medicationStatement;

  /// No description provided for @observation.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get observation;

  /// No description provided for @organization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get organization;

  /// No description provided for @practitioner.
  ///
  /// In en, this message translates to:
  /// **'Practitioner'**
  String get practitioner;

  /// No description provided for @procedure.
  ///
  /// In en, this message translates to:
  /// **'Procedure'**
  String get procedure;

  /// No description provided for @tapToViewProgress.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to view progress'**
  String get tapToViewProgress;

  /// No description provided for @screenWillDarkenInSeconds.
  ///
  /// In en, this message translates to:
  /// **'The screen will darken in {remainingSeconds} seconds.'**
  String screenWillDarkenInSeconds(int remainingSeconds);

  /// No description provided for @screenWillDarkenInZeroSeconds.
  ///
  /// In en, this message translates to:
  /// **'The screen will darken in 0 seconds.'**
  String get screenWillDarkenInZeroSeconds;

  /// No description provided for @whileDocumentsProcessed.
  ///
  /// In en, this message translates to:
  /// **'While your documents are being processed:'**
  String get whileDocumentsProcessed;

  /// No description provided for @doNotLockScreen.
  ///
  /// In en, this message translates to:
  /// **'Do not lock the screen or exit the app.'**
  String get doNotLockScreen;

  /// No description provided for @plugInCharger.
  ///
  /// In en, this message translates to:
  /// **'Plug in the charger.'**
  String get plugInCharger;

  /// No description provided for @exitFocusMode.
  ///
  /// In en, this message translates to:
  /// **'Exit Focus Mode'**
  String get exitFocusMode;

  /// No description provided for @chargerPluggedIn.
  ///
  /// In en, this message translates to:
  /// **'Charger plugged in.'**
  String get chargerPluggedIn;

  /// No description provided for @plugInChargerEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Plug in the charger...'**
  String get plugInChargerEllipsis;

  /// No description provided for @processingFailedCapacity.
  ///
  /// In en, this message translates to:
  /// **'The document is too large for the current AI context size.'**
  String get processingFailedCapacity;

  /// No description provided for @processingFailedCapacitySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Tap the settings icon above and increase the Context Size to 2048 or higher, then retry.'**
  String get processingFailedCapacitySuggestion;

  /// No description provided for @increaseAiModelCapacity.
  ///
  /// In en, this message translates to:
  /// **'Increase AI Capacity'**
  String get increaseAiModelCapacity;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// No description provided for @aiModelManage.
  ///
  /// In en, this message translates to:
  /// **'Manage AI Options'**
  String get aiModelManage;

  /// No description provided for @aiModelNotSelected.
  ///
  /// In en, this message translates to:
  /// **'No option selected'**
  String get aiModelNotSelected;

  /// No description provided for @aiModelSelect.
  ///
  /// In en, this message translates to:
  /// **'Select Option'**
  String get aiModelSelect;

  /// No description provided for @aiSettings.
  ///
  /// In en, this message translates to:
  /// **'AI Settings'**
  String get aiSettings;

  /// No description provided for @aiSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Adjust AI performance for your device. Recommended values are pre-selected.'**
  String get aiSettingsDescription;

  /// No description provided for @setAiTokensUsage.
  ///
  /// In en, this message translates to:
  /// **'Set AI Tokens Usage'**
  String get setAiTokensUsage;

  /// No description provided for @tokenUsageDescription.
  ///
  /// In en, this message translates to:
  /// **'Control how much processing power the AI can use. Higher capacity allows larger files and more complex tasks, but uses more resources and takes longer.'**
  String get tokenUsageDescription;

  /// No description provided for @tokenUsageCloudDescription.
  ///
  /// In en, this message translates to:
  /// **'This output limit applies to the active AI provider, including Gemini when cloud AI is selected.'**
  String get tokenUsageCloudDescription;

  /// No description provided for @gpuLayersLabel.
  ///
  /// In en, this message translates to:
  /// **'GPU Layers'**
  String get gpuLayersLabel;

  /// No description provided for @gpuLayersDescription.
  ///
  /// In en, this message translates to:
  /// **'Offload model layers to GPU for faster image processing. More layers = faster but uses more memory. Set to 0 if the app crashes.'**
  String get gpuLayersDescription;

  /// No description provided for @threadsLabel.
  ///
  /// In en, this message translates to:
  /// **'CPU Threads'**
  String get threadsLabel;

  /// No description provided for @threadsDescription.
  ///
  /// In en, this message translates to:
  /// **'Number of CPU threads for inference. More threads = faster but uses more battery.'**
  String get threadsDescription;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @tokenPresetLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get tokenPresetLow;

  /// No description provided for @tokenPresetLowDescription.
  ///
  /// In en, this message translates to:
  /// **'Best for small files and quick tasks.\nUses the least resources and processes fastest.'**
  String get tokenPresetLowDescription;

  /// No description provided for @tokenPresetMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get tokenPresetMedium;

  /// No description provided for @tokenPresetMediumDescription.
  ///
  /// In en, this message translates to:
  /// **'Good for most use cases.\nBalances file size, processing time, and resource usage.'**
  String get tokenPresetMediumDescription;

  /// No description provided for @tokenPresetHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get tokenPresetHigh;

  /// No description provided for @tokenPresetHighDescription.
  ///
  /// In en, this message translates to:
  /// **'Best for large files and complex processing.\nUses more resources and battery, and takes longer to complete.'**
  String get tokenPresetHighDescription;

  /// No description provided for @tokenPresetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get tokenPresetCustom;

  /// No description provided for @tokenPresetCustomDescription.
  ///
  /// In en, this message translates to:
  /// **'Set custom amount of tokens you want to use.'**
  String get tokenPresetCustomDescription;

  /// No description provided for @setTokens.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get setTokens;

  /// No description provided for @tokens.
  ///
  /// In en, this message translates to:
  /// **'tokens'**
  String get tokens;

  /// No description provided for @contextSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Context Size'**
  String get contextSizeLabel;

  /// No description provided for @contextSizeDescription.
  ///
  /// In en, this message translates to:
  /// **'Amount of text the AI can process at once. Larger context handles bigger documents but uses more memory.'**
  String get contextSizeDescription;

  /// No description provided for @useVisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Deep Scan'**
  String get useVisionLabel;

  /// No description provided for @useVisionDescription.
  ///
  /// In en, this message translates to:
  /// **'Reads images for deeper analysis (e.g. handwriting). Uses more memory and requires a more performant device.'**
  String get useVisionDescription;

  /// No description provided for @aiModelNotAvailableForDevice.
  ///
  /// In en, this message translates to:
  /// **'Not available for this phone'**
  String get aiModelNotAvailableForDevice;

  /// No description provided for @aiModelNotAvailableForDeviceDescription.
  ///
  /// In en, this message translates to:
  /// **'Sorry, your device doesn\'t have enough memory to run the AI model. You can still use the app without smart scanning.'**
  String get aiModelNotAvailableForDeviceDescription;

  /// No description provided for @noInternetConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noInternetConnectionTitle;

  /// No description provided for @noInternetConnectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again.'**
  String get noInternetConnectionDescription;

  /// No description provided for @processingStep2NotAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Deep Scan not available on this device'**
  String get processingStep2NotAvailableTitle;

  /// No description provided for @processingStep2NotEnoughRam.
  ///
  /// In en, this message translates to:
  /// **'This device doesn\'t have enough memory for Deep Scan. Text-based processing is still available and works well for most documents.'**
  String get processingStep2NotEnoughRam;

  /// No description provided for @emergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency Phone Contact'**
  String get emergencyContact;

  /// No description provided for @emergencyContactHint.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get emergencyContactHint;

  /// No description provided for @searchCountry.
  ///
  /// In en, this message translates to:
  /// **'Search country...'**
  String get searchCountry;

  /// No description provided for @rotatePage.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get rotatePage;

  /// No description provided for @deletePage.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deletePage;

  /// No description provided for @deletePageConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Page'**
  String get deletePageConfirmTitle;

  /// No description provided for @deletePageConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This page will be removed from the document.'**
  String get deletePageConfirmMessage;

  /// No description provided for @cannotDeleteLastPage.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete the last page'**
  String get cannotDeleteLastPage;

  /// No description provided for @pageRotated.
  ///
  /// In en, this message translates to:
  /// **'Page rotated'**
  String get pageRotated;

  /// No description provided for @regionAndUnits.
  ///
  /// In en, this message translates to:
  /// **'Language & Units'**
  String get regionAndUnits;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @patientModifiedNewWillBeCreated.
  ///
  /// In en, this message translates to:
  /// **'Modified — a new patient will be created'**
  String get patientModifiedNewWillBeCreated;

  /// No description provided for @patientModifiedUpdating.
  ///
  /// In en, this message translates to:
  /// **'Modifying existing patient: {name}'**
  String patientModifiedUpdating(String name);

  /// No description provided for @patientSavingModified.
  ///
  /// In en, this message translates to:
  /// **'Saving modified patient: {name}'**
  String patientSavingModified(String name);

  /// No description provided for @dropModificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Drop modifications?'**
  String get dropModificationsTitle;

  /// No description provided for @dropModificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Your changes to the patient fields will be discarded.'**
  String get dropModificationsMessage;

  /// No description provided for @modifyPatientTitle.
  ///
  /// In en, this message translates to:
  /// **'Modify patient?'**
  String get modifyPatientTitle;

  /// No description provided for @modifyPatientMessage.
  ///
  /// In en, this message translates to:
  /// **'This will update the existing patient record with your changes.'**
  String get modifyPatientMessage;

  /// No description provided for @scanIdCard.
  ///
  /// In en, this message translates to:
  /// **'Scan ID Card or Passport'**
  String get scanIdCard;

  /// No description provided for @scanIdCardDescription.
  ///
  /// In en, this message translates to:
  /// **'Auto-fill from your document. Data stays on your device.'**
  String get scanIdCardDescription;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @newPatient.
  ///
  /// In en, this message translates to:
  /// **'New patient'**
  String get newPatient;

  /// No description provided for @patientChangedTo.
  ///
  /// In en, this message translates to:
  /// **'Changed to: {name}'**
  String patientChangedTo(String name);

  /// No description provided for @patientMatchFound.
  ///
  /// In en, this message translates to:
  /// **'Existing patient: {name}'**
  String patientMatchFound(String name);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @regionUS.
  ///
  /// In en, this message translates to:
  /// **'US'**
  String get regionUS;

  /// No description provided for @regionEurope.
  ///
  /// In en, this message translates to:
  /// **'Europe'**
  String get regionEurope;

  /// No description provided for @regionUK.
  ///
  /// In en, this message translates to:
  /// **'UK'**
  String get regionUK;

  /// No description provided for @medGemmaIncompatibleDevice.
  ///
  /// In en, this message translates to:
  /// **'This model requires more memory than your device has available. Use the Standard model instead.'**
  String get medGemmaIncompatibleDevice;

  /// No description provided for @deepScanDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Vision Model'**
  String get deepScanDownloadTitle;

  /// No description provided for @deepScanDownloadMessage.
  ///
  /// In en, this message translates to:
  /// **'Deep Scan requires an additional download (~{size} MB). Download now?'**
  String deepScanDownloadMessage(int size);

  /// No description provided for @downloadingVisionModel.
  ///
  /// In en, this message translates to:
  /// **'Downloading vision model...'**
  String get downloadingVisionModel;

  /// No description provided for @shareUnknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown Device'**
  String get shareUnknownDevice;

  /// No description provided for @shareViewOnlyBanner.
  ///
  /// In en, this message translates to:
  /// **'VIEW ONLY - Data will be deleted when you close the session or leave proximity area'**
  String get shareViewOnlyBanner;

  /// No description provided for @shareViewOnlyBannerViewing.
  ///
  /// In en, this message translates to:
  /// **'VIEW ONLY - Data will be deleted when you exit'**
  String get shareViewOnlyBannerViewing;

  /// No description provided for @shareInfoBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Shared records are view-only. All data is automatically deleted when the session ends or the time limit expires.'**
  String get shareInfoBannerMessage;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareTitle;

  /// No description provided for @shareFindDevices.
  ///
  /// In en, this message translates to:
  /// **'Find Devices'**
  String get shareFindDevices;

  /// No description provided for @shareWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting...'**
  String get shareWaiting;

  /// No description provided for @shareConnectingTitle.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get shareConnectingTitle;

  /// No description provided for @shareSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get shareSending;

  /// No description provided for @shareReceiving.
  ///
  /// In en, this message translates to:
  /// **'Receiving'**
  String get shareReceiving;

  /// No description provided for @shareSessionActive.
  ///
  /// In en, this message translates to:
  /// **'Session Active'**
  String get shareSessionActive;

  /// No description provided for @shareViewingRecords.
  ///
  /// In en, this message translates to:
  /// **'Viewing Records'**
  String get shareViewingRecords;

  /// No description provided for @shareComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get shareComplete;

  /// No description provided for @shareError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get shareError;

  /// No description provided for @sharePermissionsRequired.
  ///
  /// In en, this message translates to:
  /// **'Permissions Required'**
  String get sharePermissionsRequired;

  /// No description provided for @shareHealthWalletDevice.
  ///
  /// In en, this message translates to:
  /// **'MedBat Device'**
  String get shareHealthWalletDevice;

  /// No description provided for @shareInvitationDeclined.
  ///
  /// In en, this message translates to:
  /// **'Invitation Declined'**
  String get shareInvitationDeclined;

  /// No description provided for @shareSessionComplete.
  ///
  /// In en, this message translates to:
  /// **'Session Complete'**
  String get shareSessionComplete;

  /// No description provided for @shareInvitationDeclinedMessage.
  ///
  /// In en, this message translates to:
  /// **'The receiver declined your invitation to view the records.'**
  String get shareInvitationDeclinedMessage;

  /// No description provided for @shareSessionCompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'All shared data has been securely removed from this device'**
  String get shareSessionCompleteMessage;

  /// No description provided for @shareBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back Home'**
  String get shareBackHome;

  /// No description provided for @shareConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection Failed'**
  String get shareConnectionFailed;

  /// No description provided for @shareUnableToConnect.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Please try again.'**
  String get shareUnableToConnect;

  /// No description provided for @shareNoDataReceived.
  ///
  /// In en, this message translates to:
  /// **'No data received'**
  String get shareNoDataReceived;

  /// No description provided for @shareSearchRecords.
  ///
  /// In en, this message translates to:
  /// **'Search records'**
  String get shareSearchRecords;

  /// No description provided for @shareNoRecordsMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No records match the filters'**
  String get shareNoRecordsMatchFilters;

  /// No description provided for @shareNoRecordsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No records available'**
  String get shareNoRecordsAvailable;

  /// No description provided for @shareReceiverViewingRecords.
  ///
  /// In en, this message translates to:
  /// **'Receiver is viewing records'**
  String get shareReceiverViewingRecords;

  /// No description provided for @shareSessionAutoExpire.
  ///
  /// In en, this message translates to:
  /// **'Session will auto-expire when timer reaches zero'**
  String get shareSessionAutoExpire;

  /// No description provided for @shareRecordsDelivered.
  ///
  /// In en, this message translates to:
  /// **'Records delivered successfully'**
  String get shareRecordsDelivered;

  /// No description provided for @shareConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get shareConnecting;

  /// No description provided for @shareConnectionInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Connection interrupted, reconnecting'**
  String get shareConnectionInterrupted;

  /// No description provided for @shareSendingRecords.
  ///
  /// In en, this message translates to:
  /// **'Sending records...'**
  String get shareSendingRecords;

  /// No description provided for @shareReceivingRecords.
  ///
  /// In en, this message translates to:
  /// **'Receiving records...'**
  String get shareReceivingRecords;

  /// No description provided for @shareConfirmExit.
  ///
  /// In en, this message translates to:
  /// **'Confirm Exit'**
  String get shareConfirmExit;

  /// No description provided for @shareDeleteSharedRecords.
  ///
  /// In en, this message translates to:
  /// **'Delete Shared Records?'**
  String get shareDeleteSharedRecords;

  /// No description provided for @shareDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'The shared record will be permanently deleted from this device. Action cannot be undone'**
  String get shareDeleteWarning;

  /// No description provided for @shareDeleteAndExit.
  ///
  /// In en, this message translates to:
  /// **'Delete & Exit'**
  String get shareDeleteAndExit;

  /// No description provided for @shareIncomingTransfer.
  ///
  /// In en, this message translates to:
  /// **'Incoming Transfer'**
  String get shareIncomingTransfer;

  /// No description provided for @shareViewOnlyWarning.
  ///
  /// In en, this message translates to:
  /// **'Records will be view-only and automatically deleted when you exit'**
  String get shareViewOnlyWarning;

  /// No description provided for @shareDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get shareDecline;

  /// No description provided for @shareAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get shareAccept;

  /// No description provided for @shareSearchingForDevices.
  ///
  /// In en, this message translates to:
  /// **'Searching for nearby devices...'**
  String get shareSearchingForDevices;

  /// No description provided for @shareSearchForDevices.
  ///
  /// In en, this message translates to:
  /// **'Search for devices...'**
  String get shareSearchForDevices;

  /// No description provided for @shareNoDevicesFound.
  ///
  /// In en, this message translates to:
  /// **'No Devices Found'**
  String get shareNoDevicesFound;

  /// No description provided for @shareConnectionIssue.
  ///
  /// In en, this message translates to:
  /// **'Connection Issue'**
  String get shareConnectionIssue;

  /// No description provided for @shareWifiDirectUnresponsive.
  ///
  /// In en, this message translates to:
  /// **'WiFi Direct is unresponsive on this device.'**
  String get shareWifiDirectUnresponsive;

  /// No description provided for @shareWifiToggleHint.
  ///
  /// In en, this message translates to:
  /// **'WiFi Direct unresponsive. Toggle WiFi off/on, then tap Retry.'**
  String get shareWifiToggleHint;

  /// No description provided for @shareDiscoveryHint.
  ///
  /// In en, this message translates to:
  /// **'Make sure the other device has the MedBat app opened'**
  String get shareDiscoveryHint;

  /// No description provided for @shareProximityHint.
  ///
  /// In en, this message translates to:
  /// **'The receiving device must have Share Proximity ON in Preferences to be discoverable.'**
  String get shareProximityHint;

  /// No description provided for @shareNoRecordsMatchSelectedFilters.
  ///
  /// In en, this message translates to:
  /// **'No records match the selected filters'**
  String get shareNoRecordsMatchSelectedFilters;

  /// No description provided for @shareNoRecordsForAppliedFilters.
  ///
  /// In en, this message translates to:
  /// **'No records found for the applied filters'**
  String get shareNoRecordsForAppliedFilters;

  /// No description provided for @shareTryClearingFilters.
  ///
  /// In en, this message translates to:
  /// **'Try clearing some filters'**
  String get shareTryClearingFilters;

  /// No description provided for @shareRecordsPageFiltersNoResults.
  ///
  /// In en, this message translates to:
  /// **'The Records page filters returned no results'**
  String get shareRecordsPageFiltersNoResults;

  /// No description provided for @shareImportOrSyncRecords.
  ///
  /// In en, this message translates to:
  /// **'Import or sync records to share them'**
  String get shareImportOrSyncRecords;

  /// No description provided for @shareSessionTime.
  ///
  /// In en, this message translates to:
  /// **'Session time'**
  String get shareSessionTime;

  /// No description provided for @shareSetAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get shareSetAsDefault;

  /// No description provided for @shareRecordsButton.
  ///
  /// In en, this message translates to:
  /// **'Share Records'**
  String get shareRecordsButton;

  /// No description provided for @shareSelectRecordsToShare.
  ///
  /// In en, this message translates to:
  /// **'Select records to share'**
  String get shareSelectRecordsToShare;

  /// No description provided for @shareEndSession.
  ///
  /// In en, this message translates to:
  /// **'End Session'**
  String get shareEndSession;

  /// No description provided for @shareRequestTenMin.
  ///
  /// In en, this message translates to:
  /// **'Request +10 min'**
  String get shareRequestTenMin;

  /// No description provided for @shareWaitingForResponse.
  ///
  /// In en, this message translates to:
  /// **'Waiting for response...'**
  String get shareWaitingForResponse;

  /// No description provided for @shareAddMoreTime.
  ///
  /// In en, this message translates to:
  /// **'Add more time'**
  String get shareAddMoreTime;

  /// No description provided for @shareSessionExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Session expires in'**
  String get shareSessionExpiresIn;

  /// No description provided for @shareExtensionRequestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Extension Requested'**
  String get shareExtensionRequestedTitle;

  /// No description provided for @shareHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get shareHoursLabel;

  /// No description provided for @shareMinLabel.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get shareMinLabel;

  /// No description provided for @shareSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String shareSelectedCount(int count);

  /// No description provided for @shareRecordCount.
  ///
  /// In en, this message translates to:
  /// **'{recordCount} record(s)'**
  String shareRecordCount(int recordCount);

  /// No description provided for @shareSharedFrom.
  ///
  /// In en, this message translates to:
  /// **'shared from {source}'**
  String shareSharedFrom(String source);

  /// No description provided for @shareFoundDevices.
  ///
  /// In en, this message translates to:
  /// **'Found {count} device(s)'**
  String shareFoundDevices(int count);

  /// No description provided for @shareRetryingCount.
  ///
  /// In en, this message translates to:
  /// **'Retrying ({retryCount}/3)...'**
  String shareRetryingCount(int retryCount);

  /// No description provided for @shareDeviceWantsToShare.
  ///
  /// In en, this message translates to:
  /// **'{deviceName} wants to share records with you'**
  String shareDeviceWantsToShare(String deviceName);

  /// No description provided for @shareExtensionsUsed.
  ///
  /// In en, this message translates to:
  /// **'{used}/{max} extensions used'**
  String shareExtensionsUsed(int used, int max);

  /// No description provided for @shareDurationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes} min'**
  String shareDurationHoursMinutes(int hours, int minutes);

  /// No description provided for @shareDurationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String shareDurationHours(int hours);

  /// No description provided for @shareDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String shareDurationMinutes(int minutes);

  /// No description provided for @shareTimerHoursMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}min {seconds}s'**
  String shareTimerHoursMinutesSeconds(int hours, int minutes, int seconds);

  /// No description provided for @shareTimerMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes}min {seconds}s'**
  String shareTimerMinutesSeconds(int minutes, int seconds);

  /// No description provided for @shareTimerSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String shareTimerSeconds(int seconds);

  /// No description provided for @shareMinuteCount.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minute(s)'**
  String shareMinuteCount(int minutes);

  /// No description provided for @shareSecondsCount.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds'**
  String shareSecondsCount(int seconds);

  /// No description provided for @shareExtensionRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'The {peerRole} wants to extend the session by {duration}'**
  String shareExtensionRequestMessage(String peerRole, String duration);

  /// No description provided for @shareExtensionDurationRequested.
  ///
  /// In en, this message translates to:
  /// **'{duration} requested'**
  String shareExtensionDurationRequested(String duration);

  /// No description provided for @aiProviderSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Provider'**
  String get aiProviderSectionTitle;

  /// No description provided for @aiProviderSectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how medical documents are processed. Cloud AI sends document data to Google Vertex AI (Gemini). On-device AI keeps everything on your phone.'**
  String get aiProviderSectionDescription;

  /// No description provided for @aiProviderAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get aiProviderAuto;

  /// No description provided for @aiProviderAutoDescription.
  ///
  /// In en, this message translates to:
  /// **'Use cloud AI when available, otherwise on-device.'**
  String get aiProviderAutoDescription;

  /// No description provided for @aiProviderOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On-device'**
  String get aiProviderOnDevice;

  /// No description provided for @aiProviderOnDeviceDescription.
  ///
  /// In en, this message translates to:
  /// **'Process documents locally with the downloaded model.'**
  String get aiProviderOnDeviceDescription;

  /// No description provided for @aiProviderCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get aiProviderCloud;

  /// No description provided for @aiProviderCloudDescription.
  ///
  /// In en, this message translates to:
  /// **'Process documents with Google Vertex AI (Gemini).'**
  String get aiProviderCloudDescription;

  /// No description provided for @aiCloudConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow cloud processing of medical data'**
  String get aiCloudConsentTitle;

  /// No description provided for @aiCloudConsentDescription.
  ///
  /// In en, this message translates to:
  /// **'Document images and text will be sent to Google Vertex AI for processing. This data may leave your device and is subject to Google\'s terms. Only enable if you consent.'**
  String get aiCloudConsentDescription;

  /// No description provided for @aiCloudConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Consent is required to use cloud AI.'**
  String get aiCloudConsentRequired;

  /// No description provided for @aiCloudFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Fall back to on-device AI'**
  String get aiCloudFallbackTitle;

  /// No description provided for @aiCloudFallbackDescription.
  ///
  /// In en, this message translates to:
  /// **'If the cloud request fails, retry on your phone (requires a downloaded model).'**
  String get aiCloudFallbackDescription;

  /// No description provided for @aiCloudActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI active'**
  String get aiCloudActiveTitle;

  /// No description provided for @aiCloudActiveDescription.
  ///
  /// In en, this message translates to:
  /// **'Documents will be processed in the cloud. A local model is not required.'**
  String get aiCloudActiveDescription;

  /// No description provided for @aiCloudModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cloud model'**
  String get aiCloudModelLabel;

  /// No description provided for @aiLocalSettingsCloudInfo.
  ///
  /// In en, this message translates to:
  /// **'Local performance settings are hidden while cloud AI is active.'**
  String get aiLocalSettingsCloudInfo;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show Less'**
  String get showLess;

  /// No description provided for @importLabel.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importLabel;

  /// No description provided for @heartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get heartRate;

  /// No description provided for @bloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure'**
  String get bloodPressure;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @bloodOxygen.
  ///
  /// In en, this message translates to:
  /// **'Blood Oxygen'**
  String get bloodOxygen;

  /// No description provided for @respiratoryRate.
  ///
  /// In en, this message translates to:
  /// **'Respiratory Rate'**
  String get respiratoryRate;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @bmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get bmi;

  /// No description provided for @bloodGlucose.
  ///
  /// In en, this message translates to:
  /// **'Blood Glucose'**
  String get bloodGlucose;

  /// No description provided for @systolicBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Systolic Blood Pressure'**
  String get systolicBloodPressure;

  /// No description provided for @diastolicBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Diastolic Blood Pressure'**
  String get diastolicBloodPressure;

  /// No description provided for @allergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get allergies;

  /// No description provided for @medications.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get medications;

  /// No description provided for @healthIssues.
  ///
  /// In en, this message translates to:
  /// **'Health Issues'**
  String get healthIssues;

  /// No description provided for @immunizations.
  ///
  /// In en, this message translates to:
  /// **'Immunizations'**
  String get immunizations;

  /// No description provided for @careTeam.
  ///
  /// In en, this message translates to:
  /// **'Care Team'**
  String get careTeam;

  /// No description provided for @clinicalNotes.
  ///
  /// In en, this message translates to:
  /// **'Clinical Notes'**
  String get clinicalNotes;

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// No description provided for @labResults.
  ///
  /// In en, this message translates to:
  /// **'Lab Results'**
  String get labResults;

  /// No description provided for @facilities.
  ///
  /// In en, this message translates to:
  /// **'Facilities'**
  String get facilities;

  /// No description provided for @healthGoals.
  ///
  /// In en, this message translates to:
  /// **'Health Goals'**
  String get healthGoals;

  /// No description provided for @demographics.
  ///
  /// In en, this message translates to:
  /// **'Demographics'**
  String get demographics;

  /// No description provided for @procedures.
  ///
  /// In en, this message translates to:
  /// **'Procedures'**
  String get procedures;

  /// No description provided for @healthInsurance.
  ///
  /// In en, this message translates to:
  /// **'Health Insurance'**
  String get healthInsurance;

  /// No description provided for @noRecordsSelected.
  ///
  /// In en, this message translates to:
  /// **'No records selected'**
  String get noRecordsSelected;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @selectedRecordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record selected} other{{count} records selected}}'**
  String selectedRecordsCount(int count);

  /// No description provided for @recordDetails.
  ///
  /// In en, this message translates to:
  /// **'Record Details'**
  String get recordDetails;

  /// No description provided for @encounterDetails.
  ///
  /// In en, this message translates to:
  /// **'Encounter details'**
  String get encounterDetails;

  /// No description provided for @relatedResources.
  ///
  /// In en, this message translates to:
  /// **'Related resources'**
  String get relatedResources;

  /// No description provided for @viewDocument.
  ///
  /// In en, this message translates to:
  /// **'View Document'**
  String get viewDocument;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// No description provided for @contactInformation.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInformation;

  /// No description provided for @additionalInformation.
  ///
  /// In en, this message translates to:
  /// **'Additional Information'**
  String get additionalInformation;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @birthSex.
  ///
  /// In en, this message translates to:
  /// **'Birth Sex'**
  String get birthSex;

  /// No description provided for @maritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Marital Status'**
  String get maritalStatus;

  /// No description provided for @race.
  ///
  /// In en, this message translates to:
  /// **'Race'**
  String get race;

  /// No description provided for @ethnicity.
  ///
  /// In en, this message translates to:
  /// **'Ethnicity'**
  String get ethnicity;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @multipleBirth.
  ///
  /// In en, this message translates to:
  /// **'Multiple Birth'**
  String get multipleBirth;

  /// No description provided for @mothersMaidenName.
  ///
  /// In en, this message translates to:
  /// **'Mother\'s Maiden Name'**
  String get mothersMaidenName;

  /// No description provided for @birthPlace.
  ///
  /// In en, this message translates to:
  /// **'Birth Place'**
  String get birthPlace;

  /// No description provided for @identifiers.
  ///
  /// In en, this message translates to:
  /// **'Identifiers'**
  String get identifiers;

  /// No description provided for @medicalRecordNumber.
  ///
  /// In en, this message translates to:
  /// **'Medical Record Number'**
  String get medicalRecordNumber;

  /// No description provided for @driversLicenseNumber.
  ///
  /// In en, this message translates to:
  /// **'Driver\'s License Number'**
  String get driversLicenseNumber;

  /// No description provided for @passportNumber.
  ///
  /// In en, this message translates to:
  /// **'Passport Number'**
  String get passportNumber;

  /// No description provided for @generalPractitioner.
  ///
  /// In en, this message translates to:
  /// **'General Practitioner'**
  String get generalPractitioner;

  /// No description provided for @managingOrganization.
  ///
  /// In en, this message translates to:
  /// **'Managing Organization'**
  String get managingOrganization;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Birth Date'**
  String get birthDate;

  /// No description provided for @relationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get relationship;

  /// No description provided for @qualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get qualification;

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languages;

  /// No description provided for @fax.
  ///
  /// In en, this message translates to:
  /// **'Fax'**
  String get fax;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get lastUpdated;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @birthOrder.
  ///
  /// In en, this message translates to:
  /// **'Yes (Birth order: {index})'**
  String birthOrder(int index);

  /// No description provided for @adverseEvent.
  ///
  /// In en, this message translates to:
  /// **'Adverse Event'**
  String get adverseEvent;

  /// No description provided for @binary.
  ///
  /// In en, this message translates to:
  /// **'Binary'**
  String get binary;

  /// No description provided for @claim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get claim;

  /// No description provided for @coverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get coverage;

  /// No description provided for @documentReference.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get documentReference;

  /// No description provided for @encounter.
  ///
  /// In en, this message translates to:
  /// **'Encounter'**
  String get encounter;

  /// No description provided for @explanationOfBenefit.
  ///
  /// In en, this message translates to:
  /// **'Explanation of Benefit'**
  String get explanationOfBenefit;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @immunization.
  ///
  /// In en, this message translates to:
  /// **'Immunization'**
  String get immunization;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @media.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get media;

  /// No description provided for @medication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get medication;

  /// No description provided for @medicationAdministration.
  ///
  /// In en, this message translates to:
  /// **'Medication Administration'**
  String get medicationAdministration;

  /// No description provided for @medicationDispense.
  ///
  /// In en, this message translates to:
  /// **'Medication Dispense'**
  String get medicationDispense;

  /// No description provided for @medicationRequest.
  ///
  /// In en, this message translates to:
  /// **'Medication Request'**
  String get medicationRequest;

  /// No description provided for @practitionerRole.
  ///
  /// In en, this message translates to:
  /// **'Practitioner Role'**
  String get practitionerRole;

  /// No description provided for @relatedPerson.
  ///
  /// In en, this message translates to:
  /// **'Related Person'**
  String get relatedPerson;

  /// No description provided for @serviceRequest.
  ///
  /// In en, this message translates to:
  /// **'Service Request'**
  String get serviceRequest;

  /// No description provided for @specimen.
  ///
  /// In en, this message translates to:
  /// **'Specimen'**
  String get specimen;

  /// No description provided for @generalResource.
  ///
  /// In en, this message translates to:
  /// **'Resource'**
  String get generalResource;

  /// No description provided for @documentImportUnavailableWeb.
  ///
  /// In en, this message translates to:
  /// **'Document import is not available in the web version yet. Please use the mobile or desktop app.'**
  String get documentImportUnavailableWeb;

  /// No description provided for @imageImportUnavailableWeb.
  ///
  /// In en, this message translates to:
  /// **'Image import is not available in the web version yet. Please use the mobile or desktop app.'**
  String get imageImportUnavailableWeb;

  /// No description provided for @failedToImportDocuments.
  ///
  /// In en, this message translates to:
  /// **'Failed to import documents. Please try again.'**
  String get failedToImportDocuments;

  /// No description provided for @failedToImportImages.
  ///
  /// In en, this message translates to:
  /// **'Failed to import images. Please try again.'**
  String get failedToImportImages;

  /// No description provided for @selectRecordsBeforeSharing.
  ///
  /// In en, this message translates to:
  /// **'Select records\nbefore sharing'**
  String get selectRecordsBeforeSharing;

  /// No description provided for @deleteResourceType.
  ///
  /// In en, this message translates to:
  /// **'Delete {type}'**
  String deleteResourceType(String type);

  /// No description provided for @deleteRelatedSuffix.
  ///
  /// In en, this message translates to:
  /// **'+ {count} related'**
  String deleteRelatedSuffix(int count);

  /// No description provided for @viewRelated.
  ///
  /// In en, this message translates to:
  /// **'View Related'**
  String get viewRelated;

  /// No description provided for @hideRelated.
  ///
  /// In en, this message translates to:
  /// **'Hide Related'**
  String get hideRelated;

  /// No description provided for @loadingRelatedResources.
  ///
  /// In en, this message translates to:
  /// **'Loading related resources...'**
  String get loadingRelatedResources;

  /// No description provided for @noRelatedResourcesFound.
  ///
  /// In en, this message translates to:
  /// **'No related resources found'**
  String get noRelatedResourcesFound;

  /// No description provided for @noRelatedResourcesFoundForEncounter.
  ///
  /// In en, this message translates to:
  /// **'No related resources found for this encounter'**
  String get noRelatedResourcesFoundForEncounter;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @timeRange.
  ///
  /// In en, this message translates to:
  /// **'Time Range'**
  String get timeRange;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @recordType.
  ///
  /// In en, this message translates to:
  /// **'Record type'**
  String get recordType;

  /// No description provided for @selectedRange.
  ///
  /// In en, this message translates to:
  /// **'Selected Range'**
  String get selectedRange;

  /// No description provided for @noRangeSelected.
  ///
  /// In en, this message translates to:
  /// **'No range selected'**
  String get noRangeSelected;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get endDate;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @clearDateRange.
  ///
  /// In en, this message translates to:
  /// **'Clear data range'**
  String get clearDateRange;

  /// No description provided for @dateFromPrefix.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get dateFromPrefix;

  /// No description provided for @dateUntilPrefix.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get dateUntilPrefix;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @endDateAfterStartDate.
  ///
  /// In en, this message translates to:
  /// **'End date must be after start date'**
  String get endDateAfterStartDate;

  /// No description provided for @mediaInfo.
  ///
  /// In en, this message translates to:
  /// **'Media Info'**
  String get mediaInfo;

  /// No description provided for @linkToEncounter.
  ///
  /// In en, this message translates to:
  /// **'Link to Encounter'**
  String get linkToEncounter;

  /// No description provided for @noPdfDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No PDF data available'**
  String get noPdfDataAvailable;

  /// No description provided for @errorLoadingPdf.
  ///
  /// In en, this message translates to:
  /// **'Error loading PDF: {error}'**
  String errorLoadingPdf(String error);

  /// No description provided for @errorOnPage.
  ///
  /// In en, this message translates to:
  /// **'Error on page {page}: {error}'**
  String errorOnPage(String page, String error);

  /// No description provided for @failedToLoadPdfDocument.
  ///
  /// In en, this message translates to:
  /// **'Failed to load PDF document'**
  String get failedToLoadPdfDocument;

  /// No description provided for @mediaInformation.
  ///
  /// In en, this message translates to:
  /// **'Media Information'**
  String get mediaInformation;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title:'**
  String get titleLabel;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type:'**
  String get typeLabel;

  /// No description provided for @fileSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'File Size:'**
  String get fileSizeLabel;

  /// No description provided for @createdLabel.
  ///
  /// In en, this message translates to:
  /// **'Created:'**
  String get createdLabel;

  /// No description provided for @resourceIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Resource ID:'**
  String get resourceIdLabel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @linkMediaToEncounterDescription.
  ///
  /// In en, this message translates to:
  /// **'Link this media resource to an encounter:'**
  String get linkMediaToEncounterDescription;

  /// No description provided for @encounterIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Encounter ID'**
  String get encounterIdLabel;

  /// No description provided for @encounterIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., encounter-123'**
  String get encounterIdHint;

  /// No description provided for @mediaLinkedToEncounterSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Media linked to encounter successfully'**
  String get mediaLinkedToEncounterSuccessfully;

  /// No description provided for @failedToLinkMedia.
  ///
  /// In en, this message translates to:
  /// **'Failed to link media: {error}'**
  String failedToLinkMedia(String error);

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @webAttachUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Attaching files is not available in the web version yet. Please use the mobile or desktop app.'**
  String get webAttachUnavailable;

  /// No description provided for @couldNotReadSelectedFile.
  ///
  /// In en, this message translates to:
  /// **'Could not read the selected file. Please try again.'**
  String get couldNotReadSelectedFile;

  /// No description provided for @failedToAttachFile.
  ///
  /// In en, this message translates to:
  /// **'Failed to attach file. Please try again.'**
  String get failedToAttachFile;

  /// No description provided for @couldNotOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Could not open file: {message}'**
  String couldNotOpenFile(String message);

  /// No description provided for @errorOpeningFile.
  ///
  /// In en, this message translates to:
  /// **'Error opening file: {error}'**
  String errorOpeningFile(String error);

  /// No description provided for @failedToLoadImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to load image'**
  String get failedToLoadImage;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String timeDaysAgo(int count);

  /// No description provided for @chooseRecordsForDashboard.
  ///
  /// In en, this message translates to:
  /// **'Choose the records you want to see on your dashboard.'**
  String get chooseRecordsForDashboard;

  /// No description provided for @selectAtLeastOneRecordType.
  ///
  /// In en, this message translates to:
  /// **'Select at least one record type to continue.'**
  String get selectAtLeastOneRecordType;

  /// No description provided for @chooseVitalsForDashboard.
  ///
  /// In en, this message translates to:
  /// **'Choose the vitals you want to see on your dashboard.'**
  String get chooseVitalsForDashboard;

  /// No description provided for @selectAtLeastOneVital.
  ///
  /// In en, this message translates to:
  /// **'Select at least one vital sign to continue.'**
  String get selectAtLeastOneVital;

  /// No description provided for @exportIpsPdf.
  ///
  /// In en, this message translates to:
  /// **'Export IPS (PDF)'**
  String get exportIpsPdf;

  /// No description provided for @addIpsToAppleWallet.
  ///
  /// In en, this message translates to:
  /// **'Add IPS to Apple Wallet'**
  String get addIpsToAppleWallet;

  /// No description provided for @addIpsToGoogleWallet.
  ///
  /// In en, this message translates to:
  /// **'Add IPS to Google Wallet'**
  String get addIpsToGoogleWallet;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @userFallback.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userFallback;

  /// No description provided for @sources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sources;

  /// No description provided for @allSources.
  ///
  /// In en, this message translates to:
  /// **'All Sources'**
  String get allSources;

  /// No description provided for @uploadedOn.
  ///
  /// In en, this message translates to:
  /// **'Uploaded {date}'**
  String uploadedOn(String date);

  /// No description provided for @deleteSourceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete\n\"{name}\"?'**
  String deleteSourceConfirm(String name);

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @processingDone.
  ///
  /// In en, this message translates to:
  /// **'Processing done'**
  String get processingDone;

  /// No description provided for @downloadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading... {progress}%'**
  String downloadingProgress(String progress);

  /// No description provided for @cancelDownload.
  ///
  /// In en, this message translates to:
  /// **'Cancel Download'**
  String get cancelDownload;

  /// No description provided for @cancelDownloadConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel the AI Model download? You can restart it later.'**
  String get cancelDownloadConfirm;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @emergencyMedicalId.
  ///
  /// In en, this message translates to:
  /// **'Emergency Medical ID'**
  String get emergencyMedicalId;

  /// No description provided for @emergencyPhone.
  ///
  /// In en, this message translates to:
  /// **'Emergency Phone'**
  String get emergencyPhone;

  /// No description provided for @medicalConditions.
  ///
  /// In en, this message translates to:
  /// **'Medical Conditions'**
  String get medicalConditions;

  /// No description provided for @importFile.
  ///
  /// In en, this message translates to:
  /// **'Import file'**
  String get importFile;

  /// No description provided for @importDocument.
  ///
  /// In en, this message translates to:
  /// **'Import Document'**
  String get importDocument;

  /// No description provided for @pickImageFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick Image from Gallery'**
  String get pickImageFromGallery;

  /// No description provided for @scanDocument.
  ///
  /// In en, this message translates to:
  /// **'Scan Document'**
  String get scanDocument;

  /// No description provided for @activeImportSessions.
  ///
  /// In en, this message translates to:
  /// **'Active import sessions:'**
  String get activeImportSessions;

  /// No description provided for @activeScanSessions.
  ///
  /// In en, this message translates to:
  /// **'Active scan sessions:'**
  String get activeScanSessions;

  /// No description provided for @noImportsYet.
  ///
  /// In en, this message translates to:
  /// **'No imports yet'**
  String get noImportsYet;

  /// No description provided for @noScansYet.
  ///
  /// In en, this message translates to:
  /// **'No scans yet'**
  String get noScansYet;

  /// No description provided for @importOrScanDocuments.
  ///
  /// In en, this message translates to:
  /// **'Import or scan documents to get started'**
  String get importOrScanDocuments;

  /// No description provided for @scanOrImportDocuments.
  ///
  /// In en, this message translates to:
  /// **'Scan or import documents to get started'**
  String get scanOrImportDocuments;

  /// No description provided for @noReadableFilesSelected.
  ///
  /// In en, this message translates to:
  /// **'No readable files were selected.'**
  String get noReadableFilesSelected;

  /// No description provided for @openingScanner.
  ///
  /// In en, this message translates to:
  /// **'Opening scanner...'**
  String get openingScanner;

  /// No description provided for @deleteResources.
  ///
  /// In en, this message translates to:
  /// **'Delete Resources'**
  String get deleteResources;

  /// No description provided for @switchToDiagnosticReport.
  ///
  /// In en, this message translates to:
  /// **'Switch to Diagnostic Report'**
  String get switchToDiagnosticReport;

  /// No description provided for @switchToEncounter.
  ///
  /// In en, this message translates to:
  /// **'Switch to Encounter'**
  String get switchToEncounter;

  /// No description provided for @continueWithoutAiBackground.
  ///
  /// In en, this message translates to:
  /// **'Continue without AI (download in background)'**
  String get continueWithoutAiBackground;

  /// No description provided for @continueUsingApp.
  ///
  /// In en, this message translates to:
  /// **'Continue using app'**
  String get continueUsingApp;

  /// No description provided for @attachDocumentWithoutProcessing.
  ///
  /// In en, this message translates to:
  /// **'I want to attach the document without processing'**
  String get attachDocumentWithoutProcessing;

  /// No description provided for @downloadInBackgroundHint.
  ///
  /// In en, this message translates to:
  /// **'You can navigate away - download will continue in background.\nCheck notifications for progress.'**
  String get downloadInBackgroundHint;

  /// No description provided for @documentPreview.
  ///
  /// In en, this message translates to:
  /// **'Document Preview'**
  String get documentPreview;

  /// No description provided for @fileNotFound.
  ///
  /// In en, this message translates to:
  /// **'File not found'**
  String get fileNotFound;

  /// No description provided for @fileIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'File is empty'**
  String get fileIsEmpty;

  /// No description provided for @filePathLabel.
  ///
  /// In en, this message translates to:
  /// **'Path: {path}'**
  String filePathLabel(String path);

  /// No description provided for @previewDocument.
  ///
  /// In en, this message translates to:
  /// **'Preview document'**
  String get previewDocument;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryTitle;

  /// No description provided for @totalPagesAvailable.
  ///
  /// In en, this message translates to:
  /// **'Total: {count} pages available for processing'**
  String totalPagesAvailable(int count);

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @tapToSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap to select'**
  String get tapToSelect;

  /// No description provided for @logsTitle.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logsTitle;

  /// No description provided for @fileLabel.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get fileLabel;

  /// No description provided for @logsCopied.
  ///
  /// In en, this message translates to:
  /// **'Logs copied'**
  String get logsCopied;

  /// No description provided for @waitingForLogs.
  ///
  /// In en, this message translates to:
  /// **'Waiting for logs...'**
  String get waitingForLogs;

  /// No description provided for @cameraPermissionRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera Permission Required'**
  String get cameraPermissionRequiredTitle;

  /// No description provided for @cameraPermissionRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This app needs camera access to scan. Please grant permission to continue.'**
  String get cameraPermissionRequiredMessage;

  /// No description provided for @cameraPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera Permission Denied'**
  String get cameraPermissionDeniedTitle;

  /// No description provided for @cameraPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Camera permission has been permanently denied. Please enable it in Settings to use the scanner.'**
  String get cameraPermissionDeniedMessage;

  /// No description provided for @attachedDocumentsToEncounter.
  ///
  /// In en, this message translates to:
  /// **'Successfully attached {count} documents to the encounter.'**
  String attachedDocumentsToEncounter(int count);

  /// No description provided for @viewRecords.
  ///
  /// In en, this message translates to:
  /// **'View Records'**
  String get viewRecords;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorTitle;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @canceling.
  ///
  /// In en, this message translates to:
  /// **'Canceling...'**
  String get canceling;

  /// No description provided for @waitingForAi.
  ///
  /// In en, this message translates to:
  /// **'Waiting for AI to finish...'**
  String get waitingForAi;

  /// No description provided for @deleteSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Session'**
  String get deleteSessionTitle;

  /// No description provided for @deleteSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this session?'**
  String get deleteSessionMessage;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @currentPatientSource.
  ///
  /// In en, this message translates to:
  /// **'Current Patient & Source'**
  String get currentPatientSource;

  /// No description provided for @patientSourceInformation.
  ///
  /// In en, this message translates to:
  /// **'Patient & Source Information'**
  String get patientSourceInformation;

  /// No description provided for @noPatientsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No patients available'**
  String get noPatientsAvailable;

  /// No description provided for @selectPatient.
  ///
  /// In en, this message translates to:
  /// **'Select patient'**
  String get selectPatient;

  /// No description provided for @searchEncounters.
  ///
  /// In en, this message translates to:
  /// **'Search encounters...'**
  String get searchEncounters;

  /// No description provided for @noEncountersFound.
  ///
  /// In en, this message translates to:
  /// **'No encounters found'**
  String get noEncountersFound;

  /// No description provided for @createEncounterFirstHint.
  ///
  /// In en, this message translates to:
  /// **'Create a new encounter first or select a different patient.'**
  String get createEncounterFirstHint;

  /// No description provided for @createEncounter.
  ///
  /// In en, this message translates to:
  /// **'Create Encounter'**
  String get createEncounter;

  /// No description provided for @newEncounterWithName.
  ///
  /// In en, this message translates to:
  /// **'New encounter: {name}'**
  String newEncounterWithName(String name);

  /// No description provided for @encounterName.
  ///
  /// In en, this message translates to:
  /// **'Encounter name'**
  String get encounterName;

  /// No description provided for @pleaseEnterEncounterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter an encounter name'**
  String get pleaseEnterEncounterName;

  /// No description provided for @enterEncounterName.
  ///
  /// In en, this message translates to:
  /// **'Enter encounter name'**
  String get enterEncounterName;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusProcessingPatient.
  ///
  /// In en, this message translates to:
  /// **'Processing Patient'**
  String get statusProcessingPatient;

  /// No description provided for @statusPatientExtracted.
  ///
  /// In en, this message translates to:
  /// **'Patient Extracted'**
  String get statusPatientExtracted;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @mediumConfidence.
  ///
  /// In en, this message translates to:
  /// **'Medium confidence'**
  String get mediumConfidence;

  /// No description provided for @lowConfidence.
  ///
  /// In en, this message translates to:
  /// **'Low confidence'**
  String get lowConfidence;

  /// No description provided for @mappingOrganizationName.
  ///
  /// In en, this message translates to:
  /// **'Organization Name'**
  String get mappingOrganizationName;

  /// No description provided for @mappingConditionName.
  ///
  /// In en, this message translates to:
  /// **'Condition Name'**
  String get mappingConditionName;

  /// No description provided for @mappingOnsetDate.
  ///
  /// In en, this message translates to:
  /// **'Onset Date'**
  String get mappingOnsetDate;

  /// No description provided for @mappingClinicalStatus.
  ///
  /// In en, this message translates to:
  /// **'Clinical Status'**
  String get mappingClinicalStatus;

  /// No description provided for @mappingMedicationName.
  ///
  /// In en, this message translates to:
  /// **'Medication Name'**
  String get mappingMedicationName;

  /// No description provided for @mappingDosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get mappingDosage;

  /// No description provided for @mappingObservationName.
  ///
  /// In en, this message translates to:
  /// **'Observation name'**
  String get mappingObservationName;

  /// No description provided for @mappingValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get mappingValue;

  /// No description provided for @mappingUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get mappingUnit;

  /// No description provided for @mappingReferenceRange.
  ///
  /// In en, this message translates to:
  /// **'Reference Range'**
  String get mappingReferenceRange;

  /// No description provided for @mappingReportName.
  ///
  /// In en, this message translates to:
  /// **'Report Name'**
  String get mappingReportName;

  /// No description provided for @mappingConclusion.
  ///
  /// In en, this message translates to:
  /// **'Conclusion'**
  String get mappingConclusion;

  /// No description provided for @mappingIssuedDate.
  ///
  /// In en, this message translates to:
  /// **'Issued Date'**
  String get mappingIssuedDate;

  /// No description provided for @mappingSubstance.
  ///
  /// In en, this message translates to:
  /// **'Substance'**
  String get mappingSubstance;

  /// No description provided for @mappingManifestation.
  ///
  /// In en, this message translates to:
  /// **'Manifestation'**
  String get mappingManifestation;

  /// No description provided for @mappingPractitionerName.
  ///
  /// In en, this message translates to:
  /// **'Practitioner Name'**
  String get mappingPractitionerName;

  /// No description provided for @mappingSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get mappingSpecialty;

  /// No description provided for @mappingIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Identifier'**
  String get mappingIdentifier;

  /// No description provided for @mappingProcedureName.
  ///
  /// In en, this message translates to:
  /// **'Procedure Name'**
  String get mappingProcedureName;

  /// No description provided for @mappingPerformedDate.
  ///
  /// In en, this message translates to:
  /// **'Performed Date'**
  String get mappingPerformedDate;

  /// No description provided for @mappingStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get mappingStartDate;

  /// No description provided for @bloodPressurePanel.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure Panel'**
  String get bloodPressurePanel;

  /// No description provided for @noPatientsAvailableYet.
  ///
  /// In en, this message translates to:
  /// **'No patients are available yet. Please create a patient first.'**
  String get noPatientsAvailableYet;

  /// No description provided for @unableToLoadPatients.
  ///
  /// In en, this message translates to:
  /// **'Unable to load patients. Please try again.'**
  String get unableToLoadPatients;

  /// No description provided for @chooseJsonFileWithFhir.
  ///
  /// In en, this message translates to:
  /// **'Please choose a .json file containing FHIR resources.'**
  String get chooseJsonFileWithFhir;

  /// No description provided for @selectedFileNotFound.
  ///
  /// In en, this message translates to:
  /// **'The selected file could not be found.'**
  String get selectedFileNotFound;

  /// No description provided for @selectedFileCouldNotBeRead.
  ///
  /// In en, this message translates to:
  /// **'The selected file could not be read.'**
  String get selectedFileCouldNotBeRead;

  /// No description provided for @selectedFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The selected file is too large. The maximum size is 25 MB.'**
  String get selectedFileTooLarge;

  /// No description provided for @selectedFileNotUtf8.
  ///
  /// In en, this message translates to:
  /// **'The selected file is not valid UTF-8 text.'**
  String get selectedFileNotUtf8;

  /// No description provided for @failedToReadSelectedFile.
  ///
  /// In en, this message translates to:
  /// **'Failed to read the selected file.'**
  String get failedToReadSelectedFile;

  /// No description provided for @selectPatientBeforeImport.
  ///
  /// In en, this message translates to:
  /// **'Please select a patient before importing.'**
  String get selectPatientBeforeImport;

  /// No description provided for @chooseJsonFileBeforeImport.
  ///
  /// In en, this message translates to:
  /// **'Please choose a .json file before importing.'**
  String get chooseJsonFileBeforeImport;

  /// No description provided for @importFailedCheckFile.
  ///
  /// In en, this message translates to:
  /// **'Import failed. Please check the file and try again.'**
  String get importFailedCheckFile;

  /// No description provided for @importCompleted.
  ///
  /// In en, this message translates to:
  /// **'Import completed'**
  String get importCompleted;

  /// No description provided for @importedResourcesForPatient.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 resource imported for {name}.} other{{count} resources imported for {name}.}}'**
  String importedResourcesForPatient(int count, String name);

  /// No description provided for @skippedPatientResources.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Patient resource from the file was linked to the selected patient instead of creating duplicates.} other{{count} Patient resources from the file were linked to the selected patient instead of creating duplicates.}}'**
  String skippedPatientResources(int count);

  /// No description provided for @importFhirFile.
  ///
  /// In en, this message translates to:
  /// **'Import FHIR file'**
  String get importFhirFile;

  /// No description provided for @chooseJsonFileHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a .json file with FHIR resources and select the patient these resources belong to.'**
  String get chooseJsonFileHint;

  /// No description provided for @loadingPatients.
  ///
  /// In en, this message translates to:
  /// **'Loading patients...'**
  String get loadingPatients;

  /// No description provided for @openingFilePicker.
  ///
  /// In en, this message translates to:
  /// **'Opening file picker...'**
  String get openingFilePicker;

  /// No description provided for @chooseJsonFile.
  ///
  /// In en, this message translates to:
  /// **'Choose .json file'**
  String get chooseJsonFile;

  /// No description provided for @chooseAnotherFile.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get chooseAnotherFile;

  /// No description provided for @scanQrCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get scanQrCodeTitle;

  /// No description provided for @scanQrCodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code from your Fasten server to establish a secure connection.'**
  String get scanQrCodeDescription;

  /// No description provided for @serverConnection.
  ///
  /// In en, this message translates to:
  /// **'Server connection'**
  String get serverConnection;

  /// No description provided for @serverLabel.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverLabel;

  /// No description provided for @expiresLabel.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get expiresLabel;

  /// No description provided for @syncingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncingEllipsis;

  /// No description provided for @syncSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Data was successfully synced!'**
  String get syncSuccessMessage;

  /// No description provided for @syncErrorConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Please check your network and try again.'**
  String get syncErrorConnection;

  /// No description provided for @syncErrorEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Sync endpoint not found. Please check server configuration.'**
  String get syncErrorEndpoint;

  /// No description provided for @syncErrorAuth.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please check your token.'**
  String get syncErrorAuth;

  /// No description provided for @syncErrorFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid sync data format'**
  String get syncErrorFormat;

  /// No description provided for @syncErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Data sync failed: {error}'**
  String syncErrorGeneric(String error);

  /// No description provided for @cameraAccessHttps.
  ///
  /// In en, this message translates to:
  /// **'Camera access requires HTTPS or localhost.'**
  String get cameraAccessHttps;

  /// No description provided for @cameraPreviewInitFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to initialise the camera preview.'**
  String get cameraPreviewInitFailed;

  /// No description provided for @cameraNoFrames.
  ///
  /// In en, this message translates to:
  /// **'The camera did not start producing frames. Please try again.'**
  String get cameraNoFrames;

  /// No description provided for @cameraPreviewNotReady.
  ///
  /// In en, this message translates to:
  /// **'The camera preview is not ready yet. Please try again.'**
  String get cameraPreviewNotReady;

  /// No description provided for @failedToCapturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Failed to capture the photo. Please try again.'**
  String get failedToCapturePhoto;

  /// No description provided for @cameraAccessDeniedBrowser.
  ///
  /// In en, this message translates to:
  /// **'Camera access was denied. Allow camera access in your browser and try again.'**
  String get cameraAccessDeniedBrowser;

  /// No description provided for @noCameraFound.
  ///
  /// In en, this message translates to:
  /// **'No camera was found on this device.'**
  String get noCameraFound;

  /// No description provided for @cameraInUse.
  ///
  /// In en, this message translates to:
  /// **'The camera is already in use by another application.'**
  String get cameraInUse;

  /// No description provided for @unableToAccessCameraRetry.
  ///
  /// In en, this message translates to:
  /// **'Unable to access the camera. Please try again.'**
  String get unableToAccessCameraRetry;

  /// No description provided for @switchCamera.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get switchCamera;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @failedToCreateEncounter.
  ///
  /// In en, this message translates to:
  /// **'Failed to create encounter: {error}'**
  String failedToCreateEncounter(String error);

  /// No description provided for @unknownPatient.
  ///
  /// In en, this message translates to:
  /// **'Unknown Patient'**
  String get unknownPatient;

  /// No description provided for @attachedDocuments.
  ///
  /// In en, this message translates to:
  /// **'Attached Documents'**
  String get attachedDocuments;

  /// No description provided for @failedToAttachDocuments.
  ///
  /// In en, this message translates to:
  /// **'Failed to attach documents: {error}'**
  String failedToAttachDocuments(String error);

  /// No description provided for @scanNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Document scanning is not supported on this platform.'**
  String get scanNotSupported;

  /// No description provided for @failedToSavePdf.
  ///
  /// In en, this message translates to:
  /// **'Failed to save PDF'**
  String get failedToSavePdf;

  /// No description provided for @scannerError.
  ///
  /// In en, this message translates to:
  /// **'Scanner error: {message}'**
  String scannerError(String message);

  /// No description provided for @unknownErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'Unknown error occurred'**
  String get unknownErrorOccurred;

  /// No description provided for @scanCancelled.
  ///
  /// In en, this message translates to:
  /// **'Document scanning was cancelled'**
  String get scanCancelled;

  /// No description provided for @scannerNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Document scanner is not available on this device'**
  String get scannerNotAvailable;

  /// No description provided for @cameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required. Please allow camera access when prompted.'**
  String get cameraPermissionRequired;

  /// No description provided for @cameraPermissionRequiredShort.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required. Please allow camera access.'**
  String get cameraPermissionRequiredShort;

  /// No description provided for @unableToAccessCamera.
  ///
  /// In en, this message translates to:
  /// **'Unable to access camera. Please ensure your camera is working.'**
  String get unableToAccessCamera;

  /// No description provided for @failedToScan.
  ///
  /// In en, this message translates to:
  /// **'Failed to scan. Please try again.'**
  String get failedToScan;

  /// No description provided for @noImagesGenerated.
  ///
  /// In en, this message translates to:
  /// **'No images were generated from the scan. Please try scanning again.'**
  String get noImagesGenerated;

  /// No description provided for @cloudAiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI is not available. Please sign in and enable cloud processing in settings.'**
  String get cloudAiUnavailable;

  /// No description provided for @noValidFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No valid files found'**
  String get noValidFilesFound;

  /// No description provided for @noReadableFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No readable files found'**
  String get noReadableFilesFound;

  /// No description provided for @failedToImportDocument.
  ///
  /// In en, this message translates to:
  /// **'Failed to import document: {error}'**
  String failedToImportDocument(String error);

  /// No description provided for @patientInfoExtracted.
  ///
  /// In en, this message translates to:
  /// **'{source} patient info extracted'**
  String patientInfoExtracted(String source);

  /// No description provided for @documentLabel.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get documentLabel;

  /// No description provided for @modelCheckError.
  ///
  /// In en, this message translates to:
  /// **'An error appeared while checking model existence'**
  String get modelCheckError;

  /// No description provided for @downloadingModel.
  ///
  /// In en, this message translates to:
  /// **'Downloading {name}'**
  String downloadingModel(String name);

  /// No description provided for @startingDownload.
  ///
  /// In en, this message translates to:
  /// **'Starting download...'**
  String get startingDownload;

  /// No description provided for @modelReady.
  ///
  /// In en, this message translates to:
  /// **'{name} Ready'**
  String modelReady(String name);

  /// No description provided for @modelDownloaded.
  ///
  /// In en, this message translates to:
  /// **'{name} has been downloaded successfully.'**
  String modelDownloaded(String name);

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get downloadFailed;

  /// No description provided for @downloadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Download Failed'**
  String get downloadFailedTitle;

  /// No description provided for @downloadFailedDescription.
  ///
  /// In en, this message translates to:
  /// **'AI model download failed. Please check your connection and try again.'**
  String get downloadFailedDescription;

  /// No description provided for @downloadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Download Cancelled'**
  String get downloadCancelled;

  /// No description provided for @downloadInterrupted.
  ///
  /// In en, this message translates to:
  /// **'The download was interrupted. Please try again.'**
  String get downloadInterrupted;

  /// No description provided for @aiModelDownloadCancelled.
  ///
  /// In en, this message translates to:
  /// **'AI Model Download Cancelled'**
  String get aiModelDownloadCancelled;

  /// No description provided for @pageOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String pageOfTotal(int current, int total);

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @shareStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to share'**
  String get shareStatusReady;

  /// No description provided for @shareStatusEnablePermissions.
  ///
  /// In en, this message translates to:
  /// **'Please enable permissions in Settings'**
  String get shareStatusEnablePermissions;

  /// No description provided for @shareStatusSelectionRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one record'**
  String get shareStatusSelectionRequired;

  /// No description provided for @shareStatusScanningDevices.
  ///
  /// In en, this message translates to:
  /// **'Scanning for devices...'**
  String get shareStatusScanningDevices;

  /// No description provided for @shareStatusLookingForDevices.
  ///
  /// In en, this message translates to:
  /// **'Looking for nearby devices...'**
  String get shareStatusLookingForDevices;

  /// No description provided for @shareStatusPreparingRecords.
  ///
  /// In en, this message translates to:
  /// **'Preparing records...'**
  String get shareStatusPreparingRecords;

  /// No description provided for @shareStatusFailedPrepareFiles.
  ///
  /// In en, this message translates to:
  /// **'Failed to prepare files for sending'**
  String get shareStatusFailedPrepareFiles;

  /// No description provided for @shareStatusConnectingTo.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {name}...'**
  String shareStatusConnectingTo(String name);

  /// No description provided for @shareStatusTransferring.
  ///
  /// In en, this message translates to:
  /// **'Transferring {percent}%'**
  String shareStatusTransferring(int percent);

  /// No description provided for @shareStatusMonitoringViewing.
  ///
  /// In en, this message translates to:
  /// **'Receiver is viewing records - monitoring session'**
  String get shareStatusMonitoringViewing;

  /// No description provided for @shareStatusWaitingForAccept.
  ///
  /// In en, this message translates to:
  /// **'Records sent - waiting for receiver to accept'**
  String get shareStatusWaitingForAccept;

  /// No description provided for @shareStatusTransferFailed.
  ///
  /// In en, this message translates to:
  /// **'Transfer failed'**
  String get shareStatusTransferFailed;

  /// No description provided for @shareStatusTransferCancelled.
  ///
  /// In en, this message translates to:
  /// **'Transfer cancelled'**
  String get shareStatusTransferCancelled;

  /// No description provided for @shareStatusInvitationRejected.
  ///
  /// In en, this message translates to:
  /// **'Invitation rejected'**
  String get shareStatusInvitationRejected;

  /// No description provided for @shareStatusFailedParseData.
  ///
  /// In en, this message translates to:
  /// **'Failed to parse received data'**
  String get shareStatusFailedParseData;

  /// No description provided for @shareStatusProcessingReceived.
  ///
  /// In en, this message translates to:
  /// **'Processing received records...'**
  String get shareStatusProcessingReceived;

  /// No description provided for @shareStatusFailedParseFile.
  ///
  /// In en, this message translates to:
  /// **'Failed to parse received file'**
  String get shareStatusFailedParseFile;

  /// No description provided for @shareStatusViewingRecordsFrom.
  ///
  /// In en, this message translates to:
  /// **'Viewing {count} records from {name}'**
  String shareStatusViewingRecordsFrom(int count, String name);

  /// No description provided for @shareStatusViewingRecordsCount.
  ///
  /// In en, this message translates to:
  /// **'Viewing {count} records'**
  String shareStatusViewingRecordsCount(int count);

  /// No description provided for @shareStatusExitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit? Data will be deleted.'**
  String get shareStatusExitConfirm;

  /// No description provided for @shareStatusDataDeleted.
  ///
  /// In en, this message translates to:
  /// **'Data has been securely deleted'**
  String get shareStatusDataDeleted;

  /// No description provided for @shareStatusSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired'**
  String get shareStatusSessionExpired;

  /// No description provided for @shareStatusTerminatingRemote.
  ///
  /// In en, this message translates to:
  /// **'Terminating remote session...'**
  String get shareStatusTerminatingRemote;

  /// No description provided for @shareStatusSessionTerminated.
  ///
  /// In en, this message translates to:
  /// **'Session terminated'**
  String get shareStatusSessionTerminated;

  /// No description provided for @shareStatusRemoteSessionTerminated.
  ///
  /// In en, this message translates to:
  /// **'Remote session terminated'**
  String get shareStatusRemoteSessionTerminated;

  /// No description provided for @shareStatusExtensionDeclined.
  ///
  /// In en, this message translates to:
  /// **'Extension request was declined'**
  String get shareStatusExtensionDeclined;

  /// No description provided for @shareStatusReceiverDeclined.
  ///
  /// In en, this message translates to:
  /// **'Receiver declined invitation'**
  String get shareStatusReceiverDeclined;

  /// No description provided for @shareStatusNoData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get shareStatusNoData;

  /// No description provided for @shareIncomingHealthRecords.
  ///
  /// In en, this message translates to:
  /// **'Incoming Health Records'**
  String get shareIncomingHealthRecords;

  /// No description provided for @shareWantsToShareHealthRecords.
  ///
  /// In en, this message translates to:
  /// **'{deviceName} wants to share health records with you'**
  String shareWantsToShareHealthRecords(String deviceName);

  /// No description provided for @sharePermissionExplanationIos.
  ///
  /// In en, this message translates to:
  /// **'To share records with nearby devices, MedBat needs access to:\n\n• Bluetooth - to discover and connect to nearby devices\n\nThis allows you to securely share health records with other devices nearby.'**
  String get sharePermissionExplanationIos;

  /// No description provided for @sharePermissionExplanationAndroid.
  ///
  /// In en, this message translates to:
  /// **'To share records with nearby devices, MedBat needs access to:\n\n• Bluetooth - to discover and connect to nearby devices\n• Location/Nearby Devices - required by Android to scan for Bluetooth and WiFi Direct devices\n\nYour location is never stored or transmitted.'**
  String get sharePermissionExplanationAndroid;

  /// No description provided for @sharePermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Please grant all permissions to share records with nearby devices.'**
  String get sharePermissionDeniedMessage;

  /// No description provided for @sharePermissionPermanentlyDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Some permissions were denied. Please enable them in Settings to use this feature.'**
  String get sharePermissionPermanentlyDeniedMessage;

  /// No description provided for @shareProximity.
  ///
  /// In en, this message translates to:
  /// **'Share Proximity'**
  String get shareProximity;

  /// No description provided for @shareProximityAdvertise.
  ///
  /// In en, this message translates to:
  /// **'Advertise to nearby devices'**
  String get shareProximityAdvertise;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send us your feedback'**
  String get sendFeedback;

  /// No description provided for @aiModelDownloadBackground.
  ///
  /// In en, this message translates to:
  /// **'Download continues in background'**
  String get aiModelDownloadBackground;

  /// No description provided for @verifyScanDetails.
  ///
  /// In en, this message translates to:
  /// **'Verify the details are correct. Retry scanning if needed.'**
  String get verifyScanDetails;

  /// No description provided for @scanSomeFieldsUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Some fields could not be read. Try a clearer photo.'**
  String get scanSomeFieldsUnreadable;

  /// No description provided for @scanDocumentUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not read the document. Retake with better lighting.'**
  String get scanDocumentUnreadable;

  /// No description provided for @aiModelAdvancedName.
  ///
  /// In en, this message translates to:
  /// **'Advanced Medical'**
  String get aiModelAdvancedName;

  /// No description provided for @aiModelStandardName.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get aiModelStandardName;

  /// No description provided for @aiModelAdvancedDescription.
  ///
  /// In en, this message translates to:
  /// **'Higher accuracy, larger download (~2.5 GB)'**
  String get aiModelAdvancedDescription;

  /// No description provided for @aiModelStandardDescription.
  ///
  /// In en, this message translates to:
  /// **'Fast and lightweight (~1.1 GB)'**
  String get aiModelStandardDescription;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @selectAtLeastOneItem.
  ///
  /// In en, this message translates to:
  /// **'Select at least one item to continue.'**
  String get selectAtLeastOneItem;

  /// No description provided for @couldNotOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not open PDF: {message}'**
  String couldNotOpenPdf(String message);

  /// No description provided for @errorOpeningPdf.
  ///
  /// In en, this message translates to:
  /// **'Error opening PDF: {error}'**
  String errorOpeningPdf(String error);

  /// No description provided for @notViewableFile.
  ///
  /// In en, this message translates to:
  /// **'This resource is not a viewable file'**
  String get notViewableFile;

  /// No description provided for @noFilePathFound.
  ///
  /// In en, this message translates to:
  /// **'No file path found'**
  String get noFilePathFound;

  /// No description provided for @countryAustria.
  ///
  /// In en, this message translates to:
  /// **'Austria'**
  String get countryAustria;

  /// No description provided for @countryFrance.
  ///
  /// In en, this message translates to:
  /// **'France'**
  String get countryFrance;

  /// No description provided for @countryGermany.
  ///
  /// In en, this message translates to:
  /// **'Germany'**
  String get countryGermany;

  /// No description provided for @countryItaly.
  ///
  /// In en, this message translates to:
  /// **'Italy'**
  String get countryItaly;

  /// No description provided for @countryNetherlands.
  ///
  /// In en, this message translates to:
  /// **'Netherlands'**
  String get countryNetherlands;

  /// No description provided for @countryPoland.
  ///
  /// In en, this message translates to:
  /// **'Poland'**
  String get countryPoland;

  /// No description provided for @countryRomania.
  ///
  /// In en, this message translates to:
  /// **'Romania'**
  String get countryRomania;

  /// No description provided for @countrySpain.
  ///
  /// In en, this message translates to:
  /// **'Spain'**
  String get countrySpain;

  /// No description provided for @countrySweden.
  ///
  /// In en, this message translates to:
  /// **'Sweden'**
  String get countrySweden;

  /// No description provided for @countrySwitzerland.
  ///
  /// In en, this message translates to:
  /// **'Switzerland'**
  String get countrySwitzerland;

  /// No description provided for @countryUnitedKingdom.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom'**
  String get countryUnitedKingdom;

  /// No description provided for @countryUnitedStates.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get countryUnitedStates;

  /// No description provided for @privacyEffectiveDateValue.
  ///
  /// In en, this message translates to:
  /// **'September 1, 2025'**
  String get privacyEffectiveDateValue;

  /// No description provided for @privacyCorePrincipleIntroBefore.
  ///
  /// In en, this message translates to:
  /// **'The most important thing to know is that we, the developers of '**
  String get privacyCorePrincipleIntroBefore;

  /// No description provided for @privacyCorePrincipleIntroAfter.
  ///
  /// In en, this message translates to:
  /// **', do not collect, store, or have access to any of your personal or health information. Our app operates entirely on your device.'**
  String get privacyCorePrincipleIntroAfter;

  /// No description provided for @privacyNoCloudProcessing.
  ///
  /// In en, this message translates to:
  /// **'✅ No Cloud Processing: All calculations, data organization, and other functions happen locally on your phone or tablet.'**
  String get privacyNoCloudProcessing;

  /// No description provided for @privacyNoDeveloperAccess.
  ///
  /// In en, this message translates to:
  /// **'✅ No Developer Access: We cannot see, access, or export your data. It is never sent to our servers.'**
  String get privacyNoDeveloperAccess;

  /// No description provided for @privacyYouAreInControl.
  ///
  /// In en, this message translates to:
  /// **'✅ You Are in Control: Your information is stored securely within the app\'s private storage on your device, which only you can access.'**
  String get privacyYouAreInControl;

  /// No description provided for @privacyNotCollectIntroBefore.
  ///
  /// In en, this message translates to:
  /// **'To be perfectly clear, our app is intentionally built to avoid accessing your personal data. We '**
  String get privacyNotCollectIntroBefore;

  /// No description provided for @privacyDoNot.
  ///
  /// In en, this message translates to:
  /// **'do not'**
  String get privacyDoNot;

  /// No description provided for @privacyNotCollectIntroAfter.
  ///
  /// In en, this message translates to:
  /// **' collect, store, link, or process any information that can be tied to you.'**
  String get privacyNotCollectIntroAfter;

  /// No description provided for @privacyPersonalIdentifiers.
  ///
  /// In en, this message translates to:
  /// **'Personal Identifiers: We do not access or store your name, email address, phone number, contacts, or any other personal account information from your device.'**
  String get privacyPersonalIdentifiers;

  /// No description provided for @privacyHealthInformation.
  ///
  /// In en, this message translates to:
  /// **'Health Information: Any health records, medical conditions, medications, or other data you import remain yours alone. We cannot access them.'**
  String get privacyHealthInformation;

  /// No description provided for @privacyNoCrossReferencingBefore.
  ///
  /// In en, this message translates to:
  /// **'No Cross-Referencing: The app operates in isolation. It '**
  String get privacyNoCrossReferencingBefore;

  /// No description provided for @privacyDoesNot.
  ///
  /// In en, this message translates to:
  /// **'does not'**
  String get privacyDoesNot;

  /// No description provided for @privacyNoCrossReferencingAfter.
  ///
  /// In en, this message translates to:
  /// **' scan, index, or cross-reference your health data with any other personal information on your phone (like your contacts list, name, or phone number). Its only job is to organize the records you provide to it.'**
  String get privacyNoCrossReferencingAfter;

  /// No description provided for @privacyUsageAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Usage Analytics: We do not track how you use the app, which buttons you tap, or how long you spend on certain screens.'**
  String get privacyUsageAnalytics;

  /// No description provided for @privacyOnlyDataProcessedBefore.
  ///
  /// In en, this message translates to:
  /// **'The only data processed by the app is the health information '**
  String get privacyOnlyDataProcessedBefore;

  /// No description provided for @privacyYouChooseToImport.
  ///
  /// In en, this message translates to:
  /// **'you choose to import'**
  String get privacyYouChooseToImport;

  /// No description provided for @privacyOnlyDataProcessedAfter.
  ///
  /// In en, this message translates to:
  /// **' into it. This can be done in the following ways:'**
  String get privacyOnlyDataProcessedAfter;

  /// No description provided for @privacyAddDocuments.
  ///
  /// In en, this message translates to:
  /// **'You can add health documents (such as PDFs of lab results or clinic summaries) directly into the app using standard mobile operating system features:'**
  String get privacyAddDocuments;

  /// No description provided for @privacyScanningBullet.
  ///
  /// In en, this message translates to:
  /// **'Scanning: Using your device\'s camera to scan a physical document from within the app.'**
  String get privacyScanningBullet;

  /// No description provided for @privacyShareActionBefore.
  ///
  /// In en, this message translates to:
  /// **'Share Action Sheet: Selecting a file from another app (like your email, photos, or file manager) and \"sharing\" it directly to '**
  String get privacyShareActionBefore;

  /// No description provided for @privacyShareActionAfter.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get privacyShareActionAfter;

  /// No description provided for @privacyLocalProcessingBefore.
  ///
  /// In en, this message translates to:
  /// **'Once a document is imported, the app processes it locally on your device in the background. It structures the information according to the '**
  String get privacyLocalProcessingBefore;

  /// No description provided for @privacyLocalProcessingAfter.
  ///
  /// In en, this message translates to:
  /// **' standard to make it useful and organized. This entire process happens on your device; the document and the structured data never leave it.'**
  String get privacyLocalProcessingAfter;

  /// No description provided for @privacyFastenIntroBefore.
  ///
  /// In en, this message translates to:
  /// **'Our app allows you to consolidate your health records by connecting to '**
  String get privacyFastenIntroBefore;

  /// No description provided for @privacyFastenIntroAfter.
  ///
  /// In en, this message translates to:
  /// **', a transparent, open-source platform.'**
  String get privacyFastenIntroAfter;

  /// No description provided for @privacyFastenOpenSource.
  ///
  /// In en, this message translates to:
  /// **'Open-Source and On-Premises: FastenHealth OnPrem is open-source software that you or a trusted entity controls. This provides an exceptional level of privacy.'**
  String get privacyFastenOpenSource;

  /// No description provided for @privacyFastenDownloadBefore.
  ///
  /// In en, this message translates to:
  /// **'Direct-to-Device Download: When you authorize the connection, your health records are downloaded '**
  String get privacyFastenDownloadBefore;

  /// No description provided for @privacyFastenDownloadBold.
  ///
  /// In en, this message translates to:
  /// **'directly from your FastenHealth OnPrem instance to your device'**
  String get privacyFastenDownloadBold;

  /// No description provided for @privacyFastenDownloadAfter.
  ///
  /// In en, this message translates to:
  /// **'. Our app is only a conduit; your data never passes through our servers.'**
  String get privacyFastenDownloadAfter;

  /// No description provided for @privacyDataUseIntro.
  ///
  /// In en, this message translates to:
  /// **'Since all your data resides on your device, it is only \"used\" by the app to help you organize and view your records. This includes:'**
  String get privacyDataUseIntro;

  /// No description provided for @privacyProcessBullet.
  ///
  /// In en, this message translates to:
  /// **'Processing and structuring imported or scanned documents.'**
  String get privacyProcessBullet;

  /// No description provided for @privacyDisplayBullet.
  ///
  /// In en, this message translates to:
  /// **'Displaying your health records, lab results, and medication history to you.'**
  String get privacyDisplayBullet;

  /// No description provided for @privacyNoAdvertising.
  ///
  /// In en, this message translates to:
  /// **'We do not use your information for advertising, research, or any other purpose.'**
  String get privacyNoAdvertising;

  /// No description provided for @privacyStorageBullet.
  ///
  /// In en, this message translates to:
  /// **'Storage: All your data is stored in the app\'s secure, sandboxed storage on your device. It is as secure as your device itself. We strongly recommend you protect your device with a passcode, Face ID, or other biometric security.'**
  String get privacyStorageBullet;

  /// No description provided for @privacySharingBullet.
  ///
  /// In en, this message translates to:
  /// **'Sharing: We do not and cannot share your data with anyone because we don\'t have it. If you choose to export or share your data from the app, you are in complete control of where it goes.'**
  String get privacySharingBullet;

  /// No description provided for @privacyDeletionBullet.
  ///
  /// In en, this message translates to:
  /// **'Deletion: You can delete your information at any time from within the app. Deleting the app from your device will also permanently delete all data it has stored.'**
  String get privacyDeletionBullet;

  /// No description provided for @privacyChildrensContent.
  ///
  /// In en, this message translates to:
  /// **'Our service is not directed to individuals under the age of 16, in accordance with the General Data Protection Regulation (GDPR) as applicable in Romania and across the EU. We do not knowingly collect personal information from children. If you become aware that a child has provided us with personal information, please contact us.'**
  String get privacyChildrensContent;

  /// No description provided for @privacyChangesContent.
  ///
  /// In en, this message translates to:
  /// **'We may update this policy from time to time. If we make any material changes, we will notify you through the app or by other means so you can review the changes before they take effect.'**
  String get privacyChangesContent;

  /// No description provided for @privacyContactIntro.
  ///
  /// In en, this message translates to:
  /// **'If you have any questions or concerns about this Privacy Policy, please contact us at:'**
  String get privacyContactIntro;

  /// No description provided for @shareStatusWaitingForSender.
  ///
  /// In en, this message translates to:
  /// **'Waiting for sender...'**
  String get shareStatusWaitingForSender;

  /// No description provided for @shareStatusReceivingFrom.
  ///
  /// In en, this message translates to:
  /// **'Receiving records from {name}...'**
  String shareStatusReceivingFrom(String name);

  /// No description provided for @optionalFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'{label} (optional)'**
  String optionalFieldLabel(String label);

  /// No description provided for @fieldRangeAppliesTo.
  ///
  /// In en, this message translates to:
  /// **'Range Applies To'**
  String get fieldRangeAppliesTo;

  /// No description provided for @fieldServicePeriod.
  ///
  /// In en, this message translates to:
  /// **'Service Period'**
  String get fieldServicePeriod;

  /// No description provided for @fieldEducationProvided.
  ///
  /// In en, this message translates to:
  /// **'Education Provided'**
  String get fieldEducationProvided;

  /// No description provided for @fieldVisitType.
  ///
  /// In en, this message translates to:
  /// **'Visit Type'**
  String get fieldVisitType;

  /// No description provided for @fieldEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get fieldEmergency;

  /// No description provided for @fieldContainerAdditive.
  ///
  /// In en, this message translates to:
  /// **'Container Additive'**
  String get fieldContainerAdditive;

  /// No description provided for @fieldFocalDevice.
  ///
  /// In en, this message translates to:
  /// **'Focal Device'**
  String get fieldFocalDevice;

  /// No description provided for @fieldReceivedAtLab.
  ///
  /// In en, this message translates to:
  /// **'Received at Lab'**
  String get fieldReceivedAtLab;

  /// No description provided for @fieldStatusDate.
  ///
  /// In en, this message translates to:
  /// **'Status Date'**
  String get fieldStatusDate;

  /// No description provided for @fieldDoseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Dose Quantity'**
  String get fieldDoseQuantity;

  /// No description provided for @fieldAsserter.
  ///
  /// In en, this message translates to:
  /// **'Asserter'**
  String get fieldAsserter;

  /// No description provided for @fieldUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get fieldUse;

  /// No description provided for @fieldFundingSource.
  ///
  /// In en, this message translates to:
  /// **'Funding Source'**
  String get fieldFundingSource;

  /// No description provided for @fieldAccessionNumber.
  ///
  /// In en, this message translates to:
  /// **'Accession Number'**
  String get fieldAccessionNumber;

  /// No description provided for @fieldStage.
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get fieldStage;

  /// No description provided for @fieldExpiration.
  ///
  /// In en, this message translates to:
  /// **'Expiration'**
  String get fieldExpiration;

  /// No description provided for @fieldSupplies.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get fieldSupplies;

  /// No description provided for @fieldFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get fieldFormat;

  /// No description provided for @fieldFastingStatus.
  ///
  /// In en, this message translates to:
  /// **'Fasting Status'**
  String get fieldFastingStatus;

  /// No description provided for @fieldDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get fieldDuration;

  /// No description provided for @fieldPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared'**
  String get fieldPrepared;

  /// No description provided for @fieldEffective.
  ///
  /// In en, this message translates to:
  /// **'Effective'**
  String get fieldEffective;

  /// No description provided for @fieldReportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported By'**
  String get fieldReportedBy;

  /// No description provided for @fieldCourseOfTherapy.
  ///
  /// In en, this message translates to:
  /// **'Course of Therapy'**
  String get fieldCourseOfTherapy;

  /// No description provided for @fieldDischargeTo.
  ///
  /// In en, this message translates to:
  /// **'Discharge To'**
  String get fieldDischargeTo;

  /// No description provided for @fieldParentSpecimen.
  ///
  /// In en, this message translates to:
  /// **'Parent Specimen'**
  String get fieldParentSpecimen;

  /// No description provided for @fieldInterpreter.
  ///
  /// In en, this message translates to:
  /// **'Interpreter'**
  String get fieldInterpreter;

  /// No description provided for @fieldIntent.
  ///
  /// In en, this message translates to:
  /// **'Intent'**
  String get fieldIntent;

  /// No description provided for @fieldProcedureCode.
  ///
  /// In en, this message translates to:
  /// **'Procedure Code'**
  String get fieldProcedureCode;

  /// No description provided for @fieldContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Contact Phone'**
  String get fieldContactPhone;

  /// No description provided for @fieldCriticality.
  ///
  /// In en, this message translates to:
  /// **'Criticality'**
  String get fieldCriticality;

  /// No description provided for @fieldFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get fieldFollowUp;

  /// No description provided for @fieldMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get fieldMode;

  /// No description provided for @fieldReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get fieldReport;

  /// No description provided for @fieldSpecimenType.
  ///
  /// In en, this message translates to:
  /// **'Specimen Type'**
  String get fieldSpecimenType;

  /// No description provided for @fieldOrderedBy.
  ///
  /// In en, this message translates to:
  /// **'Ordered By'**
  String get fieldOrderedBy;

  /// No description provided for @fieldItemsUsed.
  ///
  /// In en, this message translates to:
  /// **'Items Used'**
  String get fieldItemsUsed;

  /// No description provided for @fieldCustodian.
  ///
  /// In en, this message translates to:
  /// **'Custodian'**
  String get fieldCustodian;

  /// No description provided for @fieldLifecycleStatus.
  ///
  /// In en, this message translates to:
  /// **'Lifecycle Status'**
  String get fieldLifecycleStatus;

  /// No description provided for @fieldProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get fieldProvider;

  /// No description provided for @fieldProgramEligibility.
  ///
  /// In en, this message translates to:
  /// **'Program Eligibility'**
  String get fieldProgramEligibility;

  /// No description provided for @fieldAvailabilityExceptions.
  ///
  /// In en, this message translates to:
  /// **'Availability Exceptions'**
  String get fieldAvailabilityExceptions;

  /// No description provided for @fieldRelatedCondition.
  ///
  /// In en, this message translates to:
  /// **'Related Condition'**
  String get fieldRelatedCondition;

  /// No description provided for @fieldRefills.
  ///
  /// In en, this message translates to:
  /// **'Refills'**
  String get fieldRefills;

  /// No description provided for @fieldPrescribed.
  ///
  /// In en, this message translates to:
  /// **'Prescribed'**
  String get fieldPrescribed;

  /// No description provided for @fieldReactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get fieldReactions;

  /// No description provided for @fieldView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get fieldView;

  /// No description provided for @fieldSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get fieldSize;

  /// No description provided for @fieldAlsoKnownAs.
  ///
  /// In en, this message translates to:
  /// **'Also Known As'**
  String get fieldAlsoKnownAs;

  /// No description provided for @fieldDataAbsentReason.
  ///
  /// In en, this message translates to:
  /// **'Data Absent Reason'**
  String get fieldDataAbsentReason;

  /// No description provided for @fieldCollectionPeriod.
  ///
  /// In en, this message translates to:
  /// **'Collection Period'**
  String get fieldCollectionPeriod;

  /// No description provided for @fieldSubscriber.
  ///
  /// In en, this message translates to:
  /// **'Subscriber'**
  String get fieldSubscriber;

  /// No description provided for @fieldGPSCoordinates.
  ///
  /// In en, this message translates to:
  /// **'GPS Coordinates'**
  String get fieldGPSCoordinates;

  /// No description provided for @fieldConclusionCode.
  ///
  /// In en, this message translates to:
  /// **'Conclusion Code'**
  String get fieldConclusionCode;

  /// No description provided for @fieldSubpotent.
  ///
  /// In en, this message translates to:
  /// **'Subpotent'**
  String get fieldSubpotent;

  /// No description provided for @fieldComplicationDetails.
  ///
  /// In en, this message translates to:
  /// **'Complication Details'**
  String get fieldComplicationDetails;

  /// No description provided for @fieldExpirationDate.
  ///
  /// In en, this message translates to:
  /// **'Expiration Date'**
  String get fieldExpirationDate;

  /// No description provided for @fieldDateGiven.
  ///
  /// In en, this message translates to:
  /// **'Date Given'**
  String get fieldDateGiven;

  /// No description provided for @fieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fieldType;

  /// No description provided for @fieldContentType.
  ///
  /// In en, this message translates to:
  /// **'Content Type'**
  String get fieldContentType;

  /// No description provided for @fieldLastOccurrence.
  ///
  /// In en, this message translates to:
  /// **'Last Occurrence'**
  String get fieldLastOccurrence;

  /// No description provided for @fieldReasonForVisit.
  ///
  /// In en, this message translates to:
  /// **'Reason for Visit'**
  String get fieldReasonForVisit;

  /// No description provided for @fieldSpecimens.
  ///
  /// In en, this message translates to:
  /// **'Specimens'**
  String get fieldSpecimens;

  /// No description provided for @fieldDocumentStatus.
  ///
  /// In en, this message translates to:
  /// **'Document Status'**
  String get fieldDocumentStatus;

  /// No description provided for @fieldSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get fieldSeverity;

  /// No description provided for @fieldRecorder.
  ///
  /// In en, this message translates to:
  /// **'Recorder'**
  String get fieldRecorder;

  /// No description provided for @fieldHealthcareService.
  ///
  /// In en, this message translates to:
  /// **'Healthcare Service'**
  String get fieldHealthcareService;

  /// No description provided for @fieldPanelComponents.
  ///
  /// In en, this message translates to:
  /// **'Panel Components'**
  String get fieldPanelComponents;

  /// No description provided for @fieldDependent.
  ///
  /// In en, this message translates to:
  /// **'Dependent'**
  String get fieldDependent;

  /// No description provided for @fieldFacility.
  ///
  /// In en, this message translates to:
  /// **'Facility'**
  String get fieldFacility;

  /// No description provided for @fieldDimensions.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get fieldDimensions;

  /// No description provided for @fieldDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected'**
  String get fieldDetected;

  /// No description provided for @fieldReAdmission.
  ///
  /// In en, this message translates to:
  /// **'Re-admission'**
  String get fieldReAdmission;

  /// No description provided for @fieldPrimarySource.
  ///
  /// In en, this message translates to:
  /// **'Primary Source'**
  String get fieldPrimarySource;

  /// No description provided for @fieldSubstitution.
  ///
  /// In en, this message translates to:
  /// **'Substitution'**
  String get fieldSubstitution;

  /// No description provided for @fieldVerifiedBy.
  ///
  /// In en, this message translates to:
  /// **'Verified By'**
  String get fieldVerifiedBy;

  /// No description provided for @fieldLotNumber.
  ///
  /// In en, this message translates to:
  /// **'Lot Number'**
  String get fieldLotNumber;

  /// No description provided for @fieldCollectedBy.
  ///
  /// In en, this message translates to:
  /// **'Collected By'**
  String get fieldCollectedBy;

  /// No description provided for @fieldSubrogation.
  ///
  /// In en, this message translates to:
  /// **'Subrogation'**
  String get fieldSubrogation;

  /// No description provided for @fieldRangeNotes.
  ///
  /// In en, this message translates to:
  /// **'Range Notes'**
  String get fieldRangeNotes;

  /// No description provided for @fieldEpisodeOfCare.
  ///
  /// In en, this message translates to:
  /// **'Episode of Care'**
  String get fieldEpisodeOfCare;

  /// No description provided for @fieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get fieldQuantity;

  /// No description provided for @fieldContainerType.
  ///
  /// In en, this message translates to:
  /// **'Container Type'**
  String get fieldContainerType;

  /// No description provided for @fieldResultDate.
  ///
  /// In en, this message translates to:
  /// **'Result Date'**
  String get fieldResultDate;

  /// No description provided for @fieldTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get fieldTarget;

  /// No description provided for @fieldAttachmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Attachment Title'**
  String get fieldAttachmentTitle;

  /// No description provided for @fieldWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get fieldWebsite;

  /// No description provided for @fieldBasedOn.
  ///
  /// In en, this message translates to:
  /// **'Based On'**
  String get fieldBasedOn;

  /// No description provided for @fieldReaction.
  ///
  /// In en, this message translates to:
  /// **'Reaction'**
  String get fieldReaction;

  /// No description provided for @fieldRelatedDocument.
  ///
  /// In en, this message translates to:
  /// **'Related Document'**
  String get fieldRelatedDocument;

  /// No description provided for @fieldRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get fieldRecorded;

  /// No description provided for @fieldDocumentID.
  ///
  /// In en, this message translates to:
  /// **'Document ID'**
  String get fieldDocumentID;

  /// No description provided for @fieldPerformerType.
  ///
  /// In en, this message translates to:
  /// **'Performer Type'**
  String get fieldPerformerType;

  /// No description provided for @fieldEndpoints.
  ///
  /// In en, this message translates to:
  /// **'Endpoints'**
  String get fieldEndpoints;

  /// No description provided for @fieldOutcome.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get fieldOutcome;

  /// No description provided for @fieldForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get fieldForm;

  /// No description provided for @fieldComplications.
  ///
  /// In en, this message translates to:
  /// **'Complications'**
  String get fieldComplications;

  /// No description provided for @fieldManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get fieldManufacturer;

  /// No description provided for @fieldAdministeredBy.
  ///
  /// In en, this message translates to:
  /// **'Administered By'**
  String get fieldAdministeredBy;

  /// No description provided for @fieldOperator.
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get fieldOperator;

  /// No description provided for @fieldInsurer.
  ///
  /// In en, this message translates to:
  /// **'Insurer'**
  String get fieldInsurer;

  /// No description provided for @fieldEncounterType.
  ///
  /// In en, this message translates to:
  /// **'Encounter Type'**
  String get fieldEncounterType;

  /// No description provided for @fieldDietPreference.
  ///
  /// In en, this message translates to:
  /// **'Diet Preference'**
  String get fieldDietPreference;

  /// No description provided for @fieldMemberID.
  ///
  /// In en, this message translates to:
  /// **'Member ID'**
  String get fieldMemberID;

  /// No description provided for @fieldInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get fieldInstructions;

  /// No description provided for @fieldPlanName.
  ///
  /// In en, this message translates to:
  /// **'Plan Name'**
  String get fieldPlanName;

  /// No description provided for @fieldRequester.
  ///
  /// In en, this message translates to:
  /// **'Requester'**
  String get fieldRequester;

  /// No description provided for @fieldPolicyHolder.
  ///
  /// In en, this message translates to:
  /// **'Policy Holder'**
  String get fieldPolicyHolder;

  /// No description provided for @fieldDatePerformed.
  ///
  /// In en, this message translates to:
  /// **'Date Performed'**
  String get fieldDatePerformed;

  /// No description provided for @fieldPhysicalType.
  ///
  /// In en, this message translates to:
  /// **'Physical Type'**
  String get fieldPhysicalType;

  /// No description provided for @fieldCollectionDuration.
  ///
  /// In en, this message translates to:
  /// **'Collection Duration'**
  String get fieldCollectionDuration;

  /// No description provided for @fieldSecurityClassification.
  ///
  /// In en, this message translates to:
  /// **'Security Classification'**
  String get fieldSecurityClassification;

  /// No description provided for @fieldAddresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get fieldAddresses;

  /// No description provided for @fieldGroupNumber.
  ///
  /// In en, this message translates to:
  /// **'Group Number'**
  String get fieldGroupNumber;

  /// No description provided for @fieldCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get fieldCreated;

  /// No description provided for @fieldPerformedBy.
  ///
  /// In en, this message translates to:
  /// **'Performed By'**
  String get fieldPerformedBy;

  /// No description provided for @fieldPrescribedBy.
  ///
  /// In en, this message translates to:
  /// **'Prescribed By'**
  String get fieldPrescribedBy;

  /// No description provided for @fieldSeriousness.
  ///
  /// In en, this message translates to:
  /// **'Seriousness'**
  String get fieldSeriousness;

  /// No description provided for @fieldContract.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get fieldContract;

  /// No description provided for @fieldMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get fieldMethod;

  /// No description provided for @fieldContactPerson.
  ///
  /// In en, this message translates to:
  /// **'Contact Person'**
  String get fieldContactPerson;

  /// No description provided for @fieldCollectionMethod.
  ///
  /// In en, this message translates to:
  /// **'Collection Method'**
  String get fieldCollectionMethod;

  /// No description provided for @fieldContainerCapacity.
  ///
  /// In en, this message translates to:
  /// **'Container Capacity'**
  String get fieldContainerCapacity;

  /// No description provided for @fieldVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get fieldVerification;

  /// No description provided for @fieldPracticeSetting.
  ///
  /// In en, this message translates to:
  /// **'Practice Setting'**
  String get fieldPracticeSetting;

  /// No description provided for @fieldModality.
  ///
  /// In en, this message translates to:
  /// **'Modality'**
  String get fieldModality;

  /// No description provided for @fieldQuantityCollected.
  ///
  /// In en, this message translates to:
  /// **'Quantity Collected'**
  String get fieldQuantityCollected;

  /// No description provided for @fieldCostSharing.
  ///
  /// In en, this message translates to:
  /// **'Cost Sharing'**
  String get fieldCostSharing;

  /// No description provided for @fieldRequestedBy.
  ///
  /// In en, this message translates to:
  /// **'Requested By'**
  String get fieldRequestedBy;

  /// No description provided for @fieldNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get fieldNetwork;

  /// No description provided for @fieldDose.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get fieldDose;

  /// No description provided for @fieldNextDose.
  ///
  /// In en, this message translates to:
  /// **'Next Dose'**
  String get fieldNextDose;

  /// No description provided for @fieldTestDate.
  ///
  /// In en, this message translates to:
  /// **'Test Date'**
  String get fieldTestDate;

  /// No description provided for @fieldResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get fieldResults;

  /// No description provided for @fieldServiceType.
  ///
  /// In en, this message translates to:
  /// **'Service Type'**
  String get fieldServiceType;

  /// No description provided for @fieldDiagnoses.
  ///
  /// In en, this message translates to:
  /// **'Diagnoses'**
  String get fieldDiagnoses;

  /// No description provided for @fieldPartOf.
  ///
  /// In en, this message translates to:
  /// **'Part Of'**
  String get fieldPartOf;

  /// No description provided for @fieldContainers.
  ///
  /// In en, this message translates to:
  /// **'Containers'**
  String get fieldContainers;

  /// No description provided for @fieldRelatedAppointment.
  ///
  /// In en, this message translates to:
  /// **'Related Appointment'**
  String get fieldRelatedAppointment;

  /// No description provided for @fieldOccurrence.
  ///
  /// In en, this message translates to:
  /// **'Occurrence'**
  String get fieldOccurrence;

  /// No description provided for @fieldBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary'**
  String get fieldBeneficiary;

  /// No description provided for @fieldOnset.
  ///
  /// In en, this message translates to:
  /// **'Onset'**
  String get fieldOnset;

  /// No description provided for @fieldStatusReason.
  ///
  /// In en, this message translates to:
  /// **'Status Reason'**
  String get fieldStatusReason;

  /// No description provided for @fieldDaysSupply.
  ///
  /// In en, this message translates to:
  /// **'Days Supply'**
  String get fieldDaysSupply;

  /// No description provided for @fieldDerivedFrom.
  ///
  /// In en, this message translates to:
  /// **'Derived From'**
  String get fieldDerivedFrom;

  /// No description provided for @fieldTimePeriod.
  ///
  /// In en, this message translates to:
  /// **'Time Period'**
  String get fieldTimePeriod;

  /// No description provided for @fieldAvailabilityNotes.
  ///
  /// In en, this message translates to:
  /// **'Availability Notes'**
  String get fieldAvailabilityNotes;

  /// No description provided for @fieldInsuranceCompany.
  ///
  /// In en, this message translates to:
  /// **'Insurance Company'**
  String get fieldInsuranceCompany;

  /// No description provided for @fieldAdmissionSource.
  ///
  /// In en, this message translates to:
  /// **'Admission Source'**
  String get fieldAdmissionSource;

  /// No description provided for @fieldAchievementStatus.
  ///
  /// In en, this message translates to:
  /// **'Achievement Status'**
  String get fieldAchievementStatus;

  /// No description provided for @fieldSetBy.
  ///
  /// In en, this message translates to:
  /// **'Set By'**
  String get fieldSetBy;

  /// No description provided for @fieldPerformer.
  ///
  /// In en, this message translates to:
  /// **'Performer'**
  String get fieldPerformer;

  /// No description provided for @fieldResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get fieldResolved;

  /// No description provided for @fieldSeries.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get fieldSeries;

  /// No description provided for @fieldCoverageClass.
  ///
  /// In en, this message translates to:
  /// **'Coverage Class'**
  String get fieldCoverageClass;

  /// No description provided for @fieldOutcomeMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Outcome Measurements'**
  String get fieldOutcomeMeasurements;

  /// No description provided for @fieldIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get fieldIngredients;

  /// No description provided for @fieldRelationshipToSubscriber.
  ///
  /// In en, this message translates to:
  /// **'Relationship to Subscriber'**
  String get fieldRelationshipToSubscriber;

  /// No description provided for @fieldContactEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact Email'**
  String get fieldContactEmail;

  /// No description provided for @fieldRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get fieldRole;

  /// No description provided for @fieldSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get fieldSite;

  /// No description provided for @fieldAlert.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Alert'**
  String get fieldAlert;

  /// No description provided for @fieldVaccine.
  ///
  /// In en, this message translates to:
  /// **'Vaccine'**
  String get fieldVaccine;

  /// No description provided for @fieldStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get fieldStrength;

  /// No description provided for @fieldTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get fieldTotal;

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// No description provided for @fieldPlanType.
  ///
  /// In en, this message translates to:
  /// **'Plan Type'**
  String get fieldPlanType;

  /// No description provided for @fieldContext.
  ///
  /// In en, this message translates to:
  /// **'Context'**
  String get fieldContext;

  /// No description provided for @fieldHandedOver.
  ///
  /// In en, this message translates to:
  /// **'Handed Over'**
  String get fieldHandedOver;

  /// No description provided for @fieldOperationalStatus.
  ///
  /// In en, this message translates to:
  /// **'Operational Status'**
  String get fieldOperationalStatus;

  /// No description provided for @fieldBodySite.
  ///
  /// In en, this message translates to:
  /// **'Body Site'**
  String get fieldBodySite;

  /// No description provided for @fieldEffectiveDates.
  ///
  /// In en, this message translates to:
  /// **'Effective Dates'**
  String get fieldEffectiveDates;

  /// No description provided for @fieldAuthenticatedBy.
  ///
  /// In en, this message translates to:
  /// **'Authenticated By'**
  String get fieldAuthenticatedBy;

  /// No description provided for @fieldAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get fieldAuthor;

  /// No description provided for @fieldCollectionDate.
  ///
  /// In en, this message translates to:
  /// **'Collection Date'**
  String get fieldCollectionDate;

  /// No description provided for @fieldActuality.
  ///
  /// In en, this message translates to:
  /// **'Actuality'**
  String get fieldActuality;

  /// No description provided for @fieldProgressNotes.
  ///
  /// In en, this message translates to:
  /// **'Progress Notes'**
  String get fieldProgressNotes;

  /// No description provided for @fieldSpecialArrangements.
  ///
  /// In en, this message translates to:
  /// **'Special Arrangements'**
  String get fieldSpecialArrangements;

  /// No description provided for @fieldDischargeDisposition.
  ///
  /// In en, this message translates to:
  /// **'Discharge Disposition'**
  String get fieldDischargeDisposition;

  /// No description provided for @fieldDisposition.
  ///
  /// In en, this message translates to:
  /// **'Disposition'**
  String get fieldDisposition;

  /// No description provided for @fieldInformationSource.
  ///
  /// In en, this message translates to:
  /// **'Information Source'**
  String get fieldInformationSource;

  /// No description provided for @fieldOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get fieldOrder;

  /// No description provided for @fieldFacilityType.
  ///
  /// In en, this message translates to:
  /// **'Facility Type'**
  String get fieldFacilityType;

  /// No description provided for @fieldPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get fieldPriority;

  /// No description provided for @fieldBillablePeriod.
  ///
  /// In en, this message translates to:
  /// **'Billable Period'**
  String get fieldBillablePeriod;

  /// No description provided for @fieldSpecimenQuantity.
  ///
  /// In en, this message translates to:
  /// **'Specimen Quantity'**
  String get fieldSpecimenQuantity;

  /// No description provided for @fieldStatusHistory.
  ///
  /// In en, this message translates to:
  /// **'Status History'**
  String get fieldStatusHistory;

  /// No description provided for @fieldRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get fieldRoute;

  /// No description provided for @fieldDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get fieldDevice;

  /// No description provided for @fieldHealthcareFacility.
  ///
  /// In en, this message translates to:
  /// **'Healthcare Facility'**
  String get fieldHealthcareFacility;

  /// No description provided for @sectionOrganizationDetails.
  ///
  /// In en, this message translates to:
  /// **'Organization Details'**
  String get sectionOrganizationDetails;

  /// No description provided for @sectionProfessionalInformation.
  ///
  /// In en, this message translates to:
  /// **'Professional Information'**
  String get sectionProfessionalInformation;

  /// No description provided for @sectionFacilityDetails.
  ///
  /// In en, this message translates to:
  /// **'Facility Details'**
  String get sectionFacilityDetails;

  /// No description provided for @sectionAllergyDetails.
  ///
  /// In en, this message translates to:
  /// **'Allergy Details'**
  String get sectionAllergyDetails;

  /// No description provided for @sectionDocumentDetails.
  ///
  /// In en, this message translates to:
  /// **'Document Details'**
  String get sectionDocumentDetails;

  /// No description provided for @sectionVisitDetails.
  ///
  /// In en, this message translates to:
  /// **'Visit Details'**
  String get sectionVisitDetails;

  /// No description provided for @sectionLocationAndProvider.
  ///
  /// In en, this message translates to:
  /// **'Location & Provider'**
  String get sectionLocationAndProvider;

  /// No description provided for @sectionVaccinationDetails.
  ///
  /// In en, this message translates to:
  /// **'Vaccination Details'**
  String get sectionVaccinationDetails;

  /// No description provided for @sectionProcedureDetails.
  ///
  /// In en, this message translates to:
  /// **'Procedure Details'**
  String get sectionProcedureDetails;

  /// No description provided for @sectionHowToTake.
  ///
  /// In en, this message translates to:
  /// **'How to Take'**
  String get sectionHowToTake;

  /// No description provided for @sectionSpecimenDetails.
  ///
  /// In en, this message translates to:
  /// **'Specimen Details'**
  String get sectionSpecimenDetails;

  /// No description provided for @sectionCollectionInformation.
  ///
  /// In en, this message translates to:
  /// **'Collection Information'**
  String get sectionCollectionInformation;

  /// No description provided for @sectionProcessingAndStorage.
  ///
  /// In en, this message translates to:
  /// **'Processing & Storage'**
  String get sectionProcessingAndStorage;

  /// No description provided for @sectionMedicationDetails.
  ///
  /// In en, this message translates to:
  /// **'Medication Details'**
  String get sectionMedicationDetails;

  /// No description provided for @sectionCoverageDetails.
  ///
  /// In en, this message translates to:
  /// **'Coverage Details'**
  String get sectionCoverageDetails;

  /// No description provided for @sectionResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get sectionResult;

  /// No description provided for @sectionGoalDetails.
  ///
  /// In en, this message translates to:
  /// **'Goal Details'**
  String get sectionGoalDetails;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusFinal.
  ///
  /// In en, this message translates to:
  /// **'Final'**
  String get statusFinal;

  /// No description provided for @statusEnteredInProgress.
  ///
  /// In en, this message translates to:
  /// **'Entered in progress'**
  String get statusEnteredInProgress;

  /// No description provided for @statusEnteredInError.
  ///
  /// In en, this message translates to:
  /// **'Entered in error'**
  String get statusEnteredInError;

  /// No description provided for @statusPreliminary.
  ///
  /// In en, this message translates to:
  /// **'Preliminary'**
  String get statusPreliminary;

  /// No description provided for @statusRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get statusRegistered;

  /// No description provided for @statusPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get statusPartial;

  /// No description provided for @statusAmended.
  ///
  /// In en, this message translates to:
  /// **'Amended'**
  String get statusAmended;

  /// No description provided for @statusCorrected.
  ///
  /// In en, this message translates to:
  /// **'Corrected'**
  String get statusCorrected;

  /// No description provided for @statusAppended.
  ///
  /// In en, this message translates to:
  /// **'Appended'**
  String get statusAppended;

  /// No description provided for @statusStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get statusStopped;

  /// No description provided for @statusOnHold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get statusOnHold;

  /// No description provided for @statusFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get statusFinished;

  /// No description provided for @interpretationNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get interpretationNormal;

  /// No description provided for @interpretationHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get interpretationHigh;

  /// No description provided for @interpretationLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get interpretationLow;

  /// No description provided for @interpretationAbnormal.
  ///
  /// In en, this message translates to:
  /// **'Abnormal'**
  String get interpretationAbnormal;

  /// No description provided for @interpretationElevated.
  ///
  /// In en, this message translates to:
  /// **'Elevated'**
  String get interpretationElevated;

  /// No description provided for @interpretationOptimal.
  ///
  /// In en, this message translates to:
  /// **'Optimal'**
  String get interpretationOptimal;

  /// No description provided for @interpretationCriticallyHigh.
  ///
  /// In en, this message translates to:
  /// **'Critically High'**
  String get interpretationCriticallyHigh;

  /// No description provided for @interpretationCriticallyLow.
  ///
  /// In en, this message translates to:
  /// **'Critically Low'**
  String get interpretationCriticallyLow;

  /// No description provided for @interpretationCriticallyAbnormal.
  ///
  /// In en, this message translates to:
  /// **'Critically Abnormal'**
  String get interpretationCriticallyAbnormal;

  /// No description provided for @interpretationUncertain.
  ///
  /// In en, this message translates to:
  /// **'Uncertain'**
  String get interpretationUncertain;

  /// No description provided for @interpretationIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get interpretationIntermediate;

  /// No description provided for @interpretationResistant.
  ///
  /// In en, this message translates to:
  /// **'Resistant'**
  String get interpretationResistant;

  /// No description provided for @interpretationSusceptible.
  ///
  /// In en, this message translates to:
  /// **'Susceptible'**
  String get interpretationSusceptible;

  /// No description provided for @interpretationModeratelySusceptible.
  ///
  /// In en, this message translates to:
  /// **'Moderately Susceptible'**
  String get interpretationModeratelySusceptible;

  /// No description provided for @interpretationVerySusceptible.
  ///
  /// In en, this message translates to:
  /// **'Very Susceptible'**
  String get interpretationVerySusceptible;

  /// No description provided for @fieldProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing {index}'**
  String fieldProcessing(int index);

  /// No description provided for @fromValue.
  ///
  /// In en, this message translates to:
  /// **'From {value}'**
  String fromValue(String value);

  /// No description provided for @untilValue.
  ///
  /// In en, this message translates to:
  /// **'Until {value}'**
  String untilValue(String value);

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not Available'**
  String get notAvailable;

  /// No description provided for @unknownResource.
  ///
  /// In en, this message translates to:
  /// **'Unknown Resource'**
  String get unknownResource;

  /// No description provided for @unknownOrganization.
  ///
  /// In en, this message translates to:
  /// **'Unknown Organization'**
  String get unknownOrganization;

  /// No description provided for @medicalDocument.
  ///
  /// In en, this message translates to:
  /// **'Medical Document'**
  String get medicalDocument;

  /// No description provided for @scannedDocuments.
  ///
  /// In en, this message translates to:
  /// **'Scanned Documents'**
  String get scannedDocuments;

  /// No description provided for @scannedDocumentsPages.
  ///
  /// In en, this message translates to:
  /// **'Scanned Documents ({count} pages)'**
  String scannedDocumentsPages(int count);

  /// No description provided for @pdfTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF: {fileName}'**
  String pdfTitle(String fileName);

  /// No description provided for @recognitionModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Recognition mode'**
  String get recognitionModeTitle;

  /// No description provided for @recognitionModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how images and documents are recognized. Manual edits remain available before saving.'**
  String get recognitionModeDescription;

  /// No description provided for @recognitionModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get recognitionModeAuto;

  /// No description provided for @recognitionModeAutoDescription.
  ///
  /// In en, this message translates to:
  /// **'OCR text first, then automatically fall back to Vision when needed.'**
  String get recognitionModeAutoDescription;

  /// No description provided for @recognitionModeVisionOnly.
  ///
  /// In en, this message translates to:
  /// **'Vision only'**
  String get recognitionModeVisionOnly;

  /// No description provided for @recognitionModeVisionOnlyDescription.
  ///
  /// In en, this message translates to:
  /// **'Skip OCR and send images directly to Vision.'**
  String get recognitionModeVisionOnlyDescription;

  /// No description provided for @recognitionModeOcrOnly.
  ///
  /// In en, this message translates to:
  /// **'OCR only'**
  String get recognitionModeOcrOnly;

  /// No description provided for @recognitionModeOcrOnlyDescription.
  ///
  /// In en, this message translates to:
  /// **'Use OCR text only. No automatic Vision fallback.'**
  String get recognitionModeOcrOnlyDescription;

  /// No description provided for @visionRecognitionTitle.
  ///
  /// In en, this message translates to:
  /// **'Re-run with Vision?'**
  String get visionRecognitionTitle;

  /// No description provided for @visionRecognitionMessage.
  ///
  /// In en, this message translates to:
  /// **'This will replace the current extracted patient data and medical resources with fresh Vision results.'**
  String get visionRecognitionMessage;

  /// No description provided for @visionRecognitionWarning.
  ///
  /// In en, this message translates to:
  /// **'Manual edits made in this session may be overwritten.'**
  String get visionRecognitionWarning;

  /// No description provided for @visionRecognitionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Run Vision'**
  String get visionRecognitionConfirm;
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
      <String>['de', 'en', 'es', 'ro', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'ro':
      return AppLocalizationsRo();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
