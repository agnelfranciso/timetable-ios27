import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SlotType { theory, lab, activity, brk, lunch, free }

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

  SubjectInfo copyWith({String? code, String? name, String? short}) => SubjectInfo(
        key: key,
        nba: nba,
        code: code ?? this.code,
        name: name ?? this.name,
        short: short ?? this.short,
        credits: credits,
        type: type,
        faculty: faculty,
        facultyList: facultyList,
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

  const ResolvedSlot(this.slot, this.subject, this.displayShort, this.displayName, this.note);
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
  final bool is24Hour;
  final bool isDark;
  final bool showSeconds;
  final bool showAvatars;
  final bool compactRows;
  final bool busMode;
  final bool reduceMotion;

  const UserPrefs({
    this.pe = PeElective.unspecified,
    this.monLab = LabChoice.both,
    this.thuLab = LabChoice.both,
    this.is24Hour = false,
    this.isDark = true,
    this.showSeconds = true,
    this.showAvatars = true,
    this.compactRows = false,
    this.busMode = true,
    this.reduceMotion = false,
  });

  UserPrefs copyWith({
    PeElective? pe,
    LabChoice? monLab,
    LabChoice? thuLab,
    bool? is24Hour,
    bool? isDark,
    bool? showSeconds,
    bool? showAvatars,
    bool? compactRows,
    bool? busMode,
    bool? reduceMotion,
  }) =>
      UserPrefs(
        pe: pe ?? this.pe,
        monLab: monLab ?? this.monLab,
        thuLab: thuLab ?? this.thuLab,
        is24Hour: is24Hour ?? this.is24Hour,
        isDark: isDark ?? this.isDark,
        showSeconds: showSeconds ?? this.showSeconds,
        showAvatars: showAvatars ?? this.showAvatars,
        compactRows: compactRows ?? this.compactRows,
        busMode: busMode ?? this.busMode,
        reduceMotion: reduceMotion ?? this.reduceMotion,
      );
}

class TimetableData {
  static const dayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  static const weekdays = [1, 2, 3, 4, 5];

