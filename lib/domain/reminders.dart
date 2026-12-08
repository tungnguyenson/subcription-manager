import 'local_date.dart';

/// Reminder settings that hold for every item, whatever shelf it is on.
///
/// The per-shelf defaults used to live here too, as switches over a five-value
/// enum. They are columns on the shelf now, because the app no longer knows any
/// shelf by name -- see [Category]. What is left is what the whole app shares:
/// the time of day, the lead times every editor offers, and the re-check
/// cadence a shelf can opt into.
abstract final class Reminders {
  static const LocalTime defaultRemindAt = LocalTime(8, 30);

  /// Re-check cadence for items whose date can silently drift. See spec 7.5.
  static const int defaultVerifyEveryDays = 60;

  /// The lead times every reminder editor offers, furthest out first.
  ///
  /// One list, used by all three places that edit a ladder: the app-wide
  /// default, the add form, and one item's own reminders screen. There used to
  /// be three lists -- `[0, 1, 3, 7]`, `[7, 3, 0]` and `[30, 7, 3, 1, 0]` --
  /// which meant the same screen offered a different set depending on how the
  /// user got to it, and a lead picked in one place could not be un-picked in
  /// another.
  ///
  /// No zero. "On the day" is a reminder that arrives with no time left to act
  /// on it, which is the one thing this app exists to prevent.
  ///
  /// No Custom escape hatch either. It existed to reach 2, 5 and 60 days, and
  /// the cost of it was a sheet, a second offered list inside that sheet, and a
  /// chip whose label changed depending on what was behind it. An item that
  /// already carries an off-list lead keeps it and still shows a row for it --
  /// see `RemindersScreen` -- so nothing already set is lost.
  static const List<int> offered = [30, 14, 7, 3, 1];

  /// The one a new item starts on, unless the user changed the app default.
  static const int defaultLead = 3;

  /// How many rungs one item may hold.
  ///
  /// Two, and the second is opt-in per item. The number is not a platform
  /// limit, it is the budget: [NotificationPlanner.budget] is 50 pending
  /// notifications for the whole list, so one rung each fits fifty services
  /// and two rungs each fits twenty-five. Every rung past the first is bought
  /// with half the list's capacity.
  ///
  /// It is also the reliability answer. A rung repeats on its own only where
  /// the day it lands on is the same every cycle, and the nearer the rung the
  /// more often that holds: 87% of monthly due dates at one day's notice, 81%
  /// at three, 68% at seven, none at thirty. A short ladder is the one that
  /// keeps firing for a user who stops opening the app.
  static const int maxRungs = 2;
}
