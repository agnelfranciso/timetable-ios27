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
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import `in`.ac.jecc.timetable.model.PeriodSlot
import `in`.ac.jecc.timetable.model.TimetableData
import `in`.ac.jecc.timetable.model.UserPrefs
import `in`.ac.jecc.timetable.ui.components.FacultyAvatarStack
import `in`.ac.jecc.timetable.ui.glass.AppleSurfaceCard
import `in`.ac.jecc.timetable.ui.theme.AppleType
import `in`.ac.jecc.timetable.ui.theme.LocalApplePalette

@Composable
fun SubjectsScreen(
    prefs: UserPrefs,
    onOpenSettings: () -> Unit
) {
    val pal = LocalApplePalette.current
    Column(
        modifier = Modifier
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 18.dp)
            .padding(top = 4.dp, bottom = 182.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        Text("Subjects", style = AppleType.LargeTitle.copy(color = pal.label))

        AppleSurfaceCard {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column {
                    Text("TOTAL LISTED CREDITS", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
                    Text("24 Credits · 8 Courses", style = AppleType.Title2.copy(color = pal.label))
                }
                Text(
                    text = "Configure",
                    style = AppleType.Footnote.copy(color = pal.accentBlue, fontWeight = FontWeight.SemiBold),
                    modifier = Modifier.clickable { onOpenSettings() }.padding(6.dp)
                )
            }
            Spacer(Modifier.height(12.dp))
            Row(
                modifier = Modifier.fillMaxWidth().height(7.dp).clip(CircleShape),
                horizontalArrangement = Arrangement.spacedBy(2.dp)
            ) {
                TimetableData.catalogKeys.forEach { key ->
                    val s = TimetableData.resolve(PeriodSlot("09:00", "09:50", key), prefs).subject
                    Box(modifier = Modifier.weight(s.credits.toFloat()).height(7.dp).background(s.color))
                }
            }
        }

        TimetableData.catalogKeys.forEach { key ->
            val s = TimetableData.resolve(PeriodSlot("09:00", "09:50", key), prefs).subject
            AppleSurfaceCard {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("${s.nba} · ${s.code}", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
                    Text("${s.credits} cr", style = AppleType.Caption.copy(color = pal.label, fontWeight = FontWeight.SemiBold))
                }
                Spacer(Modifier.height(5.dp))
                Text(s.name, style = AppleType.Headline.copy(color = pal.label))
                Spacer(Modifier.height(10.dp))
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    FacultyAvatarStack(facultyNames = s.facultyList, size = 30.dp, borderColor = pal.surface)
                    Text(s.faculty, style = AppleType.Footnote.copy(color = pal.secondaryLabel))
                }
            }
        }

        Text("PROGRAM & COORDINATORS", style = AppleType.Caption.copy(color = pal.tertiaryLabel), modifier = Modifier.padding(top = 6.dp))
        AppleSurfaceCard {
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
                Row(modifier = Modifier.fillMaxWidth().padding(vertical = 8.dp), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text(k, style = AppleType.Footnote.copy(color = pal.tertiaryLabel))
                    Text(v, style = AppleType.Footnote.copy(color = pal.label))
                }
                if (i < rows.lastIndex) HorizontalDivider(color = pal.separator)
            }
        }
    }
}
