package `in`.ac.jecc.timetable

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.AutoStories
import androidx.compose.material.icons.outlined.CalendarMonth
import androidx.compose.material.icons.outlined.Schedule
import androidx.compose.material.icons.outlined.Settings
import androidx.compose.material.icons.rounded.Tune
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import dev.chrisbanes.haze.HazeState
import dev.chrisbanes.haze.haze
import `in`.ac.jecc.timetable.logic.TimeEngine
import `in`.ac.jecc.timetable.model.PeriodSlot
import `in`.ac.jecc.timetable.model.PrefsStore
import `in`.ac.jecc.timetable.model.TimetableData
import `in`.ac.jecc.timetable.model.UserPrefs
import `in`.ac.jecc.timetable.ui.glass.ClearGlassMiniBar
import `in`.ac.jecc.timetable.ui.glass.ClearGlassPill
import `in`.ac.jecc.timetable.ui.glass.ClearLiquidGlassDock
import `in`.ac.jecc.timetable.ui.glass.GlassTabItem
import `in`.ac.jecc.timetable.ui.screens.SettingsScreen
import `in`.ac.jecc.timetable.ui.screens.SettingsSheet
import `in`.ac.jecc.timetable.ui.screens.SimPreset
import `in`.ac.jecc.timetable.ui.screens.SlotDetailSheet
import `in`.ac.jecc.timetable.ui.screens.SubjectsScreen
import `in`.ac.jecc.timetable.ui.screens.TodayScreen
import `in`.ac.jecc.timetable.ui.screens.WeekScreen
import `in`.ac.jecc.timetable.ui.theme.AppleLiquidGlassTheme
import `in`.ac.jecc.timetable.ui.theme.AppleType
import `in`.ac.jecc.timetable.ui.theme.LocalApplePalette
import kotlinx.coroutines.delay
import java.util.Calendar

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.auto(android.graphics.Color.TRANSPARENT, android.graphics.Color.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.auto(android.graphics.Color.TRANSPARENT, android.graphics.Color.TRANSPARENT)
        )
        val prefsStore = PrefsStore(this)

        setContent {
            var prefs by remember { mutableStateOf(prefsStore.load()) }
            AppleLiquidGlassTheme(isDark = prefs.isDark) {
                TimetableApp(prefs = prefs, prefsStore = prefsStore, onUpdatePrefs = {
                    prefs = it
                    prefsStore.save(it)
                })
            }
        }
    }
}

