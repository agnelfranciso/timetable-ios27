package `in`.ac.jecc.timetable.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import `in`.ac.jecc.timetable.model.PeriodSlot
import `in`.ac.jecc.timetable.model.TimetableData
import `in`.ac.jecc.timetable.model.UserPrefs
import `in`.ac.jecc.timetable.ui.components.FacultyAvatarStack
import `in`.ac.jecc.timetable.ui.glass.LiquidGlassCard
import `in`.ac.jecc.timetable.ui.theme.AppleColors
import `in`.ac.jecc.timetable.ui.theme.AppleType

@Composable
fun SubjectsScreen(
    prefs: UserPrefs,
    onOpenSettings: () -> Unit
) {
    Column(
        modifier = Modifier
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 18.dp)
            .padding(top = 8.dp, bottom = 112.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        Text("Subjects & Faculty", style = AppleType.Title1)

        // 24-Credit Stacked Bar
        LiquidGlassCard {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column {
                    Text("TOTAL LISTED CREDITS", style = AppleType.Caption)
                    Text("24 Credits · 8 Courses", style = AppleType.Title2)
                }
                Text(
                    text = "Configure",
                    style = AppleType.Footnote.copy(color = AppleColors.Blue, fontWeight = FontWeight.SemiBold),
                    modifier = Modifier
                        .clickable { onOpenSettings() }
                        .padding(6.dp)
                )
            }
            Spacer(Modifier.height(12.dp))
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(7.dp)
                    .clip(CircleShape),
                horizontalArrangement = Arrangement.spacedBy(2.dp)
            ) {
                TimetableData.catalogKeys.forEach { key ->
                    val s = TimetableData.resolve(PeriodSlot("09:00", "09:50", key), prefs).subject
                    Box(
                        modifier = Modifier
                            .weight(s.credits.toFloat())
                            .height(7.dp)
                            .background(s.color)
                    )
                }
            }
        }

        // Course Cards with Joined Circular Faculty Avatars
        TimetableData.catalogKeys.forEach { key ->
            val s = TimetableData.resolve(PeriodSlot("09:00", "09:50", key), prefs).subject
            LiquidGlassCard {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text("${s.nba} · ${s.code}", style = AppleType.Caption)
                    Text("${s.credits} cr", style = AppleType.Caption.copy(color = AppleColors.Label))
                }
                Spacer(Modifier.height(6.dp))
                Text(s.name, style = AppleType.Headline)
                Spacer(Modifier.height(10.dp))
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    FacultyAvatarStack(facultyNames = s.facultyList, size = 30.dp)
                    Text(s.faculty, style = AppleType.Footnote)
                }
            }
        }

        // JEC Program & Coordinators (Apple Inset Grouped List)
        Text("PROGRAM & COORDINATORS", style = AppleType.Caption, modifier = Modifier.padding(top = 6.dp))
        LiquidGlassCard {
            val rows = listOf(
                "College" to "Jyothi Engineering College",
                "Department" to "B.Tech CSE – Cyber Security",
                "Semester" to "IV Semester (2025 Adm)",
                "Class Coordinators" to "Ms. Urmila M M · Ms. Geetha P V",
                "Mentoring / PTLIB" to "Ms. Urmila M M · Ms. Geetha P V",
                "Timetable Coordinator" to "Ms. Sagna L T",
                "Effective Date" to "/12/2026 (day illegible in PDF)"
            )
            rows.forEachIndexed { i, (k, v) ->
                Row(
                    modifier = Modifier.fillMaxWidth().padding(vertical = 8.dp),
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text(k, style = AppleType.Footnote, color = AppleColors.TertiaryLabel)
                    Text(v, style = AppleType.Footnote.copy(color = AppleColors.Label))
                }
                if (i < rows.lastIndex) HorizontalDivider(color = Color(0x16FFFFFF))
            }
        }
    }
}
