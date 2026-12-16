import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import '../logic/time_engine.dart';
import '../models/timetable_data.dart';
import '../services/neon_sync_service.dart';
import '../services/notification_service.dart';

const _btnShape = LiquidRoundedSuperellipse(borderRadius: 14);

Future<void> showAppUpdateSheet({
  required BuildContext context,
  required AppReleaseInfo? release,
  required VoidCallback onSyncNow,
}) {
  return GlassModalSheet.show(
    context: context,
    surfaceStyle: GlassSurfaceStyle.solid,
    initialState: GlassSheetState.half,
    builder: (ctx) {
      final isDark = CupertinoTheme.of(ctx).brightness == Brightness.dark;
      final primaryText =
          isDark ? CupertinoColors.white : CupertinoColors.black;
      final secondaryText =
          isDark ? const Color(0xFF98989F) : CupertinoColors.systemGrey;
      final hasUpdate = release != null &&
          release.buildNumber > NeonSyncService.currentBuildNumber;

      Future<void> openUrl(String url) async {
        if (url.isEmpty) return;
        final uri = Uri.tryParse(url);
        if (uri != null) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      }

      return InheritedGlassSurfaceStyle(
        surfaceStyle: GlassSurfaceStyle.solid,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sheetHeader(
                context: ctx,
                eyebrow: 'NEON CLOUD & GITHUB',
                title: hasUpdate ? 'Update Available' : 'App & Timetable Sync',
                primaryText: primaryText,
                secondaryText: secondaryText,
              ),
              const SizedBox(height: 16),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                margin: EdgeInsets.zero,
                children: [
                  GlassListTile(
                    leading: Icon(CupertinoIcons.device_phone_portrait,
                        size: 18, color: secondaryText),
                    title: Text('Installed Version',
                        style: TextStyle(color: primaryText)),
                    trailing: Text(
                      'v${NeonSyncService.currentVersion} (${NeonSyncService.currentBuildNumber})',
                      style: TextStyle(color: secondaryText),
                    ),
                  ),
                  GlassListTile(
                    leading: Icon(CupertinoIcons.cloud_download_fill,
                        size: 18, color: secondaryText),
                    title: Text('Latest Release',
                        style: TextStyle(color: primaryText)),
                    trailing: Text(
                      release != null
                          ? 'v${release.version} (${release.buildNumber})'
                          : 'v${NeonSyncService.currentVersion}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: hasUpdate
                            ? const Color(0xFF30D158)
                            : secondaryText,
                      ),
                    ),
                  ),
                  GlassListTile(
                    leading: Icon(CupertinoIcons.calendar,
                        size: 18, color: secondaryText),
                    title: Text('Timetable Data',
                        style: TextStyle(color: primaryText)),
                    trailing: Text(
                      '${TimetableData.semesterLabel} · v${TimetableData.dataVersion}',
                      style: TextStyle(fontSize: 12, color: secondaryText),
                    ),
                  ),
                ],
              ),
              if (release != null && release.releaseNotes.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  release.releaseNotes,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: secondaryText,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              if (hasUpdate) ...[
                GlassButton.custom(
                  onTap: () => openUrl(release.apkUrl),
                  width: double.infinity,
                  height: 48,
                  shape: _btnShape,
                  style: GlassButtonStyle.prominent,
                  tintColor: const Color(0xFF30D158),
                  child: const Text(
                    'Download New APK',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              GlassButton.custom(
                onTap: () {
                  onSyncNow();
                  Navigator.of(ctx).pop();
                },
                width: double.infinity,
                height: 48,
                shape: _btnShape,
                style: GlassButtonStyle.prominent,
                tintColor: const Color(0xFF0A84FF),
                child: const Text(
                  'Sync Timetable Now',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.white,
                  ),
                ),
              ),
              if (release != null && release.githubRepoUrl.isNotEmpty) ...[
                const SizedBox(height: 10),
                Center(
                  child: CupertinoButton(
                    onPressed: () => openUrl(release.githubRepoUrl),
                    child: const Text(
                      'Open GitHub Repository',
                      style: TextStyle(fontSize: 14, color: Color(0xFF0A84FF)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showAcademicAllocatorSheet({
  required BuildContext context,
  required UserPrefs prefs,
  required ValueChanged<UserPrefs> onUpdatePrefs,
}) {
  return GlassModalSheet.show(
    context: context,
    surfaceStyle: GlassSurfaceStyle.solid,
    initialState: GlassSheetState.full,
    builder: (ctx) => _AcademicAllocatorBody(
      prefs: prefs,
      onUpdatePrefs: onUpdatePrefs,
    ),
  );
}

class _AcademicAllocatorBody extends StatefulWidget {
  final UserPrefs prefs;
  final ValueChanged<UserPrefs> onUpdatePrefs;

  const _AcademicAllocatorBody({
    required this.prefs,
    required this.onUpdatePrefs,
  });

  @override
  State<_AcademicAllocatorBody> createState() => _AcademicAllocatorBodyState();
}

class _AcademicAllocatorBodyState extends State<_AcademicAllocatorBody> {
  late PeElective _pe;
  late LabChoice _monLab;
  late LabChoice _thuLab;
  late bool _hasHonorMinor;
  late TextEditingController _nameCtrl;
  late TextEditingController _codeCtrl;
  late TextEditingController _facCtrl;

  @override
  void initState() {
    super.initState();
    _pe = widget.prefs.pe;
    _monLab = widget.prefs.monLab;
    _thuLab = widget.prefs.thuLab;
    _hasHonorMinor = widget.prefs.hasHonorMinor;
    _nameCtrl = TextEditingController(text: widget.prefs.honorMinorName);
    _codeCtrl = TextEditingController(text: widget.prefs.honorMinorCode);
    _facCtrl = TextEditingController(text: widget.prefs.honorMinorFaculty);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _facCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText =
        isDark ? const Color(0xFF98989F) : CupertinoColors.systemGrey;
    final fieldBg =
        isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA);

    return InheritedGlassSurfaceStyle(
      surfaceStyle: GlassSurfaceStyle.solid,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetHeader(
              context: context,
              eyebrow: 'S4 CSE · CYBER SECURITY',
              title: 'Academic Allocator',
              primaryText: primaryText,
              secondaryText: secondaryText,
            ),
            const SizedBox(height: 18),
            _label('PE-1 ELECTIVE', secondaryText),
            GlassSegmentedControl(
              segments: const [
                GlassSegment(label: 'Not Set'),
                GlassSegment(label: 'Blockchain'),
                GlassSegment(label: 'AI & ML'),
              ],
              selectedIndex: _pe.index,
              onSegmentSelected: (idx) =>
                  setState(() => _pe = PeElective.values[idx]),
            ),
            const SizedBox(height: 18),
            _label('MONDAY LAB BATCH', secondaryText),
            GlassSegmentedControl(
              segments: const [
                GlassSegment(label: 'Both'),
                GlassSegment(label: 'OS Lab'),
                GlassSegment(label: 'DBMS Lab'),
              ],
              selectedIndex: _monLab.index,
              onSegmentSelected: (idx) =>
                  setState(() => _monLab = LabChoice.values[idx]),
            ),
            const SizedBox(height: 18),
            _label('THURSDAY LAB BATCH', secondaryText),
            GlassSegmentedControl(
              segments: const [
                GlassSegment(label: 'Both'),
                GlassSegment(label: 'OS Lab'),
                GlassSegment(label: 'DBMS Lab'),
              ],
              selectedIndex: _thuLab.index,
              onSegmentSelected: (idx) =>
                  setState(() => _thuLab = LabChoice.values[idx]),
            ),
            const SizedBox(height: 20),
            _label('HONOR / MINOR (WED 2:20 – 4:00 PM)', secondaryText),
            GlassGroupedSection(
              surfaceStyle: GlassSurfaceStyle.solid,
              margin: EdgeInsets.zero,
              children: [
                GlassListTile(
                  leading: Icon(CupertinoIcons.rosette, size: 18, color: secondaryText),
                  title: Text('Enrolled in Honor / Minor',
                      style: TextStyle(color: primaryText)),
                  subtitle: Text(
                    'Off wraps Wednesday early at 2:10 PM',
                    style: TextStyle(fontSize: 12, color: secondaryText),
                  ),
                  trailing: GlassSwitch(
                    value: _hasHonorMinor,
                    onChanged: (v) => setState(() => _hasHonorMinor = v),
                  ),
                ),
              ],
            ),
            if (_hasHonorMinor) ...[
              const SizedBox(height: 12),
              CupertinoTextField(
                controller: _nameCtrl,
                placeholder: 'Subject Name (e.g. Cloud Security)',
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: fieldBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                style: TextStyle(color: primaryText, fontSize: 15),
              ),
              const SizedBox(height: 10),
              CupertinoTextField(
                controller: _codeCtrl,
                placeholder: 'Course Code (e.g. 25CSH401)',
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: fieldBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                style: TextStyle(color: primaryText, fontSize: 15),
              ),
              const SizedBox(height: 10),
              CupertinoTextField(
                controller: _facCtrl,
                placeholder: 'Faculty Name',
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: fieldBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                style: TextStyle(color: primaryText, fontSize: 15),
              ),
            ],
            const SizedBox(height: 22),
            GlassButton.custom(
              onTap: () {
                FocusScope.of(context).unfocus();
                widget.onUpdatePrefs(widget.prefs.copyWith(
                  pe: _pe,
                  monLab: _monLab,
                  thuLab: _thuLab,
                  hasHonorMinor: _hasHonorMinor,
                  honorMinorName: _nameCtrl.text.trim().isEmpty
                      ? 'Honor / Minor'
                      : _nameCtrl.text.trim(),
                  honorMinorCode: _codeCtrl.text.trim(),
                  honorMinorFaculty: _facCtrl.text.trim(),
                ));
                Navigator.of(context).pop();
              },
              width: double.infinity,
              height: 48,
              shape: _btnShape,
              style: GlassButtonStyle.prominent,
              tintColor: const Color(0xFF0A84FF),
              child: const Text(
                'Save Academic Allocations',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showBusConfiguratorSheet({
  required BuildContext context,
  required UserPrefs prefs,
  required ValueChanged<UserPrefs> onUpdatePrefs,
}) {
  return GlassModalSheet.show(
    context: context,
    surfaceStyle: GlassSurfaceStyle.solid,
    initialState: GlassSheetState.full,
    builder: (ctx) => _BusConfigBody(
      prefs: prefs,
      onUpdatePrefs: onUpdatePrefs,
    ),
  );
}

class _BusConfigBody extends StatefulWidget {
  final UserPrefs prefs;
  final ValueChanged<UserPrefs> onUpdatePrefs;

  const _BusConfigBody({
    required this.prefs,
    required this.onUpdatePrefs,
  });

  @override
  State<_BusConfigBody> createState() => _BusConfigBodyState();
}

class _BusConfigBodyState extends State<_BusConfigBody> {
  late bool _enabled;
  late DateTime _mDep;
  late DateTime _mArr;
  late DateTime _eArr;

  @override
  void initState() {
    super.initState();
    _enabled = widget.prefs.busMode;
    _mDep = _fromHhMm(widget.prefs.busMorningDep);
    _mArr = _fromHhMm(widget.prefs.busMorningArr);
    _eArr = _fromHhMm(widget.prefs.busEveningArr);
  }

  DateTime _fromHhMm(String hhmm) {
    final p = hhmm.split(':');
    return DateTime(2026, 12, 14, int.parse(p[0]), int.parse(p[1]));
  }

  String _toHhMm(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText =
        isDark ? const Color(0xFF98989F) : CupertinoColors.systemGrey;

    return InheritedGlassSurfaceStyle(
      surfaceStyle: GlassSurfaceStyle.solid,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetHeader(
              context: context,
              eyebrow: 'COMMUTE SCHEDULE',
              title: 'College Bus',
              primaryText: primaryText,
              secondaryText: secondaryText,
            ),
            const SizedBox(height: 16),
            GlassGroupedSection(
              surfaceStyle: GlassSurfaceStyle.solid,
              margin: EdgeInsets.zero,
              children: [
                GlassListTile(
                  leading: Icon(CupertinoIcons.bus, size: 18, color: secondaryText),
                  title: Text('Enable Bus Mode',
                      style: TextStyle(color: primaryText)),
                  subtitle: Text(
                    'Hides next-day details during evening ride home',
                    style: TextStyle(fontSize: 12, color: secondaryText),
                  ),
                  trailing: GlassSwitch(
                    value: _enabled,
                    onChanged: (v) => setState(() => _enabled = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _label('MORNING BUS TO CAMPUS', secondaryText),
            GlassGroupedSection(
              surfaceStyle: GlassSurfaceStyle.solid,
              margin: EdgeInsets.zero,
              children: [
                GlassListTile(
                  leading: Icon(CupertinoIcons.sunrise_fill,
                      size: 18, color: secondaryText),
                  title: Text('Morning Departure',
                      style: TextStyle(color: primaryText)),
                  trailing: GlassDatePicker.compact(
                    initialDateTime: _mDep,
                    mode: GlassDatePickerMode.time,
                    use24hFormat: widget.prefs.is24Hour,
                    minuteInterval: 5,
                    surfaceStyle: GlassSurfaceStyle.solid,
                    tintColor: const Color(0xFF0A84FF),
                    onDateTimeChanged: (dt) => setState(() => _mDep = dt),
                  ),
                ),
                GlassListTile(
                  leading: Icon(CupertinoIcons.location_fill,
                      size: 18, color: secondaryText),
                  title: Text('Campus Arrival',
                      style: TextStyle(color: primaryText)),
                  trailing: GlassDatePicker.compact(
                    initialDateTime: _mArr,
                    mode: GlassDatePickerMode.time,
                    use24hFormat: widget.prefs.is24Hour,
                    minuteInterval: 5,
                    surfaceStyle: GlassSurfaceStyle.solid,
                    tintColor: const Color(0xFF0A84FF),
                    onDateTimeChanged: (dt) => setState(() => _mArr = dt),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _label('EVENING BUS HOME', secondaryText),
            GlassGroupedSection(
              surfaceStyle: GlassSurfaceStyle.solid,
              margin: EdgeInsets.zero,
              children: [
                GlassListTile(
                  leading: Icon(CupertinoIcons.clock_fill,
                      size: 18, color: secondaryText),
                  title: Text('Bus Departure',
                      style: TextStyle(color: primaryText)),
                  subtitle: Text(
                    'Fixed departure for all college buses',
                    style: TextStyle(fontSize: 12, color: secondaryText),
                  ),
                  trailing: Text(
                    TimeEngine.formatTime('16:15', widget.prefs.is24Hour),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: secondaryText,
                    ),
                  ),
                ),
                GlassListTile(
                  leading: Icon(CupertinoIcons.house_fill,
                      size: 18, color: secondaryText),
                  title: Text('Evening Home Arrival',
                      style: TextStyle(color: primaryText)),
                  trailing: GlassDatePicker.compact(
                    initialDateTime: _eArr,
                    mode: GlassDatePickerMode.time,
                    use24hFormat: widget.prefs.is24Hour,
                    minuteInterval: 5,
                    surfaceStyle: GlassSurfaceStyle.solid,
                    tintColor: const Color(0xFF0A84FF),
                    onDateTimeChanged: (dt) => setState(() => _eArr = dt),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            GlassButton.custom(
              onTap: () {
                widget.onUpdatePrefs(widget.prefs.copyWith(
                  busMode: _enabled,
                  busMorningDep: _toHhMm(_mDep),
                  busMorningArr: _toHhMm(_mArr),
                  busEveningArr: _toHhMm(_eArr),
                ));
                Navigator.of(context).pop();
              },
              width: double.infinity,
              height: 48,
              shape: _btnShape,
              style: GlassButtonStyle.prominent,
              tintColor: const Color(0xFF0A84FF),
              child: const Text(
                'Save Bus Timings',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showNotifyClassesSheet({
  required BuildContext context,
  required UserPrefs prefs,
  required ValueChanged<UserPrefs> onUpdatePrefs,
}) {
  return GlassModalSheet.show(
    context: context,
    surfaceStyle: GlassSurfaceStyle.solid,
    initialState: GlassSheetState.half,
    builder: (ctx) => _NotifyClassesBody(
      prefs: prefs,
      onUpdatePrefs: onUpdatePrefs,
    ),
  );
}

class _NotifyClassesBody extends StatefulWidget {
  final UserPrefs prefs;
  final ValueChanged<UserPrefs> onUpdatePrefs;

  const _NotifyClassesBody({
    required this.prefs,
    required this.onUpdatePrefs,
  });

  @override
  State<_NotifyClassesBody> createState() => _NotifyClassesBodyState();
}

class _NotifyClassesBodyState extends State<_NotifyClassesBody> {
  late bool _enabled;
  late double _minutes;
  late bool _includeBreaks;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _enabled = widget.prefs.notifyEnabled;
    _minutes = widget.prefs.notifyMinutesBefore.toDouble().clamp(5.0, 30.0);
    _includeBreaks = widget.prefs.notifyBreaks;
  }

  Future<void> _confirmAndSave() async {
    if (_saving) return;
    setState(() => _saving = true);
    var count = 0;
    try {
      if (_enabled) {
        await NotificationService.instance.requestPermission();
      }
      final next = widget.prefs.copyWith(
        notifyEnabled: _enabled,
        notifyMinutesBefore: _minutes.round(),
        notifyBreaks: _includeBreaks,
      );
      widget.onUpdatePrefs(next);
      count = await NotificationService.instance.syncSchedule(next);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    Navigator.of(context).pop();

    showGlassConfirmationDialog(
      context: context,
      title: _enabled ? 'Class Alerts Enabled' : 'Class Alerts Paused',
      message: _enabled
          ? (count > 0
              ? 'Scheduled $count weekly reminders (${_minutes.round()} min before each session).'
              : 'Saved (${_minutes.round()} min before each session).')
          : 'All scheduled class notifications have been cleared.',
      actions: [
        GlassConfirmationDialogAction(
          label: 'Done',
          isPrimary: true,
          onPressed: () {},
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText =
        isDark ? const Color(0xFF98989F) : CupertinoColors.systemGrey;

    return InheritedGlassSurfaceStyle(
      surfaceStyle: GlassSurfaceStyle.solid,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetHeader(
              context: context,
              eyebrow: 'SMART REMINDERS',
              title: 'Notify Classes',
              primaryText: primaryText,
              secondaryText: secondaryText,
            ),
            const SizedBox(height: 16),
            GlassGroupedSection(
              surfaceStyle: GlassSurfaceStyle.solid,
              margin: EdgeInsets.zero,
              children: [
                GlassListTile(
                  leading: Icon(CupertinoIcons.bell_fill,
                      size: 18, color: secondaryText),
                  title: Text('Enable Class Alerts',
                      style: TextStyle(color: primaryText)),
                  subtitle: Text(
                    'Get notified before each class starts',
                    style: TextStyle(fontSize: 12, color: secondaryText),
                  ),
                  trailing: GlassSwitch(
                    value: _enabled,
                    onChanged: (v) => setState(() => _enabled = v),
                  ),
                ),
                if (_enabled)
                  GlassListTile(
                    leading: Icon(CupertinoIcons.pause_circle_fill,
                        size: 18, color: secondaryText),
                    title: Text('Also Notify Breaks',
                        style: TextStyle(color: primaryText)),
                    trailing: GlassSwitch(
                      value: _includeBreaks,
                      onChanged: (v) => setState(() => _includeBreaks = v),
                    ),
                  ),
              ],
            ),
            if (_enabled) ...[
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _label('REMIND ME BEFORE', secondaryText),
                  Text(
                    '${_minutes.round()} min before',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0A84FF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              GlassSlider(
                value: _minutes,
                min: 5,
                max: 30,
                divisions: 5,
                activeColor: const Color(0xFF0A84FF),
                onChanged: (v) => setState(() => _minutes = v),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('5m', style: TextStyle(fontSize: 11, color: secondaryText)),
                  Text('15m', style: TextStyle(fontSize: 11, color: secondaryText)),
                  Text('30m', style: TextStyle(fontSize: 11, color: secondaryText)),
                ],
              ),
            ],
            const SizedBox(height: 22),
            GlassButton.custom(
              onTap: _saving ? () {} : _confirmAndSave,
              width: double.infinity,
              height: 48,
              shape: _btnShape,
              style: GlassButtonStyle.prominent,
              tintColor: const Color(0xFF0A84FF),
              child: Text(
                _saving
                    ? 'Scheduling...'
                    : (_enabled ? 'Confirm & Schedule Alerts' : 'Disable Alerts'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _sheetHeader({
  required BuildContext context,
  required String eyebrow,
  required String title,
  required Color primaryText,
  required Color secondaryText,
}) {
  return Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eyebrow,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
                color: secondaryText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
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
  );
}

Widget _label(String text, Color color) {
  return Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: color,
      ),
    ),
  );
}
