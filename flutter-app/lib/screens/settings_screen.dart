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
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText = isDark
        ? const Color(0xFF98989F)
        : CupertinoColors.systemGrey;
    final topPad = MediaQuery.paddingOf(context).top + 60;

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
          padding: EdgeInsets.fromLTRB(16, topPad, 16, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _sectionHeader('APPEARANCE & CLOCK', secondaryText),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                children: [
                  _switchTile(
                    icon: CupertinoIcons.moon_fill,
                    title: 'Dark Liquid Glass',
                    value: prefs.isDark,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onChanged: (v) => onUpdatePrefs(prefs.copyWith(isDark: v)),
                  ),
                  _switchTile(
                    icon: CupertinoIcons.clock,
                    title: '24-Hour Clock',
                    value: prefs.is24Hour,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onChanged: (v) =>
                        onUpdatePrefs(prefs.copyWith(is24Hour: v)),
                  ),
                  _switchTile(
                    icon: CupertinoIcons.timer,
                    title: 'Countdown Seconds',
                    value: prefs.showSeconds,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onChanged: (v) =>
                        onUpdatePrefs(prefs.copyWith(showSeconds: v)),
                  ),
                  _switchTile(
                    icon: CupertinoIcons.person_crop_circle,
                    title: 'Faculty Avatars',
                    value: prefs.showAvatars,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onChanged: (v) =>
                        onUpdatePrefs(prefs.copyWith(showAvatars: v)),
                  ),
                  _switchTile(
                    icon: CupertinoIcons.list_bullet,
                    title: 'Compact Rows',
                    value: prefs.compactRows,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onChanged: (v) =>
                        onUpdatePrefs(prefs.copyWith(compactRows: v)),
                  ),
                  _switchTile(
                    icon: CupertinoIcons.bus,
                    title: 'College Bus Mode',
                    subtitle: '8:00–8:40 AM & 4:00–5:00 PM',
                    value: prefs.busMode,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onChanged: (v) =>
                        onUpdatePrefs(prefs.copyWith(busMode: v)),
                  ),
                  _switchTile(
                    icon: CupertinoIcons.sparkles,
                    title: 'Reduce Motion',
                    value: prefs.reduceMotion,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onChanged: (v) =>
                        onUpdatePrefs(prefs.copyWith(reduceMotion: v)),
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
                    leading: Icon(
                      CupertinoIcons.arrow_counterclockwise,
                      size: 18,
                      color: secondaryText,
                    ),
                    title: Text(
                      'Use Live System Time',
                      style: TextStyle(color: primaryText),
                    ),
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
                      leading: Icon(
                        CupertinoIcons.clock_fill,
                        size: 16,
                        color: secondaryText,
                      ),
                      title: Text(
                        preset.label,
                        style: TextStyle(color: primaryText),
                      ),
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

  GlassListTile _switchTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required Color primaryText,
    required Color secondaryText,
    required ValueChanged<bool> onChanged,
  }) {
    return GlassListTile(
      leading: Icon(icon, size: 18, color: secondaryText),
      title: Text(title, style: TextStyle(color: primaryText)),
      subtitle: subtitle != null
          ? Text(subtitle, style: TextStyle(fontSize: 12, color: secondaryText))
          : null,
      trailing: GlassSwitch(value: value, onChanged: onChanged),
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
