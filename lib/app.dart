import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemChrome;
import 'package:subdock/catalog/service_catalog.dart';
import 'package:subdock/data/filter_store.dart';
import 'package:subdock/data/item_repository.dart';
import 'package:subdock/data/settings_store.dart';
import 'package:subdock/data/currency_store.dart';
import 'package:subdock/domain/currency_picks.dart';
import 'package:subdock/data/locale_store.dart';
import 'package:subdock/data/theme_store.dart';
import 'package:subdock/domain/category_book.dart';
import 'package:subdock/i18n.dart';
import 'package:subdock/domain/instalments.dart';
import 'package:subdock/domain/item_actions.dart';
import 'package:subdock/domain/local_date.dart';
import 'package:subdock/domain/model.dart';
import 'package:subdock/domain/notification_planner.dart';
import 'package:subdock/domain/reminders.dart';
import 'package:subdock/domain/upcoming_filter.dart';
import 'package:subdock/data/backup_store.dart';
import 'package:subdock/data/cloud_store.dart';
import 'package:subdock/domain/backup.dart';
import 'package:subdock/platform/backup_files.dart';
import 'package:subdock/platform/cloud_backup.dart';
import 'package:subdock/platform/notification_scheduler.dart';
import 'package:subdock/ui/app_shell.dart';
import 'package:subdock/ui/calendar_presenter.dart';
import 'package:subdock/ui/filter_presenter.dart';
import 'package:subdock/ui/item_presenter.dart';
import 'package:subdock/ui/manage_presenter.dart';
import 'package:subdock/ui/reminder_timeline.dart';
import 'package:subdock/ui/backup_presenter.dart';
import 'package:subdock/ui/csv_export.dart';
import 'package:subdock/ui/money_format.dart';
import 'package:subdock/ui/screens/add_item_screen.dart';
import 'package:subdock/ui/screens/history_screen.dart';
import 'package:subdock/ui/screens/item_detail_screen.dart';
import 'package:subdock/ui/money_presenter.dart';
import 'package:subdock/ui/savings_presenter.dart';
import 'package:subdock/ui/services_presenter.dart';
import 'package:subdock/ui/screens/money_screen.dart';
import 'package:subdock/ui/screens/savings_screen.dart';
import 'package:subdock/ui/screens/services_screen.dart';
import 'package:subdock/ui/screens/sources_screen.dart';
import 'package:subdock/ui/screens/onboarding/onboarding_screen.dart';
import 'package:subdock/ui/screens/reminder_rules_screen.dart';
import 'package:subdock/ui/screens/reminders_screen.dart';
import 'package:subdock/ui/screens/about_screen.dart';
import 'package:subdock/ui/screens/backup_screen.dart';
import 'package:subdock/ui/schedule_presenter.dart';
import 'package:subdock/ui/screens/schedule_screen.dart';
import 'package:subdock/ui/screens/settings_screen.dart';
import 'package:subdock/ui/screens/upcoming_screen.dart';
import 'package:subdock/ui/theme.dart';
import 'package:subdock/ui/upcoming_presenter.dart';
import 'package:subdock/ui/widgets/currency_picker.dart';
import 'package:subdock/ui/widgets/cancel_ask.dart';
import 'package:subdock/ui/widgets/delete_ask.dart';
import 'package:subdock/ui/widgets/language_sheet.dart';
import 'package:subdock/ui/widgets/restore_ask.dart';
import 'package:subdock/ui/widgets/filter_sheet.dart';
import 'package:subdock/ui/widgets/glass.dart';
import 'package:subdock/ui/widgets/item_row.dart';
import 'package:subdock/ui/widgets/notification_ask.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SubdockApp extends StatefulWidget {
  final ItemRepository repository;
  final SettingsStore settings;
  final FilterStore filters;
  final ThemeStore themes;
  final LocaleStore locales;
  final CurrencyStore currencies;
  final NotificationScheduler scheduler;
  final ServiceCatalog catalog;
  final BackupStore backups;
  final BackupFiles files;
  final CloudBackup cloud;
  final CloudStore clouds;

  const SubdockApp({
    super.key,
    required this.repository,
    required this.settings,
    required this.filters,
    required this.themes,
    required this.locales,
    required this.currencies,
    required this.scheduler,
    required this.catalog,
    required this.backups,
    required this.files,
    required this.cloud,
    required this.clouds,
  });

  @override
  State<SubdockApp> createState() => _SubdockAppState();
}

/// Owns which variant the app is painted in.
///
/// Above [MaterialApp] rather than inside it, and that placement is the whole
/// mechanism: [SubdockTheme] publishes the palette through an inherited
/// widget, and an inherited widget only reaches a pushed route if it sits
/// above the Navigator. Put this below and a screen the user has already
/// opened keeps the old colours until it happens to rebuild for some other
/// reason.
class _SubdockAppState extends State<SubdockApp> with WidgetsBindingObserver {
  ThemeChoice _choice = ThemeChoice.system;

  /// Null until the stored answer comes back, and null again if there is none.
  ///
  /// Kept nullable rather than seeded with a default, because "we have not
  /// asked yet" and "they chose English" are different facts and onboarding
  /// needs to tell them apart. [_locale] below is what the interface actually
  /// reads, and it falls back to the phone's language while the question is
  /// still open.
  AppLocale? _chosenLocale;
  CurrencyPicks? _chosenCurrency;

