package `in`.ac.jecc.timetable.ui.screens

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.animateContentSize
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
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
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.AutoAwesome
import androidx.compose.material.icons.outlined.AutoStories
import androidx.compose.material.icons.outlined.CheckCircle
import androidx.compose.material.icons.outlined.ChevronRight
import androidx.compose.material.icons.outlined.Edit
import androidx.compose.material.icons.outlined.FitnessCenter
import androidx.compose.material.icons.outlined.Lightbulb
import androidx.compose.material.icons.outlined.LocalCafe
import androidx.compose.material.icons.outlined.PlayArrow
import androidx.compose.material.icons.outlined.Restaurant
import androidx.compose.material.icons.outlined.Schedule
import androidx.compose.material.icons.outlined.School
import androidx.compose.material.icons.outlined.Star
import androidx.compose.material.icons.outlined.Terminal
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
import `in`.ac.jecc.timetable.ui.glass.AppleSurfaceCard
import `in`.ac.jecc.timetable.ui.glass.appleElasticTap
import `in`.ac.jecc.timetable.ui.theme.AppleColors
import `in`.ac.jecc.timetable.ui.theme.AppleType
import `in`.ac.jecc.timetable.ui.theme.LocalApplePalette
import java.util.Calendar

fun slotIcon(slot: PeriodSlot, type: SlotType): ImageVector = when {
    slot.ref == "LUNCH" -> Icons.Outlined.Restaurant
    slot.ref == "BREAK" -> Icons.Outlined.LocalCafe
    slot.ref == "PT" -> Icons.Outlined.FitnessCenter
    type == SlotType.FREE -> Icons.Outlined.CheckCircle
    type == SlotType.LAB -> Icons.Outlined.Terminal
    slot.suffix == "(R)" -> Icons.Outlined.Lightbulb
    slot.suffix == "(T)" -> Icons.Outlined.Edit
    type == SlotType.ACTIVITY -> Icons.Outlined.AutoAwesome
    else -> Icons.Outlined.AutoStories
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
    val pal = LocalApplePalette.current
    val displayDay = selectedDay ?: status.defaultDay
    val slots = TimetableData.schedule.getValue(displayDay)
    val classSlots = slots.filter { TimetableData.isClassSlot(it) }
    val curMin = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
    val isLiveToday = status.isTodayActive && displayDay == (now.get(Calendar.DAY_OF_WEEK) - 1)
    val remainingCount = if (isLiveToday) classSlots.count { TimeEngine.toMin(it.end) > curMin } else classSlots.size

    Column(
        modifier = Modifier
            .verticalScroll(rememberScrollState())
            .animateContentSize(spring(dampingRatio = 0.8f, stiffness = Spring.StiffnessLow))
            .padding(horizontal = 18.dp)
            .padding(top = 4.dp, bottom = 182.dp),
        verticalArrangement = Arrangement.spacedBy(18.dp)
    ) {
        // 1. Apple iOS 26 Large Header + Greeting
        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                Box(
                    modifier = Modifier
                        .size(7.dp)
                        .clip(CircleShape)
                        .background(status.mood.accent)
                )
                Text(
                    text = status.badge.uppercase(),
                    style = AppleType.Caption.copy(color = status.mood.accent, fontWeight = FontWeight.Bold, letterSpacing = 0.6.sp)
                )
            }
            Text(text = status.title, style = AppleType.LargeTitle.copy(color = pal.label))
            Text(text = status.greeting, style = AppleType.Subheadline.copy(color = pal.secondaryLabel))
        }

        // 2. Calm Minimal Apple At-a-Glance Cards (restrained single-accent icons, zero rainbow clutter)
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            SectionChevronHeader("At a Glance", "Your day overview", onClick = onOpenWeek)
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .horizontalScroll(rememberScrollState()),
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                MinimalGlanceTile(
                    title = if (isLiveToday) "$remainingCount left" else "${classSlots.size} classes",
                    subtitle = TimetableData.dayNames[displayDay].take(3),
                    icon = Icons.Outlined.Schedule,
                    accent = pal.accentBlue
                )
                MinimalGlanceTile(
                    title = if (classSlots.isNotEmpty()) "${TimeEngine.formatTimeShort(classSlots.first().start, prefs.is24Hour)}–${TimeEngine.formatTimeShort(classSlots.last().end, prefs.is24Hour)}" else "Free",
                    subtitle = "Window",
                    icon = Icons.Outlined.AutoStories,
                    accent = pal.secondaryLabel
                )
                MinimalGlanceTile(
                    title = TimeEngine.formatCountdown(status.countdownSec, prefs.showSeconds),
                    subtitle = status.countdownTargetTag,
                    icon = Icons.Outlined.School,
                    accent = status.mood.accent
                )
                MinimalGlanceTile(
                    title = "24 cr",
                    subtitle = "Semester",
                    icon = Icons.Outlined.Star,
                    accent = pal.secondaryLabel
                )
            }
        }

        // Live Progress Card (when in class / bus / break)
        status.progress?.let { prog ->
            val animatedPct by animateFloatAsState(prog.pct, tween(500), label = "prog")
            AppleSurfaceCard {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        status.liveSlot?.let { live ->
                            val facList = TimetableData.resolve(live, prefs).subject.facultyList
                            if (facList.isNotEmpty() && (status.mood == AppMood.LIVE || status.mood == AppMood.LAB)) {
                                FacultyAvatarStack(facultyNames = facList, size = 28.dp, borderColor = pal.surface)
                            }
                        }
                        Text(status.subtitle, style = AppleType.Footnote.copy(color = pal.secondaryLabel))
                    }
                    Text(prog.mid, style = AppleType.Footnote.copy(color = status.mood.accent, fontWeight = FontWeight.Bold))
                }
                Spacer(Modifier.height(10.dp))
                Box(modifier = Modifier.fillMaxWidth().height(6.dp).clip(CircleShape).background(pal.separator)) {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth(animatedPct)
                            .height(6.dp)
                            .clip(CircleShape)
                            .background(Brush.horizontalGradient(listOf(status.mood.accent.copy(alpha = 0.7f), status.mood.accent)))
                    )
                }
            }
        }

        // 3. Screenshot-3 "Listen Now / Up Next" Cards (hidden during bus wait/ride)
        if (!status.hideNextDetails) {
            val upcoming = slots.filter {
                TimetableData.isClassSlot(it) && (!isLiveToday || TimeEngine.toMin(it.start) >= curMin)
            }.ifEmpty { classSlots }.take(4)

            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                SectionChevronHeader(
                    title = if (isLiveToday) "Up next" else "${TimetableData.dayNames[displayDay]} lineup",
                    subtitle = "Tap any class for faculty & notes",
                    onClick = onOpenWeek
                )
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    upcoming.forEachIndexed { idx, sl ->
                        val res = TimetableData.resolve(sl, prefs)
                        val dur = TimeEngine.toMin(sl.end) - TimeEngine.toMin(sl.start)
                        val cardBg = if (idx % 2 == 1) pal.surfacePastel else pal.surface
                        Column(
                            modifier = Modifier
                                .width(178.dp)
                                .clip(RoundedCornerShape(22.dp))
                                .background(cardBg)
                                .appleElasticTap { onOpenSlot(displayDay, sl) }
                                .padding(14.dp),
                            verticalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            // Calm Minimal Artwork Tile (subtle frosted tint, less vibrant)
                            Box(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .height(92.dp)
                                    .clip(RoundedCornerShape(16.dp))
                                    .background(res.subject.color.copy(alpha = 0.14f))
                                    .padding(12.dp)
                            ) {
                                Icon(
                                    imageVector = slotIcon(sl, res.subject.type),
                                    contentDescription = null,
                                    tint = res.subject.color,
                                    modifier = Modifier.size(26.dp).align(Alignment.TopStart)
                                )
                                if (prefs.showAvatars) {
                                    Box(modifier = Modifier.align(Alignment.BottomEnd)) {
                                        FacultyAvatarStack(facultyNames = res.subject.facultyList, size = 28.dp, borderColor = cardBg)
                                    }
                                }
                            }

                            Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                                Text(
                                    text = res.displayShort,
                                    style = AppleType.Headline.copy(color = pal.label),
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis
                                )
                                Text(
                                    text = "${TimeEngine.formatTimeShort(sl.start, prefs.is24Hour)} – ${TimeEngine.formatTimeShort(sl.end, prefs.is24Hour)}",
                                    style = AppleType.Footnote.copy(color = pal.secondaryLabel),
                                    maxLines = 1
                                )
                            }

                            // Listen Now Play + Capsule Progress + Duration Row
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                Icon(Icons.Outlined.PlayArrow, contentDescription = null, tint = pal.label, modifier = Modifier.size(16.dp))
                                Box(modifier = Modifier.weight(1f).height(4.dp).clip(CircleShape).background(pal.separator)) {
                                    Box(modifier = Modifier.fillMaxWidth(0.35f).height(4.dp).clip(CircleShape).background(pal.label))
                                }
                                Text("${dur}m", style = AppleType.Caption.copy(color = pal.secondaryLabel))
                            }
                        }
                    }
                }
            }
        }

        // 4. Apple Music Tracklist Schedule
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = if (displayDay == status.defaultDay) status.scheduleHeading else TimetableData.dayNames[displayDay],
                    style = AppleType.Title2.copy(color = pal.label)
                )
                Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    TimetableData.weekdays.forEach { d ->
                        val active = d == displayDay
                        val bg by animateColorAsState(if (active) pal.label else pal.surface, label = "dayPill")
                        Box(
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(bg)
                                .clickable { onSelectDay(d) }
                                .padding(horizontal = 9.dp, vertical = 5.dp)
                        ) {
                            Text(
                                text = TimetableData.dayNames[d].take(3),
                                fontSize = 11.5.sp,
                                fontWeight = FontWeight.SemiBold,
                                color = if (active) pal.bg else pal.secondaryLabel
                            )
                        }
                    }
                }
            }

            AppleSurfaceCard(backgroundColor = pal.surface) {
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
                            .padding(vertical = if (isBreak) 5.dp else if (prefs.compactRows) 6.dp else 10.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        Column(modifier = Modifier.width(46.dp)) {
                            Text(
                                text = TimeEngine.formatTimeShort(sl.start, prefs.is24Hour),
                                style = AppleType.Footnote.copy(
                                    color = if (isPast && !isBreak) pal.tertiaryLabel else pal.label,
                                    fontWeight = FontWeight.SemiBold
                                )
                            )
                            Text(
                                text = TimeEngine.formatTimeShort(sl.end, prefs.is24Hour),
                                style = AppleType.Caption.copy(color = pal.tertiaryLabel)
                            )
                        }

                        Box(
                            modifier = Modifier
                                .size(if (isBreak) 26.dp else 36.dp)
                                .clip(RoundedCornerShape(10.dp))
                                .background(res.subject.color.copy(alpha = if (isBreak) 0.14f else 0.18f)),
                            contentAlignment = Alignment.Center
                        ) {
                            if (isLive && !isBreak) {
                                AppleEqualizerBars(color = res.subject.color)
                            } else {
                                Icon(
                                    imageVector = slotIcon(sl, res.subject.type),
                                    contentDescription = null,
                                    tint = res.subject.color,
                                    modifier = Modifier.size(17.dp)
                                )
                            }
                        }

                        Column(modifier = Modifier.weight(1f)) {
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                Text(
                                    text = res.displayName,
                                    style = if (isBreak) AppleType.Footnote.copy(color = pal.secondaryLabel)
                                    else AppleType.Body.copy(
                                        fontWeight = FontWeight.SemiBold,
                                        color = if (isPast) pal.tertiaryLabel else pal.label
                                    ),
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis,
                                    modifier = Modifier.weight(1f, fill = false)
                                )
                                if (hasNote) {
                                    Box(modifier = Modifier.size(6.dp).clip(CircleShape).background(AppleColors.Orange))
                                }
                            }
                            if (!isBreak && res.subject.faculty.isNotEmpty()) {
                                Text(
                                    text = if (res.subject.type == SlotType.LAB) "Practical · Tap for faculty" else res.subject.faculty,
                                    style = AppleType.Caption.copy(color = pal.tertiaryLabel),
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis
                                )
                            }
                        }

                        if (!isBreak) {
                            if (prefs.showAvatars) {
                                FacultyAvatarStack(facultyNames = res.subject.facultyList, size = 24.dp, borderColor = pal.surface)
                            }
                            Icon(Icons.Outlined.ChevronRight, contentDescription = null, tint = pal.tertiaryLabel, modifier = Modifier.size(16.dp))
                        }
                    }
                    if (idx < slots.lastIndex) {
                        HorizontalDivider(color = pal.separator)
                    }
                }
            }
        }
    }
}

