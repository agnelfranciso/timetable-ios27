import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../logic/time_engine.dart';
import '../models/timetable_data.dart';
import '../services/notification_service.dart';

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
  late int _mDep;
  late int _mArr;
  late int _eArr;

  @override
  void initState() {
    super.initState();
    _enabled = widget.prefs.busMode;
    _mDep = TimeEngine.toMin(widget.prefs.busMorningDep);
    _mArr = TimeEngine.toMin(widget.prefs.busMorningArr);
    _eArr = TimeEngine.toMin(widget.prefs.busEveningArr);
  }

  String _toHhMm(int mins) {
    final h = (mins ~/ 60).clamp(0, 23);
    final m = (mins % 60).clamp(0, 59);
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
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
                  title: Text('Enable Bus Mode', style: TextStyle(color: primaryText)),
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
                _timeStepperRow(
                  icon: CupertinoIcons.sunrise,
                  title: 'Morning Departure',
                  minutes: _mDep,
                  minLimit: 6 * 60,
                  maxLimit: _mArr - 5,
                  is24: widget.prefs.is24Hour,
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                  onChanged: (v) => setState(() => _mDep = v),
                ),
                _timeStepperRow(
                  icon: CupertinoIcons.location_solid,
                  title: 'Campus Arrival',
                  minutes: _mArr,
                  minLimit: _mDep + 5,
                  maxLimit: 8 * 60 + 55,
                  is24: widget.prefs.is24Hour,
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                  onChanged: (v) => setState(() => _mArr = v),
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
                  leading: Icon(CupertinoIcons.clock, size: 18, color: secondaryText),
                  title: Text('Bus Departure', style: TextStyle(color: primaryText)),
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
                _timeStepperRow(
                  icon: CupertinoIcons.house_fill,
                  title: 'Evening Home Arrival',
                  minutes: _eArr,
                  minLimit: 16 * 60 + 25,
                  maxLimit: 19 * 60 + 30,
                  is24: widget.prefs.is24Hour,
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                  onChanged: (v) => setState(() => _eArr = v),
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

  GlassListTile _timeStepperRow({
    required IconData icon,
    required String title,
    required int minutes,
    required int minLimit,
    required int maxLimit,
    required bool is24,
    required Color primaryText,
    required Color secondaryText,
    required ValueChanged<int> onChanged,
  }) {
    final hhmm = _toHhMm(minutes);
    return GlassListTile(
      leading: Icon(icon, size: 18, color: secondaryText),
      title: Text(title, style: TextStyle(color: primaryText)),
      subtitle: Text(
        TimeEngine.formatTime(hhmm, is24),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF0A84FF),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            minimumSize: const Size(32, 32),
            onPressed:
                minutes - 5 >= minLimit ? () => onChanged(minutes - 5) : null,
            child: Icon(CupertinoIcons.minus_circle, size: 22, color: primaryText),
          ),
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            minimumSize: const Size(32, 32),
            onPressed:
                minutes + 5 <= maxLimit ? () => onChanged(minutes + 5) : null,
            child: Icon(CupertinoIcons.plus_circle, size: 22, color: primaryText),
          ),
        ],
      ),
    );
  }
}

Future<void> showHonorMinorSheet({
  required BuildContext context,
  required UserPrefs prefs,
  required ValueChanged<UserPrefs> onUpdatePrefs,
}) {
  return GlassModalSheet.show(
    context: context,
    surfaceStyle: GlassSurfaceStyle.solid,
    initialState: GlassSheetState.full,
    builder: (ctx) => _HonorMinorBody(
      prefs: prefs,
      onUpdatePrefs: onUpdatePrefs,
    ),
  );
}

class _HonorMinorBody extends StatefulWidget {
  final UserPrefs prefs;
  final ValueChanged<UserPrefs> onUpdatePrefs;

  const _HonorMinorBody({
    required this.prefs,
    required this.onUpdatePrefs,
  });

  @override
  State<_HonorMinorBody> createState() => _HonorMinorBodyState();
}

class _HonorMinorBodyState extends State<_HonorMinorBody> {
  late bool _hasHonorMinor;
  late TextEditingController _nameCtrl;
  late TextEditingController _codeCtrl;
  late TextEditingController _facCtrl;

  @override
  void initState() {
    super.initState();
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
              eyebrow: 'WEDNESDAY 2:20 – 4:00 PM',
              title: 'Honor / Minor',
              primaryText: primaryText,
              secondaryText: secondaryText,
            ),
            const SizedBox(height: 16),
            GlassGroupedSection(
              surfaceStyle: GlassSurfaceStyle.solid,
              margin: EdgeInsets.zero,
              children: [
                GlassListTile(
                  leading: Icon(CupertinoIcons.rosette, size: 18, color: secondaryText),
                  title: Text('Enrolled in Honor / Minor', style: TextStyle(color: primaryText)),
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
              const SizedBox(height: 18),
              _label('SUBJECT DETAILS (OPTIONAL)', secondaryText),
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
              style: GlassButtonStyle.prominent,
              tintColor: const Color(0xFF0A84FF),
              child: const Text(
                'Save Honor / Minor',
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
    setState(() => _saving = true);
    if (_enabled) {
      await NotificationService.instance.requestPermission();
    }
    final next = widget.prefs.copyWith(
      notifyEnabled: _enabled,
      notifyMinutesBefore: _minutes.round(),
      notifyBreaks: _includeBreaks,
    );
    widget.onUpdatePrefs(next);
    final count = await NotificationService.instance.syncSchedule(next);
    if (!mounted) return;
    Navigator.of(context).pop();

    showGlassConfirmationDialog(
      context: context,
      title: _enabled ? 'Class Alerts Enabled' : 'Class Alerts Paused',
      message: _enabled
          ? 'Scheduled $count weekly reminders (${_minutes.round()} min before each session).'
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
                  leading: Icon(CupertinoIcons.bell_fill, size: 18, color: secondaryText),
                  title: Text('Enable Class Alerts', style: TextStyle(color: primaryText)),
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
                    leading: Icon(CupertinoIcons.pause_circle, size: 18, color: secondaryText),
                    title: Text('Also Notify Breaks', style: TextStyle(color: primaryText)),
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
