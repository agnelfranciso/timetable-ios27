import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SlotType { theory, lab, activity, brk, lunch, free }

enum ClockMode {
  auto('auto', 'Automatic (System)'),
  h12('12h', '12-Hour'),
  h24('24h', '24-Hour');

  final String id;
  final String label;
  const ClockMode(this.id, this.label);
}

class SubjectInfo {
  final String key;
  final String nba;
  final String code;
  final String name;
  final String short;
  final int credits;
  final SlotType type;
  final String faculty;
  final List<String> facultyList;
  final Color color;
  final String note;

  const SubjectInfo({
    required this.key,
    required this.nba,
    required this.code,
    required this.name,
    required this.short,
    required this.credits,
    required this.type,
    required this.faculty,
    required this.facultyList,
    required this.color,
    this.note = '',
  });

  SubjectInfo copyWith({
    String? code,
    String? name,
    String? short,
    SlotType? type,
    String? faculty,
    List<String>? facultyList,
  }) =>
      SubjectInfo(
        key: key,
        nba: nba,
        code: code ?? this.code,
        name: name ?? this.name,
        short: short ?? this.short,
        credits: credits,
        type: type ?? this.type,
        faculty: faculty ?? this.faculty,
        facultyList: facultyList ?? this.facultyList,
        color: color,
        note: note,
      );
}

class PeriodSlot {
  final String start;
  final String end;
  final String ref;
  final String suffix;
  final String label;
  final String labDay;
  final String note;

  const PeriodSlot(
    this.start,
    this.end,
    this.ref, {
    this.suffix = '',
    this.label = '',
    this.labDay = '',
    this.note = '',
  });
}

class ResolvedSlot {
  final PeriodSlot slot;
  final SubjectInfo subject;
  final String displayShort;
  final String displayName;
  final String note;

  const ResolvedSlot(
    this.slot,
    this.subject,
    this.displayShort,
    this.displayName,
    this.note,
  );
}

enum PeElective {
  unspecified('unspecified', 'Unassigned (PE-1 · Both)'),
  blockchain('blockchain', 'Blockchain Technologies (25CCT412)'),
  aiml('aiml', 'AI & ML (25CCT413)');

  final String id;
  final String label;
  const PeElective(this.id, this.label);
}

enum LabChoice {
  both('both', 'OS Lab / DBMS Lab'),
  os('os', 'OS Lab (25CSLA07)'),
  dbms('dbms', 'DBMS Lab (25CSLA08)');

  final String id;
  final String label;
  const LabChoice(this.id, this.label);
}

class UserPrefs {
  final PeElective pe;
  final LabChoice monLab;
  final LabChoice thuLab;
  final ClockMode clockMode;
  final bool system24Hour;
  final bool isDark;
  final bool showSeconds;
  final bool showAvatars;
  final bool compactRows;
  final bool reduceMotion;

  // College Bus Configurator
  final bool busMode;
  final String busMorningDep; // e.g. '08:00'
  final String busMorningArr; // e.g. '08:40'
  final String busEveningArr; // e.g. '17:00' (departure fixed at 16:15)

  // Honor / Minor
  final bool hasHonorMinor;
  final String honorMinorName;
  final String honorMinorCode;
  final String honorMinorFaculty;

  // Notify Classes
  final bool notifyEnabled;
  final int notifyMinutesBefore;
  final bool notifyBreaks;

  // Onboarding & Tester Mode
  final bool onboardingDone;
  final bool testerMode;

  const UserPrefs({
    this.pe = PeElective.unspecified,
    this.monLab = LabChoice.both,
    this.thuLab = LabChoice.both,
    this.clockMode = ClockMode.auto,
    this.system24Hour = false,
    this.isDark = true,
    this.showSeconds = true,
    this.showAvatars = true,
    this.compactRows = false,
    this.reduceMotion = false,
    this.busMode = true,
    this.busMorningDep = '08:00',
    this.busMorningArr = '08:40',
    this.busEveningArr = '17:00',
    this.hasHonorMinor = false,
    this.honorMinorName = 'Honor / Minor',
    this.honorMinorCode = '',
    this.honorMinorFaculty = '',
    this.notifyEnabled = false,
    this.notifyMinutesBefore = 10,
    this.notifyBreaks = false,
    this.onboardingDone = false,
    this.testerMode = false,
  });

