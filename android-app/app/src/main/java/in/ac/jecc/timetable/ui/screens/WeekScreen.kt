package `in`.ac.jecc.timetable.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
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
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import `in`.ac.jecc.timetable.logic.TimeEngine
import `in`.ac.jecc.timetable.model.PeriodSlot
import `in`.ac.jecc.timetable.model.SlotType
import `in`.ac.jecc.timetable.model.TimetableData
import `in`.ac.jecc.timetable.model.UserPrefs
import `in`.ac.jecc.timetable.ui.glass.AppleSurfaceCard
import `in`.ac.jecc.timetable.ui.glass.appleElasticTap
import `in`.ac.jecc.timetable.ui.theme.AppleColors
import `in`.ac.jecc.timetable.ui.theme.AppleType
import `in`.ac.jecc.timetable.ui.theme.LocalApplePalette
import java.util.Calendar

private enum class WeekFilter(val label: String) {
    ALL("All"), THEORY("Theory"), LAB("Labs"), ACTIVITY("Activities")
}

@Composable
fun WeekScreen(
    now: Calendar,
    prefs: UserPrefs,
    onOpenSlot: (Int, PeriodSlot) -> Unit
) {
    val pal = LocalApplePalette.current
    var filter by remember { mutableStateOf(WeekFilter.ALL) }
    val curDay = now.get(Calendar.DAY_OF_WEEK) - 1
    val curMin = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)

    val monThuHeaders = listOf(
        "09:00" to "09:50", "09:50" to "10:40", "10:50" to "11:40", "11:40" to "12:30",
        "12:30" to "13:20", "13:20" to "14:10", "14:20" to "15:10", "15:10" to "16:00"
    )
    val friHeaders = listOf(
        "09:00" to "09:50", "09:50" to "10:40", "10:50" to "11:40", "11:40" to "12:30",
        "12:30" to "13:50", "13:50" to "14:30", "14:40" to "15:20", "15:20" to "16:00"
    )

    Column(
        modifier = Modifier
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 18.dp)
            .padding(top = 4.dp, bottom = 182.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        Text("Week", style = AppleType.LargeTitle.copy(color = pal.label))

        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            WeekFilter.entries.forEach { f ->
                val active = f == filter
                Box(
                    modifier = Modifier
                        .clip(CircleShape)
                        .background(if (active) pal.label else pal.surface)
                        .clickable { filter = f }
                        .padding(horizontal = 14.dp, vertical = 7.dp)
                ) {
                    Text(
                        text = f.label,
                        fontSize = 12.5.sp,
                        fontWeight = FontWeight.SemiBold,
                        color = if (active) pal.bg else pal.secondaryLabel
                    )
                }
            }
        }

        // Horizontal Mon–Thu Matrix
        AppleSurfaceCard {
            Text("MONDAY – THURSDAY · SWIPE →", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
            Spacer(Modifier.height(10.dp))
            Row(modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.width(54.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Box(modifier = Modifier.height(26.dp), contentAlignment = Alignment.CenterStart) {
                        Text("Day", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
                    }
                    listOf(1, 2, 3, 4).forEach { d ->
                        Box(modifier = Modifier.height(62.dp).fillMaxWidth(), contentAlignment = Alignment.CenterStart) {
                            Text(
                                text = TimetableData.dayNames[d].take(3),
                                style = AppleType.Headline.copy(color = if (d == curDay) pal.accentGreen else pal.label)
                            )
                        }
                    }
                }

                Column(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                        monThuHeaders.forEach { (s, e) ->
                            Box(modifier = Modifier.width(106.dp).height(26.dp), contentAlignment = Alignment.CenterStart) {
                                Text(
                                    "${TimeEngine.formatTimeShort(s, prefs.is24Hour)}–${TimeEngine.formatTimeShort(e, prefs.is24Hour)}",
                                    style = AppleType.Caption.copy(color = pal.tertiaryLabel)
                                )
                            }
                        }
                    }
                    listOf(1, 2, 3, 4).forEach { d ->
                        HorizontalDayRow(d, curDay, curMin, prefs, filter, onOpenSlot)
                    }
                }
            }
        }

        // Horizontal Friday Row (shifted PM timings)
        AppleSurfaceCard {
            Text("FRIDAY · SHIFTED AFTERNOON TIMINGS (80M LUNCH)", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
            Spacer(Modifier.height(10.dp))
            Row(modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.width(54.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Box(modifier = Modifier.height(26.dp), contentAlignment = Alignment.CenterStart) {
                        Text("Day", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
                    }
                    Box(modifier = Modifier.height(62.dp), contentAlignment = Alignment.CenterStart) {
                        Text(
                            text = "Fri",
                            style = AppleType.Headline.copy(color = if (curDay == 5) pal.accentGreen else pal.label)
                        )
                    }
                }
                Column(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                        friHeaders.forEach { (s, e) ->
                            Box(modifier = Modifier.width(106.dp).height(26.dp), contentAlignment = Alignment.CenterStart) {
                                Text(
                                    "${TimeEngine.formatTimeShort(s, prefs.is24Hour)}–${TimeEngine.formatTimeShort(e, prefs.is24Hour)}",
                                    style = AppleType.Caption.copy(color = pal.tertiaryLabel)
                                )
                            }
                        }
                    }
                    HorizontalDayRow(5, curDay, curMin, prefs, filter, onOpenSlot)
                }
            }
        }
    }
}

