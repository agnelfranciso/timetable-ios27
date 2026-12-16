package `in`.ac.jecc.timetable.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp

/**
 * Apple iOS 26 Dark OLED + System Vibrant Palette
 */
object AppleColors {
    val Background = Color(0xFF000000)
    val SecondaryBackground = Color(0xFF1C1C1E)
    val TertiaryBackground = Color(0xFF2C2C2E)
    val GroupedBackground = Color(0xFF0A0A0C)

    val Label = Color(0xFFFFFFFF)
    val SecondaryLabel = Color(0xB3EBEBF5) // 70%
    val TertiaryLabel = Color(0x66EBEBF5)  // 40%
    val QuaternaryLabel = Color(0x38EBEBF5)

    val Separator = Color(0x28FFFFFF)
    val GlassFill = Color(0x261C1C22)
    val GlassHighlight = Color(0x52FFFFFF)
    val GlassRimBottom = Color(0x14FFFFFF)

    // Authentic Apple System Colors (Dark Mode)
    val Blue = Color(0xFF0A84FF)
    val Green = Color(0xFF30D158)
    val Teal = Color(0xFF64D2FF)
    val Mint = Color(0xFF63E6E2)
    val Orange = Color(0xFFFF9F0A)
    val Yellow = Color(0xFFFFD60A)
    val Indigo = Color(0xFF5E5CE6)
    val Purple = Color(0xFFBF5AF2)
    val Pink = Color(0xFFFF375F)
    val Gray = Color(0xFF8E8E93)
}

object AppleType {
    private val sf = FontFamily.SansSerif

    val LargeTitle = TextStyle(
        fontFamily = sf,
        fontWeight = FontWeight.Bold,
        fontSize = 33.sp,
        lineHeight = 38.sp,
        letterSpacing = (-0.8).sp,
        color = AppleColors.Label
    )
    val Title1 = TextStyle(
        fontFamily = sf,
        fontWeight = FontWeight.Bold,
        fontSize = 26.sp,
        lineHeight = 31.sp,
        letterSpacing = (-0.5).sp,
        color = AppleColors.Label
    )
    val Title2 = TextStyle(
        fontFamily = sf,
        fontWeight = FontWeight.SemiBold,
        fontSize = 21.sp,
        lineHeight = 26.sp,
        letterSpacing = (-0.3).sp,
        color = AppleColors.Label
    )
    val Headline = TextStyle(
        fontFamily = sf,
        fontWeight = FontWeight.SemiBold,
        fontSize = 16.sp,
        lineHeight = 21.sp,
        letterSpacing = (-0.2).sp,
        color = AppleColors.Label
    )
    val Body = TextStyle(
        fontFamily = sf,
        fontWeight = FontWeight.Normal,
        fontSize = 15.sp,
        lineHeight = 21.sp,
        color = AppleColors.Label
    )
    val Subheadline = TextStyle(
        fontFamily = sf,
        fontWeight = FontWeight.Normal,
        fontSize = 14.sp,
        lineHeight = 19.sp,
        color = AppleColors.SecondaryLabel
    )
    val Footnote = TextStyle(
        fontFamily = sf,
        fontWeight = FontWeight.Medium,
        fontSize = 12.5.sp,
        lineHeight = 16.sp,
        color = AppleColors.SecondaryLabel
    )
    val Caption = TextStyle(
        fontFamily = sf,
        fontWeight = FontWeight.Medium,
        fontSize = 11.5.sp,
        lineHeight = 15.sp,
        color = AppleColors.TertiaryLabel
    )
    val TimerLarge = TextStyle(
        fontFamily = sf,
        fontWeight = FontWeight.SemiBold,
        fontSize = 32.sp,
        lineHeight = 36.sp,
        letterSpacing = (-1.0).sp,
        fontFeatureSettings = "tnum",
        color = AppleColors.Label
    )
}

private val AppleDarkScheme = darkColorScheme(
    primary = AppleColors.Blue,
    onPrimary = Color.White,
    background = AppleColors.Background,
    onBackground = AppleColors.Label,
    surface = AppleColors.SecondaryBackground,
    onSurface = AppleColors.Label,
    surfaceVariant = AppleColors.TertiaryBackground,
    onSurfaceVariant = AppleColors.SecondaryLabel,
    outline = AppleColors.Separator
)

@Composable
fun AppleLiquidGlassTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = AppleDarkScheme,
        typography = Typography(
            displayLarge = AppleType.LargeTitle,
            headlineMedium = AppleType.Title1,
            titleLarge = AppleType.Title2,
            titleMedium = AppleType.Headline,
            bodyLarge = AppleType.Body,
            bodyMedium = AppleType.Subheadline,
            labelMedium = AppleType.Footnote,
            labelSmall = AppleType.Caption
        ),
        content = content
    )
}
