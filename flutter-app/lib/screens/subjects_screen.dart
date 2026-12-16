import 'package:flutter/cupertino.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import '../models/timetable_data.dart';
import '../widgets/faculty_avatars.dart';
import 'slot_detail_sheet.dart';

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

    final topPad = MediaQuery.paddingOf(context).top + 60;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, topPad, 16, 120),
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
                          TimetableData.department,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: secondaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          TimetableData.semesterLabel,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${TimetableData.collegeName} · ${TimetableData.batchLabel}',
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
                          '${TimetableData.totalCredits}',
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
                margin: EdgeInsets.zero,
                children: [
                  for (final key in TimetableData.catalogKeys)
                    _buildSubjectTile(
                      context,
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
                margin: EdgeInsets.zero,
                children: [
                  GlassListTile(
                    leading: Icon(
                      CupertinoIcons.person_2,
                      size: 18,
                      color: secondaryText,
                    ),
                    title: Text(
                      'Class Coordinators',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: primaryText,
                      ),
                    ),
                    subtitle: Text(
                      TimetableData.coordinators,
                      style: TextStyle(fontSize: 12, color: secondaryText),
                    ),
                  ),
                  GlassListTile(
                    leading: Icon(
                      CupertinoIcons.calendar,
                      size: 18,
                      color: secondaryText,
                    ),
                    title: Text(
                      'Timetable Coordinator',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: primaryText,
                      ),
                    ),
                    subtitle: Text(
                      TimetableData.timetableCoordinator,
                      style: TextStyle(fontSize: 12, color: secondaryText),
                    ),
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
    BuildContext context,
    String key,
    Color cardBg,
    Color primaryText,
    Color secondaryText,
  ) {
    final subj = TimetableData.subjects[key]!;
    return GlassListTile(
      onTap: () => showSubjectDetailSheet(
        context: context,
        subject: subj,
        prefs: prefs,
      ),
      leading: SizedBox(
        width: 56,
        child: Align(
          alignment: Alignment.centerLeft,
          child: prefs.showAvatars && subj.facultyList.isNotEmpty
              ? FacultyAvatarStack(
                  facultyNames: subj.facultyList,
                  size: 32,
                  borderColor: cardBg,
                )
              : Icon(CupertinoIcons.book, size: 20, color: secondaryText),
        ),
      ),
      title: Text(
        subj.name,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: primaryText,
        ),
      ),
      subtitle: Text(
        '${subj.nba} · ${subj.code} · ${subj.faculty}',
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
