import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subdock/data/database.dart';
import 'package:subdock/data/settings_store.dart';
import 'package:subdock/domain/local_date.dart';
import 'package:subdock/domain/reminders.dart';

void main() {
  late SubdockDatabase db;
  late SettingsStore store;

  setUp(() {
    db = SubdockDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
  });

  tearDown(() => db.close());

  test('nothing stored reads back as the defaults', () async {
    final settings = await store.read();

    expect(settings.defaultLeadDays, const AppSettings().defaultLeadDays);
    expect(settings.defaultSourceId, isNull);
  });

  test('every value survives the round trip', () async {
    await store.save(
      const AppSettings(
        defaultLeadDays: [7, 1],
        remindAt: LocalTime(21, 15),
        defaultSourceId: 'src42',
      ),
    );

    final read = await store.read();
    expect(read.defaultLeadDays, [7, 1]);
    expect(read.remindAt, const LocalTime(21, 15));
    expect(read.defaultSourceId, 'src42');
  });

  // The table only ever writes and replaces, so the empty case is a row
  // holding an empty string rather than a missing key. An id is a microsecond
  // timestamp and cannot collide with it.
  test('the default source can be cleared again', () async {
    await store.save(const AppSettings(defaultSourceId: 'src42'));
    await store.save((await store.read()).withDefaultSource(null));

    expect((await store.read()).defaultSourceId, isNull);
  });

  // Every `with…` returns a whole settings object, so one that forgot to carry
  // a field would silently reset it on the next save.
  test('changing one value leaves the others alone', () async {
    const settings = AppSettings(
      defaultLeadDays: [7],
      remindAt: LocalTime(9, 0),
      defaultSourceId: 'src42',
    );

    expect(settings.withLead(3, true).defaultSourceId, 'src42');
    expect(
      settings.withRemindAt(const LocalTime(10, 0)).defaultSourceId,
      'src42',
    );
    expect(settings.withDefaultSource('src9').defaultLeadDays, [7]);
    expect(settings.withDefaultSource('src9').remindAt, const LocalTime(9, 0));
  });

  group('the ladder cap', () {
    test('a second rung goes on', () {
      const settings = AppSettings(defaultLeadDays: [3]);
      expect(settings.withLead(7, true).defaultLeadDays, [7, 3]);
    });

    // Refused rather than evicting whichever rung was picked first. Evicting
    // would lose an answer the user gave earlier and say nothing about it.
    test('a third rung is refused, and nothing already picked is lost', () {
      const settings = AppSettings(defaultLeadDays: [7, 3]);
      expect(settings.withLead(1, true).defaultLeadDays, [7, 3]);
    });

    // A default of no reminder at all turns the app off from a screen that
    // does not say so. Switching one item off is what the service list is for.
    test('the last rung cannot be turned off', () {
      const settings = AppSettings(defaultLeadDays: [3]);
      expect(settings.withLead(3, false).defaultLeadDays, [3]);
    });

    test('one of two can be', () {
      const settings = AppSettings(defaultLeadDays: [7, 3]);
      expect(settings.withLead(7, false).defaultLeadDays, [3]);
    });

    // The list every ladder editor offers. Three lists used to disagree, so
    // which rungs existed depended on which screen the user was standing on.
    test('every editor offers the same rungs, and none of them is zero', () {
      expect(AppSettings.offeredLeads, Reminders.offered);
      expect(Reminders.offered, isNot(contains(0)));
    });
  });
}
