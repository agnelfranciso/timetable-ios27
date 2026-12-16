package `in`.ac.jecc.timetable.logic

import androidx.compose.ui.graphics.Color
import `in`.ac.jecc.timetable.model.PeriodSlot
import `in`.ac.jecc.timetable.model.ResolvedSlot
import `in`.ac.jecc.timetable.model.SlotType
import `in`.ac.jecc.timetable.model.TimetableData
import `in`.ac.jecc.timetable.model.UserPrefs
import `in`.ac.jecc.timetable.ui.theme.AppleColors
import java.util.Calendar

enum class AppMood(val accent: Color) {
    LIVE(AppleColors.Green),
    LAB(AppleColors.Teal),
    PT(AppleColors.Yellow),
    BREAK(AppleColors.Orange),
    LUNCH(AppleColors.Orange),
    MORNING_BUS(AppleColors.Blue),
    WAIT(AppleColors.Purple),
    BUS(AppleColors.Blue),
    OVER(AppleColors.Teal),
    SUNDAY(AppleColors.Indigo),
    WEEKEND(AppleColors.Purple),
    UPCOMING(AppleColors.Blue)
}

data class ProgressInfo(
    val pct: Float,
    val start: String,
    val mid: String,
    val end: String
)

data class AppStatus(
    val mood: AppMood,
    val badge: String,
    val greeting: String,
    val title: String,
    val subtitle: String,
    val progress: ProgressInfo? = null,
    val defaultDay: Int,
    val scheduleHeading: String,
    val scheduleMeta: String,
    val countdownLabel: String,
    val countdownTargetTag: String,
    val countdownSec: Long,
    val nextSlot: Pair<Int, PeriodSlot>? = null,
    val hideNextDetails: Boolean = false,
    val nextCardTitle: String = "",
    val nextCardSub: String = "",
    val nextCardTime: String = "",
    val liveSlot: PeriodSlot? = null,
    val isTodayActive: Boolean = false,
    val isContinuousBlock: Boolean = false
)

object TimeEngine {
    fun toMin(hhmm: String): Int {
        val parts = hhmm.split(":")
        return parts[0].toInt() * 60 + parts[1].toInt()
    }

    fun formatTime(hhmm: String, is24: Boolean): String {
        val parts = hhmm.split(":")
        val h = parts[0].toInt()
        val m = parts[1].toInt()
        if (is24) return "%02d:%02d".format(h, m)
        val ap = if (h >= 12) "PM" else "AM"
        val h12 = if (h % 12 == 0) 12 else h % 12
        return "%d:%02d %s".format(h12, m, ap)
    }

    fun formatTimeShort(hhmm: String, is24: Boolean): String {
        val parts = hhmm.split(":")
        val h = parts[0].toInt()
        val m = parts[1].toInt()
        if (is24) return "%02d:%02d".format(h, m)
        val h12 = if (h % 12 == 0) 12 else h % 12
        return "%d:%02d".format(h12, m)
    }

    fun formatCountdown(sec: Long, showSeconds: Boolean = true): String {
        if (sec <= 0) return if (showSeconds) "00:00:00" else "00:00"
        val d = sec / 86400
        val h = (sec % 86400) / 3600
        val m = (sec % 3600) / 60
        val s = sec % 60
        return when {
            d > 0 -> "%dd %02dh %02dm".format(d, h, m)
            showSeconds -> "%02d:%02d:%02d".format(h, m, s)
            else -> "%02d:%02d".format(h, m)
        }
    }

    fun secondsUntil(cal: Calendar, targetDay0to6: Int, hhmm: String): Long {
        val curDay = cal.get(Calendar.DAY_OF_WEEK) - 1
        val curSec = cal.get(Calendar.HOUR_OF_DAY) * 3600L + cal.get(Calendar.MINUTE) * 60L + cal.get(Calendar.SECOND)
        val targetSec = toMin(hhmm) * 60L
        var daysAhead = (targetDay0to6 - curDay + 7) % 7
        if (daysAhead == 0 && targetSec <= curSec) daysAhead = 7
        return daysAhead * 86400L + (targetSec - curSec)
    }

    private fun pick(d: Int, h: Int, m: Int, list: List<String>): String =
        list[(d * 37 + h * 13 + m / 5) % list.size]

