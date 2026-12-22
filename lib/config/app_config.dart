/// Central configuration for the whole app.
///
/// This is the ONE file to edit when something configurable changes:
/// app name, bundle ids, flavors, colours, typography, logos and assets,
/// API endpoints, Firebase projects, feature flags, thresholds and locales.
/// No other file in `lib/` may hard-code any of these values; every screen,
/// service and theme reads them from here.
///
/// Secrets (API keys, Firebase options) are NOT written in this file. They
/// come in through `--dart-define-from-file=env/<flavor>.json` and are read
/// by [AppEnv] below with `String.fromEnvironment`. The placeholder files in
/// `env/` list every key that must be filled in.
library;

import 'package:flutter/material.dart';
import 'package:watch_protocol/watch_protocol.dart' show WatchConfig;

// ---------------------------------------------------------------------------
// Flavors
// ---------------------------------------------------------------------------

/// Build flavor. Selected by the entry point (`main_dev.dart`,
/// `main_staging.dart`, `main_prod.dart`), never by runtime detection.
enum AppFlavor {
  /// Local development against emulators; debug tooling on.
  dev,

  /// Internal and external beta builds against the staging Firebase project.
  staging,

  /// Store builds.
  prod;

  /// True for every flavor that is not a store build.
  bool get isNonProd => this != AppFlavor.prod;

  /// The flavor named by the `APP_FLAVOR` define (the env file), for
  /// isolates that have no entry point of their own (push handlers).
  static AppFlavor fromEnvironment() => AppFlavor.values.firstWhere(
    (f) => f.name == AppEnv.flavorName,
    orElse: () => AppFlavor.prod,
  );
}

// ---------------------------------------------------------------------------
// Identity
// ---------------------------------------------------------------------------

/// App identity: names, identifiers and public links.
class AppIdentity {
  const AppIdentity._();

  /// User-facing product name. Shown in the launcher, the app bar and reports.
  static const String name = 'Aurawell';

  /// Short name used where space is tight (widgets, watch, notifications).
  static const String shortName = 'Aurawell';

  /// Lowercase wordmark used next to the logo mark (`assets/brand/logo.svg`,
  /// the Play feature graphic). The brand sets the name in lowercase.
  static const String wordmark = 'aurawell';

  /// Per-flavor suffix appended to [name] so testers can tell builds apart.
  static String displayName(AppFlavor flavor) => switch (flavor) {
    AppFlavor.dev => '$name (dev)',
    AppFlavor.staging => '$name (beta)',
    AppFlavor.prod => name,
  };

  /// Base application id. Flavors append a suffix (see
  /// `android/app/build.gradle.kts` and the iOS schemes, which mirror this).
  static const String bundleId = 'app.aurawell.mobile';

  /// iOS bundle id. Apple ids cannot contain underscores; [bundleId] has none,
  /// so both platforms share it. Mirrored in `ios/Runner.xcodeproj`
  /// (`PRODUCT_BUNDLE_IDENTIFIER`).
  static const String iosBundleId = bundleId;

  /// Application id for a flavor. Must match the native build configuration.
  static String bundleIdFor(AppFlavor flavor) => switch (flavor) {
    AppFlavor.dev => '$bundleId.dev',
    AppFlavor.staging => '$bundleId.staging',
    AppFlavor.prod => bundleId,
  };

  /// Scheme used by deep links (widgets, watch, notifications).
  static const String deepLinkScheme = 'aurawell';

  /// Support and legal links shown in settings and on the stores.
  static const String supportEmail = 'support@aurawell.app';
  static const String privacyPolicyUrl = 'https://aurawell.app/privacy';
  static const String termsUrl = 'https://aurawell.app/terms';
  static const String websiteUrl = 'https://aurawell.app';

  /// Page behind the "talk to your clinician" notes (medication overuse).
  static const String clinicianGuidanceUrl =
      'https://aurawell.app/talk-to-your-clinician';

  // The wellness disclaimer is copy, so it lives in the translation files
  // (`wellnessDisclaimer` in lib/core/l10n/arb/app_en.arb).
}

// ---------------------------------------------------------------------------
// Environment (secrets and endpoints)
// ---------------------------------------------------------------------------

/// Values injected at build time with `--dart-define-from-file`.
///
/// Every key here has a placeholder in `env/dev.json`, `env/staging.json.example`
/// and `env/prod.json.example`. An empty string means "not configured" and the
/// feature that needs it degrades gracefully (for example, the weather feed
/// shows a "not configured" state instead of crashing).
class AppEnv {
  const AppEnv._();

