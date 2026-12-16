import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../models/timetable_data.dart';

class SettingsScreen extends StatelessWidget {
  final UserPrefs prefs;
  final ValueChanged<UserPrefs> onUpdatePrefs;
  final DateTime? simulatedTime;
  final ValueChanged<DateTime?> onSetSimulatedTime;
  final VoidCallback onClearNotes;

  const SettingsScreen({
    super.key,
    required this.prefs,
    required this.onUpdatePrefs,
    required this.simulatedTime,
    required this.onSetSimulatedTime,
    required this.onClearNotes,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? const Color(0xFF98989F)
        : CupertinoColors.systemGrey;

    final presets = <({String label, DateTime time})>[
      (label: 'Mon 08:20 (Bus In)', time: DateTime(2026, 12, 14, 8, 20)),
      (label: 'Mon 09:15 (COA Live)', time: DateTime(2026, 12, 14, 9, 15)),
      (label: 'Tue 10:05 (COA PBL)', time: DateTime(2026, 12, 15, 10, 5)),
      (label: 'Tue 10:44 (Break)', time: DateTime(2026, 12, 15, 10, 44)),
      (label: 'Wed 14:30 (Free)', time: DateTime(2026, 12, 16, 14, 30)),
      (label: 'Thu 11:00 (Lab)', time: DateTime(2026, 12, 17, 11, 0)),
      (label: 'Fri 11:55 (PT)', time: DateTime(2026, 12, 18, 11, 55)),
      (label: 'Fri 13:10 (Long Lunch)', time: DateTime(2026, 12, 18, 13, 10)),
      (label: 'Mon 16:08 (Wait Bus)', time: DateTime(2026, 12, 14, 16, 8)),
      (label: 'Mon 16:35 (Bus Home)', time: DateTime(2026, 12, 14, 16, 35)),
      (label: 'Sun 23:25 (Bedtime)', time: DateTime(2026, 12, 13, 23, 25)),
    ];

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _sectionHeader('APPEARANCE & CLOCK', secondaryText),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                children: [
                  GlassListTile(
                    leading: const Icon(CupertinoIcons.moon_fill, size: 18),
                    title: const Text('Dark Liquid Glass'),
                    trailing: GlassSwitch(
                      value: prefs.isDark,
                      onChanged: (v) =>
                          onUpdatePrefs(prefs.copyWith(isDark: v)),
                    ),
                  ),
                  GlassListTile(
                    leading: const Icon(CupertinoIcons.clock, size: 18),
                    title: const Text('24-Hour Clock'),
                    trailing: GlassSwitch(
                      value: prefs.is24Hour,
                      onChanged: (v) =>
                          onUpdatePrefs(prefs.copyWith(is24Hour: v)),
                    ),
                  ),
                  GlassListTile(
                    leading: const Icon(CupertinoIcons.timer, size: 18),
                    title: const Text('Countdown Seconds'),
                    trailing: GlassSwitch(
                      value: prefs.showSeconds,
                      onChanged: (v) =>
                          onUpdatePrefs(prefs.copyWith(showSeconds: v)),
                    ),
                  ),
                  GlassListTile(
                    leading: const Icon(CupertinoIcons.person_crop_circle,
                        size: 18),
                    title: const Text('Faculty Avatars'),
                    trailing: GlassSwitch(
                      value: prefs.showAvatars,
                      onChanged: (v) =>
                          onUpdatePrefs(prefs.copyWith(showAvatars: v)),
                    ),
                  ),
                  GlassListTile(
                    leading:
                        const Icon(CupertinoIcons.list_bullet, size: 18),
                    title: const Text('Compact Rows'),
                    trailing: GlassSwitch(
                      value: prefs.compactRows,
                      onChanged: (v) =>
                          onUpdatePrefs(prefs.copyWith(compactRows: v)),
                    ),
                  ),
                  GlassListTile(
                    leading: const Icon(CupertinoIcons.bus, size: 18),
                    title: const Text('College Bus Mode'),
                    subtitle: const Text('8:00–8:40 AM & 4:00–5:00 PM'),
                    trailing: GlassSwitch(
                      value: prefs.busMode,
                      onChanged: (v) =>
                          onUpdatePrefs(prefs.copyWith(busMode: v)),
                    ),
                  ),
                  GlassListTile(
                    leading:
                        const Icon(CupertinoIcons.sparkles, size: 18),
                    title: const Text('Reduce Motion'),
                    trailing: GlassSwitch(
                      value: prefs.reduceMotion,
                      onChanged: (v) =>
                          onUpdatePrefs(prefs.copyWith(reduceMotion: v)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              _sectionHeader('PE-1 ELECTIVE', secondaryText),
              GlassSegmentedControl(
                segments: const [
                  GlassSegment(label: 'Not Set'),
                  GlassSegment(label: 'Blockchain'),
                  GlassSegment(label: 'AI & ML'),
                ],
                selectedIndex: prefs.pe.index,
                onSegmentSelected: (idx) => onUpdatePrefs(
                  prefs.copyWith(pe: PeElective.values[idx]),
                ),
              ),

              const SizedBox(height: 20),
              _sectionHeader('MONDAY LAB BATCH', secondaryText),
              GlassSegmentedControl(
                segments: const [
                  GlassSegment(label: 'Both'),
                  GlassSegment(label: 'OS Lab'),
                  GlassSegment(label: 'DBMS Lab'),
                ],
                selectedIndex: prefs.monLab.index,
                onSegmentSelected: (idx) => onUpdatePrefs(
                  prefs.copyWith(monLab: LabChoice.values[idx]),
                ),
              ),

              const SizedBox(height: 20),
              _sectionHeader('THURSDAY LAB BATCH', secondaryText),
              GlassSegmentedControl(
                segments: const [
                  GlassSegment(label: 'Both'),
                  GlassSegment(label: 'OS Lab'),
                  GlassSegment(label: 'DBMS Lab'),
                ],
                selectedIndex: prefs.thuLab.index,
                onSegmentSelected: (idx) => onUpdatePrefs(
                  prefs.copyWith(thuLab: LabChoice.values[idx]),
                ),
              ),

              const SizedBox(height: 22),
              _sectionHeader('TIME SCENARIO TESTER (TEMP)', secondaryText),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                children: [
                  GlassListTile(
                    leading: const Icon(CupertinoIcons.arrow_counterclockwise,
                        size: 18),
                    title: const Text('Use Live System Time'),
                    trailing: Icon(
                      simulatedTime == null
                          ? CupertinoIcons.checkmark_circle_fill
                          : CupertinoIcons.circle,
                      color: simulatedTime == null
                          ? const Color(0xFF30D158)
                          : secondaryText,
                    ),
                    onTap: () => onSetSimulatedTime(null),
                  ),
                  for (final preset in presets)
                    GlassListTile(
                      leading: const Icon(CupertinoIcons.clock_fill, size: 16),
                      title: Text(preset.label),
                      trailing: Icon(
                        simulatedTime == preset.time
                            ? CupertinoIcons.checkmark_circle_fill
                            : CupertinoIcons.chevron_right,
                        size: 16,
                        color: simulatedTime == preset.time
                            ? const Color(0xFF0A84FF)
                            : secondaryText,
                      ),
                      onTap: () => onSetSimulatedTime(preset.time),
                    ),
                ],
              ),

              const SizedBox(height: 22),
              _sectionHeader('DATA', secondaryText),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                children: [
                  GlassListTile(
                    leading: const Icon(
                      CupertinoIcons.trash,
                      size: 18,
                      color: CupertinoColors.destructiveRed,
                    ),
                    title: const Text(
                      'Clear All Slot Notes',
                      style: TextStyle(color: CupertinoColors.destructiveRed),
                    ),
                    onTap: () => _confirmClearNotes(context),
                  ),
                ],
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: color,
        ),
      ),
    );
  }

  void _confirmClearNotes(BuildContext context) {
    showGlassConfirmationDialog(
      context: context,
      title: 'Clear All Notes?',
      message: 'This removes every saved note across all weekday slots.',
      actions: [
        GlassConfirmationDialogAction(
          label: 'Clear Notes',
          isDestructive: true,
          onPressed: onClearNotes,
        ),
      ],
    );
  }
}