    fun compute(cal: Calendar, prefs: UserPrefs): AppStatus {
        val d = cal.get(Calendar.DAY_OF_WEEK) - 1 // 0=Sun .. 6=Sat
        val h = cal.get(Calendar.HOUR_OF_DAY)
        val minOfHour = cal.get(Calendar.MINUTE)
        val sec = cal.get(Calendar.SECOND)
        val m = h * 60 + minOfHour
        val is24 = prefs.is24Hour

        val classTomorrow = (d == 0 || d in 1..4)
        val tmrDay = if (d == 0) 1 else if (d <= 4) d + 1 else 1
        val tmrFirst = TimetableData.schedule.getValue(tmrDay).first()
        val tmrSub = TimetableData.resolve(tmrFirst, prefs).displayShort

        // 1) Bedtime (11 PM - 12 AM) & Past Bedtime (12 AM - 5 AM)
        if (h < 5 && (d == 6 || d == 0)) {
            val monFirst = TimetableData.schedule.getValue(1).first()
            return AppStatus(
                mood = AppMood.WEEKEND,
                badge = "Late Night · Chill",
                greeting = pick(d, h, minOfHour, listOf(
                    "Chill out mahn, no classes tomorrow.",
                    "No 9 AM alarm. Enjoy the late night vibes.",
                    "Zero lectures waiting — stay up if you want."
                )),
                title = "No class tomorrow.",
                subtitle = "Weekend mode active. Next up is Monday.",
                defaultDay = 1, scheduleHeading = "Monday", scheduleMeta = "Next week",
                countdownLabel = "Monday starts in", countdownTargetTag = "Mon ${formatTime("09:00", is24)}",
                countdownSec = secondsUntil(cal, 1, monFirst.start),
                nextSlot = 1 to monFirst
            )
        }

        if (h < 5 && d in 1..5) {
            val todayFirst = TimetableData.schedule.getValue(d).first()
            val todaySub = TimetableData.resolve(todayFirst, prefs).displayShort
            return AppStatus(
                mood = AppMood.UPCOMING,
                badge = "Past Bedtime",
                greeting = pick(d, h, minOfHour, listOf(
                    "Go to sleep mahn — $todaySub is at ${formatTime("09:00", is24)}.",
                    "Past your bedtime. Phone down, $todaySub won’t wait.",
                    "Still up? You’ve got $todaySub in a few hours."
                )),
                title = "Sleep up — $todaySub at 9 AM.",
                subtitle = "Classes start at ${formatTime("09:00", is24)} on ${TimetableData.dayNames[d]}.",
                defaultDay = d, scheduleHeading = TimetableData.dayNames[d], scheduleMeta = "Later today",
                countdownLabel = "Starts in", countdownTargetTag = formatTime("09:00", is24),
                countdownSec = secondsUntil(cal, d, todayFirst.start),
                nextSlot = d to todayFirst, isTodayActive = true
            )
        }

        if (h == 23) {
            if (classTomorrow) {
                val greeting = pick(d, h, minOfHour, buildList {
                    if (tmrDay == 2) {
                        add("Sleep well — Tuesday is the heavy one ($tmrSub at ${formatTime("09:00", is24)}).")
                        add("Hardest day tomorrow! Recharge for Tuesday’s 6 theory classes.")
                    }
                    if (tmrDay == 4) {
                        add("Easy Thursday tomorrow! Get good sleep and cruise through.")
                        add("Light day ahead — $tmrSub at ${formatTime("09:00", is24)}, then lab & chill afternoon.")
                    }
                    add("Time to sleep — $tmrSub starts at ${formatTime("09:00", is24)} tomorrow.")
                    add("Bedtime window! Charge your phone & rest up for ${TimetableData.dayNames[tmrDay]}.")
                })
                val title = when (tmrDay) {
                    2 -> "Rest up — tough Tuesday."
                    4 -> "Sleep well — easy Thursday."
                    else -> "Sleep for ${TimetableData.dayNames[tmrDay]}."
                }
                return AppStatus(
                    mood = AppMood.SUNDAY,
                    badge = "Bedtime",
                    greeting = greeting,
                    title = title,
                    subtitle = "${TimetableData.dayNames[tmrDay]} starts at ${formatTime("09:00", is24)} with $tmrSub.",
                    defaultDay = tmrDay, scheduleHeading = TimetableData.dayNames[tmrDay], scheduleMeta = "Tomorrow",
                    countdownLabel = "First class in", countdownTargetTag = "${TimetableData.dayNames[tmrDay].take(3)} ${formatTime("09:00", is24)}",
                    countdownSec = secondsUntil(cal, tmrDay, tmrFirst.start),
                    nextSlot = tmrDay to tmrFirst
                )
            } else {
                val monFirst = TimetableData.schedule.getValue(1).first()
                return AppStatus(
                    mood = AppMood.WEEKEND,
                    badge = "Late Night · Chill",
                    greeting = pick(d, h, minOfHour, listOf(
                        "Chill out mahn, no classes tomorrow.",
                        "No alarms, no 9 AM, no stress. Good vibes only.",
                        "Tomorrow is wide open — stay up, game, or just crash."
                    )),
                    title = "Chill mahn, no class tomorrow.",
                    subtitle = "Classes resume Monday at ${formatTime("09:00", is24)}.",
                    defaultDay = 1, scheduleHeading = "Monday", scheduleMeta = "Next week",
                    countdownLabel = "Monday starts in", countdownTargetTag = "Mon ${formatTime("09:00", is24)}",
                    countdownSec = secondsUntil(cal, 1, monFirst.start),
                    nextSlot = 1 to monFirst
                )
            }
        }

        // 2) Evening Bus Wait (4:00-4:15 PM) & Bus Ride Home (4:15-5:00 PM) on Mon, Tue, Thu, Fri
        val isBusDay = prefs.busMode && d in listOf(1, 2, 4, 5)
        if (isBusDay && m in 960 until 975) {
            val nd = if (d == 5) 1 else d + 1
            val elapsed = (m - 960) * 60 + sec
            val pct = (elapsed / 900f).coerceIn(0f, 1f)
            val rem = ((900 - elapsed) / 60.0).let { kotlin.math.ceil(it).toInt().coerceAtLeast(1) }
            return AppStatus(
                mood = AppMood.WAIT,
                badge = "Waiting for Bus",
                greeting = pick(d, h, minOfHour, listOf(
                    "Classes wrapped — 15 min wait for the college bus.",
                    "Head toward the bus bay. Departure at ${formatTime("16:15", is24)}.",
                    "Grab water or a quick snack before boarding."
                )),
                title = "Waiting for the bus.",
                subtitle = "Bus departs at ${formatTime("16:15", is24)} · ${rem}m wait left.",
                progress = ProgressInfo(pct, formatTime("16:00", is24), "${rem}m to board", formatTime("16:15", is24)),
                defaultDay = nd, scheduleHeading = TimetableData.dayNames[nd], scheduleMeta = if (d == 5) "Monday preview" else "Tomorrow",
                countdownLabel = "Bus leaves in", countdownTargetTag = formatTime("16:15", is24),
                countdownSec = secondsUntil(cal, d, "16:15"),
                hideNextDetails = true,
                nextCardTitle = "College Bus Departure",
                nextCardSub = "Then ride home until ${formatTime("17:00", is24)}",
                nextCardTime = formatTime("16:15", is24)
            )
        }

        if (isBusDay && m in 975 until 1020) {
            val nd = if (d == 5) 1 else d + 1
            val elapsed = (m - 975) * 60 + sec
            val pct = (elapsed / 2700f).coerceIn(0f, 1f)
            val rem = ((2700 - elapsed) / 60.0).let { kotlin.math.ceil(it).toInt().coerceAtLeast(1) }
            return AppStatus(
                mood = AppMood.BUS,
                badge = "College Bus",
                greeting = pick(d, h, minOfHour, listOf(
                    "On the bus — headphones on, chill out.",
                    "Window seat vibes. Rolling home till ${formatTime("17:00", is24)}!",
                    if (d == 5) "Friday bus ride hits different. Weekend starts now!" else "Cruising home. Tomorrow’s schedule unlocks after ${formatTime("17:00", is24)}."
                )),
                title = "Heading home.",
                subtitle = "On the college bus · Reaching around ${formatTime("17:00", is24)} (${rem}m left).",
                progress = ProgressInfo(pct, formatTime("16:15", is24), "${rem}m left", formatTime("17:00", is24)),
                defaultDay = nd, scheduleHeading = TimetableData.dayNames[nd], scheduleMeta = if (d == 5) "Weekend next" else "Tomorrow",
                countdownLabel = "Reaching home in", countdownTargetTag = formatTime("17:00", is24),
                countdownSec = secondsUntil(cal, d, "17:00"),
                hideNextDetails = true,
                nextCardTitle = if (d == 5) "Weekend starts at home" else "Home time soon",
                nextCardSub = "Next class shown after ${formatTime("17:00", is24)}",
                nextCardTime = formatTime("17:00", is24)
            )
        }

        // 3) Weekend (Fri >= 5 PM, Sat, Sun < 5 PM)
        if ((d == 5 && m >= 1020) || d == 6 || (d == 0 && m < 1020)) {
            val monFirst = TimetableData.schedule.getValue(1).first()
            val (badge, greeting) = when (d) {
                5 -> "Friday Freedom" to pick(d, h, minOfHour, listOf(
                    "Chill mahn, no classes until Monday.",
                    "Weekend officially unlocked. Log off & breathe.",
                    "Close the tabs. Next class is Monday 9 AM."
                ))
                6 -> (if (h < 12) "Saturday Morning" else if (h < 18) "Saturday Afternoon" else "Saturday Night") to pick(d, h, minOfHour, listOf(
                    "Slow Saturday — zero lectures today.",
                    "No labs, no attendance, just vibes.",
                    "Chill out mahn, still no class tomorrow."
                ))
                else -> (if (h < 12) "Sunday Morning" else "Sunday Afternoon") to pick(d, h, minOfHour, listOf(
                    "Easy Sunday — recharge in peace.",
                    "Half a weekend left. Enjoy it!"
                ))
            }
            return AppStatus(
                mood = AppMood.WEEKEND,
                badge = badge,
                greeting = greeting,
                title = "Chill mahn, no classes until Monday.",
                subtitle = "Classes resume Monday at ${formatTime("09:00", is24)} with COA.",
                defaultDay = 1, scheduleHeading = "Monday", scheduleMeta = "Next week",
                countdownLabel = "Monday starts in", countdownTargetTag = "Mon ${formatTime("09:00", is24)}",
                countdownSec = secondsUntil(cal, 1, monFirst.start),
                nextSlot = 1 to monFirst
            )
        }

        // 4) Sunday Evening (5 PM - 11 PM)
        if (d == 0) {
            val monFirst = TimetableData.schedule.getValue(1).first()
            return AppStatus(
                mood = AppMood.SUNDAY,
                badge = if (h < 19) "Sunday Reset" else "Winding Down",
                greeting = pick(d, h, minOfHour, listOf(
                    "Good evening — fresh week kicks off tomorrow.",
                    "Sunday reset time. Pack your bag & check Monday.",
                    "Fresh week tomorrow. You’ve got this!"
                )),
                title = "Tomorrow's timetable is ready.",
                subtitle = "Monday kicks off at ${formatTime("09:00", is24)} with COA, OS (T), ELE 1, DBMS & afternoon Lab.",
                defaultDay = 1, scheduleHeading = "Monday", scheduleMeta = "Tomorrow",
                countdownLabel = "First class in", countdownTargetTag = "Mon ${formatTime("09:00", is24)}",
                countdownSec = secondsUntil(cal, 1, monFirst.start),
                nextSlot = 1 to monFirst
            )
        }

        // 5) Wednesday early wrap (after 2:10 PM) or Mon-Thu evening (after 5 PM)
        if ((d == 3 && m >= 850) || (d in 1..4 && m >= 1020)) {
            val greeting = when {
                d == 3 && h < 16 -> pick(d, h, minOfHour, listOf(
                    "No Honor/Minor today — free for you bro, yay!",
                    "Wednesday wrapped up at 2:10 PM! Plus easy Thursday tomorrow."
                ))
                d == 2 && h < 19 -> "You survived Tuesday! Hardest day of the week is done."
                d == 4 && h < 19 -> "Breezy Thursday wrapped — tomorrow is Friday long lunch!"
                else -> "Classes wrapped! ${TimetableData.dayNames[tmrDay]} starts at ${formatTime("09:00", is24)} with $tmrSub."
            }
            return AppStatus(
                mood = AppMood.OVER,
                badge = if (d == 3 && h < 16) "Early Wrap · Yay" else if (d == 2 && h < 19) "Tuesday Survived" else if (d == 4 && h < 19) "Easy Thursday Done" else "Evening",
                greeting = greeting,
                title = if (d == 3 && h < 16) "Free for you bro — day wrapped! Yay." else "Classes for today are over.",
                subtitle = "Tomorrow (${TimetableData.dayNames[tmrDay]}) starts at ${formatTime("09:00", is24)} with $tmrSub.",
                defaultDay = tmrDay, scheduleHeading = TimetableData.dayNames[tmrDay], scheduleMeta = "Tomorrow",
                countdownLabel = "Next class in", countdownTargetTag = "${TimetableData.dayNames[tmrDay].take(3)} ${formatTime("09:00", is24)}",
                countdownSec = secondsUntil(cal, tmrDay, tmrFirst.start),
                nextSlot = tmrDay to tmrFirst
            )
        }

        // 6) Morning Bus to College (8:00 - 8:40 AM)
        val todayList = TimetableData.schedule.getValue(d)
        val todayFirst = todayList.first()
        if (prefs.busMode && m in 480 until 520) {
            val elapsed = (m - 480) * 60 + sec
            val pct = (elapsed / 2400f).coerceIn(0f, 1f)
            val rem = ((2400 - elapsed) / 60.0).let { kotlin.math.ceil(it).toInt().coerceAtLeast(1) }
            return AppStatus(
                mood = AppMood.MORNING_BUS,
                badge = "Morning Bus",
                greeting = pick(d, h, minOfHour, listOf(
                    "On the bus to college — headphones on, easy morning.",
                    "Rolling to campus! Reaching around ${formatTime("08:40", is24)}.",
                    if (d == 5) "Friday morning bus! 80m lunch & weekend ahead." else "Fresh start. Let’s have a good day at college."
                )),
                title = "Bus to college.",
                subtitle = "Arriving on campus around ${formatTime("08:40", is24)} · ${rem}m left.",
                progress = ProgressInfo(pct, formatTime("08:00", is24), "${rem}m left", formatTime("08:40", is24)),
                defaultDay = d, scheduleHeading = TimetableData.dayNames[d], scheduleMeta = "Today",
                countdownLabel = "Reaching campus in", countdownTargetTag = formatTime("08:40", is24),
                countdownSec = secondsUntil(cal, d, "08:40"),
                nextSlot = d to todayFirst, isTodayActive = true
            )
        }

        // 7) Early morning & heading in (5:00 - 9:00 AM, excluding 8:00-8:40)
        if (m < 540) {
            val fs = TimetableData.resolve(todayFirst, prefs)
            val greeting = when {
                d == 2 -> "Heavy Tuesday ahead — pace yourself & stay hydrated."
                d == 4 -> "Easy Thursday vibes — smooth schedule ahead."
                d == 5 -> "Friday is a good day — long 80-min lunch & weekend ahead!"
                m < 480 -> "Good morning! Breakfast first, class at ${formatTime("09:00", is24)}."
                else -> "Almost 9 AM — time to roll into class!"
            }
            return AppStatus(
                mood = AppMood.UPCOMING,
                badge = if (m < 480) "Good Morning" else "Heading In",
                greeting = greeting,
                title = "${fs.displayShort} starts at ${formatTime("09:00", is24)}.",
                subtitle = "${fs.displayName} · ${fs.subject.faculty}",
                defaultDay = d, scheduleHeading = TimetableData.dayNames[d], scheduleMeta = "Today",
                countdownLabel = "First class in", countdownTargetTag = formatTime("09:00", is24),
                countdownSec = secondsUntil(cal, d, todayFirst.start),
                nextSlot = d to todayFirst, isTodayActive = true
            )
        }

        // 8) Active School Hours (9:00 AM - 4:00 PM)
        val live = todayList.firstOrNull { m >= toMin(it.start) && m < toMin(it.end) } ?: todayList.last()
        val isSameAsLive: (PeriodSlot) -> Boolean = { sl ->
            TimetableData.isClassSlot(live) && sl.ref == live.ref && sl.suffix == live.suffix && sl.labDay == live.labDay
        }
        val nextCls = todayList.firstOrNull { toMin(it.start) > m && TimetableData.isClassSlot(it) }
        val nextDiff = todayList.firstOrNull { toMin(it.start) > m && TimetableData.isClassSlot(it) && !isSameAsLive(it) }
        val chosenNext = if (TimetableData.isClassSlot(live)) nextDiff else nextCls
        val isCont = TimetableData.isClassSlot(live) && nextCls != null && isSameAsLive(nextCls)

        val nextPair: Pair<Int, PeriodSlot>
        val cdLabel: String
        val cdTag: String
        val cdSec: Long
        if (chosenNext != null) {
            nextPair = d to chosenNext
            cdLabel = if (isCont) "After this block" else "Next class in"
            cdTag = formatTimeShort(chosenNext.start, is24)
            cdSec = secondsUntil(cal, d, chosenNext.start)
        } else {
            val nd = if (d == 5) 1 else d + 1
            val nf = TimetableData.schedule.getValue(nd).first()
            nextPair = nd to nf
            cdLabel = if (d == 5) "Monday in" else "Tomorrow in"
            cdTag = "${TimetableData.dayNames[nd].take(3)} ${formatTimeShort("09:00", is24)}"
            cdSec = secondsUntil(cal, nd, nf.start)
        }

        val stMin = toMin(live.start)
        val enMin = toMin(live.end)
        val elapsedSec = (m - stMin) * 60 + sec
        val totalSec = (enMin - stMin) * 60
        val pct = (elapsedSec.toFloat() / totalSec.toFloat()).coerceIn(0f, 1f)
        val remMin = kotlin.math.ceil((totalSec - elapsedSec) / 60.0).toInt().coerceAtLeast(1)

        if (TimetableData.isClassSlot(live)) {
            val res = TimetableData.resolve(live, prefs)
            val isLab = res.subject.type == SlotType.LAB
            val isPt = live.ref == "PT"
            val mood = when {
                isPt -> AppMood.PT
                isLab -> AppMood.LAB
                else -> AppMood.LIVE
            }
            val greeting = when {
                isPt -> "PT hour — step away from the desk & move!"
                isLab -> "Lab mode — terminal open, brain on."
                d == 2 -> "Tough Tuesday — 6 theory slots today, one period at a time!"
                d == 4 -> "Easy Thursday — light theory & smooth afternoon."
                d == 5 -> "Happy Friday — 80-min lunch & weekend ahead!"
                else -> "Focus mode on. Doing great so far."
            }
            val contText = if (isCont && nextCls != null) " · Continues until ${formatTime(nextCls.end, is24)}" else ""
            val subText = when {
                isPt -> "Physical Training · Long Friday lunch next!"
                isLab -> "Practical session · ${res.subject.code}"
                else -> "${res.subject.code}$contText"
            }
            return AppStatus(
                mood = mood,
                badge = if (isPt) "PT Hour" else if (isLab) "Lab Session" else if (isCont) "2-Hr Block · Live" else "Live Now",
                greeting = greeting,
                title = if (isPt) "Time to move." else res.displayName,
                subtitle = subText,
                progress = ProgressInfo(pct, formatTime(live.start, is24), "${remMin}m left", formatTime(live.end, is24)),
                defaultDay = d, scheduleHeading = TimetableData.dayNames[d], scheduleMeta = "Today",
                countdownLabel = cdLabel, countdownTargetTag = cdTag, countdownSec = cdSec,
                nextSlot = nextPair,
                liveSlot = live, isTodayActive = true, isContinuousBlock = isCont
            )
        }

        val isLunch = live.ref == "LUNCH"
        val isLongFri = isLunch && d == 5
        val nextName = nextCls?.let { TimetableData.resolve(it, prefs).displayName } ?: "Wrapping up"
        return AppStatus(
            mood = if (isLunch) AppMood.LUNCH else AppMood.BREAK,
            badge = if (isLongFri) "Friday Long Lunch" else if (isLunch) "Lunch Break" else (live.label.ifEmpty { "Break" }),
            greeting = if (isLongFri) "Best day of the week — enjoy that 80-minute Friday lunch!" else if (isLunch) "Lunch time — grab good food & recharge." else "Quick breather — stretch & grab water.",
            title = if (isLongFri) "Enjoy the 80-min Friday lunch!" else if (isLunch) "Lunch break." else (live.label.ifEmpty { "Quick break." }),
            subtitle = if (nextCls != null) "Next up: $nextName at ${formatTime(nextCls.start, is24)}" else "Wrapping up the day.",
            progress = ProgressInfo(pct, formatTime(live.start, is24), "${remMin}m left", formatTime(live.end, is24)),
            defaultDay = d, scheduleHeading = TimetableData.dayNames[d], scheduleMeta = "Today",
            countdownLabel = cdLabel, countdownTargetTag = cdTag, countdownSec = cdSec,
            nextSlot = nextPair,
            liveSlot = live, isTodayActive = true
        )
    }
}
