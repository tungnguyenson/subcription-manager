import 'package:meta/meta.dart';

import 'category_book.dart';
import 'instalments.dart';
import 'local_date.dart';
import 'model.dart';
import 'recurrence.dart';

import 'package:subdock/i18n.dart';

/// Whether one alert is a single firing or a standing rule.
///
/// A repeating trigger costs the same one slot as a single firing and then
/// fires for ever without the app running again -- Apple's own DTS answer on
/// the pending limit says as much: "scheduling a notification to fire every 5
/// minutes can be done in a single request". That is the only thing that lifts
/// the app's worst failure, which is not the 64-slot ceiling but the fact that
/// every alert was one-shot and only the *next* occurrence was ever computed.
/// A user who stopped opening the app went silent after one cycle whether they
/// tracked three services or thirty-three.
///
/// The values are the shapes the platforms can actually match on. Anything
/// that is not one of them stays [none] and stays one-shot.
enum AlertRepeat { none, daily, weekly, monthly, yearly }

/// Why an alert exists.
///
/// There used to be a fourth, `nag`: a repeat *after* the deadline for shelves
/// the user was not to be allowed to ignore. It is gone, and it is worth
/// knowing why, because it looks like a safety net.
///
/// The app exists to reach the user while the thing can still be prevented. A
/// nag lands after the money has gone or the service has been cut, on the day
/// the provider is sending its own message, so it repeats news the user is
/// about to get anyway. It was also the only alert with no natural count --
/// one per day for as long as something stayed undone -- and paying for that
/// took three separate rationing rules: a sixty-day horizon, a per-item cap of
/// fourteen, and a sort that pushed nags below lead rungs inside every round.
/// All three existed for it and all three went with it.
///
/// Measured before removal: one overdue item on a daily shelf, in a list of
/// eleven, held forty of the fifty slots and pushed twenty-one of the other
/// items' alerts out.
///
/// The shelf column that drove it, `Category.nag`, stays. Its real job in the
/// rest of the app is `isObligation` and `isTimeSensitive`, which decide the
/// notification channel and how the Money and Savings screens read an item.
enum AlertReason {
  /// Scheduled ahead of the act-by date.
  lead,

  /// Periodic prompt to re-check the date against its real source.
  verify,

  /// The one the user asked for by postponing.
  snoozed,
}

/// One notification the app intends to have pending with iOS.
@immutable
class PlannedAlert {
  final String itemId;
  final String itemName;
  final LocalDate date;
  final LocalTime time;
  final int leadDays;
  final AlertReason reason;
  final bool timeSensitive;

  /// Whether the device should keep firing this on its own.
  ///
  /// Only ever set on a [AlertReason.lead] rung, and only where the date it
  /// lands on repeats in a shape the platform can match. See
  /// [NotificationPlanner.repeatFor] for what disqualifies an item, which is
  /// more than it looks.
  final AlertRepeat repeat;

  /// A clause appended to the notification body, or null.
  ///
  /// Deliberately a rider on an existing alert rather than an alert of its own.
  /// The user asking to be reminded that a plan is cheaper yearly wants to hear
  /// it *when the renewal comes up*, which is a notification they were already
  /// getting — and the budget in this class is 50 slots for the whole app, so
  /// spending a second one to say one more sentence is the wrong trade.
  final String? note;

  const PlannedAlert({
    required this.itemId,
    required this.itemName,
    required this.date,
    required this.time,
    required this.leadDays,
    required this.reason,
    required this.timeSensitive,
    this.repeat = AlertRepeat.none,
    this.note,
  });

  /// What the notification says under its title.
  String get body => note == null ? itemName : '$itemName · $note';

  /// Stable across re-planning runs so iOS de-duplicates rather than stacking.
  /// The planner cancels everything and re-adds on each run, but a stable id
  /// still makes logs and tests readable.
  String get identifier => '$itemId|${reason.name}|$date|$leadDays';

  /// iOS and Android both key pending notifications by a 32-bit int, so the
  /// string identifier has to collapse to one.
  ///
  /// Hashed with FNV-1a rather than [String.hashCode]. Dart makes no promise
  /// that `hashCode` is the same in two different processes, and this number
  /// has to survive an app restart: the scheduler cancels by id, so an id that
  /// changes between launches would leave the old notification pending
  /// forever and stack a duplicate beside it.
  int get numericId {
    var hash = 0x811c9dc5;
    for (final unit in identifier.codeUnits) {
      hash = (hash ^ unit) & 0xffffffff;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }
}

/// What the planner produced, including what it had to leave out.
@immutable
class NotificationPlan {
  final List<PlannedAlert> alerts;