  // Firebase (one project per flavor). Filled from the Firebase console,
  // Project settings > General > Your apps.
  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );
  static const String firebaseApiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
  );
  static const String firebaseAppIdAndroid = String.fromEnvironment(
    'FIREBASE_APP_ID_ANDROID',
  );
  static const String firebaseAppIdIos = String.fromEnvironment(
    'FIREBASE_APP_ID_IOS',
  );
  static const String firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const String firebaseStorageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const String firebaseIosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
  );

  /// Region the Cloud Functions are deployed to.
  static const String functionsRegion = String.fromEnvironment(
    'FUNCTIONS_REGION',
    defaultValue: 'us-central1',
  );

  /// Flavor name for isolates without an entry point (see
  /// [AppFlavor.fromEnvironment]); the env files set it.
  static const String flavorName = String.fromEnvironment(
    'APP_FLAVOR',
    defaultValue: 'prod',
  );

  /// Base URL of the HTTPS Cloud Functions. Empty means "derive from the
  /// Firebase project id and [functionsRegion]".
  static const String functionsBaseUrl = String.fromEnvironment(
    'FUNCTIONS_BASE_URL',
  );

  /// Host of the Firebase emulator suite when [AppFeatureFlags.useEmulators]
  /// is on.
  static const String emulatorHost = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
    defaultValue: '10.0.2.2',
  );

  /// Google sign-in OAuth client ids (phase 32). The server (web) client id
  /// is needed on Android; the iOS client id on iOS. Both come from the
  /// Firebase console, Authentication > Sign-in method > Google.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static const String googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  /// Where clinician share links open (phase 34), for example
  /// `https://aurawell.web.app`. Empty means the Firebase Hosting
  /// default for [firebaseProjectId].
  static const String shareBaseUrl = String.fromEnvironment('SHARE_BASE_URL');

  /// RevenueCat public SDK keys (phase 35).
  static const String revenueCatApiKeyAndroid = String.fromEnvironment(
    'REVENUECAT_API_KEY_ANDROID',
  );
  static const String revenueCatApiKeyIos = String.fromEnvironment(
    'REVENUECAT_API_KEY_IOS',
  );

  /// True when the Firebase project has been configured for this build.
  static bool get hasFirebase =>
      firebaseProjectId.isNotEmpty && firebaseApiKey.isNotEmpty;
}

/// External API endpoints. The app never calls Open-Meteo directly in
/// production; it goes through the weather cache function (phase 10). The
/// direct URLs are kept here for the function's configuration and for
/// local development without Firebase.
class AppEndpoints {
  const AppEndpoints._();

  static const String openMeteoForecast =
      'https://api.open-meteo.com/v1/forecast';
  static const String openMeteoAirQuality =
      'https://air-quality-api.open-meteo.com/v1/air-quality';
  static const String openMeteoAttributionUrl = 'https://open-meteo.com/';

  /// Free geocoding for the typed-city fallback. Only the typed name leaves
  /// the device; the result is rounded to a cell like any location.
  static const String openMeteoGeocoding =
      'https://geocoding-api.open-meteo.com/v1/search';

  /// Cloud Function names, one per server job.
  static const String weatherCacheFunction = 'weatherCache';
  static const String pushWakeupFunction = 'pushWakeup';
  static const String registerPushTokenFunction = 'registerPushToken';
  static const String createShareLinkFunction = 'createShareLink';
  static const String revokeShareLinkFunction = 'revokeShareLink';
  static const String purgeAccountFunction = 'purgeAccount';
  static const String auditCountsFunction = 'auditCounts';

  /// Resolves the base URL for HTTPS functions for a flavor.
  static String functionsBaseUrl(AppFlavor flavor) {
    if (AppEnv.functionsBaseUrl.isNotEmpty) return AppEnv.functionsBaseUrl;
    if (AppFeatureFlags.useEmulators(flavor)) {
      return 'http://${AppEnv.emulatorHost}:5001/'
          '${AppEnv.firebaseProjectId}/${AppEnv.functionsRegion}';
    }
    return 'https://${AppEnv.functionsRegion}-'
        '${AppEnv.firebaseProjectId}.cloudfunctions.net';
  }
}

// ---------------------------------------------------------------------------
// Feature flags
/// Every outside source the app shows data from, for the "About the data"
/// screen. Add a row when a source is added; the screen lists this. Each
/// source's display name is translated: add a `dataSource...` string to the
/// ARB files and a case in `dataSourceName` (about_data_screen.dart).
class AppDataSources {
  const AppDataSources._();

  static const List<DataSource> entries = [
    DataSource(
      id: 'open-meteo-weather',
      url: AppEndpoints.openMeteoAttributionUrl,
      licence: 'CC BY 4.0',
      coverage: DataCoverage.worldwide,
    ),
    DataSource(
      id: 'open-meteo-air-quality',
      url: AppEndpoints.openMeteoAttributionUrl,
      licence: 'CC BY 4.0',
      coverage: DataCoverage.worldwideEuropeanAqi,
    ),
    DataSource(
      id: 'open-meteo-pollen',
      url: AppEndpoints.openMeteoAttributionUrl,
      licence: 'CC BY 4.0',
      coverage: DataCoverage.europe,
    ),
    DataSource(
      id: 'open-meteo-geocoding',
      url: AppEndpoints.openMeteoAttributionUrl,
      licence: 'CC BY 4.0',
      coverage: DataCoverage.worldwide,
    ),
    DataSource(
      id: 'device-barometer',
      url: null,
      licence: null,
      coverage: DataCoverage.phonesWithBarometer,
    ),
  ];
}

/// Where a [DataSource] has data. Shown translated.
enum DataCoverage {
  worldwide,
  worldwideEuropeanAqi,
  europe,
  phonesWithBarometer,
}