@Composable
private fun HorizontalDayRow(
    day: Int,
    curDay: Int,
    curMin: Int,
    prefs: UserPrefs,
    filter: WeekFilter,
    onOpenSlot: (Int, PeriodSlot) -> Unit
) {
    val pal = LocalApplePalette.current
    val slots = TimetableData.schedule.getValue(day).filter { it.ref != "BREAK" }
    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        slots.forEach { sl ->
            val res = TimetableData.resolve(sl, prefs)
            val dur = TimeEngine.toMin(sl.end) - TimeEngine.toMin(sl.start)
            val cols = if ((sl.ref == "COMBOLAB" || sl.ref == "SKILL") && dur > 100) 3 else 1
            val cellWidth = (106 * cols + 6 * (cols - 1)).dp
            val isLunch = sl.ref == "LUNCH"
            val isLive = day == curDay && curMin in TimeEngine.toMin(sl.start) until TimeEngine.toMin(sl.end)
            val matches = when (filter) {
                WeekFilter.ALL -> true
                WeekFilter.THEORY -> !isLunch && res.subject.type == SlotType.THEORY
                WeekFilter.LAB -> !isLunch && res.subject.type == SlotType.LAB
                WeekFilter.ACTIVITY -> !isLunch && (res.subject.type == SlotType.ACTIVITY || res.subject.type == SlotType.FREE)
            }

            Box(
                modifier = Modifier
                    .width(cellWidth)
                    .height(62.dp)
                    .alpha(if (matches) 1f else 0.2f)
                    .clip(RoundedCornerShape(14.dp))
                    .background(
                        when {
                            isLive -> res.subject.color.copy(alpha = 0.2f)
                            isLunch -> pal.bg.copy(alpha = 0.45f)
                            else -> pal.bg
                        }
                    )
                    .then(if (isLive) Modifier.border(1.2.dp, res.subject.color, RoundedCornerShape(14.dp)) else Modifier)
                    .then(if (!isLunch) Modifier.appleElasticTap { onOpenSlot(day, sl) } else Modifier)
                    .padding(horizontal = 10.dp, vertical = 8.dp),
                contentAlignment = if (isLunch) Alignment.Center else Alignment.CenterStart
            ) {
                if (isLunch) {
                    Text(
                        text = if (day == 5) "Lunch · 80m" else "Lunch",
                        style = AppleType.Caption.copy(color = if (isLive) AppleColors.Orange else pal.tertiaryLabel)
                    )
                } else {
                    Column {
                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                            Box(modifier = Modifier.size(7.dp).clip(CircleShape).background(res.subject.color))
                            Text(
                                text = res.displayShort,
                                style = AppleType.Footnote.copy(color = pal.label, fontWeight = FontWeight.SemiBold),
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis
                            )
                        }
                        Spacer(Modifier.height(2.dp))
                        Text(
                            text = if (isLive) "● LIVE" else if (cols > 1) "${TimeEngine.formatTimeShort(sl.start, prefs.is24Hour)}–${TimeEngine.formatTimeShort(sl.end, prefs.is24Hour)}" else res.subject.code,
                            style = AppleType.Caption.copy(color = if (isLive) res.subject.color else pal.tertiaryLabel),
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis
                        )
                    }
                }
            }
        }
    }
}