@Composable
fun TimetableApp(
    prefs: UserPrefs,
    prefsStore: PrefsStore,
    onUpdatePrefs: (UserPrefs) -> Unit
) {
    val pal = LocalApplePalette.current
    var now by remember { mutableStateOf(Calendar.getInstance()) }
    var currentTab by remember { mutableStateOf("today") }
    var selectedDay by remember { mutableStateOf<Int?>(null) }
    var inspectedSlot by remember { mutableStateOf<Pair<Int, PeriodSlot>?>(null) }
    var showSettings by remember { mutableStateOf(false) }
    var noteTick by remember { mutableIntStateOf(0) }
    var simPreset by remember { mutableStateOf<SimPreset?>(null) }

    LaunchedEffect(simPreset) {
        while (true) {
            val cal = Calendar.getInstance()
            simPreset?.let { p ->
                p.day0to6?.let { targetDay ->
                    val targetDow = targetDay + 1
                    cal.add(Calendar.DAY_OF_YEAR, targetDow - cal.get(Calendar.DAY_OF_WEEK))
                    cal.set(Calendar.HOUR_OF_DAY, p.hour)
                    cal.set(Calendar.MINUTE, p.min)
                }
            }
            now = cal
            delay(1000L)
        }
    }

    val status = remember(now.get(Calendar.DAY_OF_WEEK), now.get(Calendar.HOUR_OF_DAY), now.get(Calendar.MINUTE), now.get(Calendar.SECOND), prefs) {
        TimeEngine.compute(now, prefs)
    }

    val topTint by animateColorAsState(
        targetValue = status.mood.accent.copy(alpha = if (pal.isDark) 0.14f else 0.08f),
        animationSpec = tween(if (prefs.reduceMotion) 0 else 1000),
        label = "topTint"
    )

    val tabs = remember {
        listOf(
            GlassTabItem("today", "Today", Icons.Outlined.Schedule),
            GlassTabItem("week", "Week", Icons.Outlined.CalendarMonth),
            GlassTabItem("subjects", "Subjects", Icons.Outlined.AutoStories),
            GlassTabItem("settings", "Settings", Icons.Outlined.Settings)
        )
    }

    // Haze live backdrop blur capturer for Clear Liquid Glass
    val backdrop = remember { HazeState() }

    Box(modifier = Modifier.fillMaxSize().background(pal.bg)) {
        // 1. Captured Content Layer (blurred & refracted behind floating Clear Liquid Glass controls!)
        Box(
            modifier = Modifier
                .fillMaxSize()
                .haze(state = backdrop)
                .background(pal.bg)
        ) {
            // Soft sky / mood wash at the top (matching Apple Visited Places & Listen Now)
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(260.dp)
                    .background(Brush.verticalGradient(listOf(topTint, Color.Transparent)))
            )

            Column(modifier = Modifier.fillMaxSize()) {
                // Top Bar with Clear Glass Clock Pill
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .statusBarsPadding()
                        .padding(horizontal = 18.dp, vertical = 10.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "CSE · Cyber Security",
                        style = AppleType.Footnote.copy(color = pal.secondaryLabel, fontWeight = FontWeight.SemiBold)
                    )
                    val dayShort = TimetableData.dayNames[now.get(Calendar.DAY_OF_WEEK) - 1].take(3)
                    val hhmm = "%02d:%02d".format(now.get(Calendar.HOUR_OF_DAY), now.get(Calendar.MINUTE))
                    ClearGlassPill(backdrop = null, onClick = { currentTab = "settings" }) {
                        Box(modifier = Modifier.size(6.dp).clip(CircleShape).background(if (simPreset != null) Color(0xFFFF9500) else status.mood.accent))
                        Text(
                            text = if (simPreset != null) "DEMO · ${simPreset!!.label}" else "$dayShort ${TimeEngine.formatTime(hhmm, prefs.is24Hour)}",
                            fontSize = 12.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = pal.label
                        )
                    }
                }

                Box(modifier = Modifier.weight(1f)) {
                    AnimatedContent(
                        targetState = currentTab,
                        transitionSpec = {
                            if (prefs.reduceMotion) fadeIn(tween(0)) togetherWith fadeOut(tween(0))
                            else (fadeIn(tween(240)) + slideInVertically(tween(260)) { it / 24 }) togetherWith
                                (fadeOut(tween(160)) + slideOutVertically(tween(160)) { -it / 30 })
                        },
                        label = "tabContent"
                    ) { tab ->
                        when (tab) {
                            "today" -> TodayScreen(
                                now = now,
                                status = status,
                                prefs = prefs,
                                prefsStore = prefsStore,
                                selectedDay = selectedDay,
                                onSelectDay = { selectedDay = it },
                                onOpenSlot = { d, s -> inspectedSlot = d to s },
                                onOpenWeek = { currentTab = "week" }
                            )
                            "week" -> WeekScreen(
                                now = now,
                                prefs = prefs,
                                onOpenSlot = { d, s -> inspectedSlot = d to s }
                            )
                            "subjects" -> SubjectsScreen(
                                prefs = prefs,
                                onOpenSettings = { currentTab = "settings" }
                            )
                            "settings" -> SettingsScreen(
                                prefs = prefs,
                                prefsStore = prefsStore,
                                simPresetLabel = simPreset?.label,
                                onUpdatePrefs = onUpdatePrefs,
                                onSelectSim = { p ->
                                    simPreset = if (p.day0to6 == null) null else p
                                    selectedDay = null
                                    currentTab = "today"
                                },
                                onNotesCleared = { noteTick++ }
                            )
                        }
                    }
                }
            }
        }

        // 2. Floating Clear Liquid Glass Mini-Bar + Dock (live refracting content underneath!)
        Column(
            modifier = Modifier
                .align(Alignment.BottomCenter)
                .navigationBarsPadding(),
            verticalArrangement = Arrangement.spacedBy(2.dp)
        ) {
            val miniTarget = status.liveSlot?.let { (now.get(Calendar.DAY_OF_WEEK) - 1) to it } ?: status.nextSlot
            val miniTitle = when {
                status.liveSlot != null -> TimetableData.resolve(status.liveSlot, prefs).displayName
                status.hideNextDetails -> status.title
                miniTarget != null -> TimetableData.resolve(miniTarget.second, prefs).displayName
                else -> status.title
            }
            val miniSub = when {
                status.liveSlot != null -> status.progress?.mid ?: status.badge
                status.hideNextDetails -> status.subtitle
                miniTarget != null -> "${TimetableData.dayNames[miniTarget.first].take(3)} · ${TimeEngine.formatTime(miniTarget.second.start, prefs.is24Hour)}"
                else -> status.badge
            }
            val miniBadge = if (status.liveSlot != null) status.badge else TimeEngine.formatCountdown(status.countdownSec, prefs.showSeconds)

            ClearGlassMiniBar(
                backdrop = backdrop,
                title = miniTitle,
                subtitle = miniSub,
                accent = status.mood.accent,
                progressPct = status.progress?.pct,
                badgeText = miniBadge,
                onClick = miniTarget?.let { { inspectedSlot = it } }
            )

            ClearLiquidGlassDock(
                backdrop = backdrop,
                tabs = tabs,
                selectedId = currentTab,
                onSelect = { currentTab = it },
                actionIcon = Icons.Rounded.Tune,
                onActionClick = { showSettings = true }
            )
        }
    }

    inspectedSlot?.let { (d, s) ->
        SlotDetailSheet(
            day = d,
            slot = s,
            prefs = prefs,
            prefsStore = prefsStore,
            onDismiss = { inspectedSlot = null },
            onNoteSaved = { noteTick++ }
        )
    }

    if (showSettings) {
        SettingsSheet(
            prefs = prefs,
            onUpdatePrefs = onUpdatePrefs,
            onDismiss = { showSettings = false }
        )
    }
}
