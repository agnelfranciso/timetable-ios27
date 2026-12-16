import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../logic/time_engine.dart';
import '../models/timetable_data.dart';
import '../widgets/faculty_avatars.dart';
import 'slot_detail_sheet.dart';

class TodayScreen extends StatelessWidget {
  final DateTime now;
  final AppStatus status;
  final UserPrefs prefs;
  final PrefsStore store;
  final bool isDemoMode;
  final VoidCallback onOpenTester;
  final VoidCallback onNoteChanged;

  const TodayScreen({
    super.key,
    required this.now,
    required this.status,
    required this.prefs,
    required this.store,
    required this.isDemoMode,
    required this.onOpenTester,
    required this.onNoteChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText = isDark
        ? const Color(0xFF98989F)
        : CupertinoColors.systemGrey;
    final cardBg =
        isDark ? const Color(0xFF161618) : const Color(0xFFFFFFFF);
    final chipBg =
        isDark ? const Color(0xFF232326) : const Color(0xFFEEEEF2);

    final targetSlots = TimetableData.schedule[status.targetDayIndex] ?? [];
    final classCount = targetSlots.where(TimetableData.isClassSlot).length;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (isDemoMode)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: onOpenTester,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: status.mood.accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: status.mood.accent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.clock_fill,
                            size: 16,
                            color: status.mood.accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Simulated time active · Tap to adjust in Settings',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: primaryText,
                              ),
                            ),
                          ),
                          Icon(
                            CupertinoIcons.chevron_right,
                            size: 14,
                            color: secondaryText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Hero Status Card (Apple Music / iOS 27 minimal calm surface)
              AnimatedContainer(
                duration: prefs.reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF262629)
                        : const Color(0xFFE5E5EA),
                    width: 0.8,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: status.mood.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          status.badgeText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: status.mood.accent,
                          ),
                        ),
                        const Spacer(),
                        if (status.countdownSeconds != null)
                          Text(
                            TimeEngine.formatCountdown(
                              status.countdownSeconds!,
                              showSeconds: prefs.showSeconds,
                            ),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: primaryText,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      status.heroTitle,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                        height: 1.15,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      status.heroSubtitle,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        color: secondaryText,
                      ),
                    ),
                    if (status.progress != null) ...[
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          height: 5,
                          color: chipBg,
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: status.progress!.clamp(0.0, 1.0),
                            child: Container(color: status.mood.accent),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            TimeEngine.formatTime(
                              status.currentSlot!.start,
                              prefs.is24Hour,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryText,
                            ),
                          ),
                          if (status.remainingMinutes != null)
                            Text(
                              '${status.remainingMinutes} min left',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: primaryText,
                              ),
                            ),
                          Text(
                            TimeEngine.formatTime(
                              status.currentSlot!.end,
                              prefs.is24Hour,
                            ),
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (prefs.showAvatars &&
                        status.currentResolved != null &&
                        status.currentResolved!.faculty.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          FacultyAvatarStack(
                            facultyNames: status.currentResolved!.faculty,
                            size: 30,
                            borderColor: cardBg,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              status.currentResolved!.faculty.join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: secondaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaPill(
                          label: status.targetLabel,
                          bg: chipBg,
                          fg: primaryText,
                        ),
                        _MetaPill(
                          label: '$classCount sessions',
                          bg: chipBg,
                          fg: secondaryText,
                        ),
                        if (status.currentResolved?.code.isNotEmpty == true)
                          _MetaPill(
                            label: status.currentResolved!.code,
                            bg: chipBg,
                            fg: secondaryText,
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Up Next card (respects bus-home rule: hidden while on bus home)
              if (status.showNextCard && status.nextSlot != null) ...[
                const SizedBox(height: 22),
                Text(
                  status.nextCardHeader,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: secondaryText,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => showSlotDetailSheet(
                    context: context,
                    dayIndex: status.targetDayIndex,
                    slot: status.nextSlot!,
                    prefs: prefs,
                    store: store,
                    onNoteChanged: onNoteChanged,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF262629)
                            : const Color(0xFFE5E5EA),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      children: [
                        if (prefs.showAvatars &&
                            status.nextResolved != null &&
                            status.nextResolved!.faculty.isNotEmpty) ...[
                          FacultyAvatarStack(
                            facultyNames: status.nextResolved!.faculty,
                            size: 36,
                            borderColor: cardBg,
                          ),
                          const SizedBox(width: 12),
                        ] else ...[
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: chipBg,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              CupertinoIcons.arrow_right,
                              size: 16,
                              color: primaryText,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                status.nextResolved?.title ??
                                    status.nextSlot!.short,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: primaryText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${TimeEngine.formatTime(status.nextSlot!.start, prefs.is24Hour)} – ${TimeEngine.formatTime(status.nextSlot!.end, prefs.is24Hour)}'
                                '${status.nextResolved?.code.isNotEmpty == true ? ' · ${status.nextResolved!.code}' : ''}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          CupertinoIcons.chevron_right,
                          size: 16,
                          color: secondaryText,
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // Day Tracklist
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${status.targetLabel.toUpperCase()} SCHEDULE',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      color: secondaryText,
                    ),
                  ),
                  Text(
                    'Tap any slot for notes',
                    style: TextStyle(fontSize: 12, color: secondaryText),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                children: [
                  for (final slot in targetSlots)
                    _buildSlotTile(
                      context,
                      slot,
                      isDark,
                      primaryText,
                      secondaryText,
                      cardBg,
                    ),
                ],
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildSlotTile(
    BuildContext context,
    PeriodSlot slot,
    bool isDark,
    Color primaryText,
    Color secondaryText,
    Color cardBg,
  ) {
    final resolved = TimetableData.resolve(slot, prefs);
    final isCurrent = status.currentSlot?.start == slot.start &&
        status.targetDayIndex == now.weekday;
    final hasNote = store.getNote(status.targetDayIndex, slot.start).isNotEmpty;
    final startStr = TimeEngine.formatTimeShort(slot.start, prefs.is24Hour);
    final endStr = TimeEngine.formatTimeShort(slot.end, prefs.is24Hour);

    final IconData leadingIcon;
    switch (slot.type) {
      case SlotType.lab:
        leadingIcon = CupertinoIcons.lab_flask;
        break;
      case SlotType.brk:
        leadingIcon = CupertinoIcons.pause_circle;
        break;
      case SlotType.lunch:
        leadingIcon = CupertinoIcons.tray_full;
        break;
      case SlotType.activity:
        leadingIcon = slot.short == 'PT'
            ? CupertinoIcons.sportscourt
            : CupertinoIcons.sparkles;
        break;
      case SlotType.free:
        leadingIcon = CupertinoIcons.moon_stars;
        break;
      case SlotType.theory:
        leadingIcon = CupertinoIcons.book;
        break;
    }

    return GlassListTile(
      dense: prefs.compactRows,
      onTap: () => showSlotDetailSheet(
        context: context,
        dayIndex: status.targetDayIndex,
        slot: slot,
        prefs: prefs,
        store: store,
        onNoteChanged: onNoteChanged,
      ),
      leading: isCurrent
          ? Icon(
              CupertinoIcons.play_fill,
              size: 18,
              color: status.mood.accent,
            )
          : Icon(leadingIcon, size: 18, color: secondaryText),
      title: Row(
        children: [
          Flexible(
            child: Text(
              resolved.shortTitle,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                color: isCurrent ? status.mood.accent : primaryText,
              ),
            ),
          ),
          if (hasNote) ...[
            const SizedBox(width: 6),
            Icon(
              CupertinoIcons.doc_text_fill,
              size: 12,
              color: status.mood.accent,
            ),
          ],
        ],
      ),
      subtitle: Text(
        '$startStr – $endStr'
        '${resolved.tag != null ? ' · ${resolved.tag}' : ''}',
        style: TextStyle(fontSize: 12, color: secondaryText),
      ),
      trailing: prefs.showAvatars && resolved.faculty.isNotEmpty
          ? FacultyAvatarStack(
              facultyNames: resolved.faculty,
              size: 24,
              borderColor: cardBg,
            )
          : Icon(
              CupertinoIcons.chevron_right,
              size: 14,
              color: secondaryText.withValues(alpha: 0.6),
            ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _MetaPill({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
      ),
    );
  }
}
