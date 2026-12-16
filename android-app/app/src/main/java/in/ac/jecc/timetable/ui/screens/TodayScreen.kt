package `in`.ac.jecc.timetable.ui.screens

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import `in`.ac.jecc.timetable.logic.AppMood
import `in`.ac.jecc.timetable.logic.AppStatus
import `in`.ac.jecc.timetable.logic.TimeEngine
import `in`.ac.jecc.timetable.model.PeriodSlot
import `in`.ac.jecc.timetable.model.PrefsStore
import `in`.ac.jecc.timetable.model.SlotType
import `in`.ac.jecc.timetable.model.TimetableData
import `in`.ac.jecc.timetable.model.UserPrefs
import `in`.ac.jecc.timetable.ui.components.FacultyAvatarStack
import `in`.ac.jecc.timetable.ui.glass.AppleEqualizerBars
import `in`.ac.jecc.timetable.ui.glass.LiquidGlassCard
import `in`.ac.jecc.timetable.ui.glass.LiquidGlassPill
import `in`.ac.jecc.timetable.ui.glass.appleElasticTap
import `in`.ac.jecc.timetable.ui.theme.AppleColors
import `in`.ac.jecc.timetable.ui.theme.AppleType
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.AutoStories
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.Edit
import androidx.compose.material.icons.rounded.FitnessCenter
import androidx.compose.material.icons.rounded.Lightbulb
import androidx.compose.material.icons.rounded.LocalCafe
import androidx.compose.material.icons.rounded.Restaurant
import androidx.compose.material.icons.rounded.Terminal
import java.util.Calendar

fun slotIcon(slot: PeriodSlot, type: SlotType): ImageVector = when {
    slot.ref == "LUNCH" -> Icons.Rounded.Restaurant
    slot.ref == "BREAK" -> Icons.Rounded.LocalCafe
    slot.ref == "PT" -> Icons.Rounded.FitnessCenter
    type == SlotType.FREE -> Icons.Rounded.CheckCircle
    type == SlotType.LAB -> Icons.Rounded.Terminal
    slot.suffix == "(R)" -> Icons.Rounded.Lightbulb
    slot.suffix == "(T)" -> Icons.Rounded.Edit
    type == SlotType.ACTIVITY -> Icons.Rounded.AutoAwesome
    else -> Icons.Rounded.AutoStories
}

