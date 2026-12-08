import 'package:flutter/material.dart';

import 'package:subdock/domain/local_date.dart';
import 'package:subdock/ui/date_copy.dart';
import 'package:subdock/ui/money_format.dart';
import 'package:subdock/ui/schedule_presenter.dart';
import 'package:subdock/ui/theme.dart';
import 'package:subdock/ui/widgets/headers.dart';
import 'package:subdock/ui/widgets/primitives.dart';
import 'package:subdock/i18n.dart';

/// Everything the app has asked the phone to send, in the order it will send
/// it.
///
/// One screen, no warnings and no badges anywhere else in the app. The
/// alternative was marking every item on every list with its reminder state,
/// which tells the truth and asks the reader to carry a four-way distinction
/// around with them while they are doing something else. A person who wonders
/// what they will actually be reminded of comes here and reads the list.
///
/// It is also the only screen that can answer the question the repeating
/// triggers created: two items on the same list, one firing for ever and one
/// stopping after this cycle, look identical everywhere else.
class ScheduleScreen extends StatelessWidget {
  final ScheduleView view;
  final LocalDate today;

  /// Opens one item. Every row here names an item, and a row that names
  /// something and cannot take you to it is a dead end on the one screen a
  /// person arrives at with a question.
  final void Function(String itemId)? onOpen;

  final VoidCallback? onBack;

  const ScheduleScreen({
    super.key,
    required this.view,
    required this.today,
    this.onOpen,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    SubdockTheme.watch(context);
    return ListView(
      padding: SubdockSpacing.screenPadding(context),
      children: [
        BackLink(onTap: onBack),
        Text(S.t.rowSchedule, style: SubdockText.screenTitle),
        const SizedBox(height: 6),
        Text(
          S.t.scheduleHolds(view.held, view.budget),
          style: SubdockText.summary,
        ),
        // Only when some of them repeat. On a list where none do it would be
        // a sentence about zero, and the reader would have to work out that it
        // was about them.
        if (view.repeating > 0)
          Footnote(S.t.scheduleKeepsGoing(view.repeating)),

        if (view.days.isEmpty && view.silent.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(S.t.scheduleNothing, style: SubdockText.summary),
          ),

        for (final day in view.days) ...[
          SectionLabel(_dayLabel(day.date)),
          GroupedCard(
            children: [
              for (final entry in day.entries)
                _Row(
                  name: entry.itemName,
                  under: [entry.what, ?entry.repeats].join(S.t.bullet),
                  trailing: '${entry.time}',
                  onTap: onOpen == null ? null : () => onOpen!(entry.itemId),
                ),
            ],
          ),
        ],

        // Last, not first. The list above is what the app is doing; this is
        // what it is not doing, and putting the shorter, unhappier list on top
        // would make a working schedule read as a page of problems.
        if (view.silent.isNotEmpty) ...[
          SectionLabel(S.t.scheduleSilentHeading(view.silent.length)),
          GroupedCard(
            children: [
              for (final row in view.silent)
                // The same two-line row the schedule above uses, not a
                // `DetailRow`. A right-aligned single line truncated
                // `Every reminder has passed` to `Every reminder has pas...`,
                // which is trap 43 again: the half that got cut is the half
                // the row exists to say.
                _Row(
                  name: row.name,
                  under: row.reason,
                  onTap: onOpen == null ? null : () => onOpen!(row.itemId),
                ),
            ],
          ),
        ],

        Footnote(S.t.scheduleSource),
      ],
    );
  }

  /// `Tomorrow · 30/08`, or just the date once the words run out.
  ///
  /// Both halves, because the two are read for different things: the relative
  /// word is what tells you at a glance whether the next reminder is close,
  /// and the date is what you compare against the provider.
  String _dayLabel(LocalDate date) {
    final gap = today.daysUntil(date);
    final near = gap == 0 ? S.t.today : (gap == 1 ? S.t.tomorrow : null);
    final stamp = date.year == today.year
        ? MoneyFormat.shortDate(date)
        : MoneyFormat.date(date);
    return near == null
        ? '${DateCopy.weekday(date)} $stamp'
        : '$near ${S.t.bullet} $stamp';
  }
}

/// A name, a clause under it, and an optional time on the right.
///
/// Both lists on this screen use it. The clause has to be able to run the
/// width of the card -- `3 days before / repeats monthly` in English is
/// already long, and the Vietnamese is longer, per trap 40.
class _Row extends StatelessWidget {
  final String name;
  final String under;
  final String? trailing;
  final VoidCallback? onTap;

  const _Row({
    required this.name,
    required this.under,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: SubdockText.rowLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(under, style: SubdockText.footnote),
                ],
              ),
            ),
            if (trailing case final trailing?) ...[
              const SizedBox(width: 12),
              Text(trailing, style: SubdockText.rowValue),
            ],
          ],
        ),
      ),
    );
  }
}
