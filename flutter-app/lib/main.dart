import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'logic/time_engine.dart';
import 'models/timetable_data.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/subjects_screen.dart';
import 'screens/today_screen.dart';
import 'screens/week_screen.dart';
import 'services/neon_sync_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  await NotificationService.instance.init();
  final sp = await SharedPreferences.getInstance();
  final store = PrefsStore(sp);
  final cached = store.loadCachedTimetable();
  if (cached != null) {
    TimetableData.applyRemoteConfig(cached);
  }
  runApp(TimetableApp(store: store));
}

class TimetableApp extends StatefulWidget {
  final PrefsStore store;

  const TimetableApp({super.key, required this.store});

  @override
  State<TimetableApp> createState() => _TimetableAppState();
}

class _TimetableAppState extends State<TimetableApp> {
  late UserPrefs _prefs;

  @override
  void initState() {
    super.initState();
    _prefs = widget.store.load();
  }

  Future<void> _updatePrefs(UserPrefs next) async {
    setState(() => _prefs = next);
    await widget.store.save(next);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = _prefs.isDark ? Brightness.dark : Brightness.light;
    final scaffoldBg =
        _prefs.isDark ? const Color(0xFF000000) : const Color(0xFFF2F2F7);

    return CupertinoApp(
      title: 'Timetable',
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: const Color(0xFF0A84FF),
        scaffoldBackgroundColor: scaffoldBg,
        textTheme: const CupertinoTextThemeData(
          textStyle: TextStyle(fontFamily: 'SFPro'),
        ),
      ),
      builder: (context, child) => LiquidGlassWidgets.wrap(
        child: child ?? const SizedBox.shrink(),
      ),
      home: _prefs.onboardingDone
          ? MainShell(
              prefs: _prefs,
              store: widget.store,
              onUpdatePrefs: _updatePrefs,
            )
          : OnboardingScreen(
              prefs: _prefs,
              onComplete: _updatePrefs,
            ),
    );
  }
}

class MainShell extends StatefulWidget {
  final UserPrefs prefs;
  final PrefsStore store;
  final ValueChanged<UserPrefs> onUpdatePrefs;

  const MainShell({
    super.key,
    required this.prefs,
    required this.store,
    required this.onUpdatePrefs,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  DateTime? _simulatedTime;
  late DateTime _now;
  Timer? _timer;
  AppReleaseInfo? _latestRelease;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _syncFromNeon();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_simulatedTime != null) {
          _simulatedTime = _simulatedTime!.add(const Duration(seconds: 1));
          _now = _simulatedTime!;
        } else {
          _now = DateTime.now();
        }
      });
    });
  }

  Future<void> _syncFromNeon({bool showPrompts = true}) async {
    final prevVersion = TimetableData.dataVersion;
    final res = await NeonSyncService.instance.syncAll();
    if (!mounted) return;

    var dataUpdated = false;
    if (res.timetableConfig != null) {
      final remoteVer =
          int.tryParse('${res.timetableConfig!['data_version'] ?? 1}') ?? 1;
      if (remoteVer > prevVersion) {
        dataUpdated = true;
      }
      TimetableData.applyRemoteConfig(res.timetableConfig!);
      await widget.store.saveCachedTimetable(res.timetableConfig!);
    }

    setState(() {
      if (res.latestRelease != null) _latestRelease = res.latestRelease;
    });

    if (!showPrompts || !mounted) return;

    final rel = res.latestRelease;
    if (rel != null && rel.buildNumber > NeonSyncService.currentBuildNumber) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showGlassConfirmationDialog(
          context: context,
          title: 'App Update Available (v${rel.version})',
          message: rel.releaseNotes.isNotEmpty
              ? rel.releaseNotes
              : 'A new version of Timetable is ready to install.',
          actions: [
            GlassConfirmationDialogAction(
              label: 'Install Update',
              isPrimary: true,
              onPressed: () {
                final uri = Uri.tryParse(rel.apkUrl);
                if (uri != null) {
                  launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
            ),
            if (!rel.forceUpdate)
              GlassConfirmationDialogAction(
                label: 'Later',
                onPressed: () {},
              ),
          ],
        );
      });
    } else if (dataUpdated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showGlassConfirmationDialog(
          context: context,
          title: 'Timetable Updated',
          message:
              'Synced ${TimetableData.semesterLabel} (Data v${TimetableData.dataVersion}) from Neon.',
          actions: [
            GlassConfirmationDialogAction(
              label: 'Got It',
              isPrimary: true,
              onPressed: () {},
            ),
          ],
        );
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _setSimulatedTime(DateTime? target) {
    setState(() {
      _simulatedTime = target;
      _now = target ?? DateTime.now();
    });
  }

  Future<void> _clearNotes() async {
    await widget.store.clearAllNotes();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final system24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final effectivePrefs = widget.prefs.copyWith(system24Hour: system24);
    final status = TimeEngine.compute(_now, effectivePrefs);
    const titles = ['Today', 'Week', 'Subjects', 'Settings'];

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Text(titles[_tabIndex]),
      ),
      bottomBar: GlassTabBar.bottom(
        selectedIndex: _tabIndex,
        onTabSelected: (idx) => setState(() => _tabIndex = idx),
        tabs: const [
          GlassTab(
            icon: Icon(CupertinoIcons.clock),
            activeIcon: Icon(CupertinoIcons.clock_fill),
            label: 'Today',
          ),
          GlassTab(
            icon: Icon(CupertinoIcons.calendar),
            activeIcon: Icon(CupertinoIcons.calendar_today),
            label: 'Week',
          ),
          GlassTab(
            icon: Icon(CupertinoIcons.book),
            activeIcon: Icon(CupertinoIcons.book_fill),
            label: 'Subjects',
          ),
          GlassTab(
            icon: Icon(CupertinoIcons.gear),
            activeIcon: Icon(CupertinoIcons.gear_solid),
            label: 'Settings',
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          TodayScreen(
            now: _now,
            status: status,
            prefs: effectivePrefs,
            store: widget.store,
            isDemoMode: _simulatedTime != null,
            onOpenTester: () => setState(() => _tabIndex = 3),
            onNoteChanged: () => setState(() {}),
          ),
          WeekScreen(
            now: _now,
            prefs: effectivePrefs,
            store: widget.store,
            onNoteChanged: () => setState(() {}),
          ),
          SubjectsScreen(prefs: effectivePrefs),
          SettingsScreen(
            prefs: effectivePrefs,
            onUpdatePrefs: widget.onUpdatePrefs,
            simulatedTime: _simulatedTime,
            onSetSimulatedTime: _setSimulatedTime,
            onClearNotes: _clearNotes,
            latestRelease: _latestRelease,
            onSyncNow: _syncFromNeon,
          ),
        ],
      ),
    );
  }
}
