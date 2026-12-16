package `in`.ac.jecc.timetable.ui.glass

import android.graphics.RenderEffect
import android.graphics.RuntimeShader
import android.graphics.Shader
import android.os.Build
import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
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
import androidx.compose.ui.graphics.asComposeRenderEffect
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import `in`.ac.jecc.timetable.ui.theme.AppleColors

/**
 * AGSL Shader for iOS 26 Liquid Glass optical rim refraction & chromatic sheen (Android 13+ / API 33+)
 */
private const val LIQUID_GLASS_AGSL = """
    uniform float2 uSize;
    uniform float uRadius;
    uniform float uTime;
    uniform shader uContent;

    float sdRoundedBox(float2 p, float2 b, float r) {
        float2 q = abs(p) - b + r;
        return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
    }

    half4 main(float2 coord) {
        float2 halfSize = uSize * 0.5;
        float2 p = coord - halfSize;
        float d = sdRoundedBox(p, halfSize, uRadius);

        // Edge refraction band near glass bezel
        float edge = smoothstep(-18.0, 0.0, d);
        float2 normal = normalize(p + float2(0.0001));
        float2 refractOffset = normal * edge * 3.5;

        half4 base = uContent.eval(coord - refractOffset);

        // Specular 135-deg Apple catchlight rim
        float lightAngle = dot(normal, normalize(float2(-0.707, -0.707)));
        float rim = smoothstep(-3.0, 0.0, d) * (0.22 + 0.35 * max(lightAngle, 0.0));
        half3 spec = half3(1.0, 1.0, 1.0) * half(rim * 0.32);

        return half4(base.rgb + spec, base.a);
    }
"""

fun Modifier.appleLiquidGlassSurface(
    shape: Shape = RoundedCornerShape(24.dp),
    tint: Color = Color(0x301E1E26),
    rimColor: Color = Color(0x4DFFFFFF),
    cornerRadiusDp: Dp = 24.dp,
    enableBlur: Boolean = false
): Modifier = this
    .clip(shape)
    .background(
        brush = Brush.verticalGradient(
            colors = listOf(
                tint.copy(alpha = (tint.alpha + 0.08f).coerceAtMost(0.9f)),
                tint
            )
        )
    )
    .border(
        width = 0.85.dp,
        brush = Brush.linearGradient(
            colors = listOf(
                rimColor,
                Color(0x16FFFFFF),
                Color(0x0AFFFFFF),
                Color(0x28FFFFFF)
            )
        ),
        shape = shape
    )
    .let { mod ->
        if (enableBlur && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            mod.graphicsLayer {
                renderEffect = RenderEffect.createBlurEffect(28f, 28f, Shader.TileMode.CLAMP)
                    .asComposeRenderEffect()
            }
        } else {
            mod
        }
    }

/**
 * Elastic Apple spring press modifier
 */
@Composable
fun Modifier.appleElasticTap(onClick: (() -> Unit)?): Modifier {
    if (onClick == null) return this
    val interaction = remember { MutableInteractionSource() }
    val pressed by interaction.collectIsPressedAsState()
    val scale by animateFloatAsState(
        targetValue = if (pressed) 0.968f else 1f,
        animationSpec = spring(
            dampingRatio = Spring.DampingRatioMediumBouncy,
            stiffness = Spring.StiffnessMedium
        ),
        label = "elasticTap"
    )
    return this
        .graphicsLayer {
            scaleX = scale
            scaleY = scale
        }
        .clickable(
            interactionSource = interaction,
            indication = null,
            onClick = onClick
        )
}

@Composable
fun LiquidGlassCard(
    modifier: Modifier = Modifier,
    cornerRadius: Dp = 24.dp,
    tint: Color = Color(0xCC16161B),
    rimColor: Color = Color(0x42FFFFFF),
    onClick: (() -> Unit)? = null,
    content: @Composable ColumnScope.() -> Unit
) {
    val shape = RoundedCornerShape(cornerRadius)
    Column(
        modifier = modifier
            .appleElasticTap(onClick)
            .shadow(
                elevation = 16.dp,
                shape = shape,
                ambientColor = Color.Black.copy(alpha = 0.55f),
                spotColor = Color.Black.copy(alpha = 0.55f)
            )
            .appleLiquidGlassSurface(
                shape = shape,
                tint = tint,
                rimColor = rimColor,
                cornerRadiusDp = cornerRadius
            )
            .padding(18.dp),
        content = content
    )
}