/// One row of [AppDataSources.entries].
class DataSource {
  const DataSource({
    required this.id,
    required this.url,
    required this.licence,
    required this.coverage,
  });

  final String id;
  final String? url;
  final String? licence;
  final DataCoverage coverage;
}

// ---------------------------------------------------------------------------

/// Feature flags. Static per flavor; a flag that must flip at runtime gets a
/// settings entry instead.
class AppFeatureFlags {
  const AppFeatureFlags._();

  /// Shows the theme gallery and other developer screens.
  static bool showDevTools(AppFlavor flavor) => flavor.isNonProd;

  /// Talk to the Firebase emulator suite instead of the cloud project.
  static bool useEmulators(AppFlavor flavor) => flavor == AppFlavor.dev;

  /// Crash reporting is always opt-in by the user; this flag decides whether
  /// the toggle exists at all.
  static bool crashReportingAvailable(AppFlavor flavor) => true;

  /// Features that ship behind a flag until their phase is complete.
  static const bool cycleTrackingAvailable = true;
  static const bool healthSyncAvailable = true;
  static const bool voiceLogAvailable = true;
  static const bool premiumAvailable = true;
  static const bool shareLinkAvailable = true;
  static const bool experimentsAvailable = true;

  /// Optional account (phase 32). Off hides the settings entry; nothing
  /// else in the app depends on being signed in.
  static const bool accountsAvailable = true;

  /// Accuracy self-audit (phase 36). Off hides the page; the frozen daily
  /// levels are still recorded.
  static const bool selfAuditAvailable = true;

  /// Opt-in monthly upload of the audit counts. Off hides the switch.
  static const bool auditUploadAvailable = true;

  /// End-to-end encrypted backup (phase 33). Needs an account.
  static const bool backupAvailable = true;

  /// Silent push wake-ups that refresh the forecast between opens. Needs
  /// a Firebase project with Cloud Messaging; off means local scheduling
  /// only.
  static const bool pushWakeupAvailable = true;

  /// Phone side of the watch apps (phases 27 and 28). Off stops sending
  /// state to the watch and ignores watch commands.
  static const bool watchAvailable = true;
}

/// Optional account (phase 32, FR-23). Every feature except backup and
/// share links works signed out.
abstract final class AppAccounts {
  /// Sign-in methods offered. Apple shows on iOS and macOS only.
  static const bool appleEnabled = true;
  static const bool googleEnabled = true;
  static const bool emailEnabled = true;

  /// Shortest password accepted for a new email account.
  static const int minPasswordLength = 8;

  /// How soon the server purges a deleted account's data. Must match
  /// `purgeWithinMs` in functions/src/config.ts and the privacy policy.
  static const int purgeWithinHours = 24;
}

/// End-to-end encrypted backup (phase 33, FR-23). The key is derived on the
/// phone from the passphrase; the server only ever stores ciphertext.
abstract final class AppBackup {
  /// Argon2id cost (OWASP minimum: 19 MiB, 2 passes, 1 lane). Stored in
  /// each backup, so raising them later still opens old backups.
  static const int argonMemoryKiB = 19456;
  static const int argonIterations = 2;
  static const int argonParallelism = 1;

  /// Upper bounds accepted when opening a backup, so a crafted header
  /// cannot make the phone allocate gigabytes.
  static const int argonMaxMemoryKiB = 262144;
  static const int argonMaxIterations = 10;

  static const int saltBytes = 16;
  static const int minPassphraseLength = 12;

  /// One object per account: `backups/{uid}/latest.bin`. Each device's
  /// backup replaces the last one. The folder must match
  /// `storage.backupsPrefix` in functions/src/config.ts and storage.rules.
  static const String folder = 'backups';
  static const String objectName = 'latest.bin';

  /// Mirrors the size cap in storage.rules.
  static const int maxBytes = 50 * 1024 * 1024;

  /// Cloud Storage REST host; pinned to [AppAssets.backupTrustRoots].
  static const String storageHost = 'firebasestorage.googleapis.com';

  /// Storage emulator port, used when [AppFeatureFlags.useEmulators] is on.
  static const int emulatorStoragePort = 9199;

  static const Duration requestTimeout = Duration(seconds: 60);
}

/// Clinician share links (phase 34, FR-21). Lifetimes are in
/// [AppThresholds.shareLinkDays].
abstract final class AppShareLinks {
  /// Path on the share site; `firebase.json` rewrites it to the page.
  static const String pathPrefix = '/s/';

  /// The link for a token.
  static Uri url(String token) {
    final base = AppEnv.shareBaseUrl.isNotEmpty
        ? AppEnv.shareBaseUrl
        : 'https://${AppEnv.firebaseProjectId}.web.app';
    return Uri.parse('$base$pathPrefix$token');
  }
}

/// What Premium unlocks (phase 35, FR-27; widened in phase 41). Anything
/// not listed here is free for good: logging, the weather feed, the daily
/// risk level with its top factors, the medication log, the doctor report
/// as PDF and CSV, questionnaires, routines, notifications and the risk
/// widget never ask for a subscription and never run out.
enum PremiumFeature {
  shareLink,
  experiments,
  extendedFactors,
  backup,

