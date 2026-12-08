/// Settings, About, and the four screens reached from them: services, payment
/// sources, history, and the reminder defaults.
abstract class SettingsStrings {
  // ---- settings ----

  String get rowCurrency;
  String get rowLanguage;
  String get rowWidget;
  String get widgetNotYet;
  String get rowAppearance;
  String get themeSystem;
  String get themeLight;
  String get themeDark;
  String get sectionBackup;
  String get sectionApp;
  String get rowAbout;
  String get rowICloud;
  String get rowFile;
  String get rowReminders;
  String get rowPaymentSources;
  String get exportABackup;

  /// The banner that says the app could not schedule everything it was asked
  /// to. Surfaced, never buried: the phone drops the furthest-out reminders
  /// silently, and there is no other way to find out.
  String droppedRemindersTitle(int count);
  String droppedRemindersBody(int budget, String names);

  // ---- about ----

  String get aboutTitle;
  String get aboutLead;
  String get aboutThisBuild;
  String get aboutVersion;
  String get aboutBuild;
  String get aboutPrices;

  /// The title bar of the system file picker, on the way in to a restore.
  String get chooseABackup;

  // ---- payment sources ----

  String get sourcesTitle;
  String get sourcesLead;
  String get sourcesNewItems;
  String get sourcesStartsOn;
  String get sourcesYours;
  String get sourcesEmpty;
  String get sourcesAddOne;
  String get sourcesAddTitle;
  String get sourcesAddLead;
  String get sourcesNameHint;
  String sourcesDefaultUsage(String usage);
  String get sourcesRemove;

  /// The presets on the add-source sheet. Each one only fills the name field
  /// with a word the user can then edit, so it has to say what *kind* of money
  /// it is rather than name a bank: Vietnam alone has a dozen wallets and
  /// forty banks, and a closed list would be wrong within a month.
  String get sourcePresetCard;
  String get sourcePresetBank;
  String get sourcePresetWallet;
  String get sourcePresetContactless;
  String get sourcePresetCash;
  String get sourcesNotUsedYet;
  String sourcesItemCount(int count);

  // ---- all services ----

  String get servicesLead;
  String get servicesEmpty;
  String get servicesAdd;
  String servicesRemindersFor(String name);
  String get servicesOff;
  String servicesTrialEnds(String date);
  String servicesNext(String date);

  // ---- history ----

  String get historyTitle;
  String get historyAll;
  String get historyPaid;
  String get historyMissed;

  /// `July 2025` once the year stops being this one. A bare month name on a
  /// two-year-old row reads as this year's.
  String historyMonthWithYear(String month, int year);

  String historyClosedClean(int count);
  String historyClosedWithMissed(int count, int missed);
  String historyClosedOnTime(int count);
  String historyClosedLate(int count);
  String get historyEmptyAll;
  String get historyEmptyPaid;

  /// An empty Missed list is the one result on this screen that is good news,
  /// so it says what it means rather than "nothing here".
  String get historyEmptyMissed;

  String get historyVerbMissed;
  String get historyVerbHandled;
  String get historyVerbPaid;
  String get historyVerbRenewed;

  // ---- reminders, for one item and by default ----

  String get remindersDefaultSchedule;
  String get remindersSchedule;

  // ---- the schedule, as the phone is holding it ----

  /// The row in Settings, and the title of the screen behind it.
  String get rowSchedule;

  /// `43 of 50 reminders scheduled`. The one number the screen exists for.
  String scheduleHolds(int held, int budget);

  /// Said under the count, once, when any of the scheduled ones repeat.
  ///
  /// Carries the count rather than a bare "some", because the whole point of
  /// the line is the size of the share that survives without the app.
  String scheduleKeepsGoing(int count);

  /// The heading over the items that get nothing.
  String scheduleSilentHeading(int count);

  /// Said when the whole plan is empty, which is a real state and not an
  /// error: an app with no items, or one whose every item is switched off.
  String get scheduleNothing;

  /// The repeat note on one row. Four, because the platforms match on four
  /// calendar shapes and nothing else.
  String get scheduleRepeatsDaily;
  String get scheduleRepeatsWeekly;
  String get scheduleRepeatsMonthly;
  String get scheduleRepeatsYearly;

  /// Why one item is getting nothing, in a few words.
  ///
  /// Short on purpose. The item's own screen says the same four things in a
  /// sentence each, with room to explain; this is one line in a list.
  String get scheduleReasonOff;
  String get scheduleReasonClosed;
  String get scheduleReasonNoRoom;
  String get scheduleReasonLadderDone;

  /// Why the numbers here are the app's own and not the phone's.
  String get scheduleSource;

  /// Why the unlit rungs went flat. Said on both ladder editors.
  ///
  /// Carries the number rather than spelling it, so the cap and the sentence
  /// cannot drift apart.
  String remindersRungCap(int most);
  String get remindersTimeOfDay;
  String get remindersSendAt;
  String get remindersChannels;
  String get remindersPush;
  String get remindersSendTest;
  String get remindersTurnOffForItem;
  String get remindersNotificationsOff;

  /// Said out loud when the phone will not give the app an exact alarm: the
  /// reminders still arrive, but when the system next wakes rather than at the
  /// minute set above.
  String get remindersInexact;

  /// How much of the shared notification budget one item is holding.
  ///
  /// Said as the app's own limit rather than the platform's. The number comes
  /// from iOS keeping 64 pending notifications per app, and the same
  /// allocation runs on Android because there is no published figure this app
  /// would dare quote — see trap 11.
  String budgetHolds(int held, int budget);
  String budgetDroppedElsewhere(int count);
}