@Composable
fun TodayScreen(
    now: Calendar,
    status: AppStatus,
    prefs: UserPrefs,
    prefsStore: PrefsStore,
    selectedDay: Int?,
    onSelectDay: (Int) -> Unit,
    onOpenSlot: (Int, PeriodSlot) -> Unit,
    onOpenWeek: () -> Unit
) {
    val displayDay = selectedDay ?: status.defaultDay
    val slots = TimetableData.schedule.getValue(displayDay)
    val classSlots = slots.filter { TimetableData.isClassSlot(it) }
    val curMin = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
    val isLiveToday = status.isTodayActive && displayDay == (now.get(Calendar.DAY_OF_WEEK) - 1)
    val doneCount = if (isLiveToday) classSlots.count { TimeEngine.toMin(it.end) <= curMin } else 0
    val remainingCount = if (isLiveToday) classSlots.count { TimeEngine.toMin(it.end) > curMin } else classSlots.size

    Column(
        modifier = Modifier
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 18.dp)
            .padding(top = 8.dp, bottom = 178.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        // 1. Apple Liquid Glass Hero Section
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Box(
                    modifier = Modifier
                        .size(8.dp)
                        .clip(CircleShape)
                        .background(status.mood.accent)
                )
                Text(
                    text = status.badge.uppercase(),
                    color = status.mood.accent,
                    fontSize = 11.5.sp,
                    fontWeight = FontWeight.Bold,
                    letterSpacing = 0.8.sp
                )
            }

            Text(text = status.greeting, style = AppleType.Subheadline)
            Text(text = status.title, style = AppleType.LargeTitle)

            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                status.liveSlot?.let { live ->
                    val facList = TimetableData.resolve(live, prefs).subject.facultyList
                    if (facList.isNotEmpty() && (status.mood == AppMood.LIVE || status.mood == AppMood.LAB)) {
                        FacultyAvatarStack(facultyNames = facList, size = 28.dp, borderColor = AppleColors.Background)
                    }
                }
                Text(
                    text = status.subtitle,
                    style = AppleType.Subheadline,
                    color = AppleColors.SecondaryLabel
                )
            }

            // Glance Liquid Glass Pills (larger bold numerals)
            Row(
                modifier = Modifier
                    .padding(top = 6.dp)
                    .horizontalScroll(rememberScrollState()),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                LiquidGlassPill {
                    Text(
                        text = if (isLiveToday) "$remainingCount" else "${classSlots.size}",
                        fontSize = 14.sp,
                        fontWeight = FontWeight.Bold,
                        color = Color.White
                    )
                    Text(
                        text = if (isLiveToday) "left today" else "${TimetableData.dayNames[displayDay]} classes",
                        style = AppleType.Caption,
                        color = AppleColors.SecondaryLabel
                    )
                }
                if (classSlots.isNotEmpty()) {
                    LiquidGlassPill {
                        Text(
                            text = "${TimeEngine.formatTimeShort(classSlots.first().start, prefs.is24Hour)}–${TimeEngine.formatTimeShort(classSlots.last().end, prefs.is24Hour)}",
                            fontSize = 13.5.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = Color.White
                        )
                    }
                }
            }

            // Live / Bus / Lunch Progress Bar
            status.progress?.let { prog ->
                val animatedPct by animateFloatAsState(prog.pct, tween(500), label = "prog")
                Column(modifier = Modifier.padding(top = 10.dp)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Text(prog.start, style = AppleType.Caption)
                        Text(prog.mid, style = AppleType.Caption.copy(color = Color.White, fontWeight = FontWeight.SemiBold))
                        Text(prog.end, style = AppleType.Caption)
                    }
                    Spacer(Modifier.height(6.dp))
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(6.dp)
                            .clip(CircleShape)
                            .background(Color(0x24FFFFFF))
                    ) {
                        Box(
                            modifier = Modifier
                                .fillMaxWidth(animatedPct)
                                .height(6.dp)
                                .clip(CircleShape)
                                .background(
                                    Brush.horizontalGradient(
                                        listOf(status.mood.accent.copy(alpha = 0.75f), status.mood.accent)
                                    )
                                )
                        )
                    }
                }
            }
        }

        // 2. Next Class / Bus Countdown Liquid Glass Card
        val nextPair = status.nextSlot
        LiquidGlassCard(
            onClick = nextPair?.let { { onOpenSlot(it.first, it.second) } }
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Text(status.countdownLabel.uppercase(), style = AppleType.Caption)
                Text(status.countdownTargetTag, style = AppleType.Caption)
            }
            Spacer(Modifier.height(4.dp))
            Text(
                text = TimeEngine.formatCountdown(status.countdownSec),
                style = AppleType.TimerLarge
            )
            HorizontalDivider(
                modifier = Modifier.padding(vertical = 12.dp),
                color = AppleColors.Separator
            )
            if (nextPair != null) {
                val res = TimetableData.resolve(nextPair.second, prefs)
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    if (res.subject.facultyList.isNotEmpty()) {
                        FacultyAvatarStack(facultyNames = res.subject.facultyList, size = 30.dp)
                    } else {
                        Box(
                            modifier = Modifier
                                .size(10.dp)
                                .clip(CircleShape)
                                .background(res.subject.color)
                        )
                    }
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = res.displayName,
                            style = AppleType.Headline,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                        Text(
                            text = "${TimetableData.dayNames[nextPair.first].take(3)} · ${res.subject.code}",
                            style = AppleType.Footnote,
                            color = AppleColors.TertiaryLabel
                        )
                    }
                    Text(
                        text = TimeEngine.formatTime(nextPair.second.start, prefs.is24Hour),
                        style = AppleType.Footnote.copy(color = AppleColors.Blue, fontWeight = FontWeight.SemiBold)
                    )
                }
            } else if (status.hideNextDetails) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(10.dp)
                            .clip(CircleShape)
                            .background(status.mood.accent)
                    )
                    Column(modifier = Modifier.weight(1f)) {
                        Text(status.nextCardTitle, style = AppleType.Headline)
                        Text(status.nextCardSub, style = AppleType.Footnote, color = AppleColors.TertiaryLabel)
                    }
                    Text(status.nextCardTime, style = AppleType.Footnote.copy(color = status.mood.accent))
                }
            }
        }

        // 3. Apple Music "Top Picks" Horizontal Artwork Carousel (hidden during bus wait/ride)
        if (!status.hideNextDetails) {
            val upcoming = slots.filter {
                TimetableData.isClassSlot(it) && (!isLiveToday || TimeEngine.toMin(it.start) >= curMin)
            }.ifEmpty { classSlots }.take(4)

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = if (isLiveToday) "Up Next Today" else "${TimetableData.dayNames[displayDay]} Picks",
                    style = AppleType.Title2
                )
                Text(
                    text = "Full week →",
                    style = AppleType.Footnote.copy(color = AppleColors.Blue, fontWeight = FontWeight.SemiBold),
                    modifier = Modifier.clickable { onOpenWeek() }
                )
            }

            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .horizontalScroll(rememberScrollState()),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                upcoming.forEach { sl ->
                    val res = TimetableData.resolve(sl, prefs)
                    val isCardLive = isLiveToday && curMin in TimeEngine.toMin(sl.start) until TimeEngine.toMin(sl.end)
                    Column(
                        modifier = Modifier
                            .width(156.dp)
                            .height(172.dp)
                            .clip(RoundedCornerShape(24.dp))
                            .background(
                                Brush.linearGradient(
                                    listOf(
                                        res.subject.color.copy(alpha = 0.42f),
                                        Color(0xFF14141A)
                                    )
                                )
                            )
                            .appleElasticTap { onOpenSlot(displayDay, sl) }
                            .padding(14.dp),
                        verticalArrangement = Arrangement.SpaceBetween
                    ) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = "${TimeEngine.formatTimeShort(sl.start, prefs.is24Hour)}–${TimeEngine.formatTimeShort(sl.end, prefs.is24Hour)}",
                                style = AppleType.Caption.copy(color = Color.White, fontWeight = FontWeight.SemiBold)
                            )
                            if (isCardLive) {
                                AppleEqualizerBars(color = AppleColors.Green)
                            }
                        }

                        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Text(
                                text = res.displayShort,
                                style = AppleType.Title2.copy(fontSize = 18.sp),
                                maxLines = 2,
                                overflow = TextOverflow.Ellipsis
                            )
                            Text(
                                text = res.subject.code,
                                style = AppleType.Caption.copy(color = AppleColors.SecondaryLabel),
                                maxLines = 1
                            )
                        }

                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(6.dp)
                        ) {
                            FacultyAvatarStack(facultyNames = res.subject.facultyList, size = 24.dp)
                            if (res.subject.credits > 0) {
                                Text("${res.subject.credits} cr", style = AppleType.Caption.copy(color = AppleColors.SecondaryLabel))
                            }
                        }
                    }
                }
            }

            // Day Overview Ring Card
            LiquidGlassCard {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    val pctDone = if (classSlots.isNotEmpty() && isLiveToday) doneCount.toFloat() / classSlots.size else 0f
                    val sweep by animateFloatAsState(pctDone * 360f, tween(700), label = "ring")
                    Canvas(modifier = Modifier.size(60.dp)) {
                        drawArc(
                            color = Color(0x22FFFFFF),
                            startAngle = 0f,
                            sweepAngle = 360f,
                            useCenter = false,
                            style = Stroke(width = 7.dp.toPx(), cap = StrokeCap.Round)
                        )
                        drawArc(
                            color = AppleColors.Green,
                            startAngle = -90f,
                            sweepAngle = sweep,
                            useCenter = false,
                            style = Stroke(width = 7.dp.toPx(), cap = StrokeCap.Round)
                        )
                    }
                    Column {
                        Text("DAY OVERVIEW · ${TimetableData.dayNames[displayDay].take(3).uppercase()}", style = AppleType.Caption)
                        Spacer(Modifier.height(2.dp))
                        Text(
                            text = if (isLiveToday) "$doneCount / ${classSlots.size} completed" else "${classSlots.size} classes",
                            style = AppleType.Title2
                        )
                        if (classSlots.isNotEmpty()) {
                            Text(
                                text = "${TimeEngine.formatTimeShort(classSlots.first().start, prefs.is24Hour)} – ${TimeEngine.formatTimeShort(classSlots.last().end, prefs.is24Hour)}",
                                style = AppleType.Footnote,
                                color = AppleColors.TertiaryLabel
                            )
                        }
                    }
                }
            }
        }

        // 4. Day Switcher & Full Schedule Timeline
        Spacer(Modifier.height(4.dp))
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column {
                Text(
                    text = if (displayDay == status.defaultDay) status.scheduleHeading else TimetableData.dayNames[displayDay],
                    style = AppleType.Title2
                )
                Text(
                    text = if (displayDay == status.defaultDay) status.scheduleMeta else if (displayDay == 5) "Shifted afternoon timings" else "Preview",
                    style = AppleType.Caption
                )
            }
            Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                TimetableData.weekdays.forEach { d ->
                    val active = d == displayDay
                    val bg by animateColorAsState(if (active) Color.White else Color(0x14FFFFFF), label = "dayPill")
                    Box(
                        modifier = Modifier
                            .clip(CircleShape)
                            .background(bg)
                            .clickable { onSelectDay(d) }
                            .padding(horizontal = 10.dp, vertical = 6.dp)
                    ) {
                        Text(
                            text = TimetableData.dayNames[d].take(3),
                            fontSize = 12.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = if (active) Color.Black else AppleColors.SecondaryLabel
                        )
                    }
                }
            }
        }

        // iOS Inset Grouped Timeline Card
        LiquidGlassCard(modifier = Modifier.fillMaxWidth()) {
            slots.forEachIndexed { idx, sl ->
                val res = TimetableData.resolve(sl, prefs)
                val isBreak = sl.ref == "BREAK" || sl.ref == "LUNCH"
                val st = TimeEngine.toMin(sl.start)
                val en = TimeEngine.toMin(sl.end)
                val isLive = isLiveToday && curMin in st until en
                val isPast = isLiveToday && curMin >= en
                val hasNote = prefsStore.getNote(displayDay, sl.start).isNotEmpty()

                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .then(if (!isBreak) Modifier.appleElasticTap { onOpenSlot(displayDay, sl) } else Modifier)
                        .padding(vertical = if (isBreak) 6.dp else 10.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Column(modifier = Modifier.width(56.dp)) {
                        Text(
                            text = TimeEngine.formatTimeShort(sl.start, prefs.is24Hour),
                            style = AppleType.Footnote.copy(
                                color = if (isPast && !isBreak) AppleColors.TertiaryLabel else AppleColors.Label,
                                fontWeight = FontWeight.SemiBold
                            )
                        )
                        Text(
                            text = TimeEngine.formatTimeShort(sl.end, prefs.is24Hour),
                            style = AppleType.Caption
                        )
                    }

                    Box(
                        modifier = Modifier
                            .size(if (isBreak) 26.dp else 32.dp)
                            .clip(RoundedCornerShape(10.dp))
                            .background(
                                if (isLive) res.subject.color.copy(alpha = 0.24f)
                                else Color(0x14FFFFFF)
                            ),
                        contentAlignment = Alignment.Center
                    ) {
                        if (isLive && !isBreak) {
                            AppleEqualizerBars(color = res.subject.color)
                        } else {
                            Icon(
                                imageVector = slotIcon(sl, res.subject.type),
                                contentDescription = null,
                                tint = if (isPast && !isBreak) AppleColors.TertiaryLabel else res.subject.color,
                                modifier = Modifier.size(16.dp)
                            )
                        }
                    }

                    Column(modifier = Modifier.weight(1f)) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(6.dp)
                        ) {
                            Text(
                                text = res.displayName,
                                style = if (isBreak) AppleType.Footnote else AppleType.Body.copy(
                                    fontWeight = FontWeight.SemiBold,
                                    color = if (isPast) AppleColors.TertiaryLabel else AppleColors.Label
                                ),
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                                modifier = Modifier.weight(1f, fill = false)
                            )
                            if (isLive && !isBreak) {
                                Text(
                                    text = "LIVE",
                                    fontSize = 10.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = AppleColors.Green,
                                    modifier = Modifier
                                        .clip(CircleShape)
                                        .background(AppleColors.Green.copy(alpha = 0.16f))
                                        .padding(horizontal = 6.dp, vertical = 2.dp)
                                )
                            }
                            if (hasNote) {
                                Box(
                                    modifier = Modifier
                                        .size(6.dp)
                                        .clip(CircleShape)
                                        .background(AppleColors.Orange)
                                )
                            }
                        }
                        if (!isBreak && res.subject.faculty.isNotEmpty()) {
                            Text(
                                text = if (res.subject.type == SlotType.LAB) "Practical · Tap for details" else res.subject.faculty,
                                style = AppleType.Caption,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                        }
                    }

                    if (!isBreak) {
                        FacultyAvatarStack(facultyNames = res.subject.facultyList, size = 22.dp)
                        Icon(
                            imageVector = Icons.Rounded.ChevronRight,
                            contentDescription = null,
                            tint = AppleColors.QuaternaryLabel,
                            modifier = Modifier.size(16.dp)
                        )
                    }
                }
                if (idx < slots.lastIndex) {
                    HorizontalDivider(color = Color(0x16FFFFFF))
                }
            }
        }
    }
}
