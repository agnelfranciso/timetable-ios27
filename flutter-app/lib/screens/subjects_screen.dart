import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../models/timetable_data.dart';
import '../widgets/faculty_avatars.dart';

class SubjectsScreen extends StatelessWidget {
  final UserPrefs prefs;

  const SubjectsScreen({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? CupertinoColors.white : CupertinoColors.black;
    final secondaryText = isDark
        ? const Color(0xFF98989F)
        : CupertinoColors.systemGrey;
    final cardBg =
        isDark ? const Color(0xFF161618) : const Color(0xFFFFFFFF);
    final borderColor =
        isDark ? const Color(0xFF262629) : const Color(0xFFE5E5EA);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor, width: 0.8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'B.TECH CSE · CYBER SECURITY',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: secondaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'IV Semester · 2026–27',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Jyothi Engineering College · 2025 Admission',
                          style: TextStyle(
                            fontSize: 13,
                            color: secondaryText,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '24',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                        Text(
                          'Credits',
                          style: TextStyle(fontSize: 12, color: secondaryText),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                children: [
                  for (final key in TimetableData.catalogKeys)
                    _buildSubjectTile(
                      key,
                      cardBg,
                      primaryText,
                      secondaryText,
                    ),
                ],
              ),
              const SizedBox(height: 18),
              GlassGroupedSection(
                surfaceStyle: GlassSurfaceStyle.solid,
                children: [
                  GlassListTile(
                    leading: const Icon(CupertinoIcons.person_2, size: 18),
                    title: const Text('Class Coordinators'),
                    subtitle: const Text('Ms. Urmila M M · Ms. Geetha P V'),
                  ),
                  GlassListTile(
                    leading: const Icon(CupertinoIcons.calendar, size: 18),
                    title: const Text('Timetable Coordinator'),
                    subtitle: const Text('Ms. Sagna L T'),
                  ),
                ],
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectTile(
    String key,
    Color cardBg,
    Color primaryText,
    Color secondaryText,
  ) {
    final subj = TimetableData.subjects[key]!;
    return GlassListTile(
      dense: prefs.compactRows,
      leading: prefs.showAvatars && subj.faculty.isNotEmpty
          ? FacultyAvatarStack(
              facultyNames: subj.faculty,
              size: 32,
              borderColor: cardBg,
            )
          : const Icon(CupertinoIcons.book, size: 20),
      title: Text(
        subj.title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: primaryText,
        ),
      ),
      subtitle: Text(
        '${subj.nba} · ${subj.code} · ${subj.faculty.join(', ')}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12, color: secondaryText),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF0A84FF).withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${subj.credits} Cr',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0A84FF),
          ),
        ),
      ),
    );
  }
}