  /// Alerts that did not fit the budget. Never drop these silently.
  final List<PlannedAlert> dropped;

  const NotificationPlan({required this.alerts, required this.dropped});

  bool get isTruncated => dropped.isNotEmpty;
}

/// Turns the item list into the set of notifications to have pending.
///
/// This is an allocator against a hard resource budget, not a per-item
/// "schedule a reminder" call. Both platforms cap what one app may hold, and
/// deciding here, and reporting what did not fit, is the only way the app can
/// say anything true about what it will remind you of. See product-spec.md
/// section 7.3.
///
/// Both figures are measured rather than quoted, by
/// `integration_test/notification_ceiling_test.dart`.
///
/// **iOS keeps exactly 64**, on an iPhone running iOS 26.5: ask for 65 and it
/// holds 64, ask for 128 and it still holds 64. The number matches the one
/// everyone repeats, which was worth confirming, since no page of Apple's
/// states it any more.
///
/// **Which 64 is the part that was written down wrong here for a long time.**
/// Handed a hundred requests in date order, iOS keeps the *last sixty-four
/// added*, not the sixty-four firing soonest. Overflowing does not shed the
/// far future; it sheds whatever went in first. `NotificationScheduler.apply`
/// answers that by adding this list in reverse, so the head of it -- round
/// zero, every item's nearest alert -- is handed over last.
///
/// **Android throws instead of truncating.** The 501st alarm comes back as
/// `IllegalStateException: Maximum limit of concurrent alarms 500 reached for
/// uid`, measured on a Pixel 4 XL on Android 13, so this is AOSP and not the
/// Samsung quirk the plugin's README describes. A throw is worse than a
/// truncation here: one aborts the whole `apply` loop and leaves the user with
/// no reminders at all rather than fewer.
///
/// So the tighter iOS budget runs on both. The cost is that a heavy Android
/// list truncates at a tenth of what the platform would take; the benefit is
/// one number, measured, that the app can print to the user and stand behind.
///
/// Pure function, so the ranking and truncation rules are testable without a
/// device.
abstract final class NotificationPlanner {
  /// Fifty against a measured ceiling of 64, and the fourteen left over are
  /// not spare room for stray notifications the way this comment used to say.
  /// The app posts exactly one notification outside the plan, the test
  /// reminder, and it holds a slot for ten seconds.
  ///
  /// They are there because overflow is not a graceful degradation. iOS keeps
  /// the last 64 handed to it, so going over the line drops whatever went in
  /// first, and Android does not drop anything -- it throws, and one throw
  /// costs the user every reminder rather than the marginal one. Fourteen
  /// slots is the margin for a ceiling measured on one device and one OS
  /// version. Raise it against a wider set of measurements, not against this
  /// comment.
  ///
  /// Applied on Android too -- see the note on this class.
  static const int budget = 50;

  /// [now] is the clock, not just the calendar day.
  ///
  /// The time of day is an input to the plan and not decoration on it. An
  /// alert dated today at 08:30 stops being the next one at 08:31, and nothing
  /// in the database changes at that minute -- so a planner given only a date
  /// keeps offering an alert that has already been and gone. Handing that to
  /// the scheduler is worse than cosmetic: iOS never fires a trigger whose
  /// time is in the past, and Android fires it the instant it is set. Either
  /// way it spends one of the [budget] slots on nothing.
  static NotificationPlan plan(
    List<TrackedItem> items,
    CategoryBook categories,
    LocalDateTime now, {
    int budget = NotificationPlanner.budget,
  }) {
    // Grouped by item rather than poured into one list, because the budget is
    // shared out a round at a time -- see [_ordered].
    final byItem = <List<PlannedAlert>>[
      for (final item in items)
        // `isLive` and not a bare state check: an item the user switched off
        // on the service list is still ACTIVE, and the whole promise of that
        // switch is that it stops sending reminders. One predicate for the
        // list and the planner, so they can never disagree about it.
        if (item.isLive && item.state == ItemState.active)
          _alertsFor(item, categories[item.categoryId], now)..sort(_ranking),
    ];

    final ordered = _ordered(byItem);

    return NotificationPlan(
      alerts: List.unmodifiable(ordered.take(budget)),
      dropped: List.unmodifiable(ordered.skip(budget)),
    );
  }