  bool get is24Hour => switch (clockMode) {
        ClockMode.auto => system24Hour,
        ClockMode.h12 => false,
        ClockMode.h24 => true,
      };

  UserPrefs copyWith({
    PeElective? pe,
    LabChoice? monLab,
    LabChoice? thuLab,
    ClockMode? clockMode,
    bool? system24Hour,
    bool? isDark,
    bool? showSeconds,
    bool? showAvatars,
    bool? compactRows,
    bool? reduceMotion,
    bool? busMode,
    String? busMorningDep,
    String? busMorningArr,
    String? busEveningArr,
    bool? hasHonorMinor,
    String? honorMinorName,
    String? honorMinorCode,
    String? honorMinorFaculty,
    bool? notifyEnabled,
    int? notifyMinutesBefore,
    bool? notifyBreaks,
    bool? onboardingDone,
    bool? testerMode,
  }) =>
      UserPrefs(
        pe: pe ?? this.pe,
        monLab: monLab ?? this.monLab,
        thuLab: thuLab ?? this.thuLab,
        clockMode: clockMode ?? this.clockMode,
        system24Hour: system24Hour ?? this.system24Hour,
        isDark: isDark ?? this.isDark,
        showSeconds: showSeconds ?? this.showSeconds,
        showAvatars: showAvatars ?? this.showAvatars,
        compactRows: compactRows ?? this.compactRows,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        busMode: busMode ?? this.busMode,
        busMorningDep: busMorningDep ?? this.busMorningDep,
        busMorningArr: busMorningArr ?? this.busMorningArr,
        busEveningArr: busEveningArr ?? this.busEveningArr,
        hasHonorMinor: hasHonorMinor ?? this.hasHonorMinor,
        honorMinorName: honorMinorName ?? this.honorMinorName,
        honorMinorCode: honorMinorCode ?? this.honorMinorCode,
        honorMinorFaculty: honorMinorFaculty ?? this.honorMinorFaculty,
        notifyEnabled: notifyEnabled ?? this.notifyEnabled,
        notifyMinutesBefore: notifyMinutesBefore ?? this.notifyMinutesBefore,
        notifyBreaks: notifyBreaks ?? this.notifyBreaks,
        onboardingDone: onboardingDone ?? this.onboardingDone,
        testerMode: testerMode ?? this.testerMode,
      );
}

class TimetableData {
  static const List<String> dayNames = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  static const List<int> weekdays = [1, 2, 3, 4, 5];

  static const Map<String, String> facultyPhotos = {
    'Ms. Sandhya P S': 'assets/images/sandhya-ps.jpg',
    'Ms. Geetha P V': 'assets/images/geetha-pv.jpg',
    'Mr. Thomas George K': 'assets/images/thomas-george.jpg',
    'Ms. Urmila M M': 'assets/images/urmila-mm.jpg',
    'Ms. Remya M': 'assets/images/remya-m.jpg',
    'Dr. Resmi A M': 'assets/images/resmi-am.jpg',
    'Mr. Saju C J': 'assets/images/saju-cj.jpg',
    'Ms. Sagna L T': 'assets/images/sagna-lt.jpg',
    'Ms. Aswani P': 'assets/images/aswani-p.jpg',
    'Dr. Sweety Thomas': 'assets/images/sweety-thomas.jpg',
    'Mr. Joyel P R': 'assets/images/joyel-pr.jpg',
  };

  static String semesterLabel = 'IV Semester · 2026–27';
  static String batchLabel = '2025 Admission';
  static String department = 'B.TECH CSE · CYBER SECURITY';
  static String collegeName = 'Jyothi Engineering College';
  static int totalCredits = 24;
  static String coordinators = 'Ms. Urmila M M · Ms. Geetha P V';
  static String timetableCoordinator = 'Ms. Sagna L T';
  static int dataVersion = 1;

