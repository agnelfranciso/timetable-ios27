import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText =
        isDark ? const Color(0xFF98989F) : CupertinoColors.systemGrey;
    final topPad = MediaQuery.paddingOf(context).top + 64;

    return GlassScaffold(
      appBar: const GlassAppBar(
        title: Text('Legal & Privacy'),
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
                _section('PRIVACY POLICY', secondaryText),
                GlassGroupedSection(
                  surfaceStyle: GlassSurfaceStyle.solid,
                  margin: EdgeInsets.zero,
                  children: [
                    _infoTile(
                      icon: CupertinoIcons.lock_shield_fill,
                      title: 'Zero Personal Data Collection',
                      body:
                          'Timetable does not collect, sell, or track any personal information. There are no accounts, no analytics SDKs, and no advertisements.',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                    _infoTile(
                      icon: CupertinoIcons.device_phone_portrait,
                      title: 'On-Device Storage',
                      body:
                          'Your personal slot notes, PE-1 elective choice, lab batch, Honor/Minor details, bus timings, and cached schedules are stored locally on your device.',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                    _infoTile(
                      icon: CupertinoIcons.cloud_fill,
                      title: 'Read-Only Cloud Sync',
                      body:
                          'When syncing with Neon PostgreSQL, the app only reads public class timetable data, release metadata, and announcements. Nothing is uploaded from your device.',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _section('PERMISSIONS', secondaryText),
                GlassGroupedSection(
                  surfaceStyle: GlassSurfaceStyle.solid,
                  margin: EdgeInsets.zero,
                  children: [
                    _infoTile(
                      icon: CupertinoIcons.bell_fill,
                      title: 'Notifications (Optional)',
                      body:
                          'Only requested if you choose to enable Class Alerts. Used solely to trigger local reminders before your scheduled classes.',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                    _infoTile(
                      icon: CupertinoIcons.wifi,
                      title: 'Internet Access',
                      body:
                          'Used strictly to check for live timetable updates and app releases from Neon and GitHub.',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _section('OPEN SOURCE & DISCLAIMER', secondaryText),
                GlassGroupedSection(
                  surfaceStyle: GlassSurfaceStyle.solid,
                  margin: EdgeInsets.zero,
                  children: [
                    _infoTile(
                      icon: CupertinoIcons.doc_text_fill,
                      title: 'MIT Open Source License',
                      body:
                          'Created by Agnel Francis (agnel.is-a.dev). Source code is open for students and developers to fork, customize for their own class, and experiment with iOS-inspired UI on Android.',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                    ),
                    _infoTile(
                      icon: CupertinoIcons.info_circle_fill,
                      title: 'Timetable Disclaimer',
                      body:
                          'Schedule data is maintained for convenience. Always verify exam dates or sudden department circulars against official Jyothi Engineering College announcements.',
                      primaryText: primaryText,
                      secondaryText: secondaryText,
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

  Widget _section(String title, Color color) {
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

  GlassListTile _infoTile({
    required IconData icon,
    required String title,
    required String body,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return GlassListTile(
      leading: Icon(icon, size: 18, color: secondaryText),
      title: Text(title, style: TextStyle(color: primaryText)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          body,
          style: TextStyle(fontSize: 13, height: 1.4, color: secondaryText),
        ),
      ),
    );
  }
}