  static const facultyPhotos = {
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

  static const subjects = {
    'MIS': SubjectInfo(
      key: 'MIS', nba: 'C201', code: '25MAT401', name: 'Mathematics for Information Science-4', short: 'MIS',
      credits: 3, type: SlotType.theory, faculty: 'Ms. Sandhya P S', facultyList: ['Ms. Sandhya P S'],
      color: CupertinoColors.systemIndigo,
    ),
    'DBMS': SubjectInfo(
      key: 'DBMS', nba: 'C202', code: '25CST402', name: 'Database Management Systems', short: 'DBMS',
      credits: 4, type: SlotType.theory, faculty: 'Ms. Geetha P V / Mr. Thomas George K',
      facultyList: ['Ms. Geetha P V', 'Mr. Thomas George K'], color: CupertinoColors.systemBlue,
    ),
    'OS': SubjectInfo(
      key: 'OS', nba: 'C203', code: '25CST403', name: 'Operating Systems', short: 'OS',
      credits: 4, type: SlotType.theory, faculty: 'Ms. Urmila M M / Ms. Remya M',
      facultyList: ['Ms. Urmila M M', 'Ms. Remya M'], color: CupertinoColors.systemGreen,
    ),
    'COA': SubjectInfo(
      key: 'COA', nba: 'C204', code: '25CSZA04', name: 'Computer Organization and Architecture', short: 'COA',
      credits: 4, type: SlotType.theory, faculty: 'Dr. Resmi A M / Mr. Saju C J',
      facultyList: ['Dr. Resmi A M', 'Mr. Saju C J'], color: CupertinoColors.systemOrange,
    ),
    'ELE1': SubjectInfo(
      key: 'ELE1', nba: 'C205', code: '25CCT412 / 25CCT413', name: 'PE-1 (Blockchain Tech / AI & ML)', short: 'ELE 1',
      credits: 3, type: SlotType.theory, faculty: 'Ms. Sagna L T / Ms. Aswani P',
      facultyList: ['Ms. Sagna L T', 'Ms. Aswani P'], color: CupertinoColors.systemPurple,
    ),
    'EESD': SubjectInfo(
      key: 'EESD', nba: 'C206', code: '25HUT347', name: 'Engineering Ethics and Sustainable Development', short: 'EE&SD',
      credits: 2, type: SlotType.theory, faculty: 'Dr. Sweety Thomas', facultyList: ['Dr. Sweety Thomas'],
      color: CupertinoColors.systemPink,
    ),
    'OSLAB': SubjectInfo(
      key: 'OSLAB', nba: 'C207', code: '25CSLA07', name: 'Operating Systems Lab', short: 'OS Lab',
      credits: 2, type: SlotType.lab, faculty: 'Ms. Urmila M M / Mr. Thomas George K',
      facultyList: ['Ms. Urmila M M', 'Mr. Thomas George K'], color: CupertinoColors.systemTeal,
    ),
    'DBMSLAB': SubjectInfo(
      key: 'DBMSLAB', nba: 'C208', code: '25CSLA08', name: 'DBMS Lab', short: 'DBMS Lab',
      credits: 2, type: SlotType.lab, faculty: 'Ms. Geetha P V / Mr. Joyel P R',
      facultyList: ['Ms. Geetha P V', 'Mr. Joyel P R'], color: CupertinoColors.systemTeal,
    ),
    'COMBOLAB': SubjectInfo(
      key: 'COMBOLAB', nba: 'C207 / C208', code: '25CSLA07 / 25CSLA08', name: 'OS Lab / DBMS Lab', short: 'OS / DBMS Lab',
      credits: 2, type: SlotType.lab,
      faculty: 'OS: Ms. Urmila M M, Mr. Thomas George K · DBMS: Ms. Geetha P V, Mr. Joyel P R',
      facultyList: ['Ms. Urmila M M', 'Mr. Thomas George K', 'Ms. Geetha P V', 'Mr. Joyel P R'],
      color: CupertinoColors.systemTeal,
      note: 'Exact lab group split is not specified in the PDF. Set your batch in Settings.',
    ),
    'HONOR': SubjectInfo(
      key: 'HONOR', nba: '—', code: 'No Honor / Minor', name: 'Free · No Honor / Minor (Day Done!)', short: 'Free (Day Done)',
      credits: 0, type: SlotType.free, faculty: 'No Honor / Minor opted — free after 2:10 PM!',
      facultyList: [], color: CupertinoColors.systemGreen,
      note: 'You have no Honor/Minor, so your Wednesday wraps up at 2:10 PM!',
    ),
    'SKILL': SubjectInfo(
      key: 'SKILL', nba: '—', code: 'Block', name: 'Skill Development / Self Learning / Mentoring', short: 'Skill / Mentoring',
      credits: 0, type: SlotType.activity, faculty: 'Mentoring / PTLIB: Ms. Urmila M M & Ms. Geetha P V',
      facultyList: ['Ms. Urmila M M', 'Ms. Geetha P V'], color: CupertinoColors.systemGrey,
      note: 'Continuous Thursday afternoon block (1:20 – 4:00 PM) in the official timetable.',
    ),
    'PT': SubjectInfo(
      key: 'PT', nba: '—', code: 'Activity', name: 'Physical Training (PT)', short: 'PT',
      credits: 0, type: SlotType.activity, faculty: 'Physical Education / Dept.',
      facultyList: [], color: CupertinoColors.systemYellow,
    ),
    'BREAK': SubjectInfo(
      key: 'BREAK', nba: '—', code: '—', name: 'Break', short: 'Break',
      credits: 0, type: SlotType.brk, faculty: '', facultyList: [], color: CupertinoColors.systemGrey,
    ),
    'LUNCH': SubjectInfo(
      key: 'LUNCH', nba: '—', code: '—', name: 'Lunch Break', short: 'Lunch',
      credits: 0, type: SlotType.lunch, faculty: '', facultyList: [], color: CupertinoColors.systemOrange,
    ),
  };

  static const catalogKeys = ['MIS', 'DBMS', 'OS', 'COA', 'ELE1', 'EESD', 'OSLAB', 'DBMSLAB'];

  static const schedule = <int, List<PeriodSlot>>{
    1: [
      PeriodSlot('09:00', '09:50', 'COA'),
      PeriodSlot('09:50', '10:40', 'OS', suffix: '(T)', note: 'Tutorial hour (T) for Operating Systems.'),
      PeriodSlot('10:40', '10:50', 'BREAK', label: 'First Break'),
      PeriodSlot('10:50', '11:40', 'ELE1'),
      PeriodSlot('11:40', '12:30', 'DBMS'),
      PeriodSlot('12:30', '13:20', 'LUNCH', label: 'Lunch Break · 50m'),
      PeriodSlot('13:20', '16:00', 'COMBOLAB', labDay: 'mon', note: 'Continuous afternoon lab (1:20 – 4:00 PM) with no break in between.'),
    ],
    2: [
      PeriodSlot('09:00', '09:50', 'OS'),
      PeriodSlot('09:50', '10:40', 'COA', suffix: '(R)', note: 'Project-Based Learning hour (R).'),
      PeriodSlot('10:40', '10:50', 'BREAK', label: 'First Break'),
      PeriodSlot('10:50', '11:40', 'COA', suffix: '(R)', note: 'Project-Based Learning hour (R).'),
      PeriodSlot('11:40', '12:30', 'DBMS'),
      PeriodSlot('12:30', '13:20', 'LUNCH', label: 'Lunch Break · 50m'),
      PeriodSlot('13:20', '14:10', 'EESD'),
      PeriodSlot('14:10', '14:20', 'BREAK', label: 'Evening Break'),
      PeriodSlot('14:20', '15:10', 'ELE1'),
      PeriodSlot('15:10', '16:00', 'MIS'),
    ],
    3: [
      PeriodSlot('09:00', '09:50', 'DBMS'),
      PeriodSlot('09:50', '10:40', 'MIS'),
      PeriodSlot('10:40', '10:50', 'BREAK', label: 'First Break'),
      PeriodSlot('10:50', '11:40', 'COA'),
      PeriodSlot('11:40', '12:30', 'EESD'),
      PeriodSlot('12:30', '13:20', 'LUNCH', label: 'Lunch Break · 50m'),
      PeriodSlot('13:20', '14:10', 'ELE1'),
      PeriodSlot('14:10', '14:20', 'BREAK', label: 'Evening Break'),
      PeriodSlot('14:20', '15:10', 'HONOR'),
      PeriodSlot('15:10', '16:00', 'HONOR'),
    ],
    4: [
      PeriodSlot('09:00', '09:50', 'MIS'),
      PeriodSlot('09:50', '12:30', 'COMBOLAB', labDay: 'thu', note: 'Continuous morning lab (9:50 AM – 12:30 PM) with no break in between.'),
      PeriodSlot('12:30', '13:20', 'LUNCH', label: 'Lunch Break · 50m'),
      PeriodSlot('13:20', '16:00', 'SKILL', note: 'Continuous Thursday afternoon block (1:20 – 4:00 PM).'),
    ],
    5: [
      PeriodSlot('09:00', '09:50', 'COA'),
      PeriodSlot('09:50', '10:40', 'OS'),
      PeriodSlot('10:40', '10:50', 'BREAK', label: 'First Break'),
      PeriodSlot('10:50', '11:40', 'ELE1'),
      PeriodSlot('11:40', '12:30', 'PT'),
      PeriodSlot('12:30', '13:50', 'LUNCH', label: 'Long Lunch · 80m'),
      PeriodSlot('13:50', '14:30', 'MIS'),
      PeriodSlot('14:30', '14:40', 'BREAK', label: 'Evening Break'),
      PeriodSlot('14:40', '15:20', 'DBMS', suffix: '(T)', note: 'Tutorial hour (T) for Database Management Systems.'),
      PeriodSlot('15:20', '16:00', 'OS'),
    ],
  };

  static ResolvedSlot resolve(PeriodSlot slot, UserPrefs prefs) {
    var sub = subjects[slot.ref] ?? subjects['BREAK']!;
    if (slot.ref == 'ELE1') {
      if (prefs.pe == PeElective.blockchain) {
        sub = sub.copyWith(code: '25CCT412', name: 'Introduction to Blockchain Technologies', short: 'Blockchain');
      } else if (prefs.pe == PeElective.aiml) {
        sub = sub.copyWith(code: '25CCT413', name: 'Introduction to AI and ML', short: 'AI & ML');
      }
    }
    if (slot.ref == 'COMBOLAB') {
      final choice = slot.labDay == 'mon' ? prefs.monLab : prefs.thuLab;
      if (choice == LabChoice.os) sub = subjects['OSLAB']!;
      if (choice == LabChoice.dbms) sub = subjects['DBMSLAB']!;
    }
    final dShort = slot.label.isNotEmpty ? slot.label : (slot.suffix.isNotEmpty ? '${sub.short} ${slot.suffix}' : sub.short);
    final dName = slot.label.isNotEmpty ? slot.label : (slot.suffix.isNotEmpty ? '${sub.name} ${slot.suffix}' : sub.name);
    return ResolvedSlot(slot, sub, dShort, dName, slot.note.isNotEmpty ? slot.note : sub.note);
  }

  static bool isClassSlot(PeriodSlot slot) =>
      slot.ref != 'BREAK' && slot.ref != 'LUNCH' && slot.ref != 'HONOR';
}

class PrefsStore {
  final SharedPreferences _sp;
  PrefsStore(this._sp);

