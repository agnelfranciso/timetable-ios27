import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../logic/time_engine.dart';
import '../models/timetable_data.dart';
import '../widgets/faculty_avatars.dart';
import 'config_sheets.dart';
import 'slot_detail_sheet.dart';

class TodayScreen extends StatelessWidget {
  final DateTime now;
  final AppStatus status;
  final UserPrefs prefs;
  final PrefsStore store;
  final bool isDemoMode;
  final VoidCallback onOpenTester;
  final VoidCallback onNoteChanged;
  final ValueChanged<UserPrefs> onUpdatePrefs;

  const TodayScreen({
    super.key,
    required this.now,
    required this.status,
    required this.prefs,
    required this.store,
    required this.isDemoMode,
    required this.onOpenTester,
    required this.onNoteChanged,
    required this.onUpdatePrefs,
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
    final borderColor =
        isDark ? const Color(0xFF262629) : const Color(0xFFE5E5EA);

    final targetSlots = TimetableData.schedule[status.defaultDay] ?? [];
    final classCount =
        targetSlots.where((s) => TimetableData.isClassSlot(s, prefs)).length;
    final labCount = targetSlots
        .where((s) => TimetableData.resolve(s, prefs).subject.type == SlotType.lab)
        .length;
    final wrapTime = status.defaultDay == 3 && !prefs.hasHonorMinor
        ? TimeEngine.formatTime('14:10', prefs.is24Hour)
        : TimeEngine.formatTime('16:00', prefs.is24Hour);
    final liveResolved = status.liveSlot != null
        ? TimetableData.resolve(status.liveSlot!, prefs)
        : null;
    final nextResolved = status.nextSlot != null
        ? TimetableData.resolve(status.nextSlot!.$2, prefs)
        : null;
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
                          status.badge,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: status.mood.accent,
                          ),
                        ),
                        const Spacer(),
                        if (status.countdownSec > 0)
                          Text(
                            TimeEngine.formatCountdown(
                              status.countdownSec,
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
                      status.title,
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
                      status.subtitle,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        color: secondaryText,
                      ),
                    ),
                    if (status.progress != null) ...[
                      const SizedBox(height: 16),
                      _AnimatedTimeProgressBar(
                        progress: status.progress!.pct.clamp(0.0, 1.0),
                        accent: status.mood.accent,
                        trackColor: chipBg,
                        reduceMotion: prefs.reduceMotion,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            status.progress!.start,
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryText,
                            ),
                          ),
                          Text(
                            status.progress!.mid,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: primaryText,
                            ),
                          ),
                          Text(
                            status.progress!.end,
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (prefs.showAvatars &&
                        liveResolved != null &&
                        liveResolved.subject.facultyList.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          FacultyAvatarStack(
                            facultyNames: liveResolved.subject.facultyList,
                            size: 30,
                            borderColor: cardBg,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              liveResolved.subject.facultyList.join(' · '),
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
                          label: TimetableData.dayNames[status.defaultDay],
                          bg: chipBg,
                          fg: primaryText,
                        ),
                        _MetaPill(
                          label: '$classCount sessions',
                          bg: chipBg,
                          fg: secondaryText,
                        ),
                        if (liveResolved != null &&
                            liveResolved.subject.code.isNotEmpty)
                          _MetaPill(
                            label: liveResolved.subject.code,
                            bg: chipBg,
                            fg: secondaryText,
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // iOS-style 3-card Glance Strip (equal width, symmetrically aligned)
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _GlanceStatTile(
                      icon: CupertinoIcons.book_fill,
                      iconColor: const Color(0xFF0A84FF),
                      label: 'Sessions',
                      value: '$classCount',
                      cardBg: cardBg,
                      borderColor: borderColor,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GlanceStatTile(
                      icon: CupertinoIcons.lab_flask,
                      iconColor: const Color(0xFF30D158),
                      label: labCount > 0 ? 'Lab Block' : 'Format',
                      value: labCount > 0
                          ? '$labCount×'
                          : (status.defaultDay == 5 ? '80m Lunch' : 'Theory'),
                      cardBg: cardBg,
                      borderColor: borderColor,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GlanceStatTile(
                      icon: CupertinoIcons.flag_fill,
                      iconColor: const Color(0xFFFF9F0A),
                      label: 'Wrap-Up',
                      value: wrapTime,
                      cardBg: cardBg,
                      borderColor: borderColor,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                  ),
                ],
              ),

              // 2-card Quick Commute & Notify Row (equal width, interactive popups)
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => showBusConfiguratorSheet(
                        context: context,
                        prefs: prefs,
                        onUpdatePrefs: onUpdatePrefs,
                      ),
                      child: _QuickActionCard(
                        icon: CupertinoIcons.bus,
                        accent: const Color(0xFF0A84FF),
                        title: 'College Bus',
                        subtitle: prefs.busMode
                            ? '${TimeEngine.formatTimeShort(prefs.busMorningDep, prefs.is24Hour)} · ${TimeEngine.formatTimeShort('16:15', prefs.is24Hour)}'
                            : 'Off',
                        cardBg: cardBg,
                        borderColor: borderColor,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => showNotifyClassesSheet(
                        context: context,
                        prefs: prefs,
                        onUpdatePrefs: onUpdatePrefs,
                      ),
                      child: _QuickActionCard(
                        icon: prefs.notifyEnabled
                            ? CupertinoIcons.bell_fill
                            : CupertinoIcons.bell,
                        accent: prefs.notifyEnabled
                            ? const Color(0xFF30D158)
                            : secondaryText,
                        title: 'Notify Classes',
                        subtitle: prefs.notifyEnabled
                            ? '${prefs.notifyMinutesBefore}m before'
                            : 'Tap to set',
                        cardBg: cardBg,
                        borderColor: borderColor,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                      ),
                    ),
                  ),
                ],
              ),

              // Up Next card (respects bus-home rule: hidden while on bus home)
              if (!status.hideNextDetails && status.nextSlot != null) ...[
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    status.countdownLabel.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: secondaryText,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => showSlotDetailSheet(
                    context: context,
                    dayIndex: status.nextSlot!.$1,
                    slot: status.nextSlot!.$2,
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
                            nextResolved != null &&
                            nextResolved.subject.facultyList.isNotEmpty) ...[
                          FacultyAvatarStack(
                            facultyNames: nextResolved.subject.facultyList,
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
                                status.nextCardTitle.isNotEmpty
                                    ? status.nextCardTitle
                                    : (nextResolved?.displayName ?? ''),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: primaryText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                () {
                                  final t = status.nextCardTime.isNotEmpty
                                      ? status.nextCardTime
                                      : '${TimeEngine.formatTime(status.nextSlot!.$2.start, prefs.is24Hour)} – ${TimeEngine.formatTime(status.nextSlot!.$2.end, prefs.is24Hour)}';
                                  final s = status.nextCardSub.isNotEmpty
                                      ? status.nextCardSub
                                      : (nextResolved?.subject.code ?? '');
                                  return s.isNotEmpty ? '$t · $s' : t;
                                }(),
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      status.scheduleHeading.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: secondaryText,
                      ),
                    ),
                    Text(
                      status.scheduleMeta,
                      style: TextStyle(fontSize: 12, color: secondaryText),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                margin: EdgeInsets.zero,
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
    final isCurrent = status.liveSlot?.start == slot.start &&
        status.defaultDay == now.weekday;
    final hasNote = store.getNote(status.defaultDay, slot.start).isNotEmpty;
    final startStr = TimeEngine.formatTimeShort(slot.start, prefs.is24Hour);
    final endStr = TimeEngine.formatTimeShort(slot.end, prefs.is24Hour);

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
        dayIndex: status.defaultDay,
        slot: slot,
        prefs: prefs,
        store: store,
        onNoteChanged: onNoteChanged,
      ),
      leading: SizedBox(
        width: 24,
        child: Center(
          child: isCurrent
              ? Icon(
                  CupertinoIcons.play_fill,
                  size: 18,
                  color: status.mood.accent,
                )
              : Icon(leadingIcon, size: 18, color: secondaryText),
        ),
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              resolved.displayShort,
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
        '${resolved.note.isNotEmpty ? ' · ${resolved.note}' : ''}',
        style: TextStyle(fontSize: 12, color: secondaryText),
      ),
      trailing: SizedBox(
        width: 66,
        child: Align(
          alignment: Alignment.centerRight,
          child: prefs.showAvatars && resolved.subject.facultyList.isNotEmpty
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

class _GlanceStatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color cardBg;
  final Color borderColor;
  final Color primaryText;
  final Color secondaryText;

  const _GlanceStatTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.cardBg,
    required this.borderColor,
    required this.primaryText,
    required this.secondaryText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: secondaryText),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final Color cardBg;
  final Color borderColor;
  final Color primaryText;
  final Color secondaryText;

  const _QuickActionCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.cardBg,
    required this.borderColor,
    required this.primaryText,
    required this.secondaryText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: secondaryText),
                ),
              ],
            ),
          ),
          Icon(
            CupertinoIcons.chevron_right,
            size: 13,
            color: secondaryText.withValues(alpha: 0.6),
          ),
        ],
      ),
    );
  }
}