  /// Read from the platform dispatcher, not from `MediaQuery`. This state sits
  /// above [MaterialApp] and so has no MediaQuery to ask; the dispatcher is
  /// the same value the MediaQuery would be built from.
  Brightness _systemBrightness =
      WidgetsBinding.instance.platformDispatcher.platformBrightness;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadChoice());
  }

  /// The language in force: what the user picked, or the phone's if they have
  /// not been asked yet, or English if the phone speaks neither.
  ///
  /// Following the phone before the question is answered is not the same as
  /// answering it. Onboarding shows the guess as the selected tile, and the
  /// user either confirms it with the button they were pressing anyway or
  /// moves it. What must not happen is the *question itself* arriving in a
  /// language the reader does not have.
  AppLocale get _locale =>
      _chosenLocale ??
      AppLocale.forDevice(
        WidgetsBinding.instance.platformDispatcher.locale.languageCode,
      ) ??
      AppLocale.en;

  /// The same shape for money, seeded off the phone's region.
  CurrencyPicks get _currency =>
      _chosenCurrency ??
      CurrencyStore.suggestFor(
        WidgetsBinding.instance.platformDispatcher.locale.countryCode,
      );

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The phone went dark, or came back. Only [ThemeChoice.system] cares, but
  /// the value is stored either way so that switching back to System later
  /// does not need a second trip to the dispatcher.
  @override
  void didChangePlatformBrightness() {
    final next = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    if (next == _systemBrightness) return;
    setState(() => _systemBrightness = next);
  }

  Future<void> _loadChoice() async {
    final theme = await widget.themes.read();
    final locale = await widget.locales.read();
    final currency = await widget.currencies.read();
    if (!mounted) return;
    setState(() {
      _choice = theme;
      _chosenLocale = locale;
      _chosenCurrency = currency;
    });
  }

  void _setChoice(ThemeChoice choice) {
    if (choice == _choice) return;
    setState(() => _choice = choice);
    unawaited(widget.themes.save(choice));
  }

  void _setLocale(AppLocale locale) {
    if (locale == _chosenLocale) return;
    setState(() => _chosenLocale = locale);
    unawaited(widget.locales.save(locale));
  }

  void _setCurrency(CurrencyPicks picks) {
    if (picks == _chosenCurrency) return;
    setState(() => _chosenCurrency = picks);
    unawaited(widget.currencies.save(picks));
  }

  SubdockPalette get _palette => switch (_choice) {
    ThemeChoice.light => SubdockPalette.light,
    ThemeChoice.dark => SubdockPalette.dark,
    ThemeChoice.system =>
      _systemBrightness == Brightness.dark
          ? SubdockPalette.dark
          : SubdockPalette.light,
  };

  @override
  Widget build(BuildContext context) {
    final palette = _palette;

    // Pushed rather than declared through an AnnotatedRegion: the status bar
    // has to follow the palette on every screen, and the app has no single
    // widget every screen is wrapped in below the Navigator.
    SystemChrome.setSystemUIOverlayStyle(subdockOverlayStyle(palette));

    final currency = _currency;

    return SubdockTheme(
      palette: palette,
      locale: _locale,
      currency: currency.base,
      currencies: currency.codes,
      child: MaterialApp(
        title: 'SubShield',
        debugShowCheckedModeBanner: false,
        theme: buildSubdockTheme(palette),
        home: HomePage(
          backups: widget.backups,
          files: widget.files,
          cloud: widget.cloud,
          clouds: widget.clouds,
          repository: widget.repository,
          settings: widget.settings,
          filters: widget.filters,
          scheduler: widget.scheduler,
          catalog: widget.catalog,
          themeChoice: _choice,
          onThemeChoice: _setChoice,
          locale: _locale,
          onLocale: _setLocale,
          currency: currency,
          onCurrency: _setCurrency,
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final ItemRepository repository;
  final SettingsStore settings;
  final FilterStore filters;
  final NotificationScheduler scheduler;
  final ServiceCatalog catalog;
  final BackupStore backups;
  final BackupFiles files;
  final CloudBackup cloud;
  final CloudStore clouds;

  /// Which Glass variant is painted, and how to change it. Owned by
  /// [SubdockApp] rather than here, because the widget that publishes the
  /// palette has to sit above the Navigator and this one sits below it.
  final ThemeChoice themeChoice;
  final ValueChanged<ThemeChoice>? onThemeChoice;

  /// The language and the currency, owned by [SubdockApp] for the reason the
  /// palette is: all three are published above the Navigator.
  final AppLocale locale;
  final ValueChanged<AppLocale>? onLocale;
  final CurrencyPicks currency;
  final ValueChanged<CurrencyPicks>? onCurrency;

  // ignore: prefer_const_constructors_in_immutables
  HomePage({
    super.key,
    required this.repository,
    required this.settings,
    required this.filters,
    required this.scheduler,
    required this.catalog,
    required this.backups,
    required this.files,
    required this.cloud,
    required this.clouds,
    this.themeChoice = ThemeChoice.system,
    this.onThemeChoice,
    this.locale = AppLocale.en,
    this.onLocale,
    required this.currency,
    this.onCurrency,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  ShellTab _tab = ShellTab.upcoming;

  List<TrackedItem> _items = const [];

  /// The user's shelves, read from storage like everything else.
  ///
  /// Seeded with the shipped list so the first frame has labels rather than
  /// blanks; the stream replaces it as soon as the read comes back, and every
  /// screen that needs a shelf is handed this rather than reaching for the
  /// defaults itself.
  CategoryBook _categories = CategoryBook.shipped;

  List<HandledEvent> _history = const [];
  List<PaymentSource> _sources = const [];
  AppSettings _settings = const AppSettings();
  NotificationPlan _plan = const NotificationPlan(alerts: [], dropped: []);

  /// Which span the Spending screen is on. Held here rather than in the screen
  /// so it survives the rebuild every data change causes.
  MoneySpan _span = MoneySpan.month;

  /// Which month of the chart the Spending screen is showing, 1 to 12. Null
  /// until the user taps a column, which is how the screen keeps following the
  /// calendar for anyone who never touches it: a session left open past
  /// midnight on the 31st opens on the new month rather than on the old one.
  int? _monthShowing;

  /// What Upcoming is narrowed to. Held here for the same reason as [_span],
  /// and written to storage as well, so it also survives the app being killed.
  UpcomingFilter _filter = UpcomingFilter.none;

  /// Which layout Upcoming is drawing, and what the calendar is pointed at.
  ///
  /// Here rather than in the screen for the same reason as [_span]: every data
  /// change rebuilds the screen, and a month the user paged to has to survive
  /// that. Not written to storage -- unlike the filter, none of this hides
  /// anything, so arriving back on today's month costs nothing.
  UpcomingMode _upcomingMode = UpcomingMode.list;

  /// The month the grid is showing, as `(year, month)`. Null follows the
  /// calendar, the same way [_monthShowing] does.
  (int, int)? _calendarMonth;

  /// The day open under the grid. Null lets [CalendarPresenter] choose, which
  /// is what has to happen after a page: a selection in August is not a day
  /// the September grid can show.
  LocalDate? _calendarDay;

  StreamSubscription<List<PaymentSource>>? _sourceSubscription;
  StreamSubscription<List<TrackedItem>>? _itemSubscription;
  StreamSubscription<List<Category>>? _categorySubscription;
  StreamSubscription<List<HandledEvent>>? _historySubscription;
  StreamSubscription<AppSettings>? _settingsSubscription;
  StreamSubscription<LastBackups>? _lastBackupSubscription;

  bool _loaded = false;
  bool _onboardingDismissed = false;
  bool _notificationsGranted = false;

  /// What About reports about this build.
  ///
  /// Read off the bundle rather than off a constant in the source: a constant
  /// would be a second place the number lives, and the two would disagree the
  /// first time someone bumped `pubspec.yaml` and shipped without touching
  /// Dart.
  ///
  /// Read at startup rather than when the row is tapped, so the tap opens a
  /// screen instead of waiting on a channel first. Dashes until it answers,
  /// and dashes for good on a platform that will not: the rest of that screen
  /// is still worth reading, and a missing version says exactly what it is.
  String _version = '—';
  String _buildNumber = '—';

  /// How the last write to the user's own cloud went.
  ///
  /// Starts as `unsupported` off iOS rather than `idle`. `idle` reads as
  /// `Waiting for a change`, which put an iCloud row on the Android Settings
  /// screen reporting on a thing that does not exist there -- and now that the
  /// row leads somewhere, it would open a page about it.
  late CloudChannel _cloud = CloudChannel(
    kind: widget.cloud.kind,
    result: widget.cloud.isSupported
        ? CloudResult.idle
        : CloudResult.unsupported,
    // True until the startup reconnect answers. Starting the other way round
    // would show a `Last saved: Never` page for one frame to a user who has an
    // account attached and a copy sitting in it.
    needsAccount: widget.cloud.needsAccount,
    account: widget.cloud.account,
  );

  /// True while an upload is in the air, so the screen can say so.
  bool _cloudWriting = false;

  /// Re-reads who the copy belongs to, after anything that could change it.
  void _syncCloudAccount(CloudResult result) {
    if (!mounted) return;
    setState(() {
      _cloud = CloudChannel(
        kind: _cloud.kind,
        result: result,
        needsAccount: widget.cloud.needsAccount,
        account: widget.cloud.account,
        writing: _cloudWriting,
      );
    });
    _backupRevision.value++;
  }

  /// Holds the cloud write back until the edits stop.
  ///
  /// Every keystroke in the note field is a database write and therefore a
  /// stream event. Uploading on each one would spend the user's battery and
  /// their data on thirty copies of a sentence being typed.
  Timer? _cloudDebounce;

  /// Bumped whenever anything the two backup screens read has changed.
  ///
  /// They need it because they are pushed routes, and a pushed route builds
  /// its page exactly once and keeps it. Trap 34 wrote this down for colours:
  /// `setState` up here rebuilds the shell, and the widget sitting inside an
  /// already-built route is handed back untouched. The only way in is a
  /// subscription the pushed widget makes itself, which is what
  /// [ValueListenableBuilder] is.
  ///
  /// Without it the Drive page still read `Connect a Google account` after the
  /// user had connected one, and only told the truth once they went back and
  /// opened it again.
  final ValueNotifier<int> _backupRevision = ValueNotifier(0);

  /// When a backup last actually left the device, or null if never.
  LastBackups _lastBackupOn = LastBackups.none;

  /// Null until the first read, and null for good on any platform that does
  /// not gate exact alarms behind their own permission.
  bool? _exactTiming;

  /// The identifiers currently on the device. Re-scheduling means cancelling
  /// and re-adding all of them, which is cheap but not free, so it only runs
  /// when the plan actually differs.
  String _appliedSignature = '';

  /// The item whose provider page the user was just sent to, if they have not
  /// come back yet.
  ///
  /// This is the app's one chance to turn a guessed date into a confirmed one:
  /// the user has just read the real renewal date off the provider's own page,
  /// and thirty seconds later they will not remember it. Everything else the
  /// app knows about dates is what someone typed from memory.
  String? _openedProviderPageFor;

  /// How many items the user has saved this run, and where they last declined
  /// the notification prompt.
  ///
  /// The prompt fires on the first save and then not again until two more items
  /// have gone in. iOS asks the system question exactly once — a decline there
  /// is permanent — so the app's own sheet has to be shown at the moment the
  /// answer is most likely to be yes, and never so often that it trains the
  /// user to dismiss it.
  int _saves = 0;
  int? _declinedAtSave;

  /// Items already asked about after such a trip. Held for this run only, and
  /// deliberately not persisted: the rule is "do not ask twice in a row", not
  /// "never ask again", and a stored flag would silently close the door on a
  /// user who dismissed the prompt with their thumb on the way past.
  final Set<String> _askedRenewal = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Subscribed here rather than through a StreamBuilder because re-planning
    // notifications is a side effect, and a side effect inside build() runs on
    // every rebuild, including ones caused by switching tabs.
    // Ahead of the items, because the plan an item change triggers reads a
    // shelf's nag policy. A first frame planned against the shipped defaults
    // would re-plan a moment later anyway; this way it usually does not have
    // to.
    _categorySubscription = widget.repository.observeCategories().listen((
      categories,
    ) {
      if (!mounted) return;
      setState(() => _categories = CategoryBook(categories));
      _replan();
      _scheduleCloudBackup();
    });

    _itemSubscription = widget.repository.observeAll().listen((items) {
      if (!mounted) return;
      setState(() {
        _items = items;
        _loaded = true;
      });
      _replan();
      unawaited(_sweepLapsed());
      _scheduleCloudBackup();
    });

    _historySubscription = widget.repository
        .observeHistorySince(LocalDate.today().minusDays(365))
        .listen((events) {
          if (!mounted) return;
          setState(() => _history = events);
        });

    _sourceSubscription = widget.repository.observeSources().listen((sources) {
      if (!mounted) return;
      setState(() => _sources = sources);
      // Deleting a source in Settings must not leave Upcoming filtered by an
      // id nothing can match. Done here rather than at the read, because the
      // read can land before the sources do -- pruning against a list that has
      // not arrived yet would throw away a filter that was perfectly valid.
      _setFilter(_filter.prunedTo({for (final source in sources) source.id}));
    });

    _settingsSubscription = widget.settings.observe().listen((settings) {
      if (!mounted) return;
      setState(() => _settings = settings);
    });

    _lastBackupSubscription = widget.backups.observeLastSaved().listen((on) {
      if (!mounted) return;
      setState(() => _lastBackupOn = on);
      _backupRevision.value++;
    });

    unawaited(_refreshPermission());
    unawaited(_restoreFilter());
    unawaited(_readVersion());
    unawaited(_resumeCloud());
  }

  /// Picks up an account the user attached in an earlier run.
  ///
  /// Reads one row out of this app's own database and reaches nothing else.
  /// It used to ask the plugin instead, which looked harmless and was not: the
  /// Android implementation of its "lightweight" sign-in makes a second call,
  /// whenever the first finds no already-authorized account, that opens the
  /// one-tap sheet over any Google account on the phone. So opening Subdock
  /// asked people who had never wanted cloud backup to sign in to Google, in
  /// an app whose first promise is that it needs no account.
  ///
  /// Google is now reached from exactly two places: the button the user
  /// pressed, and a silent token request when there is something to upload.
  Future<void> _resumeCloud() async {
    if (!widget.cloud.isSupported) return;
    widget.cloud.resume(await widget.clouds.read());
    _syncCloudAccount(CloudResult.idle);
  }

  Future<void> _readVersion() async {
    final PackageInfo info;
    try {
      info = await PackageInfo.fromPlatform();
    } on Exception {
      return;
    }
    if (!mounted) return;
    setState(() {
      _version = info.version;
      _buildNumber = info.buildNumber;
    });
  }

  void _openAbout() =>
      _push(AboutScreen(version: _version, buildNumber: _buildNumber));

  /// Puts back the filter the last session left on Upcoming.
  ///
  /// Skipped if the user has already touched the sheet -- the read is one
  /// round trip to sqlite and they cannot realistically win the race, but
  /// losing it would mean the app overwriting a tap they just made.
  Future<void> _restoreFilter() async {
    final stored = await widget.filters.read();
    if (!mounted || stored.isEmpty || _filter.isNotEmpty) return;
    setState(() => _filter = stored);
  }

  /// The one way the filter changes, so it can never be written to the screen
  /// without also being written down.
  void _setFilter(UpcomingFilter next) {
    if (next == _filter) return;
    setState(() => _filter = next);
    unawaited(widget.filters.save(next));
  }

  /// The chips the sheet offers, rebuilt from the current data every time it
  /// opens. A shelf the user emptied yesterday should not still have a chip.
  FilterOptions get _filterOptions =>
      FilterPresenter.options(_items, _categories, sources: _sources);

  void _openFilter() {
    unawaited(
      FilterSheet.show(
        context,
        filter: _filter,
        options: _filterOptions,
        // Counted over items rather than read off the view, so the number on
        // the button is the same one the summary line will show.
        countFor: (filter) => filter.apply(_items, LocalDate.today()).length,
        onChanged: _setFilter,
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _itemSubscription?.cancel();
    _categorySubscription?.cancel();
    _sourceSubscription?.cancel();
    _historySubscription?.cancel();
    _settingsSubscription?.cancel();
    _lastBackupSubscription?.cancel();
    _backupRevision.dispose();
    _cloudDebounce?.cancel();
    super.dispose();
  }

  /// Catches the user coming back from a provider's billing page.
  ///
  /// [launchUrl] returns the moment iOS accepts the hand-off, not when the
  /// user returns, so the trip has to be noticed here instead.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Leaving the app is when the user has stopped editing, and it is the last
    // moment the process is reliably alive. A pending cloud write goes now
    // rather than waiting out a timer that may never fire.
    if (state == AppLifecycleState.paused && _cloudDebounce?.isActive == true) {
      unawaited(_runCloudBackup());
    }
    if (state != AppLifecycleState.resumed) return;

    // Both of these are stale by the time the app comes back, and neither
    // arrives through a stream. The clock has moved, and the two Android
    // permissions are granted on a system settings screen the app cannot
    // observe -- `requestExactAlarmsPermission` only opens it, and the answer
    // exists nowhere until someone asks again.
    _replan();
    unawaited(_sweepLapsed());
    unawaited(_refreshPermission());

    final itemId = _openedProviderPageFor;
    _openedProviderPageFor = null;
    if (itemId == null) return;

    final item = _items.where((i) => i.id == itemId).firstOrNull;
    if (item == null) return;
    if (!_askedRenewal.add(item.id)) return;

    _offerRenewalDate(item);
  }

  Future<void> _refreshPermission() async {
    final granted = await widget.scheduler.hasPermission();
    // Read even when permission is off, so the reminders screen has the answer
    // ready the moment the user grants it.
    final exact = await widget.scheduler.hasExactTiming();
    if (mounted) {
      setState(() {
        _notificationsGranted = granted;
        _exactTiming = exact;
      });
    }
  }

  /// Queues a cloud write for once the edits have stopped.
  ///
  /// Fired from the streams carrying the user's own rows, and deliberately not
  /// from the settings stream: [BackupStore.markSaved] writes a settings row,
  /// so listening there would have every upload schedule the next one.
  void _scheduleCloudBackup() {
    // Nothing to write to until an account is attached. Queuing anyway would
    // wake a timer every edit for a channel that answers `disconnected` to
    // everything, and would flip the Settings row from an untouched offer to
    // something that looks like a fault.
    if (!widget.cloud.isSupported || widget.cloud.needsAccount) return;
    _cloudDebounce?.cancel();
    _cloudDebounce = Timer(_cloudDelay, () => unawaited(_runCloudBackup()));
  }

  /// Long enough to swallow a form being filled in, short enough that closing
  /// the app a minute later still leaves a copy behind. Backgrounding flushes
  /// it early, which is the case that actually matters: leaving the app is
  /// exactly when the user stops making changes.
  static const Duration _cloudDelay = Duration(seconds: 12);

  Future<void> _runCloudBackup() async {
    _cloudDebounce?.cancel();
    _cloudDebounce = null;
    if (!widget.cloud.isSupported || widget.cloud.needsAccount || !_loaded) {
      return;
    }

    _cloudWriting = true;
    _syncCloudAccount(_cloud.result);

    final at = DateTime.now();
    final backup = await widget.backups.read(clock: at);
    final result = await widget.cloud.save(BackupCodec.encode(backup));
    _cloudWriting = false;

    // Only a write that landed counts as a backup. Recording one for a failed
    // upload would put a date under `Last backup` and take the warning off the
    // screen, for a file that is not there.
    //
    // Stamped against the cloud channel, and the argument is not optional in
    // spirit: leaving it off takes [BackupChannel.file], which puts today's
    // date beside `File` for a file the user never exported, and leaves
    // `Last copy` on the iCloud screen reading `Never` under a status that
    // says `Saved`.
    if (result.state == CloudState.saved) {
      await widget.backups.markSaved(at, BackupChannel.cloud);
    }
    // Through the setter rather than assigning the result on its own: a write
    // that comes back `signedOut` is often an account that has been revoked,
    // and the page has to stop naming it.
    _syncCloudAccount(result);
  }

  /// The two answers onboarding asked for, changeable afterwards.
  ///
  /// Sheets rather than pushed screens, and both land back on Settings with
  /// the row already showing the new answer. Neither rewrites anything: an
  /// amount keeps the currency it was entered in and only the combined totals
  /// move, and the language is a property of the reader rather than of the
  /// list.
  Future<void> _pickCurrency() =>
      CurrencyPicksSheet.show(context, widget.currency, (picks) {
        widget.onCurrency?.call(picks);
      });

  Future<void> _pickLanguage() async {
    final picked = await LanguageSheet.show(context, widget.locale);
    if (picked != null) widget.onLocale?.call(picked);
  }

  /// Recomputes the plan against the clock and puts it on the device.
  ///
  /// The clock is an input, not just the data. An alert set for 08:30 today is
  /// the next one at 08:29 and is history at 08:31, and no database row
  /// changes at that minute -- so this has to run on resume as well as on
  /// every data change, or the app goes on offering a reminder that has
  /// already been and gone. See [NotificationPlanner.plan].
  void _replan() {
    if (!mounted) return;
    setState(() {
      _plan = NotificationPlanner.plan(
        _items,
        _categories,
        LocalDateTime.now(),
      );
    });
    unawaited(_applyPlan());
  }

  /// Closes cancelled plans whose paid-up period has now run out.
  ///
  /// Nothing else can. [ItemState.cancelledStillActive] names a window that
  /// ends on a date, and a date going by writes no row -- exactly the shape of
  /// the stale-plan problem [_replan] exists for, which is why this runs in
  /// the same two places: on the item stream, and on resume. Left undone, a
  /// cancelled subscription sat on Upcoming for good and the Money chart drew
  /// a charge for it in every month after the one it was actually paid up to.
  ///
  /// A write rather than a predicate read at display time, unlike the trial
  /// flag it otherwise resembles. The state is a column: it goes into the CSV
  /// export and into the backup file, and neither of those carries today's
  /// date to work it out from again.
  ///
  /// The write feeds the item stream, which calls this again -- and the second
  /// pass finds nothing to close and writes nothing, so it stops there.
  Future<void> _sweepLapsed() async {
    final today = LocalDate.today();
    final closed = [
      for (final item in _items) ?ItemActions.lapsed(item, today),
    ];
    if (closed.isEmpty) return;

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final item in closed) {
      await widget.repository.upsert(item, now);
    }
  }

  Future<void> _applyPlan() async {
    final signature = _plan.alerts.map((a) => a.identifier).join('|');
    if (signature == _appliedSignature) return;

    // Do not schedule against a permission the user has not granted: the
    // plugin would accept the calls and silently drop every one of them.
    if (!await widget.scheduler.hasPermission()) return;

    await widget.scheduler.apply(_plan);
    _appliedSignature = signature;
  }

  /// Shown once, on a database that has never held anything.
  ///
  /// Keyed off "no items and not dismissed" rather than a stored flag: a user
  /// who deletes everything is back to knowing nothing about the app, and a
  /// flag would deny them the explanation.
  bool get _showOnboarding =>
      _loaded && _items.isEmpty && !_onboardingDismissed;

  @override
  Widget build(BuildContext context) {
    SubdockTheme.watch(context);

    // Nothing at all until the first list arrives, and that blank frame is the
    // point rather than a gap to be filled. `_showOnboarding` cannot answer
    // before the items do, so the other branch used to run: a brand new user
    // was shown an empty Upcoming, tab bar and all, and onboarding only
    // replaced it once the stream had ticked. The very first thing the app
    // ever said was "you have nothing", from a screen that is only meant to be
    // reached after the explanation.
    //
    // The gradient stays, so what shows is the app's own ground rather than a
    // grey hole, and so nothing moves when onboarding lands on top of it. It
    // is one frame off a local SQLite read; a spinner here would be a spinner
    // nobody has time to see and would make an instant read look slow.
    if (!_loaded) {
      return GlassBackground(
        child: Scaffold(backgroundColor: const Color(0x00000000)),
      );
    }

    if (_showOnboarding) {
      // The gradient, not the flat mid-tone. Onboarding is the first thing the
      // user sees and it is where the look has to land; `canvas` here painted
      // the whole screen the colour that is only meant to stand in where a
      // gradient cannot go.
      return GlassBackground(
        child: Scaffold(
          backgroundColor: const Color(0x00000000),
          body: SafeArea(
            child: OnboardingScreen(
              picks: widget.currency,
              locale: widget.locale,
              onCurrency: (picks) => widget.onCurrency?.call(picks),
              onLocale: (locale) => widget.onLocale?.call(locale),
              onStart: () => setState(() => _onboardingDismissed = true),
            ),
          ),
        ),
      );
    }

    return AppShell(
      current: _tab,
      onSelect: (tab) => setState(() => _tab = tab),
      onAdd: _openAdd,
      child: _screenFor(LocalDate.today()),
    );
  }

  Widget _screenFor(LocalDate today) {
    switch (_tab) {
      case ShellTab.upcoming:
        final upcoming = UpcomingPresenter.build(
          _items,
          today,
          sources: _sourcesById,
          filter: _filter,
        );
        return UpcomingScreen(
          view: upcoming,
          mode: _upcomingMode,
          onMode: (mode) => setState(() => _upcomingMode = mode),
          calendar: _upcomingMode == UpcomingMode.calendar
              ? CalendarPresenter.build(
                  _items,
                  today,
                  year: _calendarMonth?.$1,
                  month: _calendarMonth?.$2,
                  selected: _calendarDay,
                  sources: _sourcesById,
                  filter: _filter,
                )
              : null,
          // Paging drops the selected day rather than carrying it across.
          // Keeping it would leave the list under the grid reporting on a date
          // that is not in the grid, which is the one thing this pairing must
          // never do.
          onMonth: (month) => setState(() {
            _calendarMonth = month;
            _calendarDay = null;
          }),
          onSelectDay: (day) => setState(() => _calendarDay = day),
          trialOnly: _filter.trialOnly,
          onToggleTrial: () =>
              _setFilter(_filter.withTrialOnly(!_filter.trialOnly)),
          filterSummary: _filter.isEmpty
              ? null
              : FilterPresenter.summary(
                  _filter,
                  _filterOptions,
                  shown: upcoming.shown,
                  total: upcoming.total,
                ),
          onOpenFilter: _openFilter,
          onClearFilter: () => _setFilter(UpcomingFilter.none),
          banner: _notificationsGranted
              ? null
              : AlertBanner(
                  title: S.t.notificationsOffTitle,
                  body: S.t.notificationsOffBody,
                  actionLabel: S.t.turnOn,
                  onAction: _requestNotifications,
                ),
          onAdd: _openAdd,
          onOpen: _openEntry,
          onOpenServices: _openServices,
        );

      case ShellTab.money:
        final savings = _savings(today);
        return MoneyScreen(
          view: MoneyPresenter.build(
            items: _items,
            categories: _categories,
            today: today,
            span: _span,
            month: _monthShowing,
          ),
          onSpan: (span) => setState(() => _span = span),
          onMonth: (month) => setState(() => _monthShowing = month),
          // The teaser only appears when there is something behind it. A card
          // saying "cut 0 ₫ a year" is worse than no card: it teaches the user
          // that the savings screen has nothing on it.
          savings: savings.hasYearly
              ? SavingsTeaser(
                  headline: S.t.cutAYear(savings.total),
                  line: S.t.plansCostLessYearly(savings.yearly.length),
                )
              : null,
          onOpenSavings: () => setState(() => _tab = ShellTab.savings),
          onOpenHistory: _openHistory,
        );

      case ShellTab.savings:
        return SavingsScreen(
          view: _savings(today),
          monthlyCount: SavingsPresenter.monthlyCount(
            _items,
            _categories,
            today,
          ),
          onChoose: _setYearlyChoice,
          onUnskip: () => unawaited(widget.repository.clearSkippedYearly()),
          onOpenItem: _openItemById,
          onOpenCancel: _openCancelPage,
          onRemove: _deleteById,
        );

      case ShellTab.settings:
        return SettingsScreen(
          // Surfaced, never buried: iOS drops the furthest-out pending
          // notifications silently, and the user has no other way to find out
          // that a reminder they are relying on was never scheduled.
          droppedReminders: _plan.dropped
              .map((alert) => alert.itemName)
              .toSet()
              .toList(),
          servicesLine: _servicesLine,
          sourcesLine: _sources.isEmpty ? S.t.none : '${_sources.length}',
          backup: BackupPresenter.build(
            items: _items,
            saved: _lastBackupOn,
            device: _deviceBackup,
            cloud: _cloud,
          ),
          onOpenServices: _openServices,
          onOpenSources: _openSources,
          onOpenReminders: _openReminderRules,
          onOpenSchedule: _openSchedule,
          scheduleLine: '${_plan.alerts.length}/${NotificationPlanner.budget}',
          onOpenHistory: _openHistory,
          // Still wired: the warning banner at the top of Settings offers an
          // export, and someone told their list has never been copied
          // anywhere should not have to find the right screen first.
          onExport: () => unawaited(_exportBackup()),
          onOpenCloudBackup: _openCloudBackup,
          onOpenFileBackup: _openFileBackup,
          themeChoice: widget.themeChoice,
          onThemeChoice: widget.onThemeChoice,
          currencyLabel: widget.currency.codes.join(' · '),
          languageLabel: widget.locale.label,
          onOpenCurrency: _pickCurrency,
          onOpenLanguage: _pickLanguage,
          onAbout: _openAbout,
        );
    }
  }

  Map<String, PaymentSource> get _sourcesById => {
    for (final source in _sources) source.id: source,
  };

  /// Which source a new item starts on.
  ///
  /// The stored preference when it still names a source that exists, and the
  /// commonest one otherwise. Checked here rather than cleaned up on delete
  /// because there is no moment where cleaning up is guaranteed to run: a
  /// source can go while this screen is not the one on top, and a dangling id
  /// would preselect a chip that is not there.
  String? get _defaultSourceId {
    final chosen = _settings.defaultSourceId;
    if (chosen != null && _sources.any((s) => s.id == chosen)) return chosen;
    return _mostUsedSourceId;
  }

  /// The source most of the user's items already point at.
  ///
  /// The fallback, not the answer. It is a good guess and an unstateable one:
  /// someone who has just switched cards cannot say so, because the old card
  /// goes on winning the count until enough items have moved.
  String? get _mostUsedSourceId {
    final counts = <String, int>{};
    for (final item in _items) {
      final id = item.paymentSourceId;
      if (id != null) counts.update(id, (n) => n + 1, ifAbsent: () => 1);
    }
    if (counts.isEmpty) return null;
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  String get _servicesLine {
    final live = _items.where((i) => i.state != ItemState.inactive).length;
    final off = _items.where((i) => i.paused).length;
    return off == 0 ? '$live' : '$live · $off off';
  }

  SavingsView _savings(LocalDate today) => SavingsPresenter.build(
    items: _items,
    catalog: widget.catalog,
    categories: _categories,
    today: today,
    defaultLeadDays: _settings.defaultLeadDays,
  );

  Future<void> _requestNotifications() async {
    await widget.scheduler.requestPermission();
    await _refreshPermission();
    // The plan was computed while permission was still missing, so nothing was
    // scheduled. Force a re-apply rather than waiting for the next data change.
    _appliedSignature = '';
    await _applyPlan();
  }

  void _openEntry(UpcomingEntry entry) {
    final item = _items.where((i) => i.id == entry.id).firstOrNull;
    if (item != null) _openItem(item);
  }

  /// A pushed route that keeps up with the item it is about.
  ///
  /// A route's page is built once and kept, so a screen handed a
  /// [TrackedItem] at push time holds that one snapshot for as long as it is
  /// open. On a screen of switches that write to the database, that is not a
  /// stale label but a broken control: the reminders screen showed every
  /// switch flip straight back, and -- worse -- its callback recomputed the
  /// ladder from the snapshot, so turning on a second rung silently dropped
  /// the first. The write was going through the whole time; only the item the
  /// screen was reasoning about was frozen.
  ///
  /// `_openServices` already carried this stream for exactly this reason. This
  /// is the same fix with a name on it, so the next screen that needs it does
  /// not have to rediscover why.
  ///
  /// Falls back to [seed] when the id is no longer in the list. Deleting pops
  /// the route, but the list loses the row first, and a lookup with nothing to
  /// find would take the frame down in between.
  Widget _liveItem(TrackedItem seed, Widget Function(TrackedItem item) build) {
    return StreamBuilder<List<TrackedItem>>(
      initialData: _items,
      stream: widget.repository.observeAll(),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <TrackedItem>[];
        return build(items.where((i) => i.id == seed.id).firstOrNull ?? seed);
      },
    );
  }

  void _openItem(TrackedItem seed) => _push(_liveItem(seed, _detailScreen));

  Widget _detailScreen(TrackedItem item) {
    final held = _plan.alerts.where((a) => a.itemId == item.id).length;
    final category = _categories[item.categoryId];
    // Built from the plan, so it shows what is actually pending rather than
    // what the ladder would imply. A snooze, a nag and a dropped alert are all
    // invisible to `item.leadDays` and all visible here.
    final timeline = ReminderTimelinePresenter.of(
      item: item,
      category: category,
      alerts: _plan.alerts,
      dropped: _plan.dropped,
      today: LocalDate.today(),
    );

    return ItemDetailScreen(
      item: item,
      category: category,
      today: LocalDate.today(),
      history: _history.where((e) => e.itemId == item.id).toList(),
      scheduledCount: held,
      timeline: timeline,
      onEdit: () => _openEdit(item),
      onMarkPaid: () => _markPaid(item),
      onSnooze: () => _snooze(item, 3),
      onDelete: () => _delete(item),
      onStop: () => _stop(item),
      // Matched by name at display time, not stored on the item. The
      // catalogue grows between releases, so an item added before its
      // service had a price picks one up on the next update.
      catalogEntry: widget.catalog.matchByName(item.name),
      source: _sourcesById[item.paymentSourceId],
      onOpenManage: (action) => _openManage(item, action),
      onEditReminders: () => _push(_liveItem(item, _remindersScreen)),
    );
  }

  Widget _remindersScreen(TrackedItem item) {
    return RemindersScreen(
      item: item,
      today: LocalDate.today(),
      heldSlots: _plan.alerts.where((a) => a.itemId == item.id).length,
      droppedElsewhere: _plan.dropped.where((a) => a.itemId != item.id).length,
      onToggleLead: (lead, on) => _toggleLead(item, lead, on),
    );
  }

  void _openAdd() {
    _pushForm(
      AddItemScreen(
        catalog: widget.catalog,
        categories: _categories,
        today: LocalDate.today(),
        onCancel: () => Navigator.of(context).maybePop(),
        onSave: _saveDraft,
        onPickDate: _pickDate,
        sources: _sources,
        onCreateSource: _createSource,
        onOpenLink: _openLink,
        defaultSourceId: _defaultSourceId,
        defaultLeadDays: _settings.defaultLeadDays,
      ),
    );
  }

  /// Opens the same form on an item that already exists.
  void _openEdit(TrackedItem item) {
    _pushForm(
      AddItemScreen(
        catalog: widget.catalog,
        categories: _categories,
        today: LocalDate.today(),
        initial: DraftItem.of(item, _categories),
        onCancel: () => Navigator.of(context).maybePop(),
        onSave: (draft) => _saveEdit(item, draft),
        onPickDate: _pickDate,
        sources: _sources,
        onCreateSource: _createSource,
        onOpenLink: _openLink,
      ),
    );
  }

  /// Writes the edit and puts the user back on the item's own screen.
  ///
  /// Two routes come off the stack, not one. The detail screen underneath the
  /// editor is a snapshot of the item as it was before the edit, so leaving it
  /// there would show the old price under a message saying the new one was
  /// saved. It is replaced with the same screen built from the new item.
  Future<void> _saveEdit(TrackedItem original, DraftItem draft) async {
    final updated = draft.applyTo(original);
    await widget.repository.upsert(
      updated,
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    if (!mounted) return;

    final navigator = Navigator.of(context);
    navigator.pop();
    if (navigator.canPop()) navigator.pop();
    _openItem(updated);
    _confirm(S.t.savedNamed(updated.name));
  }

  void _openHistory() => _push(
    HistoryScreen(
      currentYear: LocalDate.today().year,
      done: HistoryFromEvents.build(_history, {
        for (final item in _items) item.id: item,
      }, _categories),
    ),
  );

  void _openReminderRules() => _push(
    ReminderRulesScreen(
      settings: _settings,
      pushGranted: _notificationsGranted,
      exactTiming: _exactTiming,
      onEnablePush: _requestNotifications,
      onSendTest: () => unawaited(_sendTestNotification()),
      onToggleLead: (lead, on) =>
          widget.settings.save(_settings.withLead(lead, on)),
      onPickTime: _pickRemindTime,
    ),
  );

  /// The whole plan, as a schedule.
  ///
  /// Its own stream, and the plan computed inside the builder rather than read
  /// from `_plan`. Trap 59: a pushed route keeps the widget it was built with,
  /// so a snapshot taken at push time would go stale the moment anything is
  /// edited from here -- and every row on this screen opens an item. The
  /// planner is a pure function, so recomputing it costs nothing worth saving.
  void _openSchedule() => _push(
    StreamBuilder<List<TrackedItem>>(
      initialData: _items,
      stream: widget.repository.observeAll(),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <TrackedItem>[];
        final today = LocalDate.today();
        return ScheduleScreen(
          view: SchedulePresenter.build(
            items,
            NotificationPlanner.plan(items, _categories, LocalDateTime.now()),
            today,
          ),
          today: today,
          onOpen: _openItemById,
        );
      },
    ),
  );

  /// Which of the two true answers about the device's own backup applies here.
  ///
  /// Read from [defaultTargetPlatform] rather than from `dart:io`, so a test
  /// can put the screen in either platform and check both sentences. Both are
  /// facts the app can stand behind; see [DeviceBackup] for why this is not
  /// the same case as the reminder budget, which prints one number everywhere.
  DeviceBackup get _deviceBackup => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => DeviceBackup.wholeDeviceOnly,
    TargetPlatform.android => DeviceBackup.perAppUnverifiable,
    _ => DeviceBackup.unknown,
  };

  /// Puts one notification on the device so the user can watch it arrive.
  ///
  /// Reports the time and the zone rather than "sent". The user is about to
  /// stare at a phone, and needs to know what they are waiting for and when to
  /// stop waiting; a zone that is not theirs is the answer on a device where
  /// reminders arrive at the wrong hour.
  Future<void> _sendTestNotification() async {
    final TestDelivery sent;
    try {
      sent = await widget.scheduler.sendTest();
    } on Exception catch (error) {
      // The failure worth catching is Android refusing an exact alarm, which
      // throws rather than degrading. Saying so beats a button that looks like
      // it worked.
      if (mounted) _confirm(S.t.couldNotScheduleTest('$error'));
      return;
    }
    if (!mounted) return;

    _confirm(
      sent.exact == false
          ? S.t.testSetInexact('${sent.at}', sent.zone)
          : S.t.testSet('${sent.at}', sent.zone),
    );
  }

  /// The service list. Pushed rather than a tab: it is the answer to "where did
  /// my Netflix go", which is a question asked from Upcoming, and a fifth tab
  /// for it would put a rarely-visited screen in the thumb's way forever.
  void _openServices() => _push(
    // Its own stream rather than the snapshot this route was pushed with. The
    // switch on every row writes to the database, and a pushed route holding a
    // captured list would show the switch flipping straight back.
    StreamBuilder<List<TrackedItem>>(
      initialData: _items,
      stream: widget.repository.observeAll(),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <TrackedItem>[];
        return ServicesScreen(
          groups: ServicesPresenter.groups(
            items,
            _categories,
            LocalDate.today(),
          ),
          onOpen: _openItemById,
          onToggle: (id, on) => unawaited(widget.repository.setPaused(id, !on)),
          onAdd: () {
            Navigator.of(context).maybePop();
            _openAdd();
          },
        );
      },
    ),
  );

  void _openSources() => _push(
    StreamBuilder<List<PaymentSource>>(
      initialData: _sources,
      stream: widget.repository.observeSources(),
      builder: (context, snapshot) {
        final sources = snapshot.data ?? const <PaymentSource>[];
        return SourcesScreen(
          rows: ServicesPresenter.sourceRows(
            sources,
            _items,
            defaultId: _defaultSourceId,
          ),
          onAdd: (name, glyph) => unawaited(_createSource(name, glyph)),
          onRemove: (id) => unawaited(widget.repository.deleteSource(id)),
          onSetDefault: (id) =>
              unawaited(widget.settings.save(_settings.withDefaultSource(id))),
        );
      },
    ),
  );

  /// Creates a source and returns its id so the form that asked can select it.
  ///
  /// The id is the microsecond clock, matching how items are keyed. Two sources
  /// created in the same microsecond would collide; a user tapping "Add source"
  /// twice in one microsecond is not a case worth a uuid dependency.
  /// Attaches a cloud account, from a tap and only from a tap.
  ///
  /// The guard in the middle is the one part of this that must not be dropped.
  /// Whoever opens this screen with an empty list has usually just reinstalled
  /// or changed phone, and that is precisely the person with a copy waiting.
  /// Connecting and writing straight away would overwrite it with the empty
  /// list, in the tap they made to protect themselves, and there is nothing to
  /// undo it with.
  ///
  /// So an empty list looks first. If a copy is up there the restore path
  /// takes over, confirmation sheet and all; declining it writes nothing
  /// either, because the answer to "do you want your old list back" being no
  /// is not the same as "throw it away". The next edit writes normally.
  Future<void> _connectCloud() async {
    final result = await widget.cloud.connect();
    if (!mounted) return;
    _syncCloudAccount(result);

    if (result.state == CloudState.failed) {
      _confirm(S.t.couldNotConnectDrive(result.detail ?? S.t.unknownError));
      return;
    }
    // Backing out of the sheet comes back `disconnected`, which is an answer
    // rather than a fault. Nothing to say about it.
    if (result.state != CloudState.saved) return;

    // Remembered here so the next launch can answer "is this connected" out of
    // the app's own database, without a single call to Google.
    final attached = widget.cloud.account;
    if (attached != null) await widget.clouds.save(attached);

    if (_items.isEmpty) {
      final fetch = await widget.cloud.latest();
      if (!mounted) return;
      if (fetch.state == CloudState.saved) {
        await _importFromCloud();
        return;
      }
    }

    unawaited(_runCloudBackup());
  }

  /// Detaches it. The copy stays where it is, which is what the footnote under
  /// the button says: deleting somebody's backup because they turned a switch
  /// off is not a decision this app gets to make.
  Future<void> _disconnectCloud() async {
    await widget.clouds.clear();
    await widget.cloud.disconnect();
    if (!mounted) return;
    _cloudDebounce?.cancel();
    _syncCloudAccount(const CloudResult(CloudState.disconnected));
  }

  /// The two backup channels, each on its own screen.
  ///
  /// Rebuilt from the live state on every frame of the route rather than
  /// captured when it opens: the status here changes while the screen is up --
  /// a write lands, iCloud comes back -- and a snapshot would go on reporting
  /// what was true when the row was tapped.
  void _openCloudBackup() => _push(
    ValueListenableBuilder<int>(
      valueListenable: _backupRevision,
      builder: (_, _, _) {
        final page = BackupPresenter.cloudPage(
          saved: _lastBackupOn,
          cloud: _cloud,
        );
        if (page == null) return const SizedBox.shrink();
        return BackupScreen(
          page: page,
          onRestore: () => unawaited(_importFromCloud()),
          onConnect: () => unawaited(_connectCloud()),
          onDisconnect: () => unawaited(_disconnectCloud()),
        );
      },
    ),
  );

  void _openFileBackup() => _push(
    ValueListenableBuilder<int>(
      valueListenable: _backupRevision,
      builder: (_, _, _) => BackupScreen(
        page: BackupPresenter.filePage(saved: _lastBackupOn),
        onBackUp: () => unawaited(_exportBackup()),
        onExportCsv: () => unawaited(_exportCsv()),
        onRestore: () => unawaited(_importBackup()),
      ),
    ),
  );

  Future<String?> _createSource(String name, SourceGlyph glyph) async {
    final id = 'src${DateTime.now().microsecondsSinceEpoch}';
    final first = _sources.isEmpty;
    await widget.repository.upsertSource(
      PaymentSource(id: id, name: name, glyph: glyph),
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    // The first one is the answer by elimination, so it is written down rather
    // than left to be inferred. Only the first: a second card added later is
    // an addition, not a replacement, and silently moving every future item
    // onto it would be the app deciding something the user did not say.
    if (first) {
      await widget.settings.save(_settings.withDefaultSource(id));
    }
    return id;
  }

  void _setYearlyChoice(String itemId, YearlyChoice choice) {
    unawaited(widget.repository.setYearlyChoice(itemId, choice));
    if (choice == YearlyChoice.remind) {
      _confirm(S.t.yearlyMentionedInReminder);
    }
  }

  void _openItemById(String id) {
    final item = _items.where((i) => i.id == id).firstOrNull;
    if (item != null) _openItem(item);
  }

  /// Deletes from a list, where the row that was tapped is the only thing
  /// naming what is about to go. Goes through the same ask as the detail
  /// screen: the button that opens it sits under "Cancelled", and a cancelled
  /// service is exactly the one whose recorded payments still matter.
  Future<void> _deleteById(String id) async {
    final item = _items.where((i) => i.id == id).firstOrNull;
    if (item == null) return;
    await _delete(item, pop: false);
  }

  /// Opens a link and says so when nothing on the device will take it.
  ///
  /// Deliberately without [_openedProviderPageFor]: this one is tapped from
  /// the item form, and the prompt that hook arms would come back on top of a
  /// half-filled form offering to write down a date the user is in the middle
  /// of typing.
  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (opened || !mounted) return;
    _confirm(S.t.couldNotOpenPage);
  }

  /// Leaves for the page where a service is actually cancelled.
  ///
  /// Routed through the same lifecycle hook as the manage button, so coming
  /// back from a cancel page also offers to record the date. Someone who
  /// changed their mind at the last step is exactly the person whose renewal
  /// date is now visible on screen and about to be forgotten.
  Future<void> _openCancelPage(String itemId, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;

    _openedProviderPageFor = itemId;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (opened || !mounted) return;

    _openedProviderPageFor = null;
    _confirm(S.t.couldNotOpenPage);
  }

  /// A form opened over everything: no tab bar.
  ///
  /// Add and edit are the two screens the hand-off draws without the bar, and
  /// the reason is in their own top-right corner: they say `Cancel`, so they
  /// are a task with a way out rather than a place. Leaving the bar on would
  /// offer a second way out that silently discards what was typed.
  void _pushForm(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GlassBackground(
          child: Scaffold(
            backgroundColor: const Color(0x00000000),
            body: SafeArea(bottom: false, child: screen),
          ),
        ),
      ),
    );
  }

  /// A screen opened by tapping a row: the tab bar stays.
  ///
  /// The hand-off screenshots settle this. Item detail, All services,
  /// Reminders and History all still show the bar, so none of them is a place
  /// the user has been taken *out* of the app to — they are still inside the
  /// tab they came from, one level down. Only the add and edit forms drop the
  /// bar, and those say `Cancel` instead of `Back` for the same reason.
  ///
  /// Wrapped in a whole [AppShell] rather than only the bar, because the shell
  /// is also what paints the gradient: a pushed route is a new opaque layer,
  /// so a screen that does not paint the ground itself lands on nothing.
  void _push(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppShell(
          current: _tab,
          // A tab tapped from one level down means "take me to that tab", not
          // "put that tab behind this screen". Unwind to the shell first.
          onSelect: (tab) {
            Navigator.of(context).popUntil((route) => route.isFirst);
            setState(() => _tab = tab);
          },
          onAdd: _openAdd,
          child: screen,
        ),
      ),
    );
  }

  /// The calendar, opened on [from] when the form already holds a date.
  ///
  /// The range reaches into the past. A bill that is already overdue is a
  /// real thing to add, and correcting a date the user typed wrong is the
  /// whole point of the editor; a picker that only goes forwards can do
  /// neither.
  Future<LocalDate?> _pickDate([LocalDate? from]) async {
    final today = LocalDate.today();
    final picked = await showDatePicker(
      context: context,
      initialDate: (from ?? today.plusDays(30)).toDateTimeMidnight(),
      firstDate: today.plusYears(-5).toDateTimeMidnight(),
      lastDate: today.plusYears(20).toDateTimeMidnight(),
    );
    return picked == null ? null : LocalDate.fromDateTime(picked);
  }

  Future<void> _pickRemindTime() async {
    final current = _settings.remindAt;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked == null) return;
    await widget.settings.save(
      _settings.withRemindAt(LocalTime(picked.hour, picked.minute)),
    );
  }

  Future<void> _saveDraft(DraftItem draft) async {
    final matched = draft.matched;

    // `.on` rather than the plain constructor: a new item takes the shelf's
    // reminder defaults, and the shelf is the only thing that knows them.
    final item = TrackedItem.on(
      draft.category,
      id: '${DateTime.now().microsecondsSinceEpoch}',
      name: draft.name,
      iconName: draft.iconName,
      expiresOn: draft.expiresOn,
      anchorDate: draft.expiresOn,
      cycle: draft.cycle,
      repeatCount: draft.repeatCount,
      amountMinor: draft.amountMinor,
      currency: draft.currency,
      actionUrl: matched?.cancelUrl,
      note: draft.note,
      leadDays: draft.leadDays,
      remindAt: _settings.remindAt,
      // The user typed this date from memory unless they say otherwise.
      dateSource: DateSource.userEstimated,
      // Both are on the add form, and both used to be dropped here: a new
      // item saved with the trial switch on and a card picked came out of
      // this call with neither. `applyTo` carried them on the edit path, so
      // the loss only showed on the first save.
      inTrial: draft.inTrial,
      paymentSourceId: draft.paymentSourceId,
    );

    await widget.repository.upsert(
      item,
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    if (!mounted) return;

    _saves++;
    final ask = _shouldAskForNotifications;

    // `pop`, not `maybePop`, and the difference is the whole bug. `maybePop`
    // asks the route whether it may go and so pops a microtask later; the
    // permission sheet went up in this one, and `maybePop` then found a
    // different route on top and quietly did nothing at all. The form stayed
    // on screen behind the sheet with its own Save button already spent (trap
    // 30), so the only way to learn that the item had in fact been saved was
    // to back out of a form that looked like it had saved nothing.
    Navigator.of(context).pop();

    if (!ask) {
      // An item dated a year out lands in a collapsed fold, so saving it looks
      // exactly like saving nothing. Say where it went.
      _confirm(_savedMessage(item));
      return;
    }

    // Ask only once the list is back. The sheet names the item and its dates,
    // and it reads as a question about the row now sitting behind it rather
    // than as one more step of a form that has not finished.
    await Future<void>.delayed(_formExit);
    if (!mounted) return;
    await _askForNotifications(item);
  }

  /// How long the form takes to leave, plus a beat.
  ///
  /// [MaterialPageRoute] runs its transition for 300ms. Waiting it out is what
  /// puts the permission sheet on top of the list rather than on top of a form
  /// sliding away underneath it.
  static const _formExit = Duration(milliseconds: 340);

  /// First save, then not until two more have gone in after a decline.
  bool get _shouldAskForNotifications =>
      !_notificationsGranted &&
      (_saves == 1 ||
          (_declinedAtSave != null && _saves - _declinedAtSave! >= 2));

  /// The sheet, worded with this item's own dates.
  ///
  /// The sentence is the whole point: the user has just typed a date they are
  /// afraid of forgetting, and the prompt reads it back with the reminder date
  /// and the card that pays for it. A generic "allow notifications?" at this
  /// moment throws that away.
  Future<void> _askForNotifications(TrackedItem item) async {
    final today = LocalDate.today();
    final lead = item.leadDays.isEmpty
        ? 0
        : item.leadDays.reduce((a, b) => a > b ? a : b);
    final fireOn = item.actBy.minusDays(lead);
    final source = _sourcesById[item.paymentSourceId];

    final money = item.money == null
        ? ''
        : (item.isTrialOn(today)
              ? S.t.askMoneyThen(MoneyFormat.full(item.money!))
              : S.t.askMoney(MoneyFormat.full(item.money!)));
    final from = source == null ? '' : S.t.askFrom(source.name);

    final line = lead == 0
        ? S.t.askLineOnTheDay(MoneyFormat.shortDate(fireOn), money, from)
        : S.t.askLineBefore(
            MoneyFormat.shortDate(fireOn),
            ItemPresenter.leadLabel(lead).toLowerCase(),
            MoneyFormat.shortDate(item.actBy),
            money,
            from,
          );

    final allowed = await NotificationAsk.show(
      context,
      itemName: item.name,
      iconName: item.iconName,
      title: item.isTrialOn(today)
          ? S.t.askTrialEnds
          : S.t.askBeforeCharges(item.name),
      line: line,
    );
    if (!mounted) return;

    if (allowed == true) {
      await _requestNotifications();
      if (!mounted) return;
      _confirm(S.t.reminderSetOn(MoneyFormat.shortDate(fireOn)));
      return;
    }

    _declinedAtSave = _saves;
    _confirm(_savedMessage(item));
  }

  String _savedMessage(TrackedItem item) {
    final days = LocalDate.today().daysUntil(item.actBy);
    if (days > UpcomingPresenter.monthHorizonDays) {
      return S.t.savedUnderLater(item.name);
    }
    if (days > UpcomingPresenter.weekHorizonDays) {
      return S.t.savedUnderNext30(item.name);
    }
    return S.t.savedNamed(item.name);
  }

  /// Leaves for the page that actually holds this subscription.
  ///
  /// The tap is also the answer to a question the app never asks out loud.
  /// Someone who opens the App Store listing has just said where they bought
  /// the thing, so it is written down and the alternatives stop being offered.
  /// Asking up front instead would put a question about billing plumbing
  /// between the user and adding their first item.
  Future<void> _openManage(TrackedItem item, ManageAction action) async {
    var current = item;
    final learned = current.purchaseChannel != action.records;
    if (learned) {
      current = current.copyWith(purchaseChannel: action.records);
      await widget.repository.upsert(
        current,
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
    }
    if (!mounted) return;

    // Only when something on the screen behind actually changed. That screen
    // is a snapshot taken before the channel was recorded, so it would still
    // be offering the choice the user has just made -- but rebuilding it on
    // every visit would throw the scroll position away to no purpose, and put
    // a route transition on screen at the moment the browser opens.
    if (learned) {
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.pop();
      _openItem(current);
    }

    final uri = Uri.tryParse(action.url);
    if (uri == null) return;

    _openedProviderPageFor = current.id;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (opened || !mounted) return;

    // Nothing on the device would take the link. Say so rather than leaving
    // the user tapping a button that does nothing -- the exact failure mode
    // that ruled out a USSD button for prepaid SIMs.
    _openedProviderPageFor = null;
    _confirm(S.t.couldNotOpenPage);
  }

  /// The prompt on the way back in.
  ///
  /// One question, one action, and no second attempt. The user has just seen
  /// the real renewal date; a date they type now is [DateSource.userConfirmed]
  /// rather than a guess, which is the strongest thing this app can ever say
  /// about a date.
  void _offerRenewalDate(TrackedItem item) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          S.t.sawRenewalDate,
          style: SubdockText.rowValue.copyWith(color: SubdockColors.onInk),
        ),
        backgroundColor: SubdockColors.ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SubdockRadius.card),
        ),
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: S.t.enterDate,
          textColor: SubdockColors.onInk,
          onPressed: () => unawaited(_confirmRenewalDate(item)),
        ),
      ),
    );
  }

  Future<void> _confirmRenewalDate(TrackedItem item) async {
    final picked = await _pickDate(item.expiresOn);
    if (picked == null || !mounted) return;

    // Routed through the same draft the editor uses so the anchor moves with
    // the date. Writing `expiresOn` on its own would leave an instalment plan
    // counting from the old day of the month.
    final moved = DraftItem(
      name: item.name,
      expiresOn: picked,
      category: _categories[item.categoryId],
      iconName: item.iconName,
      cycle: item.cycle,
      repeatCount: item.repeatCount,
      amountMinor: item.amountMinor,
      currency: item.currency,
      leadDays: item.leadDays,
    ).applyTo(item);

    // The one override. `applyTo` marks a retyped date as remembered, which is
    // right everywhere else and wrong here: this one was read off the
    // provider's own page a moment ago.
    final updated = moved.copyWith(dateSource: DateSource.userConfirmed);

    await widget.repository.upsert(
      updated,
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    if (!mounted) return;

    // Back to the list and straight into the item, rather than popping
    // whatever happens to be on top. The prompt lives for eight seconds and
    // the user may have wandered somewhere else in them; this lands on the
    // item they just dated wherever they answered from.
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    _openItem(updated);
    _confirm(S.t.savedConfirmedDate(MoneyFormat.date(picked)));
  }

  /// Hands the whole database to the system share sheet as one JSON file.
  ///
  /// The app never chooses where it lands. There is no folder inside it and no
  /// account behind it, so the only place a backup is safe is somewhere the
  /// user already keeps things -- Files, iCloud, a chat with themselves -- and
  /// the share sheet is the only thing that can put it there.
  Future<void> _exportBackup() async {
    final at = DateTime.now();
    final backup = await widget.backups.read(clock: at);
    if (!mounted) return;

    // Anchors the popover on iPad, where a share sheet with nothing to point
    // at is a crash rather than a centred dialog.
    final box = context.findRenderObject() as RenderBox?;

    try {
      final saved = await widget.files.save(
        BackupCodec.encode(backup),
        BackupStore.fileNameFor(at),
        origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      );
      // Nothing said on a dismissal, and nothing recorded either. The user
      // closed the sheet without picking anywhere, so no file left the phone;
      // both a "Saved" message and a date under `Last backup` would stand for
      // something that did not happen.
      if (!saved) return;
      await widget.backups.markSaved(at);
      if (mounted) _confirm(S.t.backedUp(backup.summary));
    } on Exception catch (error) {
      if (mounted) _confirm(S.t.couldNotExport('$error'));
    }
  }

  /// Hands the list to the share sheet as one spreadsheet.
  ///
  /// Out only, and it deliberately records nothing. `Last export` is the date a
  /// file exists that can put the app back, and this file cannot: it carries
  /// ten readable columns and none of the shelves, payment sources or recorded
  /// payments behind them. Stamping it would take the "nothing has been backed
  /// up" warning off the screen for someone who still has no backup.
  Future<void> _exportCsv() async {
    final at = DateTime.now();
    final box = context.findRenderObject() as RenderBox?;

    try {
      final saved = await widget.files.save(
        CsvExport.encode(_items, categories: _categories, sources: _sources),
        CsvExport.fileNameFor(at),
        mimeType: 'text/csv',
        origin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      );
      if (!saved) return;
      if (mounted) _confirm(S.t.csvExported(_items.length));
    } on Exception catch (error) {
      if (mounted) _confirm(S.t.couldNotExport('$error'));
    }
  }

  /// Restores the copy the app keeps in the user's own cloud.
  ///
  /// The answer to "it says Saved, so how do I get it back". A file sitting in
  /// iCloud Drive that the user has to find in the Files app is a backup only
  /// for people who already know it is there, and the app knew and did not say.
  Future<void> _importFromCloud() async {
    final fetch = await widget.cloud.latest();
    if (!mounted) return;

    // Which cloud is in front of the user decides every sentence below.
    // `Sign in to iCloud` on an Android phone sends them to a settings page
    // that does not exist there.
    final drive = _cloud.kind == CloudKind.drive;

    switch (fetch.state) {
      case CloudState.saved:
        break;
      case CloudState.missing:
        _confirm(drive ? S.t.noCopyInDrive : S.t.noCopyInICloud);
        return;
      case CloudState.signedOut:
      case CloudState.disconnected:
        _confirm(drive ? S.t.connectDriveFirst : S.t.signInToICloud);
        return;
      default:
        final why = fetch.detail ?? S.t.unknownError;
        _confirm(
          drive ? S.t.couldNotReadDrive(why) : S.t.couldNotReadICloud(why),
        );
        return;
    }

    final copy = fetch.copy;
    if (copy == null) return;
    await _restoreFrom(copy.contents, from: BackupChannel.cloud);
  }

  /// Reads a backup back in, replacing everything.
  ///
  /// Three steps that must stay in this order: read the file, then ask, then
  /// write. Asking first would put a destructive question on screen before the
  /// app knows whether the file is even readable, and the answer to "replace 12
  /// items with what?" has to name what.
  Future<void> _importBackup() async {
    final String? text;
    try {
      text = await widget.files.pick();
    } on Exception catch (error) {
      if (mounted) _confirm(S.t.couldNotOpenFile('$error'));
      return;
    }
    if (text == null || !mounted) return;
    await _restoreFrom(text);
  }

  /// Everything after the bytes arrive, whichever source handed them over.
  ///
  /// Shared on purpose. A copy out of iCloud and a copy off a file the user
  /// picked destroy exactly the same rows, so they must ask exactly the same
  /// question first; two paths would eventually grow two different warnings.
  Future<void> _restoreFrom(
    String text, {

    /// Which channel the bytes came off, so the date it stamps lands on the
    /// row that is about it. A copy pulled out of iCloud says iCloud is up to
    /// date, not that a file exists on disk.
    BackupChannel from = BackupChannel.file,
  }) async {
    final Backup backup;
    try {
      backup = BackupCodec.decode(text);
    } on BackupFormatException catch (error) {
      _confirm(error.message);
      return;
    }

    // Counted before the write, obviously, but also *named* on the sheet: the
    // rows about to go are ones the user typed and there is nowhere to undo
    // this from.
    final losing = _items.isEmpty
        ? null
        : '${_items.length} ${_items.length == 1 ? "item" : "items"}';

    final confirmed = await RestoreAsk.show(
      context,
      incoming: backup.summary,
      existing: losing,
      takenOn: _takenOn(backup.exportedAt),
    );
    if (confirmed != true || !mounted) return;

    try {
      await widget.backups.restore(backup, from: from);
    } on Exception catch (error) {
      if (mounted) _confirm(S.t.couldNotRestore('$error'));
      return;
    }

    // The reminders on the device were planned from rows that no longer exist.
    // The streams re-plan on their own, but the signature guard would skip the
    // re-apply whenever the new plan happens to match the old one.
    _appliedSignature = '';
    if (mounted) _confirm(S.t.restored(backup.summary));
  }

  /// `taken 25/08/2026`, or null when the file does not say.
  ///
  /// Shown because someone with three backups in a folder picks between them by
  /// date, and the file name is not visible from inside the picker's result.
  static String? _takenOn(String iso) {
    final at = DateTime.tryParse(iso);
    if (at == null) return null;
    return S.t.takenOn(MoneyFormat.date(LocalDate.fromDateTime(at.toLocal())));
  }

  void _confirm(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: SubdockText.rowValue.copyWith(color: SubdockColors.onInk),
        ),
        backgroundColor: SubdockColors.ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SubdockRadius.card),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Turns one rung of an item's ladder on or off.
  ///
  /// Refuses past [Reminders.maxRungs] here as well as on the screen. The
  /// screen disables the switch, but this is the write, and a cap enforced
  /// only where it is drawn is a cap that a restored backup or a second entry
  /// point walks straight past.
  Future<void> _toggleLead(TrackedItem item, int lead, bool on) async {
    final leads = {...item.leadDays};
    if (on) {
      if (leads.contains(lead) || leads.length >= Reminders.maxRungs) return;
      leads.add(lead);
    } else {
      leads.remove(lead);
    }
    final sorted = leads.toList()..sort((a, b) => b.compareTo(a));

    await widget.repository.upsert(
      item.copyWith(leadDays: sorted),
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }

  /// Records the payment and moves the item on to its next occurrence.
  ///
  /// The advance is the half that used to be missing. Marking a monthly bill
  /// paid and leaving its due date in the past turns a handled item into an
  /// overdue one on the very next launch.
  Future<void> _markPaid(TrackedItem item) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    await widget.repository.recordHandled(ItemActions.handledEvent(item, now));
    await widget.repository.upsert(ItemActions.advanced(item), now);
    if (mounted) Navigator.of(context).maybePop();
  }

  /// Postpones this item's nudge by [days], from the detail screen's
  /// "Remind me again in 3 days" and from the notification's "Remind
  /// tomorrow".
  ///
  /// Replaces any snooze already set rather than queueing a second one: asking
  /// twice means "not now" twice, not "twice as many reminders".
  Future<void> _snooze(TrackedItem item, int days) async {
    final until = LocalDate.today().plusDays(days);
    await widget.repository.upsert(
      ItemActions.snoozed(item, until),
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    if (!mounted) return;
    Navigator.of(context).maybePop();
    _confirm(S.t.remindingAgainOn(MoneyFormat.shortDate(until)));
  }

  /// Ends a subscription, once the user has said so on a sheet that named the
  /// consequences.
  ///
  /// Asking is not politeness here either, though what is at stake differs
  /// from the delete sheet next to it. Nothing is destroyed: the loss is that
  /// every reminder for this item is dropped, and for an app whose entire job
  /// is sending reminders that is the largest thing a single tap can do. The
  /// button said `Cancel this subscription`, which a reader can just as easily
  /// take to mean the app is about to cancel it *with the vendor* -- something
  /// it cannot do and does not claim anywhere else on the screen.
  Future<void> _stop(TrackedItem item) async {
    final today = LocalDate.today();
    final confirmed = await CancelAsk.show(
      context,
      name: item.name,
      position: Instalments.of(item),
      usableUntil: item.expiresOn,
      alreadyLapsed: today > item.expiresOn,
      reminderCount: _plan.alerts.where((a) => a.itemId == item.id).length,
    );
    if (confirmed != true) return;

    final stopped = ItemActions.stopped(item);

    await widget.repository.upsert(
      stopped,
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    if (mounted) Navigator.of(context).maybePop();
  }

  /// Deletes an item, once the user has said so on a sheet that named the
  /// cost.
  ///
  /// Asking is not politeness here. The row carries payments the user typed in
  /// by hand and `ON DELETE CASCADE` takes them with it, and there is no
  /// account, no server and no undo to get them back from — a stray tap on a
  /// quiet button is the whole loss.
  Future<void> _delete(TrackedItem item, {bool pop = true}) async {
    final confirmed = await DeleteAsk.show(
      context,
      name: item.name,
      reminderCount: _plan.alerts.where((a) => a.itemId == item.id).length,
      paymentCount: _history.where((e) => e.itemId == item.id).length,
    );
    if (confirmed != true) return;

    await widget.repository.delete(item.id);
    if (pop && mounted) Navigator.of(context).maybePop();
  }
}
