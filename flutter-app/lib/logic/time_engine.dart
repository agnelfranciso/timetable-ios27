import 'package:flutter/cupertino.dart';
import '../models/timetable_data.dart';

enum AppMood {
  live(CupertinoColors.systemGreen),
  lab(CupertinoColors.systemTeal),
  pt(CupertinoColors.systemYellow),
  brk(CupertinoColors.systemOrange),
  lunch(CupertinoColors.systemOrange),
  morningBus(CupertinoColors.systemBlue),
  wait(CupertinoColors.systemIndigo),
  bus(CupertinoColors.systemBlue),
  over(CupertinoColors.systemTeal),
  sunday(CupertinoColors.systemIndigo),
  weekend(CupertinoColors.systemPurple),
  upcoming(CupertinoColors.systemBlue);

  final Color accent;
  const AppMood(this.accent);
}

class ProgressInfo {
  final double pct;
  final String start;
  final String mid;
  final String end;
  const ProgressInfo(this.pct, this.start, this.mid, this.end);
}

class AppStatus {
  final AppMood mood;
  final String badge;
  final String greeting;
  final String title;
  final String subtitle;
  final ProgressInfo? progress;
  final int defaultDay;
  final String scheduleHeading;
  final String scheduleMeta;
  final String countdownLabel;
  final String countdownTargetTag;
  final int countdownSec;
  final (int, PeriodSlot)? nextSlot;
  final bool hideNextDetails;
  final String nextCardTitle;
  final String nextCardSub;
  final String nextCardTime;
  final PeriodSlot? liveSlot;
  final bool isTodayActive;
  final bool isContinuousBlock;

  const AppStatus({
    required this.mood,
    required this.badge,
    required this.greeting,
    required this.title,
    required this.subtitle,
    this.progress,
    required this.defaultDay,
    required this.scheduleHeading,
    required this.scheduleMeta,
    required this.countdownLabel,
    required this.countdownTargetTag,
    required this.countdownSec,
    this.nextSlot,
    this.hideNextDetails = false,
    this.nextCardTitle = '',
    this.nextCardSub = '',
    this.nextCardTime = '',
    this.liveSlot,
    this.isTodayActive = false,
    this.isContinuousBlock = false,
  });
}