class _AnimatedTimeProgressBar extends StatefulWidget {
  final double progress;
  final Color accent;
  final Color trackColor;
  final bool reduceMotion;

  const _AnimatedTimeProgressBar({
    required this.progress,
    required this.accent,
    required this.trackColor,
    required this.reduceMotion,
  });

  @override
  State<_AnimatedTimeProgressBar> createState() =>
      _AnimatedTimeProgressBarState();
}

class _AnimatedTimeProgressBarState extends State<_AnimatedTimeProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (!widget.reduceMotion) _shimmer.repeat();
  }

  @override
  void didUpdateWidget(covariant _AnimatedTimeProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion && _shimmer.isAnimating) {
      _shimmer.stop();
    } else if (!widget.reduceMotion && !_shimmer.isAnimating) {
      _shimmer.repeat();
    }
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: widget.progress.clamp(0.0, 1.0)),
          duration: widget.reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            final fillW = (maxW * value).clamp(0.0, maxW);
            return SizedBox(
              height: 10,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 6,
                    width: maxW,
                    decoration: BoxDecoration(
                      color: widget.trackColor,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  if (fillW > 0)
                    AnimatedBuilder(
                      animation: _shimmer,
                      builder: (context, _) {
                        final t = _shimmer.value;
                        return Container(
                          height: 6,
                          width: fillW,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            gradient: widget.reduceMotion
                                ? null
                                : LinearGradient(
                                    begin: Alignment(-1.5 + t * 3.0, 0),
                                    end: Alignment(-0.5 + t * 3.0, 0),
                                    colors: [
                                      widget.accent,
                                      Color.lerp(
                                        widget.accent,
                                        CupertinoColors.white,
                                        0.45,
                                      )!,
                                      widget.accent,
                                    ],
                                  ),
                            color: widget.reduceMotion ? widget.accent : null,
                            boxShadow: [
                              BoxShadow(
                                color: widget.accent.withValues(alpha: 0.45),
                                blurRadius: 8,
                                spreadRadius: 0.5,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  if (fillW > 4)
                    Positioned(
                      left: (fillW - 5).clamp(0.0, maxW - 10),
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: CupertinoColors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: widget.accent,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: widget.accent.withValues(alpha: 0.6),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