  /// The per-factor breakdown and history on "Your factors" (phase 20).
  /// The risk level and the top factors of each day stay free.
  insights,

  /// The accuracy self-audit page (phase 36).
  selfAudit,

  /// Apple Health and Health Connect import and write-back (phase 14).
  healthSync,

  /// The Wear OS and Apple Watch companions (phases 27 and 28).
  watch,
}

/// Premium tier (phase 35, FR-27), sold as store subscriptions through
/// RevenueCat. The SDK keys are [AppEnv.revenueCatApiKeyAndroid] and
/// [AppEnv.revenueCatApiKeyIos]. Turning [AppFeatureFlags.premiumAvailable]
/// off makes every feature free; set `premium.enforceOnServer` to false in
/// functions/src/config.ts at the same time.
abstract final class AppPremium {
  /// Features that need Premium. Remove one to make it free.
  static const Set<PremiumFeature> features = {
    PremiumFeature.shareLink,
    PremiumFeature.experiments,
    PremiumFeature.extendedFactors,
    PremiumFeature.backup,
    PremiumFeature.insights,
    PremiumFeature.selfAudit,
    PremiumFeature.healthSync,
    PremiumFeature.watch,
  };

  /// RevenueCat entitlement. Must match the dashboard and
  /// `premium.entitlementId` in functions/src/config.ts.
  static const String entitlementId = 'premium';

  /// RevenueCat offering shown on the paywall. Empty uses the offering
  /// marked current in the dashboard. Prices always come from the store;
  /// FR-27 targets about 2.99 a month and 19.99 a year, with a 7-day free
  /// trial on the yearly plan (set up in the stores, phase 41). The paywall
  /// shows a trial only when the store reports one.
  static const String offeringId = '';

  /// Rows of the environment factors card that count as extended factors.
  /// The keys are the row keys in `EnvironmentFactorsCard`.
  static const Set<String> extendedFactorKeys = {'pm', 'ozone', 'pollen'};

  /// With no RevenueCat key, the dev flavor unlocks everything so emulator
  /// builds can use every screen. The emulator also skips the server check.
  static bool unlockWithoutStore(AppFlavor flavor) => flavor == AppFlavor.dev;

  /// Store pages where a subscription is managed or cancelled, used when the
  /// store does not give a management link.
  static const String manageUrlAndroid =
      'https://play.google.com/store/account/subscriptions';
  static const String manageUrlIos =
      'https://apps.apple.com/account/subscriptions';
}

// ---------------------------------------------------------------------------
// Domain thresholds and timings
// ---------------------------------------------------------------------------

/// Numbers from the requirements doc that tune behaviour. Change here, not in
/// the feature code.
class AppThresholds {
  const AppThresholds._();

  /// Acute-medication days per calendar month that trigger the gentle notes.
  static const int medicationOveruseFirstNote = 10;
  static const int medicationOveruseSecondNote = 15;

  /// Logged attacks before the "still learning" badge disappears.
  static const int attacksBeforeModelIsTuned = 10;

  /// Completed attacks before the duration estimate is shown.
  static const int attacksBeforeDurationEstimate = 5;

  /// Risk learning (FR-9). An exposure counts as followed by an attack
  /// when one starts on that day or the next ([riskAttackWindowDays] = 2,
  /// the 24 to 48 h before). [riskWeightShrinkage] exposure days bring a
  /// factor's confidence to one half; [attacksBeforeModelIsTuned] attacks
  /// let it reach one. Thresholds move to the person's own load
  /// distribution after [riskThresholdMinDays] days of data.
  static const int riskAttackWindowDays = 2;
  static const int riskWeightShrinkage = 10;
  static const double riskModeratePercentile = 0.6;
  static const double riskHighPercentile = 0.85;
  static const int riskThresholdMinDays = 30;
  static const double riskThresholdMinGap = 5;

  /// Days of history the learner reads, and days ahead that are scored.
  static const int riskHistoryDays = 730;
  static const int riskForecastDays = 3;

  /// Local notifications (FR-14). A rising level is announced the evening
  /// before at [riskRisingEveningHour] and the morning of at
  /// [riskRisingMorningHour] (local hours). "Is your attack over?" fires
  /// at the person's typical attack duration, [defaultAttackDuration]
  /// until [attacksBeforeDurationEstimate] attacks exist. Delivered event
  /// keys are kept for [notificationDedupeRetention] so the same event is
  /// never announced twice.
  static const int riskRisingEveningHour = 20;
  static const int riskRisingMorningHour = 8;
  static const Duration defaultAttackDuration = Duration(hours: 4);
  static const Duration notificationDedupeRetention = Duration(days: 7);
  static const Duration notificationLeadTime = Duration(minutes: 1);

  /// A push token is re-registered with the server after this long even
  /// when unchanged, so the server's TTL (60 days) never expires a live
  /// device.
  static const Duration pushTokenRefresh = Duration(days: 7);
  static const TimeOfDay defaultMedicationReminder = TimeOfDay(
    hour: 21,
    minute: 0,
  );