  static Map<String, SubjectInfo> subjects = {
    'MIS': SubjectInfo(
      key: 'MIS',
      nba: 'C201',
      code: '25MAT401',
      name: 'Mathematics for Information Science-4',
      short: 'MIS',
      credits: 3,
      type: SlotType.theory,
      faculty: 'Ms. Sandhya P S',
      facultyList: ['Ms. Sandhya P S'],
      color: CupertinoColors.systemBlue,
    ),
    'DBMS': SubjectInfo(
      key: 'DBMS',
      nba: 'C202',
      code: '25CST402',
      name: 'Database Management Systems',
      short: 'DBMS',
      credits: 4,
      type: SlotType.theory,
      faculty: 'Ms. Geetha P V / Mr. Thomas George K',
      facultyList: ['Ms. Geetha P V', 'Mr. Thomas George K'],
      color: CupertinoColors.systemIndigo,
    ),
    'OS': SubjectInfo(
      key: 'OS',
      nba: 'C203',
      code: '25CST403',
      name: 'Operating Systems',
      short: 'OS',
      credits: 4,
      type: SlotType.theory,
      faculty: 'Ms. Urmila M M / Ms. Remya M',
      facultyList: ['Ms. Urmila M M', 'Ms. Remya M'],
      color: CupertinoColors.systemGreen,
    ),
    'COA': SubjectInfo(
      key: 'COA',
      nba: 'C204',
      code: '25CSZA04',
      name: 'Computer Organization and Architecture',
      short: 'COA',
      credits: 4,
      type: SlotType.theory,
      faculty: 'Dr. Resmi A M / Mr. Saju C J',
      facultyList: ['Dr. Resmi A M', 'Mr. Saju C J'],
      color: CupertinoColors.systemOrange,
    ),
    'ELE1': SubjectInfo(
      key: 'ELE1',
      nba: 'C205',
      code: '25CCT412 / 25CCT413',
      name: 'PE-1 (Blockchain Tech / AI & ML)',
      short: 'ELE 1',
      credits: 3,
      type: SlotType.theory,
      faculty: 'Ms. Sagna L T / Ms. Aswani P',
      facultyList: ['Ms. Sagna L T', 'Ms. Aswani P'],
      color: CupertinoColors.systemPurple,
    ),
    'EESD': SubjectInfo(
      key: 'EESD',
      nba: 'C206',
      code: '25HUT347',
      name: 'Engineering Ethics and Sustainable Development',
      short: 'EE&SD',
      credits: 2,
      type: SlotType.theory,
      faculty: 'Dr. Sweety Thomas',
      facultyList: ['Dr. Sweety Thomas'],
      color: CupertinoColors.systemPink,
    ),
    'OSLAB': SubjectInfo(
      key: 'OSLAB',
      nba: 'C207',
      code: '25CSLA07',
      name: 'Operating Systems Lab',
      short: 'OS Lab',
      credits: 2,
      type: SlotType.lab,
      faculty: 'Ms. Urmila M M / Mr. Thomas George K',
      facultyList: ['Ms. Urmila M M', 'Mr. Thomas George K'],
      color: CupertinoColors.systemTeal,
    ),
    'DBMSLAB': SubjectInfo(
      key: 'DBMSLAB',
      nba: 'C208',
      code: '25CSLA08',
      name: 'DBMS Lab',
      short: 'DBMS Lab',
      credits: 2,
      type: SlotType.lab,
      faculty: 'Ms. Geetha P V / Mr. Joyel P R',
      facultyList: ['Ms. Geetha P V', 'Mr. Joyel P R'],
      color: CupertinoColors.systemTeal,
    ),
    'LAB': SubjectInfo(
      key: 'LAB',
      nba: 'C207 / C208',
      code: '25CSLA07 / 25CSLA08',
      name: 'OS Lab / DBMS Lab',
      short: 'OS / DBMS Lab',
      credits: 2,
      type: SlotType.lab,
      faculty: 'OS: Ms. Urmila M M, Mr. Thomas George K · DBMS: Ms. Geetha P V, Mr. Joyel P R',
      facultyList: ['Ms. Urmila M M', 'Mr. Thomas George K', 'Ms. Geetha P V', 'Mr. Joyel P R'],
      color: CupertinoColors.systemTeal,
    ),
    'PT': SubjectInfo(
      key: 'PT',
      nba: '—',
      code: 'Activity',
      name: 'Physical Training (PT)',
      short: 'PT',
      credits: 0,
      type: SlotType.activity,
      faculty: 'Department Physical Education',
      facultyList: [],
      color: CupertinoColors.systemYellow,
    ),
    'HONOR': SubjectInfo(
      key: 'HONOR',
      nba: '—',
      code: 'No Honor / Minor',
      name: 'Free · No Honor / Minor (Day Done!)',
      short: 'Free',
      credits: 0,
      type: SlotType.free,
      faculty: 'Free wind-up window for you',
      facultyList: [],
      color: CupertinoColors.systemGreen,
      note: 'You do not take Honor / Minor — classes wrap up early at 2:10 PM.',
    ),
    'SKILL': SubjectInfo(
      key: 'SKILL',
      nba: '—',
      code: 'Mentoring / PTLIB',
      name: 'Skill Dev / Self Learning / Mentoring',
      short: 'Skill / Mentoring',
      credits: 0,
      type: SlotType.activity,
      faculty: 'Ms. Urmila M M / Ms. Geetha P V',
      facultyList: ['Ms. Urmila M M', 'Ms. Geetha P V'],
      color: CupertinoColors.systemIndigo,
    ),
    'BREAK': SubjectInfo(
      key: 'BREAK',
      nba: '—',
      code: 'Break',
      name: 'Short Break',
      short: 'Break',
      credits: 0,
      type: SlotType.brk,
      faculty: '10-minute breather',
      facultyList: [],
      color: CupertinoColors.systemOrange,
    ),
    'LUNCH': SubjectInfo(
      key: 'LUNCH',
      nba: '—',
      code: 'Lunch',
      name: 'Lunch Break',
      short: 'Lunch',
      credits: 0,
      type: SlotType.lunch,
      faculty: 'Cafeteria & recharge',
      facultyList: [],
      color: CupertinoColors.systemOrange,
    ),
  };

