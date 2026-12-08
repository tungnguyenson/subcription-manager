import 'package:meta/meta.dart';

import 'package:subdock/domain/local_date.dart';
import 'package:subdock/domain/model.dart';
import 'package:subdock/domain/notification_planner.dart';
import 'package:subdock/ui/item_presenter.dart';
import 'package:subdock/i18n.dart';

/// One notification the phone is holding, as the schedule screen shows it.
@immutable
class ScheduleEntry {
  final String itemId;
  final String itemName;
  final LocalTime time;

  /// What this one is: `3 days before`, `Snoozed`, `Check the date`.
  final String what;

  /// `Repeats every month`, or null for a one-off.
  ///
  /// The single most useful thing on this screen, and the thing no other
  /// screen in the app can say. A repeating alert keeps firing whether or not
  /// the app is ever opened again; a one-off is the last one this item has
  /// until someone opens the app.
  final String? repeats;

  const ScheduleEntry({
    required this.itemId,
    required this.itemName,
    required this.time,
    required this.what,
    this.repeats,
  });
}

/// Everything the phone will send on one day.
@immutable
class ScheduleDay {
  final LocalDate date;
  final List<ScheduleEntry> entries;

  const ScheduleDay({required this.date, required this.entries});
}

/// An item the app is not going to remind anyone about, and why.
@immutable
class SilentRow {
  final String itemId;
  final String name;

  /// Four words, not the sentence the item's own screen uses. That one is a
  /// footnote under a timeline with room to explain; this is one line in a
  /// list that may be twenty long.
  final String reason;

  const SilentRow({
    required this.itemId,
    required this.name,
    required this.reason,
  });
}

@immutable
class ScheduleView {
  final int held;
  final int budget;
  final List<ScheduleDay> days;
  final List<SilentRow> silent;

  const ScheduleView({
    required this.held,
    required this.budget,
    required this.days,
    required this.silent,
  });

  bool get isEmpty => days.isEmpty && silent.isEmpty;

  /// How many of the scheduled alerts go on firing without the app.
  int get repeating =>
      days.expand((d) => d.entries).where((e) => e.repeats != null).length;
}

/// The whole plan, laid out as a schedule.
///
/// Every other reminder surface in the app answers for one item: the timeline
/// on its detail screen, the ladder on its reminders screen. That leaves the
/// app-wide question unanswerable -- somebody with sixty items has no way to
/// see that ten of them are silent, and no way to tell which of the other
/// fifty will still be firing in a year.
///
/// Reads the plan, not the ladders. The plan is what was actually handed to
/// the phone, and rebuilding the answer from `item.leadDays` would produce a
/// second story that can differ from the first. Same rule as
/// [ReminderTimelinePresenter].
///
/// What it cannot do is ask the phone. The numbers here are what the app asked
/// for, not what the device is holding: iOS can be asked and Android cannot
/// -- its pending list is a blob the plugin wrote itself, see trap 11 -- so
/// asking on one platform only would have the same screen speak in two voices.
abstract final class SchedulePresenter {
  static ScheduleView build(
    List<TrackedItem> items,
    NotificationPlan plan,
    LocalDate today, {
    int budget = NotificationPlanner.budget,
  }) {
    final byDate = <LocalDate, List<ScheduleEntry>>{};

    for (final alert in plan.alerts) {
      byDate
          .putIfAbsent(alert.date, () => [])
          .add(
            ScheduleEntry(
              itemId: alert.itemId,
              itemName: alert.itemName,
              time: alert.time,
              what: _what(alert),
              repeats: _repeats(alert.repeat),
            ),
          );
    }

    final days = byDate.keys.toList()..sort();
    for (final date in days) {
      byDate[date]!.sort((a, b) {
        final byTime = a.time.compareTo(b.time);
        return byTime != 0 ? byTime : a.itemName.compareTo(b.itemName);
      });
    }

    final scheduled = plan.alerts.map((a) => a.itemId).toSet();
    final crowded = plan.dropped.map((a) => a.itemId).toSet();

    final silent = [
      for (final item in items)
        // Closed items are left out, exactly as they are on the service list.
        // They are finished rather than silenced, and a list of things the app
        // is not reminding you about should not grow by one every time you
        // finish paying for something.
        if (item.state != ItemState.inactive && !scheduled.contains(item.id))
          SilentRow(
            itemId: item.id,
            name: item.name,
            reason: _reason(item, crowded.contains(item.id)),
          ),
    ]..sort((a, b) => a.name.compareTo(b.name));

    return ScheduleView(
      held: plan.alerts.length,
      budget: budget,
      days: [
        for (final date in days)
          ScheduleDay(date: date, entries: byDate[date]!),
      ],
      silent: silent,
    );
  }

  static String _what(PlannedAlert alert) => switch (alert.reason) {
    AlertReason.lead => ItemPresenter.leadLabel(alert.leadDays),
    AlertReason.snoozed => S.t.timelineSnoozed,
    AlertReason.verify => S.t.timelineVerify,
  };

  static String? _repeats(AlertRepeat repeat) => switch (repeat) {
    AlertRepeat.none => null,
    AlertRepeat.daily => S.t.scheduleRepeatsDaily,
    AlertRepeat.weekly => S.t.scheduleRepeatsWeekly,
    AlertRepeat.monthly => S.t.scheduleRepeatsMonthly,
    AlertRepeat.yearly => S.t.scheduleRepeatsYearly,
  };

  /// The same four-way answer the item's own timeline gives, in four words.
  ///
  /// Deliberately in the same order and on the same conditions as
  /// [ReminderTimelinePresenter], so the two can never disagree about why one
  /// item is quiet. Two copies of this rule drifting apart would mean the
  /// list says one thing and the item's own screen says another.
  static String _reason(TrackedItem item, bool crowdedOut) {
    if (item.paused) return S.t.scheduleReasonOff;
    if (item.state != ItemState.active) return S.t.scheduleReasonClosed;
    if (crowdedOut) return S.t.scheduleReasonNoRoom;
    return S.t.scheduleReasonLadderDone;
  }
}