  /// Mean weight confidence below which the card says "low", and from
  /// which it says "high"; "medium" between.
  static const List<double> riskConfidenceBands = [0.3, 0.7];

  /// Exposures below which a factor is "not enough data".
  static const int minExposuresForInsight = 5;

  /// Period the doctor report opens with; the chips offer 30, 90, 180
  /// and 365 days plus a custom range.
  static const int defaultReportDays = 90;

  /// Insight buckets (FR-11) from the ratio of the learned weight to the
  /// population weight: a trigger at or above [insightTriggerLift], a
  /// protector at or below [insightProtectorLift], no clear effect
  /// between.
  static const double insightTriggerLift = 1.25;
  static const double insightProtectorLift = 0.8;

  /// Attacks before the accuracy self-audit page appears.
  static const int attacksBeforeSelfAudit = 10;

  /// Self-audit (phase 36, FR-13). An attack counts as following a High
  /// day when its start date, or one of this many days before it, was
  /// shown as High. A High day with no attack starting on it or within the
  /// same number of days after counts as a High day with no attack.
  static const int auditWindowDays = 1;

  /// Months shown in the self-audit trend, newest first.
  static const int auditTrendMonths = 6;

  /// The previous month's counts are sent from this day of the month on,
  /// so every High day's window has closed and the server, which stamps
  /// the month from its own clock, agrees on which month it was.
  static const int auditUploadFromDay = 3;

  /// Default pressure-drop alert threshold, hPa over 24 h.
  static const double defaultPressureDropAlertHpa = 5;

  /// Weather refresh cadence.
  static const Duration weatherForegroundRefresh = Duration(hours: 3);
  static const Duration weatherBackgroundRefresh = Duration(hours: 24);

  /// Forecast window shown by default, in hours.
  static const int forecastWindowHours = 72;

  /// Days of weather kept on the device (past and future).
  static const int weatherPastDays = 7;
  static const int weatherForecastDays = 7;

  /// Location rounding before any network call, in degrees.
  static const double locationRoundingDegrees = 0.1;

  /// Unpinned weather hours older than this are pruned.
  static const int weatherRetentionDays = 14;

  /// Cached weather older than this is shown with an "outdated" note.
  static const Duration weatherStaleAfter = Duration(hours: 6);

  /// Barometer (phase 12): one stored sample per interval while the app is
  /// open, the trend window shown on the gauge screen, how long samples are
  /// kept, and how old a reading may be to be stamped on a new attack.
  static const Duration barometerSampleInterval = Duration(minutes: 10);
  static const Duration barometerTrendWindow = Duration(hours: 24);
  static const Duration barometerRetention = Duration(hours: 48);
  static const Duration barometerStampMaxAge = Duration(minutes: 15);

  /// Calibration: median offset between station and sensor over this
  /// window, only once this many hourly pairs exist.
  static const Duration barometerCalibrationWindow = Duration(hours: 24);
  static const int barometerCalibrationMinPairs = 3;

  /// Gauge range in hPa.
  static const double barometerGaugeMinHpa = 950;
  static const double barometerGaugeMaxHpa = 1050;

  /// Health sync (phase 14): history imported on first consent, and the
  /// sleep-minute bounds (inclusive upper) that map imported sleep onto the
  /// 1 to 5 check-in scale: under 5 h is 1, under 6 h is 2, and so on.
  static const int healthImportDays = 30;
  static const List<int> sleepQualityMinuteBands = [300, 360, 420, 480];

  /// Environment factor bands (phase 13): upper bounds, inclusive, of the
  /// low, moderate and high bands. Above the last bound is "very high".
  /// US AQI follows the EPA breakpoints; UV the WHO index; pollen is in
  /// grains per cubic metre as served by Open-Meteo.
  static const List<int> aqiUsBands = [50, 100, 150];
  static const List<int> aqiEuBands = [20, 40, 60];
  static const List<double> uvBands = [2, 5, 7];
  static const List<double> pollenBands = [20, 50, 100];

  /// Days a check-in can be back-filled.
  static const int checkinBackfillDays = 7;

  /// Cycle length assumed until enough periods are logged, and the range an
  /// averaged length is clamped to.
  static const int defaultCycleLengthDays = 28;
  static const int minCycleLengthDays = 21;
  static const int maxCycleLengthDays = 35;

  /// Period starts averaged for the cycle length.
  static const int cycleLengthSampleSize = 6;

  /// Default daily check-in reminder time (local), until the user changes it.
  static const TimeOfDay defaultCheckinReminder = TimeOfDay(
    hour: 20,
    minute: 0,
  );

  /// Widget refresh cadence.
  static const Duration widgetRefresh = Duration(minutes: 30);

  /// Questionnaire reminder cadence (MIDAS and HIT-6 ask about the last
  /// three months), and the local hour the reminder fires.
  static const Duration questionnaireReminder = Duration(days: 90);
  static const int questionnaireReminderHour = 10;

