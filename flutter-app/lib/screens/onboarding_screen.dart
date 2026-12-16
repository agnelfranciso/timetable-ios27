import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../models/timetable_data.dart';
import '../services/notification_service.dart';
import 'about_screen.dart';
import 'legal_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final UserPrefs prefs;
  final ValueChanged<UserPrefs> onComplete;

  const OnboardingScreen({
    super.key,
    required this.prefs,
    required this.onComplete,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageCtrl = PageController();
  int _page = 0;
  bool _acceptedLegal = false;
  bool _enableAlerts = false;
  bool _requestingPerm = false;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_page < 3) {
      _pageCtrl.animateToPage(
        _page + 1,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    } else if (_acceptedLegal) {
      widget.onComplete(
        widget.prefs.copyWith(
          onboardingDone: true,
          notifyEnabled: _enableAlerts,
        ),
      );
    }
  }

  Future<void> _toggleAlerts(bool value) async {
    if (_requestingPerm) return;
    if (value) {
      setState(() => _requestingPerm = true);
      final granted = await NotificationService.instance.requestPermission();
      if (!mounted) return;
      setState(() {
        _requestingPerm = false;
        _enableAlerts = granted;
      });
    } else {
      setState(() => _enableAlerts = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF0A0A0C);
    const primaryText = CupertinoColors.white;
    const secondaryText = Color(0xFF98989F);
    const cardBg = Color(0xFF161618);
    const borderColor = Color(0xFF28282C);

    final canFinish = _page < 3 || _acceptedLegal;

    final headlines = [
      'Timetable, just made\nfor Cyber students.',
      'Inspired by iOS.\nMade for Android.',
      'Bus mode, allocator\n& live cloud sync.',
      'Ready for your\nsemester flow.',
    ];

    return CupertinoPageScaffold(
      backgroundColor: bg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Skip >
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_page > 0)
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(32, 32),
                      onPressed: () => _pageCtrl.previousPage(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(CupertinoIcons.chevron_left,
                              size: 14, color: secondaryText),
                          SizedBox(width: 2),
                          Text('Back',
                              style: TextStyle(
                                  fontSize: 14, color: secondaryText)),
                        ],
                      ),
                    )
                  else
                    const SizedBox(width: 48),
                  if (_page < 3)
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(32, 32),
                      onPressed: () => _pageCtrl.animateToPage(
                        3,
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.easeOutCubic,
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Skip',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: primaryText)),
                          SizedBox(width: 2),
                          Icon(CupertinoIcons.chevron_right,
                              size: 13, color: primaryText),
                        ],
                      ),
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
            ),

            // Visual showcase area (PageView)
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  _SlideOneVisual(cardBg: cardBg, borderColor: borderColor),
                  _SlideTwoVisual(cardBg: cardBg, borderColor: borderColor),
                  _SlideThreeVisual(cardBg: cardBg, borderColor: borderColor),
                  _buildPermissionsVisual(
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    cardBg: cardBg,
                    borderColor: borderColor,
                  ),
                ],
              ),
            ),

            // Bottom-left Headline + Dots + Full-width Crisp White Pill Button
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: Text(
                      headlines[_page],
                      key: ValueKey(_page),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                        height: 1.15,
                        color: primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (var i = 0; i < 4; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          margin: const EdgeInsets.only(right: 6),
                          width: _page == i ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _page == i
                                ? primaryText
                                : secondaryText.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: canFinish ? _nextPage : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        color: canFinish
                            ? CupertinoColors.white
                            : const Color(0xFF232326),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _page < 3
                            ? 'Continue'
                            : (_acceptedLegal
                                ? 'Get Started'
                                : 'Accept Privacy Policy above'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: canFinish
                              ? CupertinoColors.black
                              : secondaryText,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionsVisual({
    required Color primaryText,
    required Color secondaryText,
    required Color cardBg,
    required Color borderColor,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
      child: Column(
        children: [
          const AppIconBadge(size: 62, radius: 16),
          const SizedBox(height: 12),
          const Text(
            'JEC · CSE Cyber Security',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: secondaryTextColor,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderColor, width: 0.9),
            ),
            child: Column(
              children: [
                _permRow(
                  icon: CupertinoIcons.folder_fill,
                  iconColor: const Color(0xFF30D158),
                  title: 'On-Device Storage',
                  subtitle: 'Notes & preferences stay local',
                  trailing: const Icon(
                    CupertinoIcons.checkmark_circle_fill,
                    size: 20,
                    color: Color(0xFF30D158),
                  ),
                ),
                const _Hairline(),
                _permRow(
                  icon: CupertinoIcons.bell_fill,
                  iconColor: const Color(0xFF0A84FF),
                  title: 'Class Notifications',
                  subtitle: 'Optional · Pre-class alerts',
                  trailing: GlassSwitch(
                    value: _enableAlerts,
                    onChanged: _toggleAlerts,
                  ),
                ),
                const _Hairline(),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    CupertinoPageRoute(builder: (_) => const LegalScreen()),
                  ),
                  behavior: HitTestBehavior.opaque,
                  child: _permRow(
                    icon: CupertinoIcons.doc_text_fill,
                    iconColor: const Color(0xFFFF9F0A),
                    title: 'Read Privacy Policy & Legal',
                    subtitle: 'Zero tracking · Open source',
                    trailing: const Icon(
                      CupertinoIcons.chevron_right,
                      size: 15,
                      color: Color(0xFF98989F),
                    ),
                  ),
                ),
                const _Hairline(),
                _permRow(
                  icon: CupertinoIcons.lock_shield_fill,
                  iconColor: const Color(0xFF0A84FF),
                  title: 'Accept Privacy Policy',
                  subtitle: 'Required to continue',
                  trailing: GlassSwitch(
                    value: _acceptedLegal,
                    onChanged: (v) => setState(() => _acceptedLegal = v),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _permRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 19, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.white,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF98989F),
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

const Color secondaryTextColor = Color(0xFF98989F);

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.6,
      margin: const EdgeInsets.symmetric(vertical: 2),
      color: const Color(0xFF28282C),
    );
  }
}

// Slide 1 Visual: Floating tilted ghost cards + crisp Live Class preview card
class _SlideOneVisual extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;

  const _SlideOneVisual({required this.cardBg, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Subtle radial glow
        Container(
          width: 260,
          height: 260,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFF0A84FF).withValues(alpha: 0.16),
                const Color(0xFF0A0A0C).withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
        // Tilted background card 1
        Transform.translate(
          offset: const Offset(-26, -78),
          child: Transform.rotate(
            angle: -9 * math.pi / 180,
            child: Container(
              width: 210,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor.withValues(alpha: 0.6)),
              ),
              child: const Text(
                'OS Lab · 09:50 – 12:30\nContinuous morning lab',
                style: TextStyle(fontSize: 12, color: Color(0xFF6E6E73)),
              ),
            ),
          ),
        ),
        // Tilted background card 2
        Transform.translate(
          offset: const Offset(48, 86),
          child: Transform.rotate(
            angle: 7 * math.pi / 180,
            child: Container(
              width: 195,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor.withValues(alpha: 0.6)),
              ),
              child: const Text(
                'Friday Long Lunch · 80m\n12:30 – 13:50',
                style: TextStyle(fontSize: 12, color: Color(0xFF6E6E73)),
              ),
            ),
          ),
        ),
        // Foreground hero glass preview card
        Container(
          width: 292,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderColor, width: 1.0),
            boxShadow: [
              BoxShadow(
                color: CupertinoColors.black.withValues(alpha: 0.55),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF30D158),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Text(
                    'LIVE NOW',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: Color(0xFF30D158),
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    '00:34:58',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Computer Organization\n& Architecture',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  color: CupertinoColors.white,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  height: 5,
                  color: const Color(0xFF262629),
                  child: const FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 0.42,
                    child: ColoredBox(color: Color(0xFF30D158)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF232326),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '25CSZA04',
                      style: TextStyle(
                          fontSize: 11, color: Color(0xFF98989F)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '35m left',
                    style: TextStyle(fontSize: 12, color: Color(0xFF98989F)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Slide 2 Visual: Floating iOS-inspired badge cluster + glass pill
class _SlideTwoVisual extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;

  const _SlideTwoVisual({required this.cardBg, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 250,
          height: 250,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFF0A84FF).withValues(alpha: 0.18),
                const Color(0xFF0A0A0C).withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _iconTile(CupertinoIcons.clock_fill, const Color(0xFF30D158),
                    cardBg, borderColor),
                const SizedBox(width: 12),
                const AppIconBadge(size: 62, radius: 16),
                const SizedBox(width: 12),
                _iconTile(CupertinoIcons.calendar, const Color(0xFFFF9F0A),
                    cardBg, borderColor),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: 286,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: cardBg.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: CupertinoColors.black.withValues(alpha: 0.5),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(CupertinoIcons.sparkles,
                      size: 18, color: Color(0xFF0A84FF)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'iOS 27 Liquid Glass UI',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: CupertinoColors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A84FF),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Text(
                      'SF Pro',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: CupertinoColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: borderColor),
              ),
              child: const Text(
                'Dark & Light Glass · Open Source',
                style: TextStyle(fontSize: 12, color: Color(0xFF98989F)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _iconTile(
    IconData icon,
    Color color,
    Color cardBg,
    Color borderColor,
  ) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Icon(icon, size: 24, color: color),
    );
  }
}

// Slide 3 Visual: Connected workflow cards (Bus -> Allocator -> Neon Sync)
class _SlideThreeVisual extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;

  const _SlideThreeVisual({required this.cardBg, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: borderColor),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(CupertinoIcons.bus, size: 15, color: Color(0xFF0A84FF)),
                SizedBox(width: 8),
                Text(
                  'College Bus · 08:00 – 16:15',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.white,
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1.2, height: 18, color: borderColor),
          Container(
            width: 278,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardBg.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(CupertinoIcons.layers_alt_fill,
                        size: 14, color: Color(0xFFFF9F0A)),
                    SizedBox(width: 7),
                    Text(
                      'Academic Allocator',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: CupertinoColors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  'PE-1 Elective · Mon/Thu Labs · Honor / Minor',
                  style: TextStyle(fontSize: 12, color: Color(0xFF98989F)),
                ),
              ],
            ),
          ),
          Container(width: 1.2, height: 18, color: borderColor),
          Container(
            width: 292,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF0A84FF).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF0A84FF).withValues(alpha: 0.6),
                width: 1.1,
              ),
            ),
            child: const Row(
              children: [
                Icon(CupertinoIcons.cloud_download_fill,
                    size: 20, color: Color(0xFF0A84FF)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Neon Live Timetable Sync',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: CupertinoColors.white,
                        ),
                      ),
                      Text(
                        'Auto updates & class alerts ready',
                        style:
                            TextStyle(fontSize: 12, color: Color(0xFF98989F)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