@Composable
fun LiquidGlassPill(
    modifier: Modifier = Modifier,
    tint: Color = Color(0xCC1C1C22),
    rimColor: Color = Color(0x40FFFFFF),
    onClick: (() -> Unit)? = null,
    content: @Composable RowScope.() -> Unit
) {
    Row(
        modifier = modifier
            .appleElasticTap(onClick)
            .appleLiquidGlassSurface(
                shape = CircleShape,
                tint = tint,
                rimColor = rimColor,
                cornerRadiusDp = 50.dp
            )
            .padding(horizontal = 12.dp, vertical = 7.dp),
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
 * Apple iOS 26 Floating Liquid Glass Bottom Dock with sliding spring pill
 */
@Composable
fun LiquidGlassTabBar(
    tabs: List<GlassTabItem>,
    selectedId: String,
    onSelect: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val selectedIndex = tabs.indexOfFirst { it.id == selectedId }.coerceAtLeast(0)
    val density = LocalDensity.current

    BoxWithConstraints(
        modifier = modifier
            .padding(horizontal = 18.dp, vertical = 10.dp)
            .fillMaxWidth()
            .height(64.dp)
            .shadow(24.dp, CircleShape, ambientColor = Color.Black, spotColor = Color.Black)
            .appleLiquidGlassSurface(
                shape = CircleShape,
                tint = Color(0xE6141418),
                rimColor = Color(0x55FFFFFF),
                cornerRadiusDp = 32.dp
            )
            .padding(5.dp)
    ) {
        val tabWidth = maxWidth / tabs.size
        val indicatorOffset by animateDpAsState(
            targetValue = tabWidth * selectedIndex,
            animationSpec = spring(
                dampingRatio = 0.72f,
                stiffness = Spring.StiffnessMediumLow
            ),
            label = "glassDockSlide"
        )

        // Sliding liquid glass capsule
        Box(
            modifier = Modifier
                .offset(x = indicatorOffset)
                .width(tabWidth)
                .fillMaxHeight()
                .appleLiquidGlassSurface(
                    shape = CircleShape,
                    tint = Color(0x3DFFFFFF),
                    rimColor = Color(0x66FFFFFF),
                    cornerRadiusDp = 28.dp
                )
        )

        Row(modifier = Modifier.fillMaxSize()) {
            tabs.forEach { tab ->
                val active = tab.id == selectedId
                val tint by animateColorAsState(
                    targetValue = if (active) Color.White else AppleColors.TertiaryLabel,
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
                    Icon(
                        imageVector = tab.icon,
                        contentDescription = tab.label,
                        tint = tint,
                        modifier = Modifier.size(20.dp)
                    )
                    Spacer(Modifier.height(2.dp))
                    Text(
                        text = tab.label,
                        color = tint,
                        fontSize = 10.5.sp,
                        fontWeight = if (active) FontWeight.SemiBold else FontWeight.Medium,
                        maxLines = 1
                    )
                }
            }
        }
    }
}

/**
 * Authentic iOS-style toggle switch
 */
@Composable
fun AppleSwitch(
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit
) {
    val trackColor by animateColorAsState(
        targetValue = if (checked) AppleColors.Green else Color(0xFF39393D),
        label = "switchTrack"
    )
    val thumbOffset by animateDpAsState(
        targetValue = if (checked) 20.dp else 0.dp,
        animationSpec = spring(dampingRatio = 0.72f, stiffness = Spring.StiffnessMedium),
        label = "switchThumb"
    )

    Box(
        modifier = Modifier
            .width(50.dp)
            .height(30.dp)
            .clip(CircleShape)
            .background(trackColor)
            .clickable(
                interactionSource = remember { MutableInteractionSource() },
                indication = null
            ) { onCheckedChange(!checked) }
            .padding(2.dp),
        contentAlignment = Alignment.CenterStart
    ) {
        Box(
            modifier = Modifier
                .offset(x = thumbOffset)
                .size(26.dp)
                .shadow(4.dp, CircleShape)
                .clip(CircleShape)
                .background(Color.White)
        )
    }
}

/**
 * Animated Apple Music Equalizer Bars for active live class
 */
@Composable
fun AppleEqualizerBars(
    color: Color,
    modifier: Modifier = Modifier
) {
    val inf = androidx.compose.animation.core.rememberInfiniteTransition(label = "eq")
    val b1 by inf.animateFloat(
        initialValue = 0.35f, targetValue = 1f,
        animationSpec = androidx.compose.animation.core.infiniteRepeatable(
            animation = androidx.compose.animation.core.tween(420),
            repeatMode = androidx.compose.animation.core.RepeatMode.Reverse
        ), label = "eq1"
    )
    val b2 by inf.animateFloat(
        initialValue = 0.9f, targetValue = 0.3f,
        animationSpec = androidx.compose.animation.core.infiniteRepeatable(
            animation = androidx.compose.animation.core.tween(360),
            repeatMode = androidx.compose.animation.core.RepeatMode.Reverse
        ), label = "eq2"
    )
    val b3 by inf.animateFloat(
        initialValue = 0.45f, targetValue = 0.95f,
        animationSpec = androidx.compose.animation.core.infiniteRepeatable(
            animation = androidx.compose.animation.core.tween(500),
            repeatMode = androidx.compose.animation.core.RepeatMode.Reverse
        ), label = "eq3"
    )
    Row(
        modifier = modifier.height(14.dp),
        horizontalArrangement = Arrangement.spacedBy(2.dp),
        verticalAlignment = Alignment.Bottom
    ) {
        listOf(b1, b2, b3).forEach { h ->
            Box(
                modifier = Modifier
                    .width(3.dp)
                    .fillMaxHeight(h)
                    .clip(CircleShape)
                    .background(color)
            )
        }
    }
}

/**
 * Apple Music iOS 26 Floating "Now Playing" Liquid Glass Mini-Bar (.tabViewBottomAccessory)
 */
@Composable
fun LiquidGlassMiniBar(
    title: String,
    subtitle: String,
    accent: Color,
    progressPct: Float?,
    badgeText: String,
    onClick: (() -> Unit)?,
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier
            .padding(horizontal = 18.dp)
            .fillMaxWidth()
            .appleElasticTap(onClick)
            .shadow(18.dp, RoundedCornerShape(22.dp), ambientColor = Color.Black, spotColor = Color.Black)
            .appleLiquidGlassSurface(
                shape = RoundedCornerShape(22.dp),
                tint = Color(0xEB18181E),
                rimColor = Color(0x58FFFFFF),
                cornerRadiusDp = 22.dp
            )
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 12.dp, vertical = 10.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(11.dp)
        ) {
            // Mini Apple Music Album-Art Tile
            Box(
                modifier = Modifier
                    .size(36.dp)
                    .clip(RoundedCornerShape(10.dp))
                    .background(
                        Brush.linearGradient(
                            listOf(accent.copy(alpha = 0.9f), accent.copy(alpha = 0.35f))
                        )
                    ),
                contentAlignment = Alignment.Center
            ) {
                if (progressPct != null) {
                    AppleEqualizerBars(color = Color.White)
                } else {
                    Box(
                        modifier = Modifier
                            .size(10.dp)
                            .clip(CircleShape)
                            .background(Color.White)
                    )
                }
            }

            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = title,
                    color = Color.White,
                    fontSize = 13.5.sp,
                    fontWeight = FontWeight.SemiBold,
                    maxLines = 1
                )
                Text(
                    text = subtitle,
                    color = AppleColors.SecondaryLabel,
                    fontSize = 11.5.sp,
                    maxLines = 1
                )
            }

            Text(
                text = badgeText,
                color = accent,
                fontSize = 11.5.sp,
                fontWeight = FontWeight.SemiBold,
                modifier = Modifier
                    .clip(CircleShape)
                    .background(accent.copy(alpha = 0.16f))
                    .padding(horizontal = 9.dp, vertical = 4.dp)
            )
        }
        if (progressPct != null) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(2.5.dp)
                    .background(Color(0x18FFFFFF))
            ) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth(progressPct.coerceIn(0f, 1f))
                        .height(2.5.dp)
                        .background(accent)
                )
            }
        }
    }
}