@Composable
private fun SectionChevronHeader(
    title: String,
    subtitle: String,
    onClick: () -> Unit
) {
    val pal = LocalApplePalette.current
    Column(modifier = Modifier.clickable(onClick = onClick)) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(3.dp)) {
            Text(title, style = AppleType.Title2.copy(color = pal.label))
            Icon(Icons.Outlined.ChevronRight, contentDescription = null, tint = pal.tertiaryLabel, modifier = Modifier.size(20.dp))
        }
        Text(subtitle, style = AppleType.Subheadline.copy(color = pal.secondaryLabel))
    }
}

@Composable
private fun MinimalGlanceTile(
    title: String,
    subtitle: String,
    icon: ImageVector,
    accent: Color
) {
    val pal = LocalApplePalette.current
    Column(
        modifier = Modifier
            .width(122.dp)
            .height(98.dp)
            .clip(RoundedCornerShape(20.dp))
            .background(pal.surface)
            .padding(12.dp),
        verticalArrangement = Arrangement.SpaceBetween
    ) {
        Icon(icon, contentDescription = null, tint = accent, modifier = Modifier.size(20.dp))
        Column {
            Text(title, style = AppleType.Headline.copy(color = pal.label, fontSize = 15.sp), maxLines = 1, overflow = TextOverflow.Ellipsis)
            Text(subtitle, style = AppleType.Caption.copy(color = pal.tertiaryLabel), maxLines = 1)
        }
    }
}
