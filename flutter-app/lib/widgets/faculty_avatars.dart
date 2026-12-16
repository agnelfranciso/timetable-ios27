import 'package:flutter/cupertino.dart';
import '../models/timetable_data.dart';

class FacultyAvatarStack extends StatelessWidget {
  final List<String> facultyNames;
  final double size;
  final double overlap;
  final Color borderColor;

  const FacultyAvatarStack({
    super.key,
    required this.facultyNames,
    this.size = 28,
    this.overlap = 8,
    this.borderColor = const Color(0xFF1C1C1E),
  });

  @override
  Widget build(BuildContext context) {
    if (facultyNames.isEmpty) return const SizedBox.shrink();

    final count = facultyNames.length.clamp(1, 3);
    final totalWidth = size + (count - 1) * (size - overlap);

    return SizedBox(
      width: totalWidth,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < count; i++)
            Positioned(
              left: i * (size - overlap),
              child: _SingleAvatar(
                name: facultyNames[i],
                size: size,
                borderColor: borderColor,
              ),
            ),
        ],
      ),
    );
  }
}

class _SingleAvatar extends StatelessWidget {
  final String name;
  final double size;
  final Color borderColor;

  const _SingleAvatar({
    required this.name,
    required this.size,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final assetPath = TimetableData.facultyPhotos[name];
    final initials = _initials(name);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 1.5),
        color: const Color(0xFF2C2C2E),
      ),
      child: ClipOval(
        child: assetPath != null
            ? Image.asset(
                assetPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _InitialsFallback(
                  initials: initials,
                  size: size,
                ),
              )
            : _InitialsFallback(initials: initials, size: size),
      ),
    );
  }

  String _initials(String fullName) {
    final cleaned = fullName
        .replaceAll('Dr.', '')
        .replaceAll('Ms.', '')
        .replaceAll('Mr.', '')
        .trim();
    final parts = cleaned.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}

class _InitialsFallback extends StatelessWidget {
  final String initials;
  final double size;

  const _InitialsFallback({required this.initials, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF3A3A3C),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w600,
          color: CupertinoColors.white,
        ),
      ),
    );
  }
}