  /// Voice logging: the longest a listen runs, the silence that ends it,
  /// and whether recognition must stay on the device (FR-3). With
  /// [voiceOnDeviceOnly] a phone without an offline speech model shows a
  /// message instead of sending audio to a server.
  static const Duration voiceListenFor = Duration(seconds: 20);
  static const Duration voicePauseFor = Duration(seconds: 3);
  static const bool voiceOnDeviceOnly = true;

  /// Home widget pressure trend: a 24 h change within this many hPa
  /// either way reads as steady.
  static const double widgetPressureSteadyHpa = 2;

  /// Points of score history drawn on the questionnaire chart.
  static const int questionnaireChartPoints = 8;

  /// Self-care routine suggestions (FR-22): a stress or neck-tension
  /// check-in at or above this value suggests a routine, as does a high
  /// day; at most [routineSuggestionsMax] show on home.
  static const int routineCheckinTrigger = 4;
  static const int routineSuggestionsMax = 2;

  /// Paced breathing: seconds in, seconds out, rounds (one minute).
  static const Duration breathingIn = Duration(seconds: 4);
  static const Duration breathingOut = Duration(seconds: 6);
  static const int breathingRounds = 6;

  /// Experiment comparison window, in days, and the fewest attacks in a
  /// period before the comparison stops calling itself "too few".
  static const int experimentWindowDays = 14;
  static const int experimentMinAttacks = 3;

  /// Attack duration estimate (FR-5): the fewest completed attacks before
  /// it shows, and the fewest in a matching group before that group is
  /// used. Intensities within [durationIntensityBand] count as similar.
  static const int durationEstimateMinAttacks = 5;
  static const int durationIntensityBand = 2;

  /// Below this the range is rounded to half hours, above to whole hours.
  static const Duration durationFineStepBelow = Duration(hours: 3);

  /// Share link lifetimes offered to the user. Must match
  /// `shareLink.allowedDays` in functions/src/config.ts.
  static const List<int> shareLinkDays = [7, 30];

  /// Attack-mode flow targets from the requirements doc.
  static const Duration attackLogTarget = Duration(seconds: 30);
  static const Duration checkinTarget = Duration(seconds: 10);
}

// ---------------------------------------------------------------------------
// Background tasks
// ---------------------------------------------------------------------------

/// Names of scheduled background jobs. The iOS identifiers must also be
/// listed in `ios/Runner/Info.plist` under BGTaskSchedulerPermittedIdentifiers.
class AppBackgroundTasks {
  const AppBackgroundTasks._();

  /// Daily weather refresh (workmanager / BGTaskScheduler).
  static const String weatherRefresh = 'app.aurawell.weatherRefresh';

  /// `data.type` of the silent push the wake-up function sends; must match
  /// `config.push.wakeupType` in `functions/src/config.ts`.
  static const String pushWakeupType = 'wakeup';
}

/// Home-screen widgets (phase 26). Every value here is mirrored in native
/// code; see docs/CONFIGURATION.md, "Native mirrors".
class AppHomeWidgets {
  const AppHomeWidgets._();

  /// Android `AppWidgetProvider` class name (in the app package).
  static const String androidProvider = 'RiskWidgetProvider';

  /// iOS WidgetKit `kind`.
  static const String iosKind = 'RiskWidget';

  /// iOS App Group shared by the app and the widget extension.
  static const String iosAppGroup = 'group.${AppIdentity.iosBundleId}';

  /// Deep link the widget's start button opens. The `homeWidget` query
  /// marks it as a widget launch for the plugin on iOS.
  static const String startAttackHost = 'widget';
  static const String startAttackPath = '/start-attack';
  static Uri get startAttackUri => Uri(
    scheme: AppIdentity.deepLinkScheme,
    host: startAttackHost,
    path: startAttackPath,
    query: 'homeWidget',
  );

  /// Keys of the strings the app writes and the native widgets read.
  static const String keyLevel = 'level';
  static const String keyLevelLabel = 'levelLabel';
  static const String keyHeadline = 'headline';
  static const String keyPressure = 'pressure';
  static const String keyUpdated = 'updated';
  static const String keyStartLabel = 'startLabel';
  static const String keyRunning = 'running';
}

/// Watch apps (phases 27 and 28). The values both the phone and the Wear OS
/// app read live in `packages/watch_protocol/lib/src/watch_config.dart`
/// (`WatchConfig`), the one place the watch app can import; they are
/// re-exported here so phone code reads them from this file like any other
/// setting. The on/off switch is `AppFeatureFlags.watchAvailable`.
typedef AppWatch = WatchConfig;

/// Local notification channels (Android) and categories (iOS). The ids
/// are stored by the OS; renaming one creates a new channel.
class AppNotificationChannels {
  const AppNotificationChannels._();

  static const String alerts = 'alerts';
  static const String reminders = 'reminders';
  static const String attack = 'attack';

  /// iOS category carrying the "End attack" action.
  static const String attackCategory = 'attack';

  /// Action identifier shared by Android and iOS.
  static const String endAttackAction = 'end-attack';

  /// Android small icon resource.
  static const String androidIcon = '@mipmap/ic_launcher';
}

// ---------------------------------------------------------------------------
// Theme tokens
// ---------------------------------------------------------------------------

