package `in`.ac.jecc.timetable.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Check
import androidx.compose.material.icons.outlined.DarkMode
import androidx.compose.material.icons.outlined.DeleteOutline
import androidx.compose.material.icons.outlined.DirectionsBus
import androidx.compose.material.icons.outlined.Groups
import androidx.compose.material.icons.outlined.MotionPhotosPaused
import androidx.compose.material.icons.outlined.Schedule
import androidx.compose.material.icons.outlined.Timer
import androidx.compose.material.icons.outlined.ViewAgenda
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import `in`.ac.jecc.timetable.model.LabChoice
import `in`.ac.jecc.timetable.model.PeElective
import `in`.ac.jecc.timetable.model.PrefsStore
import `in`.ac.jecc.timetable.model.UserPrefs
import `in`.ac.jecc.timetable.ui.glass.AppleSurfaceCard
import `in`.ac.jecc.timetable.ui.glass.AppleSwitch
import `in`.ac.jecc.timetable.ui.glass.appleElasticTap
import `in`.ac.jecc.timetable.ui.theme.AppleColors
import `in`.ac.jecc.timetable.ui.theme.AppleType
import `in`.ac.jecc.timetable.ui.theme.LocalApplePalette

data class SimPreset(
    val label: String,
    val sub: String,
    val day0to6: Int?,
    val hour: Int = 9,
    val min: Int = 0
)

