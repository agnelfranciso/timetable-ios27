package `in`.ac.jecc.timetable.ui.glass

import android.os.Build
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.RowScope
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.kyant.backdrop.Backdrop
import com.kyant.backdrop.drawBackdrop
import com.kyant.backdrop.effects.blur
import com.kyant.backdrop.effects.lens
import com.kyant.backdrop.effects.vibrancy
import com.kyant.backdrop.highlight.Highlight
import com.kyant.backdrop.shadow.Shadow
import `in`.ac.jecc.timetable.ui.theme.AppleColors
import `in`.ac.jecc.timetable.ui.theme.LocalApplePalette
import `in`.ac.jecc.timetable.ui.theme.SFPro

/**
 * Real Apple iOS 26 / iOS 27 Clear Liquid Glass modifier powered by Kyant0/AndroidLiquidGlass (backdrop)
 * Live-refracts & blurs scrolling content behind floating controls on Android 13+, graceful blur/frost below.
 */
@Composable
fun Modifier.appleClearGlass(
    backdrop: Backdrop?,
    shape: Shape = RoundedCornerShape(24.dp),
    tint: Color = LocalApplePalette.current.glassTint
): Modifier {
    val pal = LocalApplePalette.current
    val rimBrush = Brush.linearGradient(
        if (pal.isDark) listOf(Color(0x66FFFFFF), Color(0x18FFFFFF), Color(0x38FFFFFF))
        else listOf(Color(0xE6FFFFFF), Color(0x66FFFFFF), Color(0xCCFFFFFF))
    )

    return if (backdrop != null) {
        this
            .drawBackdrop(
                backdrop = backdrop,
                shape = { shape },
                effects = {
                    vibrancy()
                    blur(18.dp.toPx())
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        lens(
                            refractionHeight = 10.dp.toPx(),
                            refractionAmount = 22.dp.toPx(),
                            chromaticAberration = true
                        )
                    }
                },
                highlight = { Highlight.Default },
                shadow = { Shadow.Default }
            )
            .background(tint, shape)
            .border(0.8.dp, rimBrush, shape)
    } else {
        this
            .clip(shape)
            .background(tint)
            .border(0.8.dp, rimBrush, shape)
    }
}

@Composable
fun Modifier.appleElasticTap(onClick: (() -> Unit)?): Modifier {
    if (onClick == null) return this
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) 0.965f else 1f,
        animationSpec = spring(dampingRatio = Spring.DampingRatioMediumBouncy, stiffness = Spring.StiffnessMedium),
        label = "elasticTap"
    )
    return this
        .graphicsLayer { scaleX = scale; scaleY = scale }
        .clickable(interactionSource = interaction, indication = null, onClick = onClick)
}

@Composable
fun AppleSurfaceCard(
    modifier: Modifier = Modifier,
    cornerRadius: Dp = 22.dp,
    backgroundColor: Color = LocalApplePalette.current.surface,
    onClick: (() -> Unit)? = null,
    content: @Composable ColumnScope.() -> Unit
) {
    val shape = RoundedCornerShape(cornerRadius)
    Column(
        modifier = modifier
            .appleElasticTap(onClick)
            .clip(shape)
            .background(backgroundColor)
            .padding(16.dp),
        content = content
    )
}

