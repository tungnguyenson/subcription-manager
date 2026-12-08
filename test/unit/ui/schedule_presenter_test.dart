import 'package:flutter_test/flutter_test.dart';
import 'package:subdock/domain/category_book.dart';
import 'package:subdock/domain/local_date.dart';
import 'package:subdock/domain/model.dart';
import 'package:subdock/domain/notification_planner.dart';
import 'package:subdock/domain/recurrence.dart';
import 'package:subdock/ui/schedule_presenter.dart';

void main() {
  final today = LocalDate.parse('2026-08-15');
  final now = LocalDateTime(today, const LocalTime(0, 0));

  TrackedItem item(
    String id, {
    required String expiresOn,
    List<int> leadDays = const [3],
    Cycle? cycle = Cycle.monthly,
    bool paused = false,
    ItemState state = ItemState.active,
  }) => TrackedItem(
    id: id,
    name: id,
    categoryId: 'STREAMING',
    expiresOn: LocalDate.parse(expiresOn),
    anchorDate: LocalDate.parse(expiresOn),
    leadDays: leadDays,
    paused: paused,
    state: state,
    cycle: cycle,
  );

  ScheduleView build(List<TrackedItem> items, {int budget = 50}) =>
      SchedulePresenter.build(
        items,
        NotificationPlanner.plan(
          items,
          CategoryBook.shipped,
          now,
          budget: budget,
        ),
        today,
        budget: budget,
      );

  test('one row per pending notification, grouped by the day it fires', () {
    final view = build([
      item('a', expiresOn: '2026-08-20'),
      item('b', expiresOn: '2026-08-25'),
    ]);

    expect(view.days.map((d) => d.date), [
      LocalDate.parse('2026-08-17'),
      LocalDate.parse('2026-08-22'),
    ]);
    expect(view.days.first.entries.single.itemName, 'a');
    expect(view.held, 2);
  });

  test('two items firing on the same day share one group', () {
    final view = build([
      item('a', expiresOn: '2026-08-20'),
      item('b', expiresOn: '2026-08-20'),
    ]);

    expect(view.days.length, 1);
    expect(view.days.single.entries.map((e) => e.itemName), ['a', 'b']);
  });

  // The one thing no other screen in the app can say. A repeating alert goes
  // on firing whether or not the app is ever opened again.
  group('which rows say they repeat', () {
    test('a rung whose day of the month holds says so', () {
      final view = build([item('nf', expiresOn: '2026-08-20')]);
      expect(view.days.single.entries.single.repeats, 'repeats monthly');
      expect(view.repeating, 1);
    });

    // Due on the 2nd with three days' notice lands on the 30th, the 30th,
    // then the 28th, because February is short. Nothing to repeat on.
    test('a rung whose day drifts says nothing', () {
      final view = build([item('drift', expiresOn: '2026-09-02')]);
      expect(view.days.single.entries.single.repeats, isNull);
      expect(view.repeating, 0);
    });

    test('an item with no cycle says nothing', () {
      final view = build([
        item('passport', expiresOn: '2027-06-01', cycle: null),
      ]);
      expect(view.days.single.entries.single.repeats, isNull);
    });
  });

  group('items getting nothing', () {
    test('a switched-off item is listed with its reason', () {
      final view = build([
        item('off', expiresOn: '2026-08-20', paused: true),
      ]);

      expect(view.days, isEmpty);
      expect(view.silent.single.name, 'off');
      expect(view.silent.single.reason, 'Reminders off');
    });

    test('an item whose every rung has passed is listed', () {
      final view = build([item('gone', expiresOn: '2026-08-14')]);

      expect(view.silent.single.reason, 'Every reminder has passed');
    });

    // The budget is the one cause that fixes itself, so it says something
    // different from the ladder having run out.
    test('an item the budget pushed out is listed as having no slot', () {
      final view = build([
        item('soon', expiresOn: '2026-08-20'),
        item('later', expiresOn: '2026-08-25'),
      ], budget: 1);

      expect(view.silent.single.name, 'later');
      expect(view.silent.single.reason, 'No slot left');
    });

    // Closed items are finished rather than silenced, and they are already
    // gone from the service list. A page listing what the app is not
    // reminding you about must not grow by one every time you finish paying
    // for something.
    test('a closed item is not listed at all', () {
      final view = build([
        item('done', expiresOn: '2026-08-20', state: ItemState.inactive),
      ]);

      expect(view.silent, isEmpty);
      expect(view.isEmpty, isTrue);
    });
  });

  test('an empty list is empty rather than an error', () {
    expect(build(const []).isEmpty, isTrue);
  });
}