/// Colour, type and shape tokens. `lib/core/theme/` builds the Material 3
/// themes from these; widgets never reference a raw colour.
class AppThemeTokens {
  const AppThemeTokens._();

  /// Seed colour for the light and dark schemes.
  static const Color seed = Color(0xFF5B5BD6);

  /// Risk level colours. The light set is used as a fill with white text
  /// and as text on light surfaces; the dark set as text and fills on dark
  /// surfaces. All pairs meet WCAG 2.2 AA (4.5:1), checked by
  /// `test/core/theme/contrast_test.dart`.
  static const Color riskLow = Color(0xFF2E7D32);
  static const Color riskModerate = Color(0xFF9A5B00);
  static const Color riskHigh = Color(0xFFC62828);
  static const Color riskLowDark = Color(0xFF81C784);
  static const Color riskModerateDark = Color(0xFFFFB74D);
  static const Color riskHighDark = Color(0xFFEF9A9A);

  /// Segment colours of the load meter, one per factor in `Factor` order
  /// (fourteen). Chosen to stay distinguishable from their neighbours on
  /// both light and dark surfaces; names are always shown beside them.
  static const List<Color> factorPalette = [
    Color(0xFF5B5BD6), // pressure drop
    Color(0xFF26A69A), // humidity
    Color(0xFFEF6C00), // temperature swing
    Color(0xFF8D6E63), // air quality
    Color(0xFF9CCC65), // pollen
    Color(0xFFFFCA28), // bright light
    Color(0xFF42A5F5), // screen time
    Color(0xFF7E57C2), // poor sleep
    Color(0xFFEC407A), // stress
    Color(0xFFAB47BC), // neck tension
    Color(0xFF6D4C41), // caffeine
    Color(0xFFD4E157), // alcohol
    Color(0xFF29B6F6), // dehydration
    Color(0xFFF06292), // cycle phase
  ];

  /// Attack theme: high-contrast dark palette for photophobia.
  static const Color attackBackground = Color(0xFF000000);
  static const Color attackSurface = Color(0xFF0E0E0E);
  static const Color attackSurfaceRaised = Color(0xFF1E1E1E);
  static const Color attackOnBackground = Color(0xFFE6E6E6);
  static const Color attackAccent = Color(0xFFFFB74D);
  static const Color attackMuted = Color(0xFFA0A0A0);

  /// Semantic colours (light surfaces; the dark theme reuses the risk set).
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFF9A5B00);
  static const Color danger = Color(0xFFC62828);
  static const Color info = Color(0xFF1565C0);
  static const Color infoDark = Color(0xFF90CAF9);

  /// Typography. Null family means the platform default.
  static const String? fontFamily = null;
  static const double fontDisplay = 44;
  static const double fontHeadline = 28;
  static const double fontTitle = 22;
  static const double fontBody = 17;
  static const double fontBodySmall = 15;
  static const double fontLabel = 15;

  /// Spacing scale in logical pixels.
  static const double space1 = 4;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 24;
  static const double space6 = 32;

  /// Corner radii.
  static const double radiusSmall = 8;
  static const double radiusMedium = 12;
  static const double radiusLarge = 20;

  /// Tap targets. Attack-mode controls use the larger value.
  static const double minTapTarget = 48;
  static const double attackTapTarget = 56;

  /// Dynamic type ceiling the attack screen must honour without truncation.
  static const double maxTextScale = 2;

  /// Above this text scale, worded app bar actions turn into icons with a
  /// tooltip, because the words no longer fit beside the title.
  static const double appBarTextActionMaxScale = 1.3;

  /// Animation durations; honoured only when reduce-motion is off.
  static const Duration animationShort = Duration(milliseconds: 150);
  static const Duration animationMedium = Duration(milliseconds: 300);
}

// ---------------------------------------------------------------------------
// Storage
// ---------------------------------------------------------------------------

/// On-device storage names. Changing these after release needs a migration.
class AppStorage {
  const AppStorage._();

  /// SQLCipher database file inside the application support directory.
  static const String databaseFileName = 'migraine_tracker.db';

  /// Keystore entry that holds the database key.
  static const String databaseKeyName = 'migraine_tracker.db.key';
}

// ---------------------------------------------------------------------------
// Assets
// ---------------------------------------------------------------------------

/// Paths of bundled assets. Replace the files, keep the paths.
class AppAssets {
  const AppAssets._();

  static const String logo = 'assets/brand/logo.svg';
  static const String logoMark = 'assets/brand/logo_mark.svg';
  static const String launcherIcon = 'assets/brand/launcher_icon.png';
  static const String headMap = 'assets/images/head_map.svg';
  static const String routinesDir = 'assets/routines/';

  /// Root certificates the backup upload trusts, and nothing else
  /// (certificate pinning, phase 33).
  static const String backupTrustRoots = 'assets/certs/google_trust_roots.pem';

  /// Noto Sans JP (SIL Open Font License) for Japanese PDF reports. One
  /// weight keeps the app small; headings use size, not bold.
  static const String pdfFontJapanese = 'assets/fonts/NotoSansJP-Regular.ttf';

  /// Illustration for a routine code (`stretches`, `breathing`, ...).
  static String routineIllustration(String code) => '$routinesDir$code.svg';
}

