import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_no.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_sv.dart';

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
    Locale('da'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('nl'),
    Locale('no'),
    Locale('pl'),
    Locale('pt'),
    Locale('sv'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'BadPlan'**
  String get appTitle;

  /// No description provided for @gameLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level}'**
  String gameLevel(int level);

  /// No description provided for @gameExecutePlan.
  ///
  /// In es, this message translates to:
  /// **'¡EJECUTAR PLAN!'**
  String get gameExecutePlan;

  /// No description provided for @gamePlanningPhase.
  ///
  /// In es, this message translates to:
  /// **'Planifica tus pasos'**
  String get gamePlanningPhase;

  /// No description provided for @gameExecutingPhase.
  ///
  /// In es, this message translates to:
  /// **'Ejecutando...'**
  String get gameExecutingPhase;

  /// No description provided for @gameMovesRemaining.
  ///
  /// In es, this message translates to:
  /// **'Movimientos: {max} ({remaining} restantes)'**
  String gameMovesRemaining(int max, int remaining);

  /// No description provided for @gameActionMoveUp.
  ///
  /// In es, this message translates to:
  /// **'Arriba'**
  String get gameActionMoveUp;

  /// No description provided for @gameActionMoveDown.
  ///
  /// In es, this message translates to:
  /// **'Abajo'**
  String get gameActionMoveDown;

  /// No description provided for @gameActionMoveLeft.
  ///
  /// In es, this message translates to:
  /// **'Izquierda'**
  String get gameActionMoveLeft;

  /// No description provided for @gameActionMoveRight.
  ///
  /// In es, this message translates to:
  /// **'Derecha'**
  String get gameActionMoveRight;

  /// No description provided for @gameActionJump.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get gameActionJump;

  /// No description provided for @gameActionWait.
  ///
  /// In es, this message translates to:
  /// **'Esperar'**
  String get gameActionWait;

  /// No description provided for @gameActionPickup.
  ///
  /// In es, this message translates to:
  /// **'Recoger'**
  String get gameActionPickup;

  /// No description provided for @gameGiftsCollected.
  ///
  /// In es, this message translates to:
  /// **'Regalos: {collected} / {total}'**
  String gameGiftsCollected(int collected, int total);

  /// No description provided for @gameVictoryTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Plan Perfecto!'**
  String get gameVictoryTitle;

  /// No description provided for @gameVictoryMessage.
  ///
  /// In es, this message translates to:
  /// **'Has llegado a la meta con éxito.'**
  String get gameVictoryMessage;

  /// No description provided for @gameNextLevel.
  ///
  /// In es, this message translates to:
  /// **'Siguiente Nivel'**
  String get gameNextLevel;

  /// No description provided for @gameDefeatTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Mal Plan!'**
  String get gameDefeatTitle;

  /// No description provided for @gameDefeatObstacle.
  ///
  /// In es, this message translates to:
  /// **'¡Te ha atrapado un obstáculo!'**
  String get gameDefeatObstacle;

  /// No description provided for @gameDefeatWater.
  ///
  /// In es, this message translates to:
  /// **'¡Has caído al agua!'**
  String get gameDefeatWater;

  /// No description provided for @gameDefeatOutOfBounds.
  ///
  /// In es, this message translates to:
  /// **'¡Te has salido del mapa!'**
  String get gameDefeatOutOfBounds;

  /// No description provided for @gameRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get gameRetry;

  /// No description provided for @gameClearPlan.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get gameClearPlan;

  /// No description provided for @gameMaxStepsReached.
  ///
  /// In es, this message translates to:
  /// **'Límite de pasos alcanzado'**
  String get gameMaxStepsReached;

  /// No description provided for @gameEmptyPlan.
  ///
  /// In es, this message translates to:
  /// **'Añade al menos una acción antes de empezar'**
  String get gameEmptyPlan;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'da',
    'de',
    'en',
    'es',
    'fr',
    'it',
    'nl',
    'no',
    'pl',
    'pt',
    'sv',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'nl':
      return AppLocalizationsNl();
    case 'no':
      return AppLocalizationsNo();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'sv':
      return AppLocalizationsSv();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
