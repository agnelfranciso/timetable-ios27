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
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import `in`.ac.jecc.timetable.logic.TimeEngine
import `in`.ac.jecc.timetable.model.LabChoice
import `in`.ac.jecc.timetable.model.PeElective
import `in`.ac.jecc.timetable.model.PeriodSlot
import `in`.ac.jecc.timetable.model.PrefsStore
import `in`.ac.jecc.timetable.model.TimetableData
import `in`.ac.jecc.timetable.model.UserPrefs
import `in`.ac.jecc.timetable.ui.components.FacultyAvatarStack
import `in`.ac.jecc.timetable.ui.glass.AppleSwitch
import `in`.ac.jecc.timetable.ui.glass.LiquidGlassCard
import `in`.ac.jecc.timetable.ui.theme.AppleColors
import `in`.ac.jecc.timetable.ui.theme.AppleType
import io.github.alexzhirkevich.cupertino.icons.CupertinoIcons
import io.github.alexzhirkevich.cupertino.icons.outlined.Checkmark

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
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
    val res = TimetableData.resolve(slot, prefs)
    val dur = TimeEngine.toMin(slot.end) - TimeEngine.toMin(slot.start)
    var noteText by remember(day, slot.start) { mutableStateOf(prefsStore.getNote(day, slot.start)) }

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = Color(0xFF141418),
        contentColor = AppleColors.Label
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
            Text(res.displayName, style = AppleType.Title1)
            Text("${res.subject.code} · NBA ${res.subject.nba}", style = AppleType.Footnote, color = AppleColors.TertiaryLabel)

            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                DetailTile("DAY", TimetableData.dayNames[day], Modifier.weight(1f))
                DetailTile(
                    "TIME",
                    "${TimeEngine.formatTimeShort(slot.start, prefs.is24Hour)} – ${TimeEngine.formatTimeShort(slot.end, prefs.is24Hour)}",
                    Modifier.weight(1f)
                )
            }
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                DetailTile("DURATION", "$dur min", Modifier.weight(1f))
                DetailTile("CREDITS", if (res.subject.credits > 0) "${res.subject.credits} Credits" else "Activity", Modifier.weight(1f))
            }

            LiquidGlassCard {
                Text("FACULTY", style = AppleType.Caption)
                Spacer(Modifier.height(8.dp))
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    FacultyAvatarStack(facultyNames = res.subject.facultyList, size = 34.dp)
                    Text(res.subject.faculty.ifEmpty { "—" }, style = AppleType.Body)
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
                    Text(res.note, style = AppleType.Footnote.copy(color = Color(0xFFFDE68A)))
                }
            }

            Text("PERSONAL NOTE", style = AppleType.Caption)
            OutlinedTextField(
                value = noteText,
                onValueChange = { noteText = it },
                placeholder = { Text("Room number, quiz date, lab reminder…") },
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(16.dp),
                colors = OutlinedTextFieldDefaults.colors(
                    focusedBorderColor = AppleColors.Blue,
                    unfocusedBorderColor = AppleColors.Separator,
                    focusedTextColor = Color.White,
                    unfocusedTextColor = Color.White
                )
            )
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(16.dp))
                    .background(AppleColors.Blue)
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
    Column(
        modifier = modifier
            .clip(RoundedCornerShape(16.dp))
            .background(Color(0x14FFFFFF))
            .padding(12.dp)
    ) {
        Text(label, style = AppleType.Caption)
        Spacer(Modifier.height(3.dp))
        Text(value, style = AppleType.Headline)
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SettingsSheet(
    prefs: UserPrefs,
    onUpdatePrefs: (UserPrefs) -> Unit,
    onDismiss: () -> Unit
) {
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = Color(0xFF141418),
        contentColor = AppleColors.Label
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
            Text("Settings", style = AppleType.Title1)

            // 12/24h Clock Toggle (iOS Inset Grouped)
            Text("CLOCK FORMAT", style = AppleType.Caption)
            LiquidGlassCard {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text("24-Hour Time", style = AppleType.Headline)
                        Text(if (prefs.is24Hour) "09:00 / 14:30" else "9:00 AM / 2:30 PM", style = AppleType.Caption)
                    }
                    AppleSwitch(
                        checked = prefs.is24Hour,
                        onCheckedChange = { onUpdatePrefs(prefs.copy(is24Hour = it)) }
                    )
                }
            }

            // PE-1 Elective Selector
            Text("PE-1 ELECTIVE", style = AppleType.Caption)
            LiquidGlassCard {
                PeElective.entries.forEachIndexed { idx, opt ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { onUpdatePrefs(prefs.copy(pe = opt)) }
                            .padding(vertical = 10.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(opt.label, style = AppleType.Body)
                        if (prefs.pe == opt) {
                            Icon(CupertinoIcons.Outlined.Checkmark, contentDescription = null, tint = AppleColors.Blue, modifier = Modifier.size(18.dp))
                        }
                    }
                    if (idx < PeElective.entries.lastIndex) HorizontalDivider(color = Color(0x16FFFFFF))
                }
            }

            // Monday Lab Selector
            Text("MONDAY LAB BATCH", style = AppleType.Caption)
            LiquidGlassCard {
                LabChoice.entries.forEachIndexed { idx, opt ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { onUpdatePrefs(prefs.copy(monLab = opt)) }
                            .padding(vertical = 10.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(opt.label, style = AppleType.Body)
                        if (prefs.monLab == opt) {
                            Icon(CupertinoIcons.Outlined.Checkmark, contentDescription = null, tint = AppleColors.Blue, modifier = Modifier.size(18.dp))
                        }
                    }
                    if (idx < LabChoice.entries.lastIndex) HorizontalDivider(color = Color(0x16FFFFFF))
                }
            }

            // Thursday Lab Selector
            Text("THURSDAY LAB BATCH", style = AppleType.Caption)
            LiquidGlassCard {
                LabChoice.entries.forEachIndexed { idx, opt ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { onUpdatePrefs(prefs.copy(thuLab = opt)) }
                            .padding(vertical = 10.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(opt.label, style = AppleType.Body)
                        if (prefs.thuLab == opt) {
                            Icon(CupertinoIcons.Outlined.Checkmark, contentDescription = null, tint = AppleColors.Blue, modifier = Modifier.size(18.dp))
                        }
                    }
                    if (idx < LabChoice.entries.lastIndex) HorizontalDivider(color = Color(0x16FFFFFF))
                }
            }
        }
    }
}