  /// Every item heard from once before any item is heard from twice.
  ///
  /// Round 0 is each item's soonest alert, round 1 each item's second, and so
  /// on; inside a round it is still soonest first. Sorting the whole pile by
  /// date instead -- which is what this did -- hands the budget to whichever
  /// item happens to generate the densest run of near dates, and every other
  /// item on the list goes silent with nothing on any screen saying so.
  ///
  /// A ladder is capped at [Reminders.maxRungs] now, so no single item can
  /// generate more than two alerts and the pathological case is gone. Round
  /// robin stays because it is the rule that makes the budget legible: with
  /// fifty slots, every item is heard once before any item is heard twice, so
  /// what fits is a number the user can work out.
  ///
  /// Round order is the order [items] came in, which is the caller's order and
  /// therefore stable across re-plans. That matters at the budget edge for the
  /// same reason the identifier tiebreaker in [_ranking] does.
  static List<PlannedAlert> _ordered(List<List<PlannedAlert>> byItem) {
    final out = <PlannedAlert>[];
    final deepest = byItem.fold(0, (n, l) => l.length > n ? l.length : n);

    for (var round = 0; round < deepest; round++) {
      final take = [
        for (final alerts in byItem)
          if (round < alerts.length) alerts[round],
      ]..sort(_ranking);
      out.addAll(take);
    }
    return out;
  }

  /// Soonest first, within one item and within one round of [_ordered].
  ///
  /// There is no severity ranking to apply any more, so what is left is what
  /// happens next. That is the honest allocation once every item is equal.
  ///
  /// The identifier tiebreaker at the end is not cosmetic. Dart's [List.sort]
  /// is not guaranteed stable, so a comparator that returns 0 for two distinct
  /// alerts lets their order vary between runs. At the budget boundary that
  /// means a different alert is dropped each time the app re-plans, which is
  /// exactly the silent, irreproducible loss this class exists to prevent.
  static int _ranking(PlannedAlert a, PlannedAlert b) {
    final byDate = a.date.compareTo(b.date);
    if (byDate != 0) return byDate;
    final byLead = a.leadDays.compareTo(b.leadDays);
    if (byLead != 0) return byLead;
    return a.identifier.compareTo(b.identifier);
  }

  /// How many occurrences ahead [repeatFor] checks before trusting a pattern.
  ///
  /// Fourteen, so a monthly probe crosses a February and a yearly one crosses
  /// a leap year. Cheap: it is date arithmetic on a handful of dates, once per
  /// rung per re-plan.
  static const int repeatProbe = 14;

  /// Whether this rung can be handed over as a standing rule, and in what
  /// shape.
  ///
  /// Two questions, and the second is the one that is easy to get wrong.
  ///
  /// **Is the cycle a shape the platform matches?** Daily, weekly, monthly and
  /// yearly are; quarterly, half-yearly and a hand-typed "every 10 days" are
  /// not, and stay one-shot.
  ///
  /// **Does the date actually repeat in that shape?** This is the trap. The
  /// app does not schedule the deadline, it schedules the deadline *minus the
  /// notice*, and those two do not sit still in the same way. A monthly repeat
  /// matches on a fixed day of the month, but Netflix due on the 5th with a
  /// week's notice lands on the 29th, the 29th, then the 26th, because
  /// February is short. There is no fixed day to repeat on, so it stays
  /// one-shot.
  ///
  /// Rather than deriving the arithmetic -- the deadline day has to be greater
  /// than the notice and no later than the 28th, which is right but is exactly
  /// the kind of reasoning that is quietly wrong at a boundary -- this walks
  /// [repeatProbe] real occurrences through [Recurrence] and checks the parts
  /// the platform matches on are identical every time. If the dates disagree,
  /// there is nothing to repeat, whatever the arithmetic says.
  ///
  /// Three kinds of item are refused outright even where the dates line up,
  /// because a standing rule outlives the thing it is about:
  ///
  ///   * a counted plan, which would keep asking for money after the last
  ///     instalment;
  ///   * anything not [ItemState.active], since a cancelled subscription's
  ///     paid-up window ends on a date that only `_sweepLapsed` closes, and it
  ///     needs the app to be opened;
  ///   * an item with no cycle, which has nothing to repeat.
  @visibleForTesting
  static AlertRepeat repeatFor(TrackedItem item, int lead) {
    final cycle = item.cycle;
    if (cycle == null) return AlertRepeat.none;
    if (item.state != ItemState.active) return AlertRepeat.none;
    if (Instalments.of(item) != null) return AlertRepeat.none;

    final shape = switch ((cycle.unit, cycle.step)) {
      (CycleUnit.day, 1) => AlertRepeat.daily,
      (CycleUnit.day, 7) => AlertRepeat.weekly,
      (CycleUnit.month, 1) => AlertRepeat.monthly,
      (CycleUnit.month, 12) => AlertRepeat.yearly,
      _ => AlertRepeat.none,
    };
    if (shape == AlertRepeat.none) return shape;

    final from = Recurrence.cyclesElapsed(
      item.anchorDate,
      cycle,
      item.expiresOn,
    );
    final dates = [
      for (var n = 0; n < repeatProbe; n++)
        Recurrence.actBy(
          Recurrence.occurrenceAfter(item.anchorDate, cycle, from + n),
          item.actByOffsetDays,
        ).minusDays(lead),
    ];

    // What each shape has the device match on. Daily matches the time alone
    // and weekly the weekday, both of which a fixed-length cycle keeps by
    // construction; the two calendar shapes are the ones that can drift.
    final holds = switch (shape) {
      AlertRepeat.daily => true,
      AlertRepeat.weekly => dates.every(
        (d) => d.weekday == dates.first.weekday,
      ),
      AlertRepeat.monthly => dates.every((d) => d.day == dates.first.day),
      AlertRepeat.yearly => dates.every(
        (d) => d.day == dates.first.day && d.month == dates.first.month,
      ),
      AlertRepeat.none => false,
    };

    return holds ? shape : AlertRepeat.none;
  }

