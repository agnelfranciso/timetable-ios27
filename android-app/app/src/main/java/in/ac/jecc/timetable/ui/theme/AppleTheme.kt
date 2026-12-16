package `in`.ac.jecc.timetable.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import `in`.ac.jecc.timetable.R

val SFPro = FontFamily(
    Font(R.font.sf_regular, FontWeight.Normal),
    Font(R.font.sf_regular, FontWeight.Medium),
    Font(R.font.sf_bold, FontWeight.SemiBold),
    Font(R.font.sf_bold, FontWeight.Bold)
)

object AppleColors {
    val Blue = Color(0xFF007AFF)
    val BlueDark = Color(0xFF0A84FF)
    val Green = Color(0xFF34C759)
    val GreenDark = Color(0xFF30D158)
    val Teal = Color(0xFF32ADE6)
    val Orange = Color(0xFFFF9500)
    val Yellow = Color(0xFFFFCC00)
    val Indigo = Color(0xFF5856D6)
    val Purple = Color(0xFFAF52DE)
    val Pink = Color(0xFFFF2D55)
    val Red = Color(0xFFFF3B30)
    val Gray = Color(0xFF8E8E93)
}

data class ApplePalette(
    val isDark: Boolean,
    val bg: Color,
    val surface: Color,
    val surfacePastel: Color,
    val label: Color,
    val secondaryLabel: Color,
    val tertiaryLabel: Color,
    val separator: Color,
    val glassTint: Color,
    val glassActivePill: Color,
    val accentBlue: Color,
    val accentGreen: Color
)

val LightApplePalette = ApplePalette(
    isDark = false,
    bg = Color(0xFFFFFFFF),
    surface = Color(0xFFF2F2F7),
    surfacePastel = Color(0xFFFEF6DC),
    label = Color(0xFF000000),
    secondaryLabel = Color(0xFF6C6C70),
    tertiaryLabel = Color(0xFF8E8E93),
    separator = Color(0x1F000000),
    glassTint = Color(0xB8FFFFFF),
    glassActivePill = Color(0x22000000),
    accentBlue = AppleColors.Blue,
    accentGreen = AppleColors.Green
)

val DarkApplePalette = ApplePalette(
    isDark = true,
    bg = Color(0xFF000000),
    surface = Color(0xFF1C1C1E),
    surfacePastel = Color(0xFF26231C),
    label = Color(0xFFFFFFFF),
    secondaryLabel = Color(0xB3EBEBF5),
    tertiaryLabel = Color(0x66EBEBF5),
    separator = Color(0x28FFFFFF),
    glassTint = Color(0xB81C1C22),
    glassActivePill = Color(0x38FFFFFF),
    accentBlue = AppleColors.BlueDark,
    accentGreen = AppleColors.GreenDark
)

val LocalApplePalette = staticCompositionLocalOf { LightApplePalette }

object AppleType {
    val LargeTitle = TextStyle(fontFamily = SFPro, fontWeight = FontWeight.Bold, fontSize = 34.sp, lineHeight = 40.sp, letterSpacing = (-0.8).sp)
    val Title1 = TextStyle(fontFamily = SFPro, fontWeight = FontWeight.Bold, fontSize = 26.sp, lineHeight = 31.sp, letterSpacing = (-0.5).sp)
    val Title2 = TextStyle(fontFamily = SFPro, fontWeight = FontWeight.Bold, fontSize = 20.sp, lineHeight = 25.sp, letterSpacing = (-0.3).sp)
    val Headline = TextStyle(fontFamily = SFPro, fontWeight = FontWeight.SemiBold, fontSize = 16.sp, lineHeight = 21.sp, letterSpacing = (-0.2).sp)
    val Body = TextStyle(fontFamily = SFPro, fontWeight = FontWeight.Normal, fontSize = 15.sp, lineHeight = 20.sp)
    val Subheadline = TextStyle(fontFamily = SFPro, fontWeight = FontWeight.Normal, fontSize = 14.sp, lineHeight = 19.sp)
    val Footnote = TextStyle(fontFamily = SFPro, fontWeight = FontWeight.Medium, fontSize = 12.5.sp, lineHeight = 16.sp)
    val Caption = TextStyle(fontFamily = SFPro, fontWeight = FontWeight.Medium, fontSize = 11.5.sp, lineHeight = 15.sp)
    val TimerLarge = TextStyle(fontFamily = SFPro, fontWeight = FontWeight.Bold, fontSize = 30.sp, lineHeight = 34.sp, letterSpacing = (-0.9).sp, fontFeatureSettings = "tnum")
}

@Composable
fun AppleLiquidGlassTheme(
    isDark: Boolean = false,
    content: @Composable () -> Unit
) {
    val palette = if (isDark) DarkApplePalette else LightApplePalette
    val scheme = if (isDark) {
        darkColorScheme(primary = AppleColors.BlueDark, background = palette.bg, surface = palette.surface, onBackground = palette.label, onSurface = palette.label)
    } else {
        lightColorScheme(primary = AppleColors.Blue, background = palette.bg, surface = palette.surface, onBackground = palette.label, onSurface = palette.label)
    }
    CompositionLocalProvider(LocalApplePalette provides palette) {
        MaterialTheme(colorScheme = scheme, content = content)
    }
}