class TimeEngine {
  static int toMin(String hhmm) {
    final p = hhmm.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  static String formatTime(String hhmm, bool is24) {
    final p = hhmm.split(':');
    final h = int.parse(p[0]);
    final m = int.parse(p[1]);
    if (is24) return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    final ap = h >= 12 ? 'PM' : 'AM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:${m.toString().padLeft(2, '0')} $ap';
  }

  static String formatTimeShort(String hhmm, bool is24) {
    final p = hhmm.split(':');
    final h = int.parse(p[0]);
    final m = int.parse(p[1]);
    if (is24) return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:${m.toString().padLeft(2, '0')}';
  }

  static String formatCountdown(int sec, {bool showSeconds = true}) {
    if (sec <= 0) return showSeconds ? '00:00:00' : '00:00';
    final d = sec ~/ 86400;
    final h = (sec % 86400) ~/ 3600;
    final m = (sec % 3600) ~/ 60;
    final s = sec % 60;
    if (d > 0) return '${d}d ${h.toString().padLeft(2, '0')}h ${m.toString().padLeft(2, '0')}m';
    if (showSeconds) return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  static int secondsUntil(DateTime now, int targetDay0to6, String hhmm) {
    final curDay = now.weekday % 7; // Sun=0, Mon=1..Sat=6
    final curSec = now.hour * 3600 + now.minute * 60 + now.second;
    final targetSec = toMin(hhmm) * 60;
    var daysAhead = (targetDay0to6 - curDay + 7) % 7;
    if (daysAhead == 0 && targetSec <= curSec) daysAhead = 7;
    return daysAhead * 86400 + (targetSec - curSec);
  }

  static String _pick(int d, int h, int m, List<String> list) => list[(d * 37 + h * 13 + m ~/ 5) % list.length];

  static AppStatus compute(DateTime now, UserPrefs prefs) {
    final d = now.weekday % 7; // Sun=0, Mon=1..Fri=5, Sat=6
    final h = now.hour;
    final minOfHour = now.minute;
    final sec = now.second;
    final m = h * 60 + minOfHour;
    final is24 = prefs.is24Hour;

    final classTomorrow = d == 0 || (d >= 1 && d <= 4);
    final tmrDay = d == 0 ? 1 : (d <= 4 ? d + 1 : 1);
    final tmrFirst = TimetableData.schedule[tmrDay]!.first;
    final tmrSub = TimetableData.resolve(tmrFirst, prefs).displayShort;

    if (h < 5 && (d == 6 || d == 0)) {
      final monFirst = TimetableData.schedule[1]!.first;
      return AppStatus(
        mood: AppMood.weekend,
        badge: 'Late Night · Chill',
        greeting: _pick(d, h, minOfHour, [
          'Chill out mahn, no classes tomorrow.',
          'No 9 AM alarm. Enjoy the late night vibes.',
          'Zero lectures waiting — stay up if you want.',
        ]),
        title: 'No class tomorrow.',
        subtitle: 'Weekend mode active. Next up is Monday.',
        defaultDay: 1,
        scheduleHeading: 'Monday',
        scheduleMeta: 'Next week',
        countdownLabel: 'Monday starts in',
        countdownTargetTag: 'Mon ${formatTime('09:00', is24)}',
        countdownSec: secondsUntil(now, 1, monFirst.start),
        nextSlot: (1, monFirst),
      );
    }

    if (h < 5 && d >= 1 && d <= 5) {
      final todayFirst = TimetableData.schedule[d]!.first;
      final todaySub = TimetableData.resolve(todayFirst, prefs).displayShort;
      return AppStatus(
        mood: AppMood.upcoming,
        badge: 'Past Bedtime',
        greeting: _pick(d, h, minOfHour, [
          'Go to sleep mahn — $todaySub is at ${formatTime('09:00', is24)}.',
          'Past your bedtime. Phone down, $todaySub won’t wait.',
          'Still up? You’ve got $todaySub in a few hours.',
        ]),
        title: 'Sleep up — $todaySub at 9 AM.',
        subtitle: 'Classes start at ${formatTime('09:00', is24)} on ${TimetableData.dayNames[d]}.',
        defaultDay: d,
        scheduleHeading: TimetableData.dayNames[d],
        scheduleMeta: 'Later today',
        countdownLabel: 'Starts in',
        countdownTargetTag: formatTime('09:00', is24),
        countdownSec: secondsUntil(now, d, todayFirst.start),
        nextSlot: (d, todayFirst),
        isTodayActive: true,
      );
    }

    if (h == 23) {
      if (classTomorrow) {
        final opts = <String>[
          if (tmrDay == 2) ...[
            'Sleep well — Tuesday is the heavy one ($tmrSub at ${formatTime('09:00', is24)}).',
            'Hardest day tomorrow! Recharge for Tuesday’s 6 theory classes.',
          ],
          if (tmrDay == 4) ...[
            'Easy Thursday tomorrow! Get good sleep and cruise through.',
            'Light day ahead — $tmrSub at ${formatTime('09:00', is24)}, then lab & chill afternoon.',
          ],
          'Time to sleep — $tmrSub starts at ${formatTime('09:00', is24)} tomorrow.',
          'Bedtime window! Charge your phone & rest up for ${TimetableData.dayNames[tmrDay]}.',
        ];
        final title = tmrDay == 2
            ? 'Rest up — tough Tuesday.'
            : (tmrDay == 4 ? 'Sleep well — easy Thursday.' : 'Sleep for ${TimetableData.dayNames[tmrDay]}.');
        return AppStatus(
          mood: AppMood.sunday,
          badge: 'Bedtime',
          greeting: _pick(d, h, minOfHour, opts),
          title: title,
          subtitle: '${TimetableData.dayNames[tmrDay]} starts at ${formatTime('09:00', is24)} with $tmrSub.',
          defaultDay: tmrDay,
          scheduleHeading: TimetableData.dayNames[tmrDay],
          scheduleMeta: 'Tomorrow',
          countdownLabel: 'First class in',
          countdownTargetTag: '${TimetableData.dayNames[tmrDay].substring(0, 3)} ${formatTime('09:00', is24)}',
          countdownSec: secondsUntil(now, tmrDay, tmrFirst.start),
          nextSlot: (tmrDay, tmrFirst),
        );
      } else {
        final monFirst = TimetableData.schedule[1]!.first;
        return AppStatus(
          mood: AppMood.weekend,
          badge: 'Late Night · Chill',
          greeting: _pick(d, h, minOfHour, [
            'Chill out mahn, no classes tomorrow.',
            'No alarms, no 9 AM, no stress. Good vibes only.',
            'Tomorrow is wide open — stay up, game, or just crash.',
          ]),
          title: 'Chill mahn, no class tomorrow.',
          subtitle: 'Classes resume Monday at ${formatTime('09:00', is24)}.',
          defaultDay: 1,
          scheduleHeading: 'Monday',
          scheduleMeta: 'Next week',
          countdownLabel: 'Monday starts in',
          countdownTargetTag: 'Mon ${formatTime('09:00', is24)}',
          countdownSec: secondsUntil(now, 1, monFirst.start),
          nextSlot: (1, monFirst),
        );
      }
    }

    final busMDep = toMin(prefs.busMorningDep);
    final busMArr = toMin(prefs.busMorningArr);
    final busEArr = toMin(prefs.busEveningArr);
    const busEDep = 975; // 16:15 fixed departure for all college buses

    final isBusDay = prefs.busMode &&
        (d == 1 || d == 2 || (d == 3 && prefs.hasHonorMinor) || d == 4 || d == 5);
    if (isBusDay && m >= 960 && m < busEDep) {
      final nd = d == 5 ? 1 : d + 1;
      final elapsed = (m - 960) * 60 + sec;
      final pct = (elapsed / 900.0).clamp(0.0, 1.0);
      final rem = ((900 - elapsed) / 60.0).ceil().clamp(1, 15);
      return AppStatus(
        mood: AppMood.wait,
        badge: 'Waiting for Bus',
        greeting: _pick(d, h, minOfHour, [
          'Classes wrapped — 15 min wait for the college bus.',
          'Head toward the bus bay. Departure at ${formatTime('16:15', is24)}.',
          'Grab water or a quick snack before boarding.',
        ]),
        title: 'Waiting for the bus.',
        subtitle: 'Bus departs at ${formatTime('16:15', is24)} · ${rem}m wait left.',
        progress: ProgressInfo(pct, formatTime('16:00', is24), '${rem}m to board', formatTime('16:15', is24)),
        defaultDay: nd,
        scheduleHeading: TimetableData.dayNames[nd],
        scheduleMeta: d == 5 ? 'Monday preview' : 'Tomorrow',
        countdownLabel: 'Bus leaves in',
        countdownTargetTag: formatTime('16:15', is24),
        countdownSec: secondsUntil(now, d, '16:15'),
        hideNextDetails: true,
        nextCardTitle: 'College Bus Departure',
        nextCardSub: 'Then ride home until ${formatTime(prefs.busEveningArr, is24)}',
        nextCardTime: formatTime('16:15', is24),
      );
    }

    if (isBusDay && m >= busEDep && m < busEArr) {
      final nd = d == 5 ? 1 : d + 1;
      final totalSec = ((busEArr - busEDep) * 60).clamp(60, 18000);
      final elapsed = (m - busEDep) * 60 + sec;
      final pct = (elapsed / totalSec).clamp(0.0, 1.0);
      final rem = ((totalSec - elapsed) / 60.0).ceil().clamp(1, 300);
      return AppStatus(
        mood: AppMood.bus,
        badge: 'College Bus',
        greeting: _pick(d, h, minOfHour, [
          'On the bus — headphones on, chill out.',
          'Window seat vibes. Rolling home till ${formatTime(prefs.busEveningArr, is24)}!',
          d == 5 ? 'Friday bus ride hits different. Weekend starts now!' : 'Cruising home. Tomorrow unlocks after ${formatTime(prefs.busEveningArr, is24)}.',
        ]),
        title: 'Heading home.',
        subtitle: 'On the college bus · Reaching around ${formatTime(prefs.busEveningArr, is24)} (${rem}m left).',
        progress: ProgressInfo(pct, formatTime('16:15', is24), '${rem}m left', formatTime(prefs.busEveningArr, is24)),
        defaultDay: nd,
        scheduleHeading: TimetableData.dayNames[nd],
        scheduleMeta: d == 5 ? 'Weekend next' : 'Tomorrow',
        countdownLabel: 'Reaching home in',
        countdownTargetTag: formatTime(prefs.busEveningArr, is24),
        countdownSec: secondsUntil(now, d, prefs.busEveningArr),
        hideNextDetails: true,
        nextCardTitle: d == 5 ? 'Weekend starts at home' : 'Home time soon',
        nextCardSub: 'Next class shown after ${formatTime(prefs.busEveningArr, is24)}',
        nextCardTime: formatTime(prefs.busEveningArr, is24),
      );
    }

    final friEndMin = prefs.busMode ? busEArr : 960;
    if ((d == 5 && m >= friEndMin) || d == 6 || (d == 0 && m < 1020)) {
      final monFirst = TimetableData.schedule[1]!.first;
      final badge = d == 5
          ? 'Friday Freedom'
          : (d == 6 ? (h < 12 ? 'Saturday Morning' : (h < 18 ? 'Saturday Afternoon' : 'Saturday Night')) : (h < 12 ? 'Sunday Morning' : 'Sunday Afternoon'));
      final greeting = _pick(d, h, minOfHour, d == 5
          ? ['Chill mahn, no classes until Monday.', 'Weekend officially unlocked. Log off & breathe.']
          : ['Slow weekend — zero lectures today.', 'Chill out mahn, no class until Monday.']);
      return AppStatus(
        mood: AppMood.weekend,
        badge: badge,
        greeting: greeting,
        title: 'Chill mahn, no classes until Monday.',
        subtitle: 'Classes resume Monday at ${formatTime('09:00', is24)} with COA.',
        defaultDay: 1,
        scheduleHeading: 'Monday',
        scheduleMeta: 'Next week',
        countdownLabel: 'Monday starts in',
        countdownTargetTag: 'Mon ${formatTime('09:00', is24)}',
        countdownSec: secondsUntil(now, 1, monFirst.start),
        nextSlot: (1, monFirst),
      );
    }

    if (d == 0) {
      final monFirst = TimetableData.schedule[1]!.first;
      return AppStatus(
        mood: AppMood.sunday,
        badge: h < 19 ? 'Sunday Reset' : 'Winding Down',
        greeting: _pick(d, h, minOfHour, [
          'Good evening — fresh week kicks off tomorrow.',
          'Sunday reset time. Pack your bag & check Monday.',
        ]),
        title: "Tomorrow's timetable is ready.",
        subtitle: 'Monday kicks off at ${formatTime('09:00', is24)} with COA, OS (T), ELE 1, DBMS & afternoon Lab.',
        defaultDay: 1,
        scheduleHeading: 'Monday',
        scheduleMeta: 'Tomorrow',
        countdownLabel: 'First class in',
        countdownTargetTag: 'Mon ${formatTime('09:00', is24)}',
        countdownSec: secondsUntil(now, 1, monFirst.start),
        nextSlot: (1, monFirst),
      );
    }

    if ((!prefs.hasHonorMinor && d == 3 && m >= 850) || (d >= 1 && d <= 4 && m >= 960)) {
      final greeting = !prefs.hasHonorMinor && d == 3 && h < 16
          ? 'No Honor/Minor today — free for you bro, yay!'
          : (d == 2 && h < 19
              ? 'You survived Tuesday! Hardest day of the week is done.'
              : (d == 4 && h < 19
                  ? 'Breezy Thursday wrapped — tomorrow is Friday long lunch!'
                  : 'Classes wrapped! ${TimetableData.dayNames[tmrDay]} starts at ${formatTime('09:00', is24)} with $tmrSub.'));
      return AppStatus(
        mood: AppMood.over,
        badge: !prefs.hasHonorMinor && d == 3 && h < 16 ? 'Early Wrap · Yay' : (d == 2 && h < 19 ? 'Tuesday Survived' : (d == 4 && h < 19 ? 'Easy Thursday Done' : 'Evening')),
        greeting: greeting,
        title: !prefs.hasHonorMinor && d == 3 && h < 16 ? 'Free for you bro — day wrapped! Yay.' : 'Classes for today are over.',
        subtitle: 'Tomorrow (${TimetableData.dayNames[tmrDay]}) starts at ${formatTime('09:00', is24)} with $tmrSub.',
        defaultDay: tmrDay,
        scheduleHeading: TimetableData.dayNames[tmrDay],
        scheduleMeta: 'Tomorrow',
        countdownLabel: 'Next class in',
        countdownTargetTag: '${TimetableData.dayNames[tmrDay].substring(0, 3)} ${formatTime('09:00', is24)}',
        countdownSec: secondsUntil(now, tmrDay, tmrFirst.start),
        nextSlot: (tmrDay, tmrFirst),
      );
    }

    final todayList = TimetableData.schedule[d]!;
    final todayFirst = todayList.first;
    if (prefs.busMode && m >= busMDep && m < busMArr) {
      final totalSec = ((busMArr - busMDep) * 60).clamp(60, 18000);
      final elapsed = (m - busMDep) * 60 + sec;
      final pct = (elapsed / totalSec).clamp(0.0, 1.0);
      final rem = ((totalSec - elapsed) / 60.0).ceil().clamp(1, 300);
      return AppStatus(
        mood: AppMood.morningBus,
        badge: 'Morning Bus',
        greeting: _pick(d, h, minOfHour, [
          'On the bus to college — headphones on, easy morning.',
          'Rolling to campus! Reaching around ${formatTime(prefs.busMorningArr, is24)}.',
          if (d == 5) 'Friday morning bus! 80m lunch & weekend ahead.',
        ]),
        title: 'Bus to college.',
        subtitle: 'Departs ${formatTime(prefs.busMorningDep, is24)} · Arrives ${formatTime(prefs.busMorningArr, is24)} (${rem}m left).',
        progress: ProgressInfo(pct, formatTime(prefs.busMorningDep, is24), '${rem}m left', formatTime(prefs.busMorningArr, is24)),
        defaultDay: d,
        scheduleHeading: TimetableData.dayNames[d],
        scheduleMeta: 'Today',
        countdownLabel: 'Reaching campus in',
        countdownTargetTag: formatTime(prefs.busMorningArr, is24),
        countdownSec: secondsUntil(now, d, prefs.busMorningArr),
        nextSlot: (d, todayFirst),
        isTodayActive: true,
      );
    }

    if (m < 540) {
      final fs = TimetableData.resolve(todayFirst, prefs);
      final greeting = d == 2
          ? 'Heavy Tuesday ahead — pace yourself & stay hydrated.'
          : (d == 4
              ? 'Easy Thursday vibes — smooth schedule ahead.'
              : (d == 5 ? 'Friday is a good day — long 80-min lunch & weekend ahead!' : 'Good morning! First class at ${formatTime('09:00', is24)}.'));
      return AppStatus(
        mood: AppMood.upcoming,
        badge: m < 480 ? 'Good Morning' : 'Heading In',
        greeting: greeting,
        title: '${fs.displayShort} starts at ${formatTime('09:00', is24)}.',
        subtitle: '${fs.displayName} · ${fs.subject.faculty}',
        defaultDay: d,
        scheduleHeading: TimetableData.dayNames[d],
        scheduleMeta: 'Today',
        countdownLabel: 'First class in',
        countdownTargetTag: formatTime('09:00', is24),
        countdownSec: secondsUntil(now, d, todayFirst.start),
        nextSlot: (d, todayFirst),
        isTodayActive: true,
      );
    }

    final live = todayList.firstWhere((it) => m >= toMin(it.start) && m < toMin(it.end), orElse: () => todayList.last);
    bool isSameAsLive(PeriodSlot sl) => TimetableData.isClassSlot(live, prefs) && sl.ref == live.ref && sl.suffix == live.suffix && sl.labDay == live.labDay;
    final nextCls = todayList.where((it) => toMin(it.start) > m && TimetableData.isClassSlot(it, prefs)).firstOrNull;
    final nextDiff = todayList.where((it) => toMin(it.start) > m && TimetableData.isClassSlot(it, prefs) && !isSameAsLive(it)).firstOrNull;
    final chosenNext = TimetableData.isClassSlot(live, prefs) ? nextDiff : nextCls;
    final isCont = TimetableData.isClassSlot(live, prefs) && nextCls != null && isSameAsLive(nextCls);

    late final (int, PeriodSlot) nextPair;
    late final String cdLabel;
    late final String cdTag;
    late final int cdSec;
    if (chosenNext != null) {
      nextPair = (d, chosenNext);
      cdLabel = isCont ? 'After this block' : 'Next class in';
      cdTag = formatTimeShort(chosenNext.start, is24);
      cdSec = secondsUntil(now, d, chosenNext.start);
    } else {
      final nd = d == 5 ? 1 : d + 1;
      final nf = TimetableData.schedule[nd]!.first;
      nextPair = (nd, nf);
      cdLabel = d == 5 ? 'Monday in' : 'Tomorrow in';
      cdTag = '${TimetableData.dayNames[nd].substring(0, 3)} ${formatTimeShort('09:00', is24)}';
      cdSec = secondsUntil(now, nd, nf.start);
    }

    final stMin = toMin(live.start);
    final enMin = toMin(live.end);
    final elapsedSec = (m - stMin) * 60 + sec;
    final totalSec = (enMin - stMin) * 60;
    final pct = (elapsedSec / totalSec).clamp(0.0, 1.0);
    final remMin = ((totalSec - elapsedSec) / 60.0).ceil().clamp(1, 180);

    if (TimetableData.isClassSlot(live)) {
      final res = TimetableData.resolve(live, prefs);
      final isLab = res.subject.type == SlotType.lab;
      final isPt = live.ref == 'PT';
      final mood = isPt ? AppMood.pt : (isLab ? AppMood.lab : AppMood.live);
      final greeting = isPt
          ? 'PT hour — step away from the desk & move!'
          : (isLab
              ? 'Lab mode — terminal open, brain on.'
              : (d == 2
                  ? 'Tough Tuesday — 6 theory slots today, one period at a time!'
                  : (d == 4 ? 'Easy Thursday — light theory & smooth afternoon.' : (d == 5 ? 'Happy Friday — 80-min lunch & weekend ahead!' : 'Focus mode on. Doing great so far.'))));
      final contText = isCont ? ' · Continues until ${formatTime(nextCls.end, is24)}' : '';
      return AppStatus(
        mood: mood,
        badge: isPt ? 'PT Hour' : (isLab ? 'Lab Session' : (isCont ? '2-Hr Block · Live' : 'Live Now')),
        greeting: greeting,
        title: isPt ? 'Time to move.' : res.displayName,
        subtitle: isPt ? 'Physical Training · Long Friday lunch next!' : (isLab ? 'Practical session · ${res.subject.code}' : '${res.subject.code}$contText'),
        progress: ProgressInfo(pct, formatTime(live.start, is24), '${remMin}m left', formatTime(live.end, is24)),
        defaultDay: d,
        scheduleHeading: TimetableData.dayNames[d],
        scheduleMeta: 'Today',
        countdownLabel: cdLabel,
        countdownTargetTag: cdTag,
        countdownSec: cdSec,
        nextSlot: nextPair,
        liveSlot: live,
        isTodayActive: true,
        isContinuousBlock: isCont,
      );
    }

    final isLunch = live.ref == 'LUNCH';
    final isLongFri = isLunch && d == 5;
    final nextName = nextCls != null ? TimetableData.resolve(nextCls, prefs).displayName : 'Wrapping up';
    return AppStatus(
      mood: isLunch ? AppMood.lunch : AppMood.brk,
      badge: isLongFri ? 'Friday Long Lunch' : (isLunch ? 'Lunch Break' : (live.label.isNotEmpty ? live.label : 'Break')),
      greeting: isLongFri ? 'Best day of the week — enjoy that 80-minute Friday lunch!' : (isLunch ? 'Lunch time — grab good food & recharge.' : 'Quick breather — stretch & grab water.'),
      title: isLongFri ? 'Enjoy the 80-min Friday lunch!' : (isLunch ? 'Lunch break.' : (live.label.isNotEmpty ? live.label : 'Quick break.')),
      subtitle: nextCls != null ? 'Next up: $nextName at ${formatTime(nextCls.start, is24)}' : 'Wrapping up the day.',
      progress: ProgressInfo(pct, formatTime(live.start, is24), '${remMin}m left', formatTime(live.end, is24)),
      defaultDay: d,
      scheduleHeading: TimetableData.dayNames[d],
      scheduleMeta: 'Today',
      countdownLabel: cdLabel,
      countdownTargetTag: cdTag,
      countdownSec: cdSec,
      nextSlot: nextPair,
      liveSlot: live,
      isTodayActive: true,
    );
  }
}
