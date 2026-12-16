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
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.Check
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import `in`.ac.jecc.timetable.logic.TimeEngine
import `in`.ac.jecc.timetable.model.LabChoice
import `in`.ac.jecc.timetable.model.PeElective
import `in`.ac.jecc.timetable.model.PeriodSlot
import `in`.ac.jecc.timetable.model.PrefsStore
import `in`.ac.jecc.timetable.model.TimetableData
import `in`.ac.jecc.timetable.model.UserPrefs
import `in`.ac.jecc.timetable.ui.components.FacultyAvatarStack
import `in`.ac.jecc.timetable.ui.glass.AppleSurfaceCard
import `in`.ac.jecc.timetable.ui.glass.AppleSwitch
import `in`.ac.jecc.timetable.ui.theme.AppleColors
import `in`.ac.jecc.timetable.ui.theme.AppleType
import `in`.ac.jecc.timetable.ui.theme.LocalApplePalette

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SlotDetailSheet(
    day: Int,
    slot: PeriodSlot,
    prefs: UserPrefs,
    prefsStore: PrefsStore,
    onDismiss: () -> Unit,
    onNoteSaved: () -> Unit
) {
    val pal = LocalApplePalette.current
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val res = TimetableData.resolve(slot, prefs)
    val dur = TimeEngine.toMin(slot.end) - TimeEngine.toMin(slot.start)
    var noteText by remember(day, slot.start) { mutableStateOf(prefsStore.getNote(day, slot.start)) }

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = pal.bg,
        contentColor = pal.label
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp)
                .padding(bottom = 24.dp)
                .navigationBarsPadding(),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text(res.displayName, style = AppleType.Title1.copy(color = pal.label))
            Text("${res.subject.code} · NBA ${res.subject.nba}", style = AppleType.Footnote.copy(color = pal.tertiaryLabel))

            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                DetailTile("DAY", TimetableData.dayNames[day], Modifier.weight(1f))
                DetailTile("TIME", "${TimeEngine.formatTimeShort(slot.start, prefs.is24Hour)} – ${TimeEngine.formatTimeShort(slot.end, prefs.is24Hour)}", Modifier.weight(1f))
            }
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                DetailTile("DURATION", "$dur min", Modifier.weight(1f))
                DetailTile("CREDITS", if (res.subject.credits > 0) "${res.subject.credits} Credits" else "Activity", Modifier.weight(1f))
            }

            AppleSurfaceCard {
                Text("FACULTY", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
                Spacer(Modifier.height(8.dp))
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    FacultyAvatarStack(facultyNames = res.subject.facultyList, size = 34.dp, borderColor = pal.surface)
                    Text(res.subject.faculty.ifEmpty { "—" }, style = AppleType.Body.copy(color = pal.label))
                }
            }

            if (res.note.isNotEmpty()) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(16.dp))
                        .background(AppleColors.Orange.copy(alpha = 0.14f))
                        .padding(14.dp)
                ) {
                    Text(res.note, style = AppleType.Footnote.copy(color = if (pal.isDark) Color(0xFFFDE68A) else Color(0xFF9A5B00)))
                }
            }

            Text("PERSONAL NOTE", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
            OutlinedTextField(
                value = noteText,
                onValueChange = { noteText = it },
                placeholder = { Text("Room number, quiz date, lab reminder…") },
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(16.dp),
                colors = OutlinedTextFieldDefaults.colors(
                    focusedBorderColor = pal.accentBlue,
                    unfocusedBorderColor = pal.separator,
                    focusedTextColor = pal.label,
                    unfocusedTextColor = pal.label
                )
            )
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(16.dp))
                    .background(pal.accentBlue)
                    .clickable {
                        prefsStore.saveNote(day, slot.start, noteText)
                        onNoteSaved()
                        onDismiss()
                    }
                    .padding(vertical = 14.dp),
                contentAlignment = Alignment.Center
            ) {
                Text("Save Note", style = AppleType.Headline.copy(color = Color.White))
            }
        }
    }
}

