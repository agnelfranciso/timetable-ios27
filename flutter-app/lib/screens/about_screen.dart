import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/timetable_data.dart';
import '../services/neon_sync_service.dart';
import 'legal_screen.dart';

class AboutAppScreen extends StatefulWidget {
  final UserPrefs prefs;
  final ValueChanged<UserPrefs> onUpdatePrefs;

  const AboutAppScreen({
    super.key,
    required this.prefs,
    required this.onUpdatePrefs,
  });

  @override
  State<AboutAppScreen> createState() => _AboutAppScreenState();
}

class _AboutAppScreenState extends State<AboutAppScreen> {
  int _tapCount = 0;
  String? _testerHint;

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _onTapDeveloperName() {
    if (widget.prefs.testerMode) {
      setState(() => _testerHint = 'Tester Mode is already active');
      return;
    }
    HapticFeedback.selectionClick();
    final next = _tapCount + 1;
    if (next >= 7) {
      HapticFeedback.mediumImpact();
      widget.onUpdatePrefs(widget.prefs.copyWith(testerMode: true));
      setState(() {
        _tapCount = 0;
        _testerHint = 'Tester Mode Unlocked in Settings';
      });
    } else {
      setState(() {
        _tapCount = next;
        _testerHint = next >= 4
            ? '${7 - next} more tap${7 - next == 1 ? '' : 's'} for Tester Mode'
            : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText =
        isDark ? const Color(0xFF98989F) : CupertinoColors.systemGrey;
    final cardBg =
        isDark ? const Color(0xFF161618) : const Color(0xFFFFFFFF);
    final borderColor =
        isDark ? const Color(0xFF262629) : const Color(0xFFE5E5EA);
    final topPad = MediaQuery.paddingOf(context).top + 64;

    return GlassScaffold(
      appBar: const GlassAppBar(
        title: Text('About App'),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, topPad, 16, 48),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // App Icon + Title Header
                Center(
                  child: Column(
                    children: [
                      const AppIconBadge(size: 84, radius: 20),
                      const SizedBox(height: 14),
                      Text(
                        'Timetable',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'v${NeonSyncService.currentVersion} (${NeonSyncService.currentBuildNumber}) · JEC CSE Cyber Security',
                        style: TextStyle(fontSize: 13, color: secondaryText),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),
                _header('DEVELOPER', secondaryText),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor, width: 0.8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: _onTapDeveloperName,
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0A84FF)
                                    .withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                CupertinoIcons.person_fill,
                                size: 20,
                                color: Color(0xFF0A84FF),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Agnel Francis',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: primaryText,
                                    ),
                                  ),
                                  Text(
                                    _testerHint ?? 'Developer & Creator',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: _testerHint != null
                                          ? const Color(0xFF30D158)
                                          : secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Students often struggle to find reliable, up-to-date timetable data for class. This started as a small solution for my class—built to be open source so anyone can adapt and make their own timetable, and as a playground to experiment with authentic Apple iOS 27 Liquid Glass UI on Android.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.48,
                          color: secondaryText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      GlassButton.custom(
                        onTap: () => _openUrl('https://agnel.is-a.dev'),
                        width: double.infinity,
                        height: 46,
                        shape: const LiquidRoundedSuperellipse(borderRadius: 14),
                        style: GlassButtonStyle.prominent,
                        tintColor: const Color(0xFF0A84FF),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.globe,
                              size: 17,
                              color: CupertinoColors.white,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'agnel.is-a.dev',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: CupertinoColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),
                _header('OPEN SOURCE & LEGAL', secondaryText),
                GlassGroupedSection(
                  surfaceStyle: GlassSurfaceStyle.solid,
                  margin: EdgeInsets.zero,
                  children: [
                    GlassListTile(
                      leading: Icon(
                          CupertinoIcons.chevron_left_slash_chevron_right,
                          size: 18,
                          color: secondaryText),
                      title: Text('Source Code on GitHub',
                          style: TextStyle(color: primaryText)),
                      subtitle: Text('agnelfranciso/timetable-ios27',
                          style: TextStyle(fontSize: 12, color: secondaryText)),
                      trailing: Icon(CupertinoIcons.arrow_up_right,
                          size: 15, color: secondaryText),
                      onTap: () => _openUrl(
                          'https://github.com/agnelfranciso/timetable-ios27'),
                    ),
                    GlassListTile(
                      leading: Icon(CupertinoIcons.lock_shield_fill,
                          size: 18, color: secondaryText),
                      title: Text('Legal & Privacy Policy',
                          style: TextStyle(color: primaryText)),
                      trailing: Icon(CupertinoIcons.chevron_right,
                          size: 15, color: secondaryText),
                      onTap: () => Navigator.of(context).push(
                        CupertinoPageRoute(
                            builder: (_) => const LegalScreen()),
                      ),
                    ),
                    GlassListTile(
                      leading: Icon(CupertinoIcons.sparkles,
                          size: 18, color: secondaryText),
                      title: Text('UI Experiment',
                          style: TextStyle(color: primaryText)),
                      trailing: Text('iOS 27 Liquid Glass',
                          style: TextStyle(fontSize: 13, color: secondaryText)),
                    ),
                    GlassListTile(
                      leading: Icon(CupertinoIcons.cloud_fill,
                          size: 18, color: secondaryText),
                      title: Text('Live Data Backend',
                          style: TextStyle(color: primaryText)),
                      trailing: Text('Neon PostgreSQL',
                          style: TextStyle(fontSize: 13, color: secondaryText)),
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: color,
        ),
      ),
    );
  }
}

class AppIconBadge extends StatelessWidget {
  final double size;
  final double radius;

  const AppIconBadge({
    super.key,
    this.size = 28,
    this.radius = 7,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1D8CFF),
            Color(0xFF0051D5),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0A84FF).withValues(alpha: 0.28),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Padding(
          padding: EdgeInsets.all(size * 0.14),
          child: Image.asset(
            'assets/images/app_icon.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