  UserPrefs load() => UserPrefs(
        pe: PeElective.values.firstWhere((e) => e.id == _sp.getString('pe'), orElse: () => PeElective.unspecified),
        monLab: LabChoice.values.firstWhere((e) => e.id == _sp.getString('monLab'), orElse: () => LabChoice.both),
        thuLab: LabChoice.values.firstWhere((e) => e.id == _sp.getString('thuLab'), orElse: () => LabChoice.both),
        is24Hour: _sp.getBool('is24Hour') ?? false,
        isDark: _sp.getBool('isDark') ?? true,
        showSeconds: _sp.getBool('showSeconds') ?? true,
        showAvatars: _sp.getBool('showAvatars') ?? true,
        compactRows: _sp.getBool('compactRows') ?? false,
        busMode: _sp.getBool('busMode') ?? true,
        reduceMotion: _sp.getBool('reduceMotion') ?? false,
      );

  Future<void> save(UserPrefs p) async {
    await _sp.setString('pe', p.pe.id);
    await _sp.setString('monLab', p.monLab.id);
    await _sp.setString('thuLab', p.thuLab.id);
    await _sp.setBool('is24Hour', p.is24Hour);
    await _sp.setBool('isDark', p.isDark);
    await _sp.setBool('showSeconds', p.showSeconds);
    await _sp.setBool('showAvatars', p.showAvatars);
    await _sp.setBool('compactRows', p.compactRows);
    await _sp.setBool('busMode', p.busMode);
    await _sp.setBool('reduceMotion', p.reduceMotion);
  }

  String getNote(int day, String start) => _sp.getString('note_${day}_$start') ?? '';

  Future<void> saveNote(int day, String start, String note) async {
    if (note.trim().isEmpty) {
      await _sp.remove('note_${day}_$start');
    } else {
      await _sp.setString('note_${day}_$start', note.trim());
    }
  }

  Future<void> clearAllNotes() async {
    for (final k in _sp.getKeys().where((k) => k.startsWith('note_')).toList()) {
      await _sp.remove(k);
    }
  }
}