  static List<PlannedAlert> _alertsFor(
    TrackedItem item,
    Category category,
    LocalDateTime now,
  ) {
    final out = <PlannedAlert>[];
    final actBy = item.actBy;

    // The first day this item still has a reminder left to give. Per item,
    // because the send time is per item: at 18:40 an item set to 08:30 is done
    // for the day while one set to 21:00 is not.
    //
    // Strictly earlier, not "at or earlier". [LocalTime] has no seconds, so an
    // alert whose minute is the current minute may already have fired forty
    // seconds ago; re-scheduling it would fire a second copy immediately.
    // Being one minute pessimistic costs nothing, being one minute optimistic
    // costs the user a duplicate.
    final earliest = now.time < item.remindAt ? now.date : now.date.plusDays(1);

    // The rider the user asked for on the Savings screen. It rides on a lead
    // rung, which is the only alert that lands before the money goes; saying
    // the yearly plan is cheaper after the charge is worse than silence.
    final note = item.yearlyChoice == YearlyChoice.remind
        ? S.t.notifYearlyCostsLess
        : null;

    for (final lead in item.leadDays) {
      final fireOn = actBy.minusDays(lead);
      // Floor rather than a clamp: a lead rung names a specific day relative
      // to the deadline. Once today's has passed it is gone, and moving it to
      // tomorrow would tell the user "3 days before" on the day that is two
      // days before.
      //
      // No ceiling. A rung five hundred days out is scheduled five hundred
      // days out, because the alternative is a screen that promises a reminder
      // it has not asked the system for. Both platforms take a trigger dated
      // any distance ahead, and Android re-registers them after a reboot
      // through `ScheduledNotificationBootReceiver`.
      if (fireOn >= earliest) {
        out.add(
          _alert(
            item,
            category,
            fireOn,
            lead,
            AlertReason.lead,
            note: note,
            // Only a lead rung repeats. A snooze is a one-off by definition,
            // and a verify prompt runs on its own interval, which matches no
            // calendar shape the platforms can key on.
            repeat: repeatFor(item, lead),
          ),
        );
      }
    }

    // A snooze is what the user asked for by name, so it is scheduled even
    // when the ladder for this item is empty.
    final snoozed = item.snoozedUntil;
    if (snoozed != null && snoozed >= earliest) {
      out.add(_alert(item, category, snoozed, 0, AlertReason.snoozed));
    }

    final verify = _verifyAlert(item, category, earliest);
    if (verify != null) out.add(verify);

    return out;
  }

  /// Prompt to re-check a date against its real source. Independent of the due
  /// date: a prepaid balance's validity moves every time the user tops up, and
  /// the app has no way to notice. See spec section 7.5.
  static PlannedAlert? _verifyAlert(
    TrackedItem item,
    Category category,
    LocalDate earliest,
  ) {
    final every = item.verifyEveryDays;
    if (every == null) return null;

    final since = item.lastVerifiedAt ?? item.anchorDate;
    final due = since.plusDays(every);
    // Clamped rather than dropped, unlike a lead rung: a prompt to re-check a
    // date keeps being worth sending, so a missed one moves to the next day
    // rather than disappearing.
    final fireOn = LocalDate.max(due, earliest);
    return _alert(item, category, fireOn, 0, AlertReason.verify);
  }

  static PlannedAlert _alert(
    TrackedItem item,
    Category category,
    LocalDate date,
    int lead,
    AlertReason reason, {
    String? note,
    AlertRepeat repeat = AlertRepeat.none,
  }) => PlannedAlert(
    itemId: item.id,
    itemName: item.name,
    date: date,
    time: item.remindAt,
    leadDays: lead,
    reason: reason,
    timeSensitive: category.isTimeSensitive,
    repeat: repeat,
    note: note,
  );
}
