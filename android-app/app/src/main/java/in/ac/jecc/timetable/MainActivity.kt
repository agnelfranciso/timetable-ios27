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
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Icon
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
import `in`.ac.jecc.timetable.logic.TimeEngine
import `in`.ac.jecc.timetable.model.PeriodSlot
import `in`.ac.jecc.timetable.model.PrefsStore
import `in`.ac.jecc.timetable.model.TimetableData
import `in`.ac.jecc.timetable.ui.glass.GlassTabItem
import `in`.ac.jecc.timetable.ui.glass.LiquidGlassMiniBar
import `in`.ac.jecc.timetable.ui.glass.LiquidGlassPill
import `in`.ac.jecc.timetable.ui.glass.LiquidGlassTabBar
import `in`.ac.jecc.timetable.ui.screens.SettingsSheet
import `in`.ac.jecc.timetable.ui.screens.SlotDetailSheet
import `in`.ac.jecc.timetable.ui.screens.SubjectsScreen
import `in`.ac.jecc.timetable.ui.screens.TodayScreen
import `in`.ac.jecc.timetable.ui.screens.WeekScreen
import `in`.ac.jecc.timetable.ui.theme.AppleColors
import `in`.ac.jecc.timetable.ui.theme.AppleLiquidGlassTheme
import `in`.ac.jecc.timetable.ui.theme.AppleType
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.AutoStories
import androidx.compose.material.icons.rounded.CalendarMonth
import androidx.compose.material.icons.rounded.Schedule
import androidx.compose.material.icons.rounded.Tune
import kotlinx.coroutines.delay
import java.util.Calendar

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.dark(android.graphics.Color.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.dark(android.graphics.Color.TRANSPARENT)
        )
        val prefsStore = PrefsStore(this)

        setContent {
            AppleLiquidGlassTheme {
                TimetableApp(prefsStore)
            }
        }
    }
}

@Composable
fun TimetableApp(prefsStore: PrefsStore) {
    var prefs by remember { mutableStateOf(prefsStore.load()) }
    var now by remember { mutableStateOf(Calendar.getInstance()) }
    var currentTab by remember { mutableStateOf("today") }
    var selectedDay by remember { mutableStateOf<Int?>(null) }
    var inspectedSlot by remember { mutableStateOf<Pair<Int, PeriodSlot>?>(null) }
    var showSettings by remember { mutableStateOf(false) }
    var noteTick by remember { mutableIntStateOf(0) }

    LaunchedEffect(Unit) {
        while (true) {
            now = Calendar.getInstance()
            delay(1000L)
        }
    }

    val status = remember(now.get(Calendar.DAY_OF_WEEK), now.get(Calendar.HOUR_OF_DAY), now.get(Calendar.MINUTE), now.get(Calendar.SECOND), prefs) {
        TimeEngine.compute(now, prefs)
    }

    val ambientGlow by animateColorAsState(
        targetValue = status.mood.accent.copy(alpha = 0.22f),
        animationSpec = tween(1200),
        label = "ambientGlow"
    )

    val tabs = remember {
        listOf(
            GlassTabItem("today", "Today", Icons.Rounded.Schedule),
            GlassTabItem("week", "Week", Icons.Rounded.CalendarMonth),
            GlassTabItem("subjects", "Subjects", Icons.Rounded.AutoStories)
        )
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(AppleColors.Background)
    ) {
        // Apple iOS 26 Ambient Mood Aura
        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(
                    Brush.radialGradient(
                        colors = listOf(ambientGlow, Color.Transparent),
                        radius = 950f
                    )
                )
        )

        Column(modifier = Modifier.fillMaxSize()) {
            // Flush Edge-to-Edge Apple Liquid Glass Top Bar
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(
                        Brush.verticalGradient(
                            listOf(Color(0xF5000000), Color(0xCC000000), Color.Transparent)
                        )
                    )
                    .statusBarsPadding()
                    .padding(horizontal = 18.dp, vertical = 10.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column {
                    Text("Timetable", style = AppleType.Headline)
                    Text("CSE · Cyber Security", style = AppleType.Caption)
                }

                Row(
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    val dayShort = TimetableData.dayNames[now.get(Calendar.DAY_OF_WEEK) - 1].take(3)
                    val hhmm = "%02d:%02d".format(now.get(Calendar.HOUR_OF_DAY), now.get(Calendar.MINUTE))
                    LiquidGlassPill {
                        Box(
                            modifier = Modifier
                                .size(6.dp)
                                .clip(CircleShape)
                                .background(status.mood.accent)
                        )
                        Text(
                            text = "$dayShort ${TimeEngine.formatTime(hhmm, prefs.is24Hour)}",
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Medium,
                            color = AppleColors.SecondaryLabel
                        )
                    }

                    LiquidGlassPill(onClick = { showSettings = true }) {
                        Icon(
                            imageVector = Icons.Rounded.Tune,
                            contentDescription = "Settings",
                            tint = Color.White,
                            modifier = Modifier.size(16.dp)
                        )
                    }
                }
            }

            // Animated Screen Switcher
            Box(modifier = Modifier.weight(1f)) {
                AnimatedContent(
                    targetState = currentTab,
                    transitionSpec = { fadeIn(tween(220)) togetherWith fadeOut(tween(180)) },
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
                            onOpenSettings = { showSettings = true }
                        )
                    }
                }
            }
        }

        // Floating Apple Music iOS 26 Now Playing Mini-Bar + Liquid Glass Bottom Tab Dock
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
            val miniBadge = if (status.liveSlot != null) status.badge else TimeEngine.formatCountdown(status.countdownSec)

            LiquidGlassMiniBar(
                title = miniTitle,
                subtitle = miniSub,
                accent = status.mood.accent,
                progressPct = status.progress?.pct,
                badgeText = miniBadge,
                onClick = miniTarget?.let { { inspectedSlot = it } }
            )

            LiquidGlassTabBar(
                tabs = tabs,
                selectedId = currentTab,
                onSelect = { currentTab = it }
            )
        }
    }

    // Slot Detail Sheet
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

    // Apple Settings Sheet
    if (showSettings) {
        SettingsSheet(
            prefs = prefs,
            onUpdatePrefs = {
                prefs = it
                prefsStore.save(it)
            },
            onDismiss = { showSettings = false }
        )
    }
}
