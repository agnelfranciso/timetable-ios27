import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../logic/time_engine.dart';
import '../models/timetable_data.dart';
import '../widgets/faculty_avatars.dart';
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
  late int _selectedDayIdx; // 0..4 => Mon..Fri

  @override
  void initState() {
    super.initState();
    _selectedDayIdx = (widget.now.weekday >= 1 && widget.now.weekday <= 5)
        ? widget.now.weekday - 1
        : 0;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText =
        isDark ? const Color(0xFF98989F) : CupertinoColors.systemGrey;
    final cardBg =
        isDark ? const Color(0xFF161618) : const Color(0xFFFFFFFF);
    final chipBg =
        isDark ? const Color(0xFF232326) : const Color(0xFFEEEEF2);
    final borderColor =
        isDark ? const Color(0xFF262629) : const Color(0xFFE5E5EA);
    final topPad = MediaQuery.paddingOf(context).top + 60;

    final dayNumber = _selectedDayIdx + 1;
    final dayName = TimetableData.dayNames[dayNumber];
    final slots = TimetableData.schedule[dayNumber] ?? const [];
    final classCount =
        slots.where((s) => TimetableData.isClassSlot(s, widget.prefs)).length;
    final isToday = widget.now.weekday == dayNumber;
    const accent = Color(0xFF0A84FF);

    final dayNote = switch (dayNumber) {
      1 => '9:00 AM – 4:00 PM · Morning theory + OS/DBMS Lab',
      2 => '9:00 AM – 4:00 PM · Heavy theory day (6 classes + 2× COA PBL)',
      3 => widget.prefs.hasHonorMinor
          ? '9:00 AM – 4:00 PM · Honor / Minor (${widget.prefs.honorMinorName})'
          : '9:00 AM – 2:10 PM · Early wrap (Honor/Minor free for you)',
      4 => '9:00 AM – 4:00 PM · Unbroken Lab (9:50–12:30) + Skill Block',
      5 => '9:00 AM – 4:00 PM · PT Hour, 80m Lunch & shifted PM timings',
      _ => '',
    };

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
                  GlassSegment(label: 'Mon'),
                  GlassSegment(label: 'Tue'),
                  GlassSegment(label: 'Wed'),
                  GlassSegment(label: 'Thu'),
                  GlassSegment(label: 'Fri'),
                ],
                selectedIndex: _selectedDayIdx,
                onSegmentSelected: (idx) =>
                    setState(() => _selectedDayIdx = idx),
              ),
              const SizedBox(height: 16),

              // Selected Day Summary Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isToday ? accent.withValues(alpha: 0.5) : borderColor,
                    width: isToday ? 1.1 : 0.8,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          dayName,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (isToday)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'TODAY',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: accent,
                              ),
                            ),
                          ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: chipBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$classCount sessions',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: primaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dayNote,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${dayName.toUpperCase()} TIMETABLE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: secondaryText,
                      ),
                    ),
                    Text(
                      'Tap any slot for details',
                      style: TextStyle(fontSize: 12, color: secondaryText),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Full-Detail Schedule for Selected Day
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                margin: EdgeInsets.zero,
                children: [
                  for (final slot in slots)
                    _buildDetailedTile(
                      context,
                      dayNumber,
                      slot,
                      primaryText,
                      secondaryText,
                      cardBg,
                    ),
                ],
              ),

              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'FULL WEEK AT A GLANCE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: secondaryText,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              for (final d in const [1, 2, 3, 4, 5]) ...[
                _OverviewDayCard(
                  dayIndex: d,
                  isSelected: d == dayNumber,
                  isToday: widget.now.weekday == d,
                  slots: TimetableData.schedule[d] ?? const [],
                  prefs: widget.prefs,
                  store: widget.store,
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                  cardBg: cardBg,
                  borderColor: borderColor,
                  onSelectDay: () => setState(() => _selectedDayIdx = d - 1),
                  onTapSlot: (slot) => showSlotDetailSheet(
                    context: context,
                    dayIndex: d,
                    slot: slot,
                    prefs: widget.prefs,
                    store: widget.store,
                    onNoteChanged: widget.onNoteChanged,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedTile(
    BuildContext context,
    int dayNumber,
    PeriodSlot slot,
    Color primaryText,
    Color secondaryText,
    Color cardBg,
  ) {
    final resolved = TimetableData.resolve(slot, widget.prefs);
    final isBreak = resolved.subject.type == SlotType.brk ||
        resolved.subject.type == SlotType.lunch;
    final hasNote = widget.store.getNote(dayNumber, slot.start).isNotEmpty;
    final startStr = TimeEngine.formatTime(slot.start, widget.prefs.is24Hour);
    final endStr = TimeEngine.formatTime(slot.end, widget.prefs.is24Hour);

    final IconData leadingIcon = switch (resolved.subject.type) {
      SlotType.lab => CupertinoIcons.lab_flask,
      SlotType.brk => CupertinoIcons.pause_circle,
      SlotType.lunch => CupertinoIcons.tray_full,
      SlotType.activity => slot.ref == 'PT'
          ? CupertinoIcons.sportscourt
          : CupertinoIcons.sparkles,
      SlotType.free => CupertinoIcons.moon_stars,
      SlotType.theory => CupertinoIcons.book,
    };

    return GlassListTile(
      onTap: () => showSlotDetailSheet(
        context: context,
        dayIndex: dayNumber,
        slot: slot,
        prefs: widget.prefs,
        store: widget.store,
        onNoteChanged: widget.onNoteChanged,
      ),
      leading: SizedBox(
        width: 24,
        child: Center(
          child: Icon(
            leadingIcon,
            size: 18,
            color: isBreak ? secondaryText : primaryText,
          ),
        ),
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              resolved.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: isBreak ? FontWeight.w400 : FontWeight.w600,
                color: isBreak ? secondaryText : primaryText,
              ),
            ),
          ),
          if (hasNote) ...[
            const SizedBox(width: 6),
            const Icon(
              CupertinoIcons.doc_text_fill,
              size: 12,
              color: Color(0xFF0A84FF),
            ),
          ],
        ],
      ),
      subtitle: Text(
        '$startStr – $endStr'
        '${resolved.subject.code.isNotEmpty ? ' · ${resolved.subject.code}' : ''}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          color: secondaryText,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      trailing: SizedBox(
        width: 66,
        child: Align(
          alignment: Alignment.centerRight,
          child: widget.prefs.showAvatars &&
                  resolved.subject.facultyList.isNotEmpty
              ? FacultyAvatarStack(
                  facultyNames: resolved.subject.facultyList,
                  size: 24,
                  borderColor: cardBg,
                )
              : Icon(
                  CupertinoIcons.chevron_right,
                  size: 14,
                  color: secondaryText.withValues(alpha: 0.6),
                ),
        ),
      ),
    );
  }
}

