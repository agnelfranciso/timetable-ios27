import 'dart:convert';
import 'dart:io';

class AppReleaseInfo {
  final String version;
  final int buildNumber;
  final int minSupportedBuild;
  final String apkUrl;
  final String githubRepoUrl;
  final String releaseNotes;
  final bool forceUpdate;

  const AppReleaseInfo({
    required this.version,
    required this.buildNumber,
    required this.minSupportedBuild,
    required this.apkUrl,
    required this.githubRepoUrl,
    required this.releaseNotes,
    required this.forceUpdate,
  });

  factory AppReleaseInfo.fromRow(Map<String, dynamic> row) => AppReleaseInfo(
        version: (row['version'] ?? '').toString(),
        buildNumber: int.tryParse('${row['build_number']}') ?? 1,
        minSupportedBuild: int.tryParse('${row['min_supported_build']}') ?? 1,
        apkUrl: (row['apk_url'] ?? '').toString(),
        githubRepoUrl: (row['github_repo_url'] ?? '').toString(),
        releaseNotes: (row['release_notes'] ?? '').toString(),
        forceUpdate: row['force_update'] == true || row['force_update'] == 'true',
      );
}

class AdminAnnouncement {
  final int id;
  final String title;
  final String message;
  final String badge;

  const AdminAnnouncement({
    required this.id,
    required this.title,
    required this.message,
    required this.badge,
  });

  factory AdminAnnouncement.fromRow(Map<String, dynamic> row) =>
      AdminAnnouncement(
        id: int.tryParse('${row['id']}') ?? 0,
        title: (row['title'] ?? '').toString(),
        message: (row['message'] ?? '').toString(),
        badge: (row['badge'] ?? 'Notice').toString(),
      );
}

class NeonSyncResult {
  final Map<String, dynamic>? timetableConfig;
  final AppReleaseInfo? latestRelease;
  final AdminAnnouncement? announcement;
  final bool success;

  const NeonSyncResult({
    this.timetableConfig,
    this.latestRelease,
    this.announcement,
    required this.success,
  });
}

class NeonSyncService {
  NeonSyncService._();
  static final NeonSyncService instance = NeonSyncService._();

  static const int currentBuildNumber = 4;
  static const String currentVersion = '2.2.0';

  static const String _endpoint =
      'https://ep-round-butterfly-bezvumvp-pooler.c-9.us-east-2.aws.neon.tech/sql';
  static const String _connString =
      'postgresql://student_reader:jec_s4_cs_readonly_2026@ep-round-butterfly-bezvumvp-pooler.c-9.us-east-2.aws.neon.tech/neondb?sslmode=require';

  Future<List<Map<String, dynamic>>> _query(String sql) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.postUrl(Uri.parse(_endpoint));
      req.headers.set('Content-Type', 'application/json');
      req.headers.set('Neon-Connection-String', _connString);
      req.add(utf8.encode(jsonEncode({'query': sql})));
      final res = await req.close().timeout(const Duration(seconds: 10));
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode < 200 || res.statusCode >= 300) {
        return const [];
      }
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final rows = decoded['rows'] as List<dynamic>? ?? const [];
      return rows.cast<Map<String, dynamic>>();
    } finally {
      client.close(force: true);
    }
  }

  Future<NeonSyncResult> syncAll() async {
    try {
      final results = await Future.wait([
        _query(
          'SELECT id, semester_label, batch_label, department, academic_year, '
          'college_name, total_credits, coordinators, timetable_coordinator, '
          'data_version, subjects_json, schedule_json '
          'FROM timetable_configs WHERE is_active = true '
          'ORDER BY updated_at DESC LIMIT 1',
        ),
        _query(
          'SELECT version, build_number, min_supported_build, apk_url, '
          'github_repo_url, release_notes, force_update '
          'FROM app_releases WHERE is_latest = true '
          'ORDER BY build_number DESC LIMIT 1',
        ),
        _query(
          'SELECT id, title, message, badge '
          'FROM admin_announcements WHERE is_active = true '
          'ORDER BY created_at DESC LIMIT 1',
        ),
      ]);

      final ttRows = results[0];
      final relRows = results[1];
      final annRows = results[2];

      return NeonSyncResult(
        timetableConfig: ttRows.isNotEmpty ? ttRows.first : null,
        latestRelease:
            relRows.isNotEmpty ? AppReleaseInfo.fromRow(relRows.first) : null,
        announcement:
            annRows.isNotEmpty ? AdminAnnouncement.fromRow(annRows.first) : null,
        success: ttRows.isNotEmpty || relRows.isNotEmpty,
      );
    } catch (_) {
      return const NeonSyncResult(success: false);
    }
  }
}
