import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../logic/time_engine.dart';
import '../models/timetable_data.dart';
import 'slot_detail_sheet.dart';

class WeekScreen extends StatefulWidget {
  final DateTime now;
  final UserPrefs prefs;
  final PrefsStore store;
  final VoidCallback onNoteChanged;

  const WeekScreen({
    super.key,
    required this.now,
    required this.prefs,
    required this.store,
    required this.onNoteChanged,
  });

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  int _filter = 0; // 0 = All, 1 = Mon-Thu, 2 = Friday

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText = isDark
        ? const Color(0xFF98989F)
        : CupertinoColors.systemGrey;
    final cardBg =
        isDark ? const Color(0xFF161618) : const Color(0xFFFFFFFF);
    final borderColor =
        isDark ? const Color(0xFF262629) : const Color(0xFFE5E5EA);

    final days = _filter == 1
        ? const [1, 2, 3, 4]
        : _filter == 2
            ? const [5]
            : const [1, 2, 3, 4, 5];

    final topPad = MediaQuery.paddingOf(context).top + 60;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, topPad, 16, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              GlassSegmentedControl(
                segments: const [
                  GlassSegment(label: 'All'),
                  GlassSegment(label: 'Mon – Thu'),
                  GlassSegment(label: 'Friday'),
                ],
                selectedIndex: _filter,
                onSegmentSelected: (idx) => setState(() => _filter = idx),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final dayIdx in days)
                      _DayColumn(
                        dayIndex: dayIdx,
                        isToday: widget.now.weekday == dayIdx,
                        slots: TimetableData.schedule[dayIdx] ?? const [],
                        prefs: widget.prefs,
                        store: widget.store,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        cardBg: cardBg,
                        borderColor: borderColor,
                        onTapSlot: (slot) => showSlotDetailSheet(
                          context: context,
                          dayIndex: dayIdx,
                          slot: slot,
                          prefs: widget.prefs,
                          store: widget.store,
                          onNoteChanged: widget.onNoteChanged,
                        ),
                      ),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _DayColumn extends StatelessWidget {
  final int dayIndex;
  final bool isToday;
  final List<PeriodSlot> slots;
  final UserPrefs prefs;
  final PrefsStore store;
  final Color primaryText;
  final Color secondaryText;
  final Color cardBg;
  final Color borderColor;
  final ValueChanged<PeriodSlot> onTapSlot;

  const _DayColumn({
    required this.dayIndex,
    required this.isToday,
    required this.slots,
    required this.prefs,
    required this.store,
    required this.primaryText,
    required this.secondaryText,
    required this.cardBg,
    required this.borderColor,
    required this.onTapSlot,
  });

  @override
  Widget build(BuildContext context) {
    final dayName = TimetableData.dayNames[dayIndex];
    final accent = isToday ? const Color(0xFF0A84FF) : secondaryText;

    return Container(
      width: 210,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isToday ? accent.withValues(alpha: 0.6) : borderColor,
          width: isToday ? 1.2 : 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dayName,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: isToday ? accent : primaryText,
                ),
              ),
              if (isToday)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'TODAY',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          for (final slot in slots)
            _MiniSlotRow(
              slot: slot,
              dayIndex: dayIndex,
              prefs: prefs,
              store: store,
              primaryText: primaryText,
              secondaryText: secondaryText,
              onTap: () => onTapSlot(slot),
            ),
        ],
      ),
    );
  }
}

class _MiniSlotRow extends StatelessWidget {
  final PeriodSlot slot;
  final int dayIndex;
  final UserPrefs prefs;
  final PrefsStore store;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onTap;

  const _MiniSlotRow({
    required this.slot,
    required this.dayIndex,
    required this.prefs,
    required this.store,
    required this.primaryText,
    required this.secondaryText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final resolved = TimetableData.resolve(slot, prefs);
    final isBreak = resolved.subject.type == SlotType.brk ||
        resolved.subject.type == SlotType.lunch;
    final hasNote = store.getNote(dayIndex, slot.start).isNotEmpty;
    final timeStr = TimeEngine.formatTimeShort(slot.start, prefs.is24Hour);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: prefs.compactRows ? 5 : 7,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Text(
                timeStr,
                style: TextStyle(
                  fontSize: 11,
                  color: secondaryText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            Expanded(
              child: Text(
                resolved.displayShort,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isBreak ? FontWeight.w400 : FontWeight.w600,
                  color: isBreak ? secondaryText : primaryText,
                ),
              ),
            ),
            if (hasNote)
              const Icon(
                CupertinoIcons.circle_fill,
                size: 6,
                color: Color(0xFF0A84FF),
              ),
          ],
        ),
      ),
    );
  }
}