@Composable
fun ClearGlassPill(
    backdrop: Backdrop?,
    modifier: Modifier = Modifier,
    onClick: (() -> Unit)? = null,
    content: @Composable RowScope.() -> Unit
) {
    Row(
        modifier = modifier
            .appleElasticTap(onClick)
            .appleClearGlass(backdrop, CircleShape)
            .padding(horizontal = 13.dp, vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(6.dp),
        content = content
    )
}

data class GlassTabItem(
    val id: String,
    val label: String,
    val icon: ImageVector
)

/**
 * Apple iOS 26/27 Clear Liquid Glass Floating Bottom Tab Dock + Detached Circular Action Pill (exact match to screenshots)
 */
@Composable
fun ClearLiquidGlassDock(
    backdrop: Backdrop,
    tabs: List<GlassTabItem>,
    selectedId: String,
    onSelect: (String) -> Unit,
    actionIcon: ImageVector,
    onActionClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val pal = LocalApplePalette.current
    val selectedIndex = tabs.indexOfFirst { it.id == selectedId }.coerceAtLeast(0)

    Row(
        modifier = modifier
            .padding(horizontal = 16.dp, vertical = 10.dp)
            .fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(10.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        BoxWithConstraints(
            modifier = Modifier
                .weight(1f)
                .height(60.dp)
                .appleClearGlass(backdrop, CircleShape)
                .padding(4.dp)
        ) {
            val tabWidth = maxWidth / tabs.size
            val indicatorOffset by animateDpAsState(
                targetValue = tabWidth * selectedIndex,
                animationSpec = spring(dampingRatio = 0.72f, stiffness = Spring.StiffnessMediumLow),
                label = "dockSlide"
            )

            Box(
                modifier = Modifier
                    .offset(x = indicatorOffset)
                    .width(tabWidth)
                    .fillMaxHeight()
                    .clip(CircleShape)
                    .background(pal.glassActivePill)
            )

            Row(modifier = Modifier.fillMaxSize()) {
                tabs.forEach { tab ->
                    val active = tab.id == selectedId
                    val tint by animateColorAsState(
                        targetValue = if (active) pal.accentBlue else pal.label.copy(alpha = 0.72f),
                        label = "tabTint"
                    )
                    Column(
                        modifier = Modifier
                            .weight(1f)
                            .fillMaxHeight()
                            .clip(CircleShape)
                            .clickable(
                                interactionSource = remember { MutableInteractionSource() },
                                indication = null
                            ) { onSelect(tab.id) },
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.Center
                    ) {
                        Icon(tab.icon, contentDescription = tab.label, tint = tint, modifier = Modifier.size(20.dp))
                        Spacer(Modifier.height(2.dp))
                        Text(
                            text = tab.label,
                            color = tint,
                            fontFamily = SFPro,
                            fontSize = 10.sp,
                            fontWeight = if (active) FontWeight.SemiBold else FontWeight.Medium,
                            maxLines = 1
                        )
                    }
                }
            }
        }

        // Detached Clear Liquid Glass Circular Pill (like Search/Action button in iOS 26.5 / 27)
        Box(
            modifier = Modifier
                .size(60.dp)
                .appleElasticTap(onActionClick)
                .appleClearGlass(backdrop, CircleShape),
            contentAlignment = Alignment.Center
        ) {
            Icon(actionIcon, contentDescription = "Settings", tint = pal.label, modifier = Modifier.size(22.dp))
        }
    }
}

/**
 * Apple Music iOS 26/27 Floating Clear Liquid Glass Mini-Player Bar
 */
@Composable
fun ClearGlassMiniBar(
    backdrop: Backdrop,
    title: String,
    subtitle: String,
    accent: Color,
    progressPct: Float?,
    badgeText: String,
    onClick: (() -> Unit)?,
    modifier: Modifier = Modifier
) {
    val pal = LocalApplePalette.current
    Column(
        modifier = modifier
            .padding(horizontal = 16.dp)
            .fillMaxWidth()
            .appleElasticTap(onClick)
            .appleClearGlass(backdrop, RoundedCornerShape(22.dp))
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 12.dp, vertical = 9.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Box(
                modifier = Modifier
                    .size(36.dp)
                    .clip(RoundedCornerShape(9.dp))
                    .background(Brush.linearGradient(listOf(accent, accent.copy(alpha = 0.65f)))),
                contentAlignment = Alignment.Center
            ) {
                if (progressPct != null) {
                    AppleEqualizerBars(color = Color.White)
                } else {
                    Box(modifier = Modifier.size(9.dp).clip(CircleShape).background(Color.White))
                }
            }

            Column(modifier = Modifier.weight(1f)) {
                Text(title, fontFamily = SFPro, color = pal.label, fontSize = 13.5.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
                Text(subtitle, fontFamily = SFPro, color = pal.secondaryLabel, fontSize = 11.5.sp, maxLines = 1)
            }

            Text(
                text = badgeText,
                fontFamily = SFPro,
                color = accent,
                fontSize = 11.5.sp,
                fontWeight = FontWeight.SemiBold,
                modifier = Modifier
                    .clip(CircleShape)
                    .background(accent.copy(alpha = 0.14f))
                    .padding(horizontal = 9.dp, vertical = 4.dp)
            )
        }
        if (progressPct != null) {
            Box(modifier = Modifier.fillMaxWidth().height(2.5.dp).background(pal.separator)) {
                Box(modifier = Modifier.fillMaxWidth(progressPct.coerceIn(0f, 1f)).height(2.5.dp).background(accent))
            }
        }
    }
}

@Composable
fun AppleEqualizerBars(color: Color, modifier: Modifier = Modifier) {
    val inf = rememberInfiniteTransition(label = "eq")
    val b1 by inf.animateFloat(0.35f, 1f, infiniteRepeatable(tween(420), RepeatMode.Reverse), label = "eq1")
    val b2 by inf.animateFloat(0.9f, 0.3f, infiniteRepeatable(tween(360), RepeatMode.Reverse), label = "eq2")
    val b3 by inf.animateFloat(0.45f, 0.95f, infiniteRepeatable(tween(500), RepeatMode.Reverse), label = "eq3")
    Row(modifier = modifier.height(14.dp), horizontalArrangement = Arrangement.spacedBy(2.dp), verticalAlignment = Alignment.Bottom) {
        listOf(b1, b2, b3).forEach { h ->
            Box(modifier = Modifier.width(3.dp).fillMaxHeight(h).clip(CircleShape).background(color))
        }
    }
}

@Composable
fun AppleSwitch(checked: Boolean, onCheckedChange: (Boolean) -> Unit) {
    val pal = LocalApplePalette.current
    val trackColor by animateColorAsState(if (checked) pal.accentGreen else Color(0xFFAEAEB2), label = "sw")
    val thumbOffset by animateDpAsState(if (checked) 20.dp else 0.dp, spring(0.72f, Spring.StiffnessMedium), label = "thumb")
    Box(
        modifier = Modifier
            .width(50.dp)
            .height(30.dp)
            .clip(CircleShape)
            .background(trackColor)
            .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null) { onCheckedChange(!checked) }
            .padding(2.dp),
        contentAlignment = Alignment.CenterStart
    ) {
        Box(modifier = Modifier.offset(x = thumbOffset).size(26.dp).shadow(4.dp, CircleShape).clip(CircleShape).background(Color.White))
    }
}