  static List<String> catalogKeys = [
    'MIS',
    'DBMS',
    'OS',
    'COA',
    'ELE1',
    'EESD',
    'OSLAB',
    'DBMSLAB',
  ];

  static Map<int, List<PeriodSlot>> schedule = {
    1: [
      PeriodSlot('09:00', '09:50', 'COA'),
      PeriodSlot('09:50', '10:40', 'OS', suffix: '(T)', note: 'Tutorial hour (T) for Operating Systems.'),
      PeriodSlot('10:40', '10:50', 'BREAK', label: 'First Break', note: '10-minute morning break.'),
      PeriodSlot('10:50', '11:40', 'ELE1'),
      PeriodSlot('11:40', '12:30', 'DBMS'),
      PeriodSlot('12:30', '13:20', 'LUNCH', label: 'Lunch Break · 50m', note: '50-minute lunch break.'),
      PeriodSlot('13:20', '16:00', 'LAB', labDay: 'mon', note: 'Continuous afternoon lab (1:20 – 4:00 PM) with no break in between.'),
    ],
    2: [
      PeriodSlot('09:00', '09:50', 'OS'),
      PeriodSlot('09:50', '10:40', 'COA', suffix: '(R)', note: 'Project-based learning hour (R).'),
      PeriodSlot('10:40', '10:50', 'BREAK', label: 'First Break', note: '10-minute morning break.'),
      PeriodSlot('10:50', '11:40', 'COA', suffix: '(R)', note: 'Project-based learning hour (R) — second consecutive period.'),
      PeriodSlot('11:40', '12:30', 'DBMS'),
      PeriodSlot('12:30', '13:20', 'LUNCH', label: 'Lunch Break · 50m', note: '50-minute lunch break.'),
      PeriodSlot('13:20', '14:10', 'EESD'),
      PeriodSlot('14:10', '14:20', 'BREAK', label: 'Evening Break', note: '10-minute afternoon break.'),
      PeriodSlot('14:20', '15:10', 'ELE1'),
      PeriodSlot('15:10', '16:00', 'MIS'),
    ],
    3: [
      PeriodSlot('09:00', '09:50', 'DBMS'),
      PeriodSlot('09:50', '10:40', 'MIS'),
      PeriodSlot('10:40', '10:50', 'BREAK', label: 'First Break', note: '10-minute morning break.'),
      PeriodSlot('10:50', '11:40', 'COA'),
      PeriodSlot('11:40', '12:30', 'EESD'),
      PeriodSlot('12:30', '13:20', 'LUNCH', label: 'Lunch Break · 50m', note: '50-minute lunch break.'),
      PeriodSlot('13:20', '14:10', 'ELE1'),
      PeriodSlot('14:10', '14:20', 'BREAK', label: 'Evening Break', note: '10-minute afternoon break.'),
      PeriodSlot('14:20', '15:10', 'HONOR'),
      PeriodSlot('15:10', '16:00', 'HONOR'),
    ],
    4: [
      PeriodSlot('09:00', '09:50', 'MIS'),
      PeriodSlot('09:50', '12:30', 'LAB', labDay: 'thu', note: 'Continuous morning lab (9:50 AM – 12:30 PM) with no break in between.'),
      PeriodSlot('12:30', '13:20', 'LUNCH', label: 'Lunch Break · 50m', note: '50-minute lunch break.'),
      PeriodSlot('13:20', '16:00', 'SKILL', note: 'Continuous Thursday afternoon block (1:20 – 4:00 PM).'),
    ],
    5: [
      PeriodSlot('09:00', '09:50', 'COA'),
      PeriodSlot('09:50', '10:40', 'OS'),
      PeriodSlot('10:40', '10:50', 'BREAK', label: 'First Break', note: '10-minute morning break.'),
      PeriodSlot('10:50', '11:40', 'ELE1'),
      PeriodSlot('11:40', '12:30', 'PT'),
      PeriodSlot('12:30', '13:50', 'LUNCH', label: 'Long Lunch · 80m', note: 'Friday special 80-minute lunch break!'),
      PeriodSlot('13:50', '14:30', 'MIS'),
      PeriodSlot('14:30', '14:40', 'BREAK', label: 'Evening Break', note: 'Friday afternoon 10-minute break.'),
      PeriodSlot('14:40', '15:20', 'DBMS', suffix: '(T)', note: 'Tutorial hour (T) for DBMS.'),
      PeriodSlot('15:20', '16:00', 'OS'),
    ],
  };