class _OverviewDayCard extends StatelessWidget {
  final int dayIndex;
  final bool isSelected;
  final bool isToday;
  final List<PeriodSlot> slots;
  final UserPrefs prefs;
  final PrefsStore store;
  final Color primaryText;
  final Color secondaryText;
  final Color cardBg;
  final Color borderColor;
  final VoidCallback onSelectDay;
  final ValueChanged<PeriodSlot> onTapSlot;

  const _OverviewDayCard({
    required this.dayIndex,
    required this.isSelected,
    required this.isToday,
    required this.slots,
    required this.prefs,
    required this.store,
    required this.primaryText,
    required this.secondaryText,
    required this.cardBg,
    required this.borderColor,
    required this.onSelectDay,
    required this.onTapSlot,
  });

  @override
  Widget build(BuildContext context) {
    final dayName = TimetableData.dayNames[dayIndex];
    const accent = Color(0xFF0A84FF);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected
              ? accent.withValues(alpha: 0.45)
              : borderColor,
          width: isSelected ? 1.0 : 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onSelectDay,
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Text(
                  dayName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? accent : primaryText,
                  ),
                ),
                if (isToday) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'TODAY',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  '${slots.where((s) => TimetableData.isClassSlot(s, prefs)).length} sessions',
                  style: TextStyle(fontSize: 12, color: secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          for (final slot in slots)
            _OverviewSlotRow(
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

class _OverviewSlotRow extends StatelessWidget {
  final PeriodSlot slot;
  final int dayIndex;
  final UserPrefs prefs;
  final PrefsStore store;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onTap;

  const _OverviewSlotRow({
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
    final startStr = TimeEngine.formatTimeShort(slot.start, prefs.is24Hour);
    final endStr = TimeEngine.formatTimeShort(slot.end, prefs.is24Hour);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: prefs.compactRows ? 4 : 6),
        child: Row(
          children: [
            SizedBox(
              width: 104,
              child: Text(
                '$startStr – $endStr',
                style: TextStyle(
                  fontSize: 12,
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
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Icon(
                  CupertinoIcons.circle_fill,
                  size: 6,
                  color: Color(0xFF0A84FF),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
