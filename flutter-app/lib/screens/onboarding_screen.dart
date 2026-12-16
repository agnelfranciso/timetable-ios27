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
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText =
        isDark ? const Color(0xFF98989F) : CupertinoColors.systemGrey;
    final cardBg =
        isDark ? const Color(0xFF161618) : const Color(0xFFFFFFFF);
    final borderColor =
        isDark ? const Color(0xFF262629) : const Color(0xFFE5E5EA);

    final canFinish = _page < 3 || _acceptedLegal;

    return GlassScaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with subtle step skip to permissions
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_page > 0)
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _pageCtrl.previousPage(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeOutCubic,
                      ),
                      child: Text(
                        'Back',
                        style: TextStyle(fontSize: 15, color: secondaryText),
                      ),
                    )
                  else
                    const SizedBox(width: 48),
                  if (_page < 3)
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => _pageCtrl.animateToPage(
                        3,
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.easeOutCubic,
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(fontSize: 15, color: Color(0xFF0A84FF)),
                      ),
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
            ),

            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  _buildWelcomeSlide(primaryText, secondaryText),
                  _buildDesignSlide(primaryText, secondaryText, cardBg, borderColor),
                  _buildFeaturesSlide(primaryText, secondaryText),
                  _buildPermissionsSlide(primaryText, secondaryText),
                ],
              ),
            ),

            // Page dots + Primary Button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 4; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _page == i ? 20 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: _page == i
                                ? const Color(0xFF0A84FF)
                                : secondaryText.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  GlassButton.custom(
                    onTap: canFinish ? _nextPage : () {},
                    width: double.infinity,
                    height: 50,
                    shape: const LiquidRoundedSuperellipse(borderRadius: 14),
                    style: GlassButtonStyle.prominent,
                    tintColor: canFinish
                        ? const Color(0xFF0A84FF)
                        : const Color(0xFF3A3A3C),
                    child: Text(
                      _page < 3
                          ? 'Continue'
                          : (_acceptedLegal
                              ? 'Get Started'
                              : 'Accept Privacy Policy to Continue'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: canFinish
                            ? CupertinoColors.white
                            : secondaryText,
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

  Widget _buildWelcomeSlide(Color primaryText, Color secondaryText) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppIconBadge(size: 96, radius: 24),
          const SizedBox(height: 28),
          Text(
            'JEC · B.TECH CSE',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: const Color(0xFF0A84FF),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Timetable, just made for Cyber students.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.7,
              height: 1.15,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Every lecture, unbroken lab block, tutorial hour, and Friday schedule—organized cleanly for IV Semester CSE (Cyber Security).',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.45,
              color: secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesignSlide(
    Color primaryText,
    Color secondaryText,
    Color cardBg,
    Color borderColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: const Color(0xFF0A84FF).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFF0A84FF).withValues(alpha: 0.3),
              ),
            ),
            child: const Icon(
              CupertinoIcons.sparkles,
              size: 36,
              color: Color(0xFF0A84FF),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'DESIGN PHILOSOPHY',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: secondaryText,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Inspired by iOS.\nMade for Android.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.7,
              height: 1.15,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Built as an open-source experiment bringing authentic iOS 27 Liquid Glass surfaces, SF Pro typography, and fluid animations to Android.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.45,
              color: secondaryText,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: 0.8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _miniPill('SF Pro', primaryText),
                _miniPill('Liquid Glass', primaryText),
                _miniPill('Dark & Light', primaryText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniPill(String label, Color color) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }

  Widget _buildFeaturesSlide(Color primaryText, Color secondaryText) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FEATURES',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: const Color(0xFF0A84FF),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Built for Your Daily Flow',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 18),
          GlassGroupedSection(
            surfaceStyle: GlassSurfaceStyle.solid,
            margin: EdgeInsets.zero,
            children: [
              GlassListTile(
                leading: const Icon(CupertinoIcons.clock_fill,
                    size: 20, color: Color(0xFF30D158)),
                title: Text('Live Countdown & Bus Mode',
                    style: TextStyle(color: primaryText)),
                subtitle: Text(
                  'Tracks active lectures, unbroken labs, breaks, and customizable college bus timings.',
                  style: TextStyle(fontSize: 12, color: secondaryText),
                ),
              ),
              GlassListTile(
                leading: const Icon(CupertinoIcons.layers_alt_fill,
                    size: 20, color: Color(0xFF0A84FF)),
                title: Text('Academic Allocator',
                    style: TextStyle(color: primaryText)),
                subtitle: Text(
                  'Configure your PE-1 elective, Mon/Thu lab batch, and Honor/Minor subject in Settings.',
                  style: TextStyle(fontSize: 12, color: secondaryText),
                ),
              ),
              GlassListTile(
                leading: const Icon(CupertinoIcons.cloud_download_fill,
                    size: 20, color: Color(0xFFFF9F0A)),
                title: Text('Live Cloud Sync & Alerts',
                    style: TextStyle(color: primaryText)),
                subtitle: Text(
                  'Automatic timetable & semester updates from Neon plus optional pre-class notifications.',
                  style: TextStyle(fontSize: 12, color: secondaryText),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionsSlide(Color primaryText, Color secondaryText) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SETUP',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: const Color(0xFF0A84FF),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Permissions & Privacy',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 18),
          GlassGroupedSection(
            surfaceStyle: GlassSurfaceStyle.solid,
            margin: EdgeInsets.zero,
            children: [
              GlassListTile(
                leading: Icon(CupertinoIcons.folder_fill,
                    size: 18, color: secondaryText),
                title: Text('On-Device Storage',
                    style: TextStyle(color: primaryText)),
                subtitle: Text(
                  'Required · Saves notes & preferences locally',
                  style: TextStyle(fontSize: 12, color: secondaryText),
                ),
                trailing: const Icon(
                  CupertinoIcons.checkmark_circle_fill,
                  size: 18,
                  color: Color(0xFF30D158),
                ),
              ),
              GlassListTile(
                leading: Icon(CupertinoIcons.bell_fill,
                    size: 18, color: secondaryText),
                title: Text('Class Notifications',
                    style: TextStyle(color: primaryText)),
                subtitle: Text(
                  'Optional · Remind before classes start',
                  style: TextStyle(fontSize: 12, color: secondaryText),
                ),
                trailing: GlassSwitch(
                  value: _enableAlerts,
                  onChanged: _toggleAlerts,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GlassGroupedSection(
            surfaceStyle: GlassSurfaceStyle.solid,
            margin: EdgeInsets.zero,
            children: [
              GlassListTile(
                leading: Icon(CupertinoIcons.doc_text_fill,
                    size: 18, color: secondaryText),
                title: Text('Read Privacy Policy & Legal',
                    style: TextStyle(color: primaryText)),
                subtitle: Text(
                  'Zero tracking · Open source · Read-only sync',
                  style: TextStyle(fontSize: 12, color: secondaryText),
                ),
                trailing: Icon(CupertinoIcons.chevron_right,
                    size: 15, color: secondaryText),
                onTap: () => Navigator.of(context).push(
                  CupertinoPageRoute(builder: (_) => const LegalScreen()),
                ),
              ),
              GlassListTile(
                leading: const Icon(CupertinoIcons.lock_shield_fill,
                    size: 18, color: Color(0xFF0A84FF)),
                title: Text('Accept Privacy Policy',
                    style: TextStyle(color: primaryText)),
                trailing: GlassSwitch(
                  value: _acceptedLegal,
                  onChanged: (v) => setState(() => _acceptedLegal = v),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