@Composable
private fun DetailTile(label: String, value: String, modifier: Modifier = Modifier) {
    val pal = LocalApplePalette.current
    Column(
        modifier = modifier
            .clip(RoundedCornerShape(16.dp))
            .background(pal.surface)
            .padding(12.dp)
    ) {
        Text(label, style = AppleType.Caption.copy(color = pal.tertiaryLabel))
        Spacer(Modifier.height(3.dp))
        Text(value, style = AppleType.Headline.copy(color = pal.label))
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SettingsSheet(
    prefs: UserPrefs,
    onUpdatePrefs: (UserPrefs) -> Unit,
    onDismiss: () -> Unit
) {
    val pal = LocalApplePalette.current
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = pal.bg,
        contentColor = pal.label
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 20.dp)
                .padding(bottom = 28.dp)
                .navigationBarsPadding(),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            Text("Settings", style = AppleType.Title1.copy(color = pal.label))

            Text("APPEARANCE & CLOCK", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
            AppleSurfaceCard {
                Row(
                    modifier = Modifier.fillMaxWidth().padding(bottom = 10.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text("Dark Liquid Glass", style = AppleType.Headline.copy(color = pal.label))
                        Text(if (prefs.isDark) "Dark OLED" else "Clear Light (iOS 26)", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
                    }
                    AppleSwitch(checked = prefs.isDark, onCheckedChange = { onUpdatePrefs(prefs.copy(isDark = it)) })
                }
                HorizontalDivider(color = pal.separator)
                Row(
                    modifier = Modifier.fillMaxWidth().padding(top = 10.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text("24-Hour Time", style = AppleType.Headline.copy(color = pal.label))
                        Text(if (prefs.is24Hour) "09:00 / 14:30" else "9:00 AM / 2:30 PM", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
                    }
                    AppleSwitch(checked = prefs.is24Hour, onCheckedChange = { onUpdatePrefs(prefs.copy(is24Hour = it)) })
                }
            }

            Text("PE-1 ELECTIVE", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
            AppleSurfaceCard {
                PeElective.entries.forEachIndexed { idx, opt ->
                    Row(
                        modifier = Modifier.fillMaxWidth().clickable { onUpdatePrefs(prefs.copy(pe = opt)) }.padding(vertical = 10.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(opt.label, style = AppleType.Body.copy(color = pal.label))
                        if (prefs.pe == opt) Icon(Icons.Rounded.Check, contentDescription = null, tint = pal.accentBlue, modifier = Modifier.size(18.dp))
                    }
                    if (idx < PeElective.entries.lastIndex) HorizontalDivider(color = pal.separator)
                }
            }

            Text("MONDAY LAB BATCH", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
            AppleSurfaceCard {
                LabChoice.entries.forEachIndexed { idx, opt ->
                    Row(
                        modifier = Modifier.fillMaxWidth().clickable { onUpdatePrefs(prefs.copy(monLab = opt)) }.padding(vertical = 10.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(opt.label, style = AppleType.Body.copy(color = pal.label))
                        if (prefs.monLab == opt) Icon(Icons.Rounded.Check, contentDescription = null, tint = pal.accentBlue, modifier = Modifier.size(18.dp))
                    }
                    if (idx < LabChoice.entries.lastIndex) HorizontalDivider(color = pal.separator)
                }
            }

            Text("THURSDAY LAB BATCH", style = AppleType.Caption.copy(color = pal.tertiaryLabel))
            AppleSurfaceCard {
                LabChoice.entries.forEachIndexed { idx, opt ->
                    Row(
                        modifier = Modifier.fillMaxWidth().clickable { onUpdatePrefs(prefs.copy(thuLab = opt)) }.padding(vertical = 10.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(opt.label, style = AppleType.Body.copy(color = pal.label))
                        if (prefs.thuLab == opt) Icon(Icons.Rounded.Check, contentDescription = null, tint = pal.accentBlue, modifier = Modifier.size(18.dp))
                    }
                    if (idx < LabChoice.entries.lastIndex) HorizontalDivider(color = pal.separator)
                }
            }
        }
    }
}