  static ResolvedSlot resolve(PeriodSlot slot, UserPrefs prefs) {
    var s = subjects[slot.ref]!;
    if (slot.ref == 'ELE1') {
      if (prefs.pe == PeElective.blockchain) {
        s = s.copyWith(
          code: '25CCT412',
          name: 'Introduction to Blockchain Technologies',
          short: 'Blockchain',
        );
      } else if (prefs.pe == PeElective.aiml) {
        s = s.copyWith(
          code: '25CCT413',
          name: 'Introduction to AI and ML',
          short: 'AI & ML',
        );
      }
    } else if (slot.ref == 'LAB') {
      final pick = slot.labDay == 'mon' ? prefs.monLab : prefs.thuLab;
      if (pick == LabChoice.os) s = subjects['OSLAB']!;
      if (pick == LabChoice.dbms) s = subjects['DBMSLAB']!;
    } else if (slot.ref == 'HONOR' && prefs.hasHonorMinor) {
      final title = prefs.honorMinorName.trim().isNotEmpty
          ? prefs.honorMinorName.trim()
          : 'Honor / Minor';
      final code = prefs.honorMinorCode.trim().isNotEmpty
          ? prefs.honorMinorCode.trim()
          : 'Honor / Minor';
      final fac = prefs.honorMinorFaculty.trim().isNotEmpty
          ? prefs.honorMinorFaculty.trim()
          : 'Honor / Minor Faculty';
      s = s.copyWith(
        code: code,
        name: title,
        short: title,
        type: SlotType.theory,
        faculty: fac,
        facultyList: const [],
      );
    }

    final displayShort = slot.label.isNotEmpty
        ? slot.label
        : (slot.suffix.isNotEmpty ? '${s.short} ${slot.suffix}' : s.short);
    final displayName = slot.label.isNotEmpty
        ? slot.label
        : (slot.suffix.isNotEmpty ? '${s.name} ${slot.suffix}' : s.name);
    final note = slot.note.isNotEmpty ? slot.note : s.note;
    return ResolvedSlot(slot, s, displayShort, displayName, note);
  }