val SIM_PRESETS = listOf(
    SimPreset("Live Clock", "System time", null),
    SimPreset("Mon 08:20", "Morning bus", 1, 8, 20),
    SimPreset("Tue 10:15", "Hard Tue · COA (R)", 2, 10, 15),
    SimPreset("Wed 14:25", "No Honor · Done!", 3, 14, 25),
    SimPreset("Thu 10:10", "Easy Thu · Lab", 4, 10, 10),
    SimPreset("Fri 12:00", "PT Hour", 5, 12, 0),
    SimPreset("Fri 13:05", "80m Long Lunch", 5, 13, 5),
    SimPreset("Tue 16:08", "Bus Wait (15m)", 2, 16, 8),
    SimPreset("Tue 16:35", "Bus Home", 2, 16, 35),
    SimPreset("Fri 17:30", "Chill Weekend", 5, 17, 30),
    SimPreset("Sun 23:20", "Bedtime → Mon", 0, 23, 20)
)

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun SettingsScreen(
    prefs: UserPrefs,
    prefsStore: PrefsStore,
    simPresetLabel: String?,
    onUpdatePrefs: (UserPrefs) -> Unit,
    onSelectSim: (SimPreset) -> Unit,
    onNotesCleared: () -> Unit
) {
    val pal = LocalApplePalette.current
    var clearedFeedback by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 18.dp)
            .padding(top = 4.dp, bottom = 182.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Text("Settings", style = AppleType.LargeTitle.copy(color = pal.label))

        // 1. CLOCK & DISPLAY
        SectionTitle("CLOCK & DISPLAY")
        AppleSurfaceCard {
            SettingSwitchRow(
                icon = Icons.Outlined.Schedule,
                iconBg = pal.accentBlue,
                title = "24-Hour Clock",
                subtitle = if (prefs.is24Hour) "09:00 · 14:30" else "9:00 AM · 2:30 PM",
                checked = prefs.is24Hour,
                onCheckedChange = { onUpdatePrefs(prefs.copy(is24Hour = it)) }
            )
            HorizontalDivider(color = pal.separator, modifier = Modifier.padding(vertical = 8.dp))
            SettingSwitchRow(
                icon = Icons.Outlined.Timer,
                iconBg = AppleColors.Indigo,
                title = "Show Countdown Seconds",
                subtitle = if (prefs.showSeconds) "HH:MM:SS" else "HH:MM",
                checked = prefs.showSeconds,
                onCheckedChange = { onUpdatePrefs(prefs.copy(showSeconds = it)) }
            )
            HorizontalDivider(color = pal.separator, modifier = Modifier.padding(vertical = 8.dp))
            SettingSwitchRow(
                icon = Icons.Outlined.DirectionsBus,
                iconBg = AppleColors.Teal,
                title = "College Bus Tracking",
                subtitle = "8:00–8:40 AM & 4:00–5:00 PM commute",
                checked = prefs.busMode,
                onCheckedChange = { onUpdatePrefs(prefs.copy(busMode = it)) }
            )
        }

        // 2. APPEARANCE & MOTION
        SectionTitle("APPEARANCE & MOTION")
        AppleSurfaceCard {
            SettingSwitchRow(
                icon = Icons.Outlined.DarkMode,
                iconBg = Color(0xFF3A3A3C),
                title = "Dark Liquid Glass",
                subtitle = if (prefs.isDark) "OLED Dark" else "Clear Light (iOS 26)",
                checked = prefs.isDark,
                onCheckedChange = { onUpdatePrefs(prefs.copy(isDark = it)) }
            )
            HorizontalDivider(color = pal.separator, modifier = Modifier.padding(vertical = 8.dp))
            SettingSwitchRow(
                icon = Icons.Outlined.Groups,
                iconBg = AppleColors.Green,
                title = "Faculty Avatars",
                subtitle = "Joined circular portrait pills",
                checked = prefs.showAvatars,
                onCheckedChange = { onUpdatePrefs(prefs.copy(showAvatars = it)) }
            )
            HorizontalDivider(color = pal.separator, modifier = Modifier.padding(vertical = 8.dp))
            SettingSwitchRow(
                icon = Icons.Outlined.ViewAgenda,
                iconBg = AppleColors.Gray,
                title = "Compact Schedule Rows",
                subtitle = "Tighter vertical density",
                checked = prefs.compactRows,
                onCheckedChange = { onUpdatePrefs(prefs.copy(compactRows = it)) }
            )
            HorizontalDivider(color = pal.separator, modifier = Modifier.padding(vertical = 8.dp))
            SettingSwitchRow(
                icon = Icons.Outlined.MotionPhotosPaused,
                iconBg = AppleColors.Orange,
                title = "Reduce Motion",
                subtitle = "Calm static transitions",
                checked = prefs.reduceMotion,
                onCheckedChange = { onUpdatePrefs(prefs.copy(reduceMotion = it)) }
            )
        }

        // 3. ACADEMIC ALLOCATION
        SectionTitle("PE-1 ELECTIVE")
        AppleSurfaceCard {
            PeElective.entries.forEachIndexed { idx, opt ->
                Row(
                    modifier = Modifier.fillMaxWidth().clickable { onUpdatePrefs(prefs.copy(pe = opt)) }.padding(vertical = 9.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(opt.label, style = AppleType.Body.copy(color = pal.label))
                    if (prefs.pe == opt) Icon(Icons.Outlined.Check, contentDescription = null, tint = pal.accentBlue, modifier = Modifier.size(18.dp))
                }
                if (idx < PeElective.entries.lastIndex) HorizontalDivider(color = pal.separator)
            }
        }

        SectionTitle("MONDAY LAB BATCH")
        AppleSurfaceCard {
            LabChoice.entries.forEachIndexed { idx, opt ->
                Row(
                    modifier = Modifier.fillMaxWidth().clickable { onUpdatePrefs(prefs.copy(monLab = opt)) }.padding(vertical = 9.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(opt.label, style = AppleType.Body.copy(color = pal.label))
                    if (prefs.monLab == opt) Icon(Icons.Outlined.Check, contentDescription = null, tint = pal.accentBlue, modifier = Modifier.size(18.dp))
                }
                if (idx < LabChoice.entries.lastIndex) HorizontalDivider(color = pal.separator)
            }
        }

        SectionTitle("THURSDAY LAB BATCH")
        AppleSurfaceCard {
            LabChoice.entries.forEachIndexed { idx, opt ->
                Row(
                    modifier = Modifier.fillMaxWidth().clickable { onUpdatePrefs(prefs.copy(thuLab = opt)) }.padding(vertical = 9.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(opt.label, style = AppleType.Body.copy(color = pal.label))
                    if (prefs.thuLab == opt) Icon(Icons.Outlined.Check, contentDescription = null, tint = pal.accentBlue, modifier = Modifier.size(18.dp))
                }
                if (idx < LabChoice.entries.lastIndex) HorizontalDivider(color = pal.separator)
            }
        }

        // 4. TEMPORARY DEMO TIME TESTER (for testing all scenarios right now)
        SectionTitle("TIME SCENARIO TESTER (DEMO)")
        AppleSurfaceCard {
            Text(
                text = if (simPresetLabel == null) "Currently using live device clock." else "Simulating: $simPresetLabel",
                style = AppleType.Footnote.copy(color = if (simPresetLabel == null) pal.secondaryLabel else pal.accentBlue)
            )
            Spacer(Modifier.height(10.dp))
            FlowRow(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                SIM_PRESETS.forEach { preset ->
                    val isSelected = (simPresetLabel == null && preset.day0to6 == null) || simPresetLabel == preset.label
                    Column(
                        modifier = Modifier
                            .clip(RoundedCornerShape(14.dp))
                            .background(if (isSelected) pal.accentBlue else pal.bg)
                            .appleElasticTap { onSelectSim(preset) }
                            .padding(horizontal = 12.dp, vertical = 8.dp)
                    ) {
                        Text(
                            text = preset.label,
                            fontSize = 12.5.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = if (isSelected) Color.White else pal.label
                        )
                        Text(
                            text = preset.sub,
                            fontSize = 10.5.sp,
                            color = if (isSelected) Color.White.copy(alpha = 0.85f) else pal.tertiaryLabel
                        )
                    }
                }
            }
        }

        // 5. STORAGE & ABOUT
        SectionTitle("DATA")
        AppleSurfaceCard {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clickable {
                        prefsStore.clearAllNotes()
                        clearedFeedback = true
                        onNotesCleared()
                    }
                    .padding(vertical = 4.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Box(
                    modifier = Modifier.size(30.dp).clip(RoundedCornerShape(8.dp)).background(AppleColors.Red),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(Icons.Outlined.DeleteOutline, contentDescription = null, tint = Color.White, modifier = Modifier.size(17.dp))
                }
                Text(
                    text = if (clearedFeedback) "All Personal Notes Cleared" else "Clear All Personal Notes",
                    style = AppleType.Body.copy(color = AppleColors.Red, fontWeight = FontWeight.Medium)
                )
            }
        }
    }
}

@Composable
private fun SectionTitle(text: String) {
    val pal = LocalApplePalette.current
    Text(
        text = text,
        style = AppleType.Caption.copy(color = pal.tertiaryLabel, letterSpacing = 0.5.sp),
        modifier = Modifier.padding(horizontal = 4.dp)
    )
}

@Composable
private fun SettingSwitchRow(
    icon: ImageVector,
    iconBg: Color,
    title: String,
    subtitle: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit
) {
    val pal = LocalApplePalette.current
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Row(
            modifier = Modifier.weight(1f).padding(end = 10.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Box(
                modifier = Modifier.size(30.dp).clip(RoundedCornerShape(8.dp)).background(iconBg),
                contentAlignment = Alignment.Center
            ) {
                Icon(icon, contentDescription = null, tint = Color.White, modifier = Modifier.size(17.dp))
            }
            Column {
                Text(title, style = AppleType.Headline.copy(color = pal.label))
                Text(subtitle, style = AppleType.Caption.copy(color = pal.tertiaryLabel))
            }
        }
        AppleSwitch(checked = checked, onCheckedChange = onCheckedChange)
    }
}
