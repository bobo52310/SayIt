import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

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
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SayIt'**
  String get appTitle;

  /// No description provided for @tabRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get tabRecord;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @tabDictionary.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get tabDictionary;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @recordIdle.
  ///
  /// In en, this message translates to:
  /// **'Tap or hold to record'**
  String get recordIdle;

  /// No description provided for @recordRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording...'**
  String get recordRecording;

  /// No description provided for @recordTranscribing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing...'**
  String get recordTranscribing;

  /// No description provided for @recordEnhancing.
  ///
  /// In en, this message translates to:
  /// **'Enhancing...'**
  String get recordEnhancing;

  /// No description provided for @recordDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get recordDone;

  /// No description provided for @recordError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get recordError;

  /// No description provided for @recordNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'No speech detected'**
  String get recordNoSpeech;

  /// No description provided for @recordMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission denied'**
  String get recordMicDenied;

  /// No description provided for @recordCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get recordCopied;

  /// No description provided for @recordDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get recordDismiss;

  /// No description provided for @recordCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get recordCopy;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transcriptions yet'**
  String get historyEmpty;

  /// No description provided for @historyCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get historyCopied;

  /// No description provided for @historyCopyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get historyCopyToClipboard;

  /// No description provided for @dictionaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get dictionaryTitle;

  /// No description provided for @dictionaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No vocabulary entries yet.\nTap + to add.'**
  String get dictionaryEmpty;

  /// No description provided for @dictionaryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add vocabulary'**
  String get dictionaryAdd;

  /// No description provided for @dictionaryEnterTerm.
  ///
  /// In en, this message translates to:
  /// **'Enter a term'**
  String get dictionaryEnterTerm;

  /// No description provided for @dictionaryAutoLearned.
  ///
  /// In en, this message translates to:
  /// **'Auto-learned'**
  String get dictionaryAutoLearned;

  /// No description provided for @dictionaryManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get dictionaryManual;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsApiKey.
  ///
  /// In en, this message translates to:
  /// **'Groq API Key'**
  String get settingsApiKey;

  /// No description provided for @settingsApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'gsk_...'**
  String get settingsApiKeyHint;

  /// No description provided for @settingsApiKeySaved.
  ///
  /// In en, this message translates to:
  /// **'API key saved'**
  String get settingsApiKeySaved;

  /// No description provided for @settingsWhisperModel.
  ///
  /// In en, this message translates to:
  /// **'Whisper Model'**
  String get settingsWhisperModel;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsAutoDetect.
  ///
  /// In en, this message translates to:
  /// **'Auto detect'**
  String get settingsAutoDetect;

  /// No description provided for @settingsEnhancement.
  ///
  /// In en, this message translates to:
  /// **'AI Text Enhancement'**
  String get settingsEnhancement;

  /// No description provided for @settingsEnhancementDesc.
  ///
  /// In en, this message translates to:
  /// **'Polish transcriptions with LLM'**
  String get settingsEnhancementDesc;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound Feedback'**
  String get settingsSound;

  /// No description provided for @settingsSoundDesc.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback on start/stop'**
  String get settingsSoundDesc;

  /// No description provided for @settingsSmartDict.
  ///
  /// In en, this message translates to:
  /// **'Smart Dictionary'**
  String get settingsSmartDict;

  /// No description provided for @settingsSmartDictDesc.
  ///
  /// In en, this message translates to:
  /// **'Auto-learn new vocabulary'**
  String get settingsSmartDictDesc;

  /// No description provided for @settingsRecordMode.
  ///
  /// In en, this message translates to:
  /// **'Recording Mode'**
  String get settingsRecordMode;

  /// No description provided for @settingsHold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get settingsHold;

  /// No description provided for @settingsToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle'**
  String get settingsToggle;

  /// No description provided for @settingsEnhancementModel.
  ///
  /// In en, this message translates to:
  /// **'Enhancement Model'**
  String get settingsEnhancementModel;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'SayIt Mobile v{version}'**
  String settingsVersion(Object version);

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;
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
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