  static bool isClassSlot(PeriodSlot slot, [UserPrefs? prefs]) {
    if (slot.ref == 'HONOR') {
      return prefs?.hasHonorMinor == true;
    }
    final type = subjects[slot.ref]?.type;
    return type == SlotType.theory ||
        type == SlotType.lab ||
        type == SlotType.activity;
  }

  static void applyRemoteConfig(Map<String, dynamic> row) {
    try {
      final rawSubjects = row['subjects_json'];
      final rawSchedule = row['schedule_json'];
      final subMap = rawSubjects is String
          ? jsonDecode(rawSubjects) as Map<String, dynamic>
          : rawSubjects as Map<String, dynamic>;
      final schMap = rawSchedule is String
          ? jsonDecode(rawSchedule) as Map<String, dynamic>
          : rawSchedule as Map<String, dynamic>;

      final parsedSubjects = <String, SubjectInfo>{};
      final parsedCatalog = <String>[];
      subMap.forEach((key, val) {
        final m = val as Map<String, dynamic>;
        final typeStr = (m['type'] ?? 'theory').toString();
        final type = SlotType.values.firstWhere(
          (e) => e.name == typeStr,
          orElse: () => SlotType.theory,
        );
        final facList = (m['facultyList'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();
        final credits = int.tryParse('${m['credits'] ?? 0}') ?? 0;
        parsedSubjects[key] = SubjectInfo(
          key: key,
          nba: (m['nba'] ?? '—').toString(),
          code: (m['code'] ?? '').toString(),
          name: (m['name'] ?? key).toString(),
          short: (m['short'] ?? key).toString(),
          credits: credits,
          type: type,
          faculty: (m['faculty'] ?? '').toString(),
          facultyList: facList,
          color: subjects[key]?.color ?? CupertinoColors.systemBlue,
          note: (m['note'] ?? '').toString(),
        );
        if (credits > 0 && key != 'LAB') {
          parsedCatalog.add(key);
        }
      });

      final parsedSchedule = <int, List<PeriodSlot>>{};
      schMap.forEach((dayStr, val) {
        final day = int.tryParse(dayStr);
        if (day == null) return;
        final list = (val as List<dynamic>).map((item) {
          final m = item as Map<String, dynamic>;
          return PeriodSlot(
            (m['start'] ?? '09:00').toString(),
            (m['end'] ?? '09:50').toString(),
            (m['ref'] ?? 'BREAK').toString(),
            suffix: (m['suffix'] ?? '').toString(),
            label: (m['label'] ?? '').toString(),
            labDay: (m['labDay'] ?? '').toString(),
            note: (m['note'] ?? '').toString(),
          );
        }).toList();
        parsedSchedule[day] = list;
      });

      if (parsedSubjects.isNotEmpty && parsedSchedule.isNotEmpty) {
        subjects = parsedSubjects;
        if (parsedCatalog.isNotEmpty) catalogKeys = parsedCatalog;
        schedule = parsedSchedule;
        semesterLabel =
            (row['semester_label'] ?? semesterLabel).toString();
        batchLabel = (row['batch_label'] ?? batchLabel).toString();
        department = (row['department'] ?? department).toString();
        collegeName = (row['college_name'] ?? collegeName).toString();
        totalCredits =
            int.tryParse('${row['total_credits'] ?? totalCredits}') ??
                totalCredits;
        coordinators = (row['coordinators'] ?? coordinators).toString();
        timetableCoordinator =
            (row['timetable_coordinator'] ?? timetableCoordinator).toString();
        dataVersion =
            int.tryParse('${row['data_version'] ?? dataVersion}') ?? dataVersion;
      }
    } catch (_) {}
  }
}

class PrefsStore {
  final SharedPreferences _sp;
  PrefsStore(this._sp);

  UserPrefs load() {
    final peId = _sp.getString('pe') ?? 'unspecified';
    final monId = _sp.getString('mon_lab') ?? 'both';
    final thuId = _sp.getString('thu_lab') ?? 'both';
    final clockId = _sp.getString('clock_mode') ?? 'auto';
    return UserPrefs(
      pe: PeElective.values.firstWhere((e) => e.id == peId, orElse: () => PeElective.unspecified),
      monLab: LabChoice.values.firstWhere((e) => e.id == monId, orElse: () => LabChoice.both),
      thuLab: LabChoice.values.firstWhere((e) => e.id == thuId, orElse: () => LabChoice.both),
      clockMode: ClockMode.values.firstWhere((e) => e.id == clockId, orElse: () => ClockMode.auto),
      isDark: _sp.getBool('is_dark') ?? true,
      showSeconds: _sp.getBool('show_seconds') ?? true,
      showAvatars: _sp.getBool('show_avatars') ?? true,
      compactRows: _sp.getBool('compact_rows') ?? false,
      reduceMotion: _sp.getBool('reduce_motion') ?? false,
      busMode: _sp.getBool('bus_mode') ?? true,
      busMorningDep: _sp.getString('bus_m_dep') ?? '08:00',
      busMorningArr: _sp.getString('bus_m_arr') ?? '08:40',
      busEveningArr: _sp.getString('bus_e_arr') ?? '17:00',
      hasHonorMinor: _sp.getBool('has_honor_minor') ?? false,
      honorMinorName: _sp.getString('honor_name') ?? 'Honor / Minor',
      honorMinorCode: _sp.getString('honor_code') ?? '',
      honorMinorFaculty: _sp.getString('honor_faculty') ?? '',
      notifyEnabled: _sp.getBool('notify_enabled') ?? false,
      notifyMinutesBefore: _sp.getInt('notify_mins') ?? 10,
      notifyBreaks: _sp.getBool('notify_breaks') ?? false,
      onboardingDone: _sp.getBool('onboarding_done') ?? false,
      testerMode: _sp.getBool('tester_mode') ?? false,
    );
  }

  Future<void> save(UserPrefs p) async {
    await _sp.setString('pe', p.pe.id);
    await _sp.setString('mon_lab', p.monLab.id);
    await _sp.setString('thu_lab', p.thuLab.id);
    await _sp.setString('clock_mode', p.clockMode.id);
    await _sp.setBool('is_dark', p.isDark);
    await _sp.setBool('show_seconds', p.showSeconds);
    await _sp.setBool('show_avatars', p.showAvatars);
    await _sp.setBool('compact_rows', p.compactRows);
    await _sp.setBool('reduce_motion', p.reduceMotion);
    await _sp.setBool('bus_mode', p.busMode);
    await _sp.setString('bus_m_dep', p.busMorningDep);
    await _sp.setString('bus_m_arr', p.busMorningArr);
    await _sp.setString('bus_e_arr', p.busEveningArr);
    await _sp.setBool('has_honor_minor', p.hasHonorMinor);
    await _sp.setString('honor_name', p.honorMinorName);
    await _sp.setString('honor_code', p.honorMinorCode);
    await _sp.setString('honor_faculty', p.honorMinorFaculty);
    await _sp.setBool('notify_enabled', p.notifyEnabled);
    await _sp.setInt('notify_mins', p.notifyMinutesBefore);
    await _sp.setBool('notify_breaks', p.notifyBreaks);
    await _sp.setBool('onboarding_done', p.onboardingDone);
    await _sp.setBool('tester_mode', p.testerMode);
  }

  String getNote(int day, String start) =>
      _sp.getString('note_${day}_$start') ?? '';

  Future<void> saveNote(int day, String start, String text) async {
    final key = 'note_${day}_$start';
    if (text.trim().isEmpty) {
      await _sp.remove(key);
    } else {
      await _sp.setString(key, text.trim());
    }
  }

  Future<void> clearAllNotes() async {
    final keys = _sp.getKeys().where((k) => k.startsWith('note_')).toList();
    for (final k in keys) {
      await _sp.remove(k);
    }
  }

  Map<String, dynamic>? loadCachedTimetable() {
    final raw = _sp.getString('cached_timetable_config');
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCachedTimetable(Map<String, dynamic> row) async {
    await _sp.setString('cached_timetable_config', jsonEncode(row));
  }
}
