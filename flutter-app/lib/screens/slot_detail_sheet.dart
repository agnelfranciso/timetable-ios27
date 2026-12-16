import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../logic/time_engine.dart';
import '../models/timetable_data.dart';
import '../widgets/faculty_avatars.dart';

Future<void> showSubjectDetailSheet({
  required BuildContext context,
  required SubjectInfo subject,
  required UserPrefs prefs,
}) {
  return GlassModalSheet.show(
    context: context,
    surfaceStyle: GlassSurfaceStyle.solid,
    initialState: GlassSheetState.half,
    builder: (sheetCtx) {
      final isDark = CupertinoTheme.of(sheetCtx).brightness == Brightness.dark;
      final primaryText =
          isDark ? CupertinoColors.white : CupertinoColors.black;
      final secondaryText =
          isDark ? const Color(0xFF98989F) : CupertinoColors.systemGrey;
      final surfaceBg =
          isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7);

      // Collect weekly occurrences of this subject
      final occurrences = <({String day, String time, String suffix})>[];
      for (final day in TimetableData.weekdays) {
        final slots = TimetableData.schedule[day] ?? const [];
        for (final s in slots) {
          final matchLab = (subject.key == 'OSLAB' || subject.key == 'DBMSLAB') &&
              s.ref == 'LAB';
          if (s.ref == subject.key || matchLab) {
            occurrences.add((
              day: TimetableData.dayNames[day],
              time:
                  '${TimeEngine.formatTime(s.start, prefs.is24Hour)} – ${TimeEngine.formatTime(s.end, prefs.is24Hour)}',
              suffix: s.suffix,
            ));
          }
        }
      }

      return InheritedGlassSurfaceStyle(
        surfaceStyle: GlassSurfaceStyle.solid,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${subject.nba} · ${subject.code}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                            color: secondaryText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subject.name,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GlassIconButton(
                    icon: const Icon(CupertinoIcons.xmark, size: 18),
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                margin: EdgeInsets.zero,
                children: [
                  GlassListTile(
                    leading: Icon(CupertinoIcons.star_fill,
                        size: 18, color: secondaryText),
                    title: Text('Credits', style: TextStyle(color: primaryText)),
                    trailing: Text(
                      '${subject.credits}',
                      style: TextStyle(color: secondaryText),
                    ),
                  ),
                  GlassListTile(
                    leading: Icon(CupertinoIcons.tag_fill,
                        size: 18, color: secondaryText),
                    title: Text('Short Code',
                        style: TextStyle(color: primaryText)),
                    trailing: Text(
                      subject.short,
                      style: TextStyle(color: secondaryText),
                    ),
                  ),
                ],
              ),
              if (subject.facultyList.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  'FACULTY',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: secondaryText,
                  ),
                ),
                const SizedBox(height: 8),
                GlassGroupedSection(
                  surfaceStyle: GlassSurfaceStyle.solid,
                  margin: EdgeInsets.zero,
                  children: [
                    for (final name in subject.facultyList)
                      GlassListTile(
                        leading: FacultyAvatarStack(
                          facultyNames: [name],
                          size: 32,
                          borderColor: surfaceBg,
                        ),
                        title:
                            Text(name, style: TextStyle(color: primaryText)),
                      ),
                  ],
                ),
              ],
              if (occurrences.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  'WEEKLY SCHEDULE (${occurrences.length})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: secondaryText,
                  ),
                ),
                const SizedBox(height: 8),
                GlassGroupedSection(
                  surfaceStyle: GlassSurfaceStyle.solid,
                  margin: EdgeInsets.zero,
                  children: [
                    for (final occ in occurrences)
                      GlassListTile(
                        leading: Icon(CupertinoIcons.calendar,
                            size: 18, color: secondaryText),
                        title: Text(
                          occ.suffix.isNotEmpty
                              ? '${occ.day} ${occ.suffix}'
                              : occ.day,
                          style: TextStyle(color: primaryText),
                        ),
                        trailing: Text(
                          occ.time,
                          style: TextStyle(
                            fontSize: 13,
                            color: secondaryText,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showSlotDetailSheet({
  required BuildContext context,
  required int dayIndex,
  required PeriodSlot slot,
  required UserPrefs prefs,
  required PrefsStore store,
  required VoidCallback onNoteChanged,
}) {
  final resolved = TimetableData.resolve(slot, prefs);
  final dayName = TimetableData.dayNames[dayIndex];
  final initialNote = store.getNote(dayIndex, slot.start);

  return GlassModalSheet.show(
    context: context,
    surfaceStyle: GlassSurfaceStyle.solid,
    initialState: GlassSheetState.half,
    builder: (sheetCtx) {
      return _SlotDetailBody(
        dayIndex: dayIndex,
        dayName: dayName,
        slot: slot,
        resolved: resolved,
        prefs: prefs,
        store: store,
        initialNote: initialNote,
        onNoteChanged: onNoteChanged,
      );
    },
  );
}

class _SlotDetailBody extends StatefulWidget {
  final int dayIndex;
  final String dayName;
  final PeriodSlot slot;
  final ResolvedSlot resolved;
  final UserPrefs prefs;
  final PrefsStore store;
  final String initialNote;
  final VoidCallback onNoteChanged;

  const _SlotDetailBody({
    required this.dayIndex,
    required this.dayName,
    required this.slot,
    required this.resolved,
    required this.prefs,
    required this.store,
    required this.initialNote,
    required this.onNoteChanged,
  });

  @override
  State<_SlotDetailBody> createState() => _SlotDetailBodyState();
}

class _SlotDetailBodyState extends State<_SlotDetailBody> {
  late final TextEditingController _controller;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    FocusScope.of(context).unfocus();
    await widget.store.saveNote(
      widget.dayIndex,
      widget.slot.start,
      _controller.text.trim(),
    );
    widget.onNoteChanged();
    if (mounted) {
      setState(() => _saved = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _saved = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText = isDark
        ? CupertinoColors.systemGrey.darkColor
        : CupertinoColors.systemGrey;
    final surfaceBg =
        isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7);

    final startStr =
        TimeEngine.formatTime(widget.slot.start, widget.prefs.is24Hour);
    final endStr = TimeEngine.formatTime(widget.slot.end, widget.prefs.is24Hour);
    final duration =
        TimeEngine.toMin(widget.slot.end) - TimeEngine.toMin(widget.slot.start);

    return InheritedGlassSurfaceStyle(
      surfaceStyle: GlassSurfaceStyle.solid,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.dayName.toUpperCase()} · $startStr – $endStr',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                          color: secondaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.resolved.displayName,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                GlassIconButton(
                  icon: const Icon(CupertinoIcons.xmark, size: 18),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GlassGroupedSection(
              surfaceStyle: GlassSurfaceStyle.solid,
              margin: EdgeInsets.zero,
              children: [
                GlassListTile(
                  leading: Icon(CupertinoIcons.clock, size: 20, color: secondaryText),
                  title: Text('Duration', style: TextStyle(color: primaryText)),
                  trailing: Text(
                    '$duration min',
                    style: TextStyle(color: secondaryText),
                  ),
                ),
                if (widget.resolved.subject.code.isNotEmpty)
                  GlassListTile(
                    leading: Icon(CupertinoIcons.number, size: 20, color: secondaryText),
                    title: Text('Course Code', style: TextStyle(color: primaryText)),
                    trailing: Text(
                      '${widget.resolved.subject.nba} · ${widget.resolved.subject.code}',
                      style: TextStyle(color: secondaryText),
                    ),
                  ),
                if (widget.resolved.subject.credits > 0)
                  GlassListTile(
                    leading: Icon(CupertinoIcons.star, size: 20, color: secondaryText),
                    title: Text('Credits', style: TextStyle(color: primaryText)),
                    trailing: Text(
                      '${widget.resolved.subject.credits}',
                      style: TextStyle(color: secondaryText),
                    ),
                  ),
                if (widget.resolved.note.isNotEmpty)
                  GlassListTile(
                    leading: Icon(CupertinoIcons.tag, size: 20, color: secondaryText),
                    title: Text('Session Info', style: TextStyle(color: primaryText)),
                    subtitle: Text(
                      widget.resolved.note,
                      style: TextStyle(fontSize: 13, color: secondaryText),
                    ),
                  ),
              ],
            ),
            if (widget.resolved.subject.facultyList.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'FACULTY',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  color: secondaryText,
                ),
              ),
              const SizedBox(height: 8),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                margin: EdgeInsets.zero,
                children: [
                  for (final name in widget.resolved.subject.facultyList)
                    GlassListTile(
                      leading: FacultyAvatarStack(
                        facultyNames: [name],
                        size: 32,
                        borderColor: surfaceBg,
                      ),
                      title: Text(name, style: TextStyle(color: primaryText)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            Text(
              'PERSONAL NOTE',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: secondaryText,
              ),
            ),
            const SizedBox(height: 8),
            CupertinoTextField(
              controller: _controller,
              maxLines: 3,
              placeholder: 'Add assignment, room number, or reminder...',
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2C2C2E)
                    : const Color(0xFFE5E5EA),
                borderRadius: BorderRadius.circular(14),
              ),
              style: TextStyle(color: primaryText, fontSize: 15),
            ),
            const SizedBox(height: 12),
            GlassButton.custom(
              onTap: _saveNote,
              width: double.infinity,
              height: 48,
              shape: const LiquidRoundedSuperellipse(borderRadius: 14),
              style: GlassButtonStyle.prominent,
              tintColor: _saved
                  ? const Color(0xFF30D158)
                  : const Color(0xFF0A84FF),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _saved
                        ? CupertinoIcons.checkmark_circle_fill
                        : CupertinoIcons.doc_text,
                    size: 18,
                    color: CupertinoColors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _saved ? 'Saved' : 'Save Note',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
