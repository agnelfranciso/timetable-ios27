import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../logic/time_engine.dart';
import '../models/timetable_data.dart';
import 'config_sheets.dart';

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
    final secondaryText =
        isDark ? const Color(0xFF98989F) : CupertinoColors.systemGrey;
    final topPad = MediaQuery.paddingOf(context).top + 60;

    final busSummary = prefs.busMode
        ? '${TimeEngine.formatTimeShort(prefs.busMorningDep, prefs.is24Hour)}–${TimeEngine.formatTimeShort(prefs.busMorningArr, prefs.is24Hour)} · ${TimeEngine.formatTimeShort('16:15', prefs.is24Hour)}–${TimeEngine.formatTimeShort(prefs.busEveningArr, prefs.is24Hour)}'
        : 'Off';
    final honorSummary = prefs.hasHonorMinor
        ? prefs.honorMinorName
        : 'None (Early Wed)';
    final notifySummary = prefs.notifyEnabled
        ? 'On · ${prefs.notifyMinutesBefore}m before'
        : 'Off';

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, topPad, 16, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _sectionHeader('COMMUTE & ALERTS', secondaryText),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                margin: EdgeInsets.zero,
                children: [
                  GlassListTile(
                    leading: Icon(CupertinoIcons.bus, size: 18, color: secondaryText),
                    title: Text('College Bus', style: TextStyle(color: primaryText)),
                    subtitle: Text(busSummary, style: TextStyle(fontSize: 12, color: secondaryText)),
                    trailing: Icon(CupertinoIcons.chevron_right, size: 15, color: secondaryText),
                    onTap: () => showBusConfiguratorSheet(
                      context: context,
                      prefs: prefs,
                      onUpdatePrefs: onUpdatePrefs,
                    ),
                  ),
                  GlassListTile(
                    leading: Icon(CupertinoIcons.bell_fill, size: 18, color: secondaryText),
                    title: Text('Notify Classes', style: TextStyle(color: primaryText)),
                    subtitle: Text(notifySummary, style: TextStyle(fontSize: 12, color: secondaryText)),
                    trailing: Icon(CupertinoIcons.chevron_right, size: 15, color: secondaryText),
                    onTap: () => showNotifyClassesSheet(
                      context: context,
                      prefs: prefs,
                      onUpdatePrefs: onUpdatePrefs,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),
              _sectionHeader('ACADEMICS', secondaryText),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                margin: EdgeInsets.zero,
                children: [
                  GlassListTile(
                    leading: Icon(CupertinoIcons.rosette, size: 18, color: secondaryText),
                    title: Text('Honor / Minor', style: TextStyle(color: primaryText)),
                    subtitle: Text(honorSummary, style: TextStyle(fontSize: 12, color: secondaryText)),
                    trailing: Icon(CupertinoIcons.chevron_right, size: 15, color: secondaryText),
                    onTap: () => showHonorMinorSheet(
                      context: context,
                      prefs: prefs,
                      onUpdatePrefs: onUpdatePrefs,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _subLabel('PE-1 Elective', secondaryText),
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
              const SizedBox(height: 14),
              _subLabel('Monday Lab Batch', secondaryText),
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
              const SizedBox(height: 14),
              _subLabel('Thursday Lab Batch', secondaryText),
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
              _sectionHeader('APPEARANCE & CLOCK', secondaryText),
              _subLabel('Clock Format', secondaryText),
              GlassSegmentedControl(
                segments: const [
                  GlassSegment(label: 'Auto'),
                  GlassSegment(label: '12-Hour'),
                  GlassSegment(label: '24-Hour'),
                ],
                selectedIndex: prefs.clockMode.index,
                onSegmentSelected: (idx) => onUpdatePrefs(
                  prefs.copyWith(clockMode: ClockMode.values[idx]),
                ),
              ),
              const SizedBox(height: 12),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                margin: EdgeInsets.zero,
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

              const SizedBox(height: 22),
              _sectionHeader('DEVELOPER & DATA', secondaryText),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                margin: EdgeInsets.zero,
                children: [
                  GlassListTile(
                    leading: Icon(CupertinoIcons.clock_fill, size: 18, color: secondaryText),
                    title: Text('Time Scenario Tester', style: TextStyle(color: primaryText)),
                    subtitle: Text(
                      simulatedTime == null ? 'Live system time' : 'Simulated time active',
                      style: TextStyle(fontSize: 12, color: secondaryText),
                    ),
                    trailing: Icon(CupertinoIcons.chevron_right, size: 15, color: secondaryText),
                    onTap: () => _openTimeTesterSheet(context),
                  ),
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

  void _openTimeTesterSheet(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText =
        isDark ? const Color(0xFF98989F) : CupertinoColors.systemGrey;

    final presets = <({String label, DateTime time})>[
      (label: 'Mon 08:20 (Bus In)', time: DateTime(2026, 12, 14, 8, 20)),
      (label: 'Mon 09:15 (COA Live)', time: DateTime(2026, 12, 14, 9, 15)),
      (label: 'Tue 10:05 (COA PBL)', time: DateTime(2026, 12, 15, 10, 5)),
      (label: 'Tue 10:44 (Break)', time: DateTime(2026, 12, 15, 10, 44)),
      (label: 'Wed 14:30 (After 2:10)', time: DateTime(2026, 12, 16, 14, 30)),
      (label: 'Thu 11:00 (Lab)', time: DateTime(2026, 12, 17, 11, 0)),
      (label: 'Fri 11:55 (PT)', time: DateTime(2026, 12, 18, 11, 55)),
      (label: 'Fri 13:10 (Long Lunch)', time: DateTime(2026, 12, 18, 13, 10)),
      (label: 'Mon 16:08 (Wait Bus)', time: DateTime(2026, 12, 14, 16, 8)),
      (label: 'Mon 16:35 (Bus Home)', time: DateTime(2026, 12, 14, 16, 35)),
      (label: 'Sun 23:25 (Bedtime)', time: DateTime(2026, 12, 13, 23, 25)),
    ];

    GlassModalSheet.show(
      context: context,
      surfaceStyle: GlassSurfaceStyle.solid,
      initialState: GlassSheetState.full,
      builder: (ctx) => InheritedGlassSurfaceStyle(
        surfaceStyle: GlassSurfaceStyle.solid,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Time Scenario Tester',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: primaryText,
                      ),
                    ),
                  ),
                  GlassIconButton(
                    icon: const Icon(CupertinoIcons.xmark, size: 18),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                margin: EdgeInsets.zero,
                children: [
                  GlassListTile(
                    leading: Icon(CupertinoIcons.arrow_counterclockwise,
                        size: 18, color: secondaryText),
                    title: Text('Use Live System Time',
                        style: TextStyle(color: primaryText)),
                    trailing: Icon(
                      simulatedTime == null
                          ? CupertinoIcons.checkmark_circle_fill
                          : CupertinoIcons.circle,
                      color: simulatedTime == null
                          ? const Color(0xFF30D158)
                          : secondaryText,
                    ),
                    onTap: () {
                      onSetSimulatedTime(null);
                      Navigator.of(ctx).pop();
                    },
                  ),
                  for (final preset in presets)
                    GlassListTile(
                      leading: Icon(CupertinoIcons.clock_fill,
                          size: 16, color: secondaryText),
                      title: Text(preset.label,
                          style: TextStyle(color: primaryText)),
                      trailing: Icon(
                        simulatedTime == preset.time
                            ? CupertinoIcons.checkmark_circle_fill
                            : CupertinoIcons.chevron_right,
                        size: 16,
                        color: simulatedTime == preset.time
                            ? const Color(0xFF0A84FF)
                            : secondaryText,
                      ),
                      onTap: () {
                        onSetSimulatedTime(preset.time);
                        Navigator.of(ctx).pop();
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  GlassListTile _switchTile({
    required IconData icon,
    required String title,
    required bool value,
    required Color primaryText,
    required Color secondaryText,
    required ValueChanged<bool> onChanged,
  }) {
    return GlassListTile(
      leading: Icon(icon, size: 18, color: secondaryText),
      title: Text(title, style: TextStyle(color: primaryText)),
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

  Widget _subLabel(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        title,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: color),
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
