import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import 'package:subdock/data/mappers.dart';
import 'package:subdock/domain/local_date.dart';
import 'package:subdock/domain/reminders.dart';

import 'database.dart';

/// The preferences that apply to the app rather than to one item.
///
/// Deliberately small. Every value here has to be worth a screen, and a
/// preference nobody changes is a preference that should have been a decision.
@immutable
class AppSettings {
  /// The ladder a new item starts with.
  ///
  /// A list rather than a single value, capped at [Reminders.maxRungs]: one
  /// rung is the default and a second is opt-in.
  ///
  /// This used to be read by nothing. The screen that edits it says the values
  /// "apply to items added from now on", and they did not: the add form seeded
  /// its own rail from [Reminders.defaultLead] and `TrackedItem.on` took the
  /// shelf's column, so the setting was a switch wired to nothing. It is the
  /// form's starting ladder now.
  final List<int> defaultLeadDays;

  /// What time of day every reminder is sent.
  final LocalTime remindAt;

  /// Which payment source a new item starts on, or null before there is one.
  ///
  /// Stored rather than worked out from the items. The app used to guess by
  /// counting which source most items already pointed at, which is a good
  /// guess and an unstateable one: someone who has just switched cards cannot
  /// tell the app so, because the old card wins the count until enough items
  /// have moved. A person knows which card they pay with; this is where they
  /// say it.
  ///
  /// Not validated here. The source it names can be removed on another screen,
  /// and the caller checks it still exists rather than this class reaching for
  /// a list it does not have.
  final String? defaultSourceId;

  /// One list for every ladder editor in the app. See [Reminders.offered].
  static List<int> get offeredLeads => Reminders.offered;

  const AppSettings({
    this.defaultLeadDays = const [Reminders.defaultLead],
    this.remindAt = Reminders.defaultRemindAt,
    this.defaultSourceId,
  });

  /// Turns one rung on or off, within the cap.
  ///
  /// Both edges refuse rather than shuffle. Adding past [Reminders.maxRungs]
  /// is ignored, because evicting a rung the user picked earlier to make room
  /// for one they just tapped loses an answer without saying so; removing the
  /// last one is ignored, because a default of "no reminder at all" is a
  /// setting that turns the app off from a screen that does not say so.
  AppSettings withLead(int lead, bool on) {
    final next = {...defaultLeadDays};
    if (on) {
      if (next.contains(lead) || next.length >= Reminders.maxRungs) return this;
      next.add(lead);
    } else {
      if (next.length <= 1) return this;
      next.remove(lead);
    }
    // Sorted furthest-out first, which is the order they fire in.
    final sorted = next.toList()..sort((a, b) => b.compareTo(a));
    return AppSettings(
      defaultLeadDays: sorted,
      remindAt: remindAt,
      defaultSourceId: defaultSourceId,
    );
  }

  AppSettings withRemindAt(LocalTime time) => AppSettings(
    defaultLeadDays: defaultLeadDays,
    remindAt: time,
    defaultSourceId: defaultSourceId,
  );

  /// [id] may be null, which is how the setting is cleared.
  AppSettings withDefaultSource(String? id) => AppSettings(
    defaultLeadDays: defaultLeadDays,
    remindAt: remindAt,
    defaultSourceId: id,
  );
}

/// Reads and writes [AppSettings] as key-value rows.
///
/// Every read falls back to the default rather than throwing. A settings row
/// written by a newer build, or corrupted, must not stop the app from starting:
/// the worst outcome of a bad value here is a reminder at the wrong hour, and
/// the worst outcome of throwing is an app that cannot open.
class SettingsStore {
  static const String _leadDaysKey = 'default_lead_days';
  static const String _remindAtKey = 'remind_at';
  static const String _defaultSourceKey = 'default_source_id';

  /// What an empty [AppSettings.defaultSourceId] is written as.
  ///
  /// A row rather than a deleted key, because the table only ever writes and
  /// replaces. An empty string cannot collide with an id, which is a
  /// microsecond timestamp.
  static const String _noSource = '';

  final SubdockDatabase _db;

  SettingsStore(this._db);

  Stream<AppSettings> observe() => _db.selectAllSettings().watch().map(_decode);

  Future<AppSettings> read() async =>
      _decode(await _db.selectAllSettings().get());

  Future<void> save(AppSettings settings) async {
    await _write(_leadDaysKey, encodeLeadDays(settings.defaultLeadDays));
    await _write(_remindAtKey, settings.remindAt.toString());
    await _write(_defaultSourceKey, settings.defaultSourceId ?? _noSource);
  }

  Future<void> _write(String key, String value) => _db
      .into(_db.settingRow)
      .insert(
        SettingRowCompanion(settingKey: Value(key), value: Value(value)),
        mode: InsertMode.insertOrReplace,
      );

  AppSettings _decode(List<SettingRowData> rows) {
    final map = {for (final row in rows) row.settingKey: row.value};

    final leads = map[_leadDaysKey];
    final at = map[_remindAtKey];
    final source = map[_defaultSourceKey];

    return AppSettings(
      defaultLeadDays: leads == null
          ? const AppSettings().defaultLeadDays
          : decodeLeadDays(leads),
      remindAt:
          (at == null ? null : LocalTime.tryParse(at)) ??
          Reminders.defaultRemindAt,
      defaultSourceId: source == null || source == _noSource ? null : source,
    );
  }
}