// ---------------------------------------------------------------------------
// Release
// ---------------------------------------------------------------------------

/// Release settings (phase 39). The release workflow, the fastlane lanes
/// and the budget check read their own copies; `release_config_test.dart`
/// keeps those copies equal to these.
class AppRelease {
  const AppRelease._();

  /// Git tags that start a store release: `v1.0.0` must match the
  /// `version:` line in pubspec.yaml.
  static const String tagPrefix = 'v';

  /// Play track each tagged build goes to (`android/fastlane/Fastfile`).
  static const String playTrack = 'internal';

  /// Play track for the Wear OS bundle.
  static const String wearPlayTrack = 'wear:internal';

  /// Share of production users at each staged-rollout step, in order. The
  /// `promote` lane takes the next one.
  static const List<double> productionRollout = [0.05, 0.2, 0.5, 1];

  /// Crash-free users needed before the next rollout step: Play Console
  /// Android vitals (user-perceived crash rate at most 1 minus this) and
  /// App Store Connect crash metrics. Crashlytics alone cannot show the
  /// share without Google Analytics, which the app leaves out.
  static const double crashFreeUsersTarget = 0.995;

  /// Days a rollout step must run before the next one.
  static const int minDaysPerRolloutStep = 2;

  /// Added to the version code of the Wear OS app, which shares the phone's
  /// package name: Play needs distinct codes (`wear/android/app/build.gradle.kts`).
  static const int wearVersionCodeOffset = 100000000;

  /// Monthly Google Cloud budget per project in US dollars, and the alert
  /// thresholds as shares of it (\$10 and \$25 at the defaults), checked by
  /// `tool/check_budgets.sh`.
  static const int monthlyBudgetUsd = 25;
  static const List<double> budgetAlertShares = [0.4, 1];
}

// ---------------------------------------------------------------------------
// Localization
// ---------------------------------------------------------------------------

/// Supported locales. The first entry is the fallback.
class AppLocales {
  const AppLocales._();

  static const List<Locale> supported = [
    Locale('en'),
    Locale('es'),
    Locale('pt'),
    Locale('de'),
    Locale('fr'),
    Locale('hi'),
    Locale('ja'),
  ];

  static const Locale fallback = Locale('en');

  /// Languages the PDF report cannot set yet, and the language it uses
  /// for them instead. The PDF engine has no complex-script shaping, so
  /// Devanagari would print with broken conjuncts; the app screens and the
  /// share link page are unaffected.
  static const Map<String, String> pdfFallback = {'hi': 'en'};

  /// Unicode font for the PDF by language, for scripts outside Latin-1.
  /// Other languages use the built-in Helvetica.
  static const Map<String, String> pdfFonts = {'ja': AppAssets.pdfFontJapanese};

  /// Pseudo-locale (generated by tool/pseudo_arb.dart) used by tests and
  /// the CI check to catch hard-coded copy and text that overflows when
  /// translated. Offered only in dev and staging builds, where it matches
  /// Android's "English (XA)" developer language.
  static const Locale pseudo = Locale('en', 'XA');

  /// The locales a build offers: [supported], plus [pseudo] in builds
  /// that show dev tools.
  static List<Locale> forBuild({required bool devTools}) => [
    ...supported,
    if (devTools) pseudo,
  ];
}

/// Measurement units. Values are stored in hPa and °C; only the display
/// changes. The person can change both in Settings > Units.
class AppUnits {
  const AppUnits._();

  /// Regions whose phones default to inches of mercury.
  static const Set<String> inHgRegions = {'US'};

  /// Regions whose phones default to Fahrenheit.
  static const Set<String> fahrenheitRegions = {
    'US',
    'BS',
    'BZ',
    'KY',
    'LR',
    'PW',
  };

  /// Decimal places shown per pressure unit, for values and chart axes.
  static const int hpaDigits = 1;
  static const int inHgDigits = 2;
  static const int mmHgDigits = 1;

  /// hPa in one inch and one millimetre of mercury.
  static const double hpaPerInHg = 33.8639;
  static const double hpaPerMmHg = 1.33322;
}

// ---------------------------------------------------------------------------
// Aggregate
// ---------------------------------------------------------------------------

/// The resolved configuration for the running flavor. Built once in
/// `bootstrap()` and provided through Riverpod as `appConfigProvider`.
@immutable
class AppConfig {
  const new({required this.flavor});

  final AppFlavor flavor;

  String get displayName => AppIdentity.displayName(flavor);
  String get bundleId => AppIdentity.bundleIdFor(flavor);
  bool get showDevTools => AppFeatureFlags.showDevTools(flavor);
  bool get useEmulators => AppFeatureFlags.useEmulators(flavor);
  bool get hasFirebase => AppEnv.hasFirebase;
  String get functionsBaseUrl => AppEndpoints.functionsBaseUrl(flavor);

  @override
  bool operator ==(Object other) =>
      other is AppConfig && other.flavor == flavor;

  @override
  int get hashCode => flavor.hashCode;

  @override
  String toString() => 'AppConfig(flavor: ${flavor.name})';
}
