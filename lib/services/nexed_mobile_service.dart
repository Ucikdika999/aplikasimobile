import 'package:dio/dio.dart';
import '../core/network/api_client.dart';

class NexedUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? nimOrNip;
  final int? semester;
  final String? prodi;

  const NexedUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.nimOrNip,
    this.semester,
    this.prodi,
  });

  factory NexedUser.fromJson(Map<String, dynamic> json) {
    return NexedUser(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Pengguna NexedAI').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'mahasiswa').toString(),
      nimOrNip: json['nimOrNip']?.toString(),
      semester: json['semester'] is int
          ? json['semester'] as int
          : int.tryParse('${json['semester'] ?? ''}'),
      prodi: json['prodi']?.toString(),
    );
  }
}

class NexedBadgeItem {
  final String id;
  final String code;
  final String title;
  final String description;
  final String tier;
  final bool unlocked;

  const NexedBadgeItem({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.tier,
    required this.unlocked,
  });

  factory NexedBadgeItem.fromJson(Map<String, dynamic> json) {
    return NexedBadgeItem(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      tier: (json['tier'] ?? 'Bronze').toString(),
      unlocked: json['unlocked'] == true,
    );
  }
}

class NexedUserStats {
  final int totalXp;
  final int weeklyXp;
  final int streakDays;
  final String level;

  const NexedUserStats({
    required this.totalXp,
    required this.weeklyXp,
    required this.streakDays,
    required this.level,
  });

  factory NexedUserStats.fromJson(Map<String, dynamic> json) {
    return NexedUserStats(
      totalXp: (json['totalXp'] as num?)?.toInt() ?? 0,
      weeklyXp: (json['weeklyXp'] as num?)?.toInt() ?? 0,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
      level: (json['level'] ?? 'Lvl 1 • Novice').toString(),
    );
  }
}

class AdaptiveStage {
  final String title;
  final String summary;
  final List<String> keyPoints;

  const AdaptiveStage({
    required this.title,
    required this.summary,
    required this.keyPoints,
  });
}

class NexedMobileService {
  NexedMobileService._();

  static Future<NexedUser> login(String email, String password) async {
    try {
      final res = await NexedApiClient.dio.post<Map<String, dynamic>>(
        '/api/auth/login',
        data: {'email': email.trim(), 'password': password, 'rememberMe': true},
      );
      final body = res.data ?? {};
      if (body['success'] == true && body['user'] is Map<String, dynamic>) {
        final token = body['token']?.toString();
        if (token != null && token.isNotEmpty) {
          await NexedApiClient.saveToken(token);
        }
        return NexedUser.fromJson(body['user'] as Map<String, dynamic>);
      }
      throw Exception(body['message']?.toString() ?? 'Login gagal.');
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response?.data['message']?.toString() ?? 'Email atau kata sandi salah.')
          : 'Tidak dapat terhubung ke server NexedAI.';
      throw Exception(msg);
    }
  }

  static Future<NexedUser> register({
    required String name,
    required String email,
    required String password,
    String? nimOrNip,
  }) async {
    try {
      final res = await NexedApiClient.dio.post<Map<String, dynamic>>(
        '/api/auth/register',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'role': 'mahasiswa',
          if (nimOrNip != null && nimOrNip.trim().isNotEmpty) 'nimOrNip': nimOrNip.trim(),
        },
      );
      final body = res.data ?? {};
      if (body['success'] == true && body['user'] is Map<String, dynamic>) {
        final token = body['token']?.toString();
        if (token != null && token.isNotEmpty) {
          await NexedApiClient.saveToken(token);
        }
        return NexedUser.fromJson(body['user'] as Map<String, dynamic>);
      }
      throw Exception(body['message']?.toString() ?? 'Pendaftaran gagal.');
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response?.data['message']?.toString() ?? 'Pendaftaran gagal.')
          : 'Tidak dapat terhubung ke server NexedAI.';
      throw Exception(msg);
    }
  }

  static Future<NexedUser?> restoreSession() async {
    final token = await NexedApiClient.readToken();
    if (token == null || token.isEmpty) return null;

    try {
      final res = await NexedApiClient.dio.get<Map<String, dynamic>>('/api/auth/me');
      final body = res.data ?? {};
      if (body['authenticated'] == true && body['user'] is Map<String, dynamic>) {
        return NexedUser.fromJson(body['user'] as Map<String, dynamic>);
      }
    } catch (_) {
      // Token expired or unreachable
    }
    return null;
  }

  static Future<void> logout() async {
    try {
      await NexedApiClient.dio.post('/api/auth/logout');
    } catch (_) {}
    await NexedApiClient.clearSession();
  }

  static Future<({NexedUserStats stats, List<NexedBadgeItem> badges})> fetchStatsAndBadges() async {
    NexedUserStats stats = const NexedUserStats(
      totalXp: 0,
      weeklyXp: 0,
      streakDays: 0,
      level: 'Lvl 1 • Novice',
    );
    List<NexedBadgeItem> badges = [];

    try {
      final results = await Future.wait([
        NexedApiClient.dio.get<Map<String, dynamic>>('/api/activities/stats'),
        NexedApiClient.dio.get<Map<String, dynamic>>('/api/gamification/badges'),
      ]);

      final statsData = results[0].data?['stats'];
      if (statsData is Map<String, dynamic>) {
        stats = NexedUserStats.fromJson(statsData);
      }

      final badgesRaw = results[1].data?['data'];
      if (badgesRaw is List) {
        badges = badgesRaw
            .whereType<Map<String, dynamic>>()
            .map(NexedBadgeItem.fromJson)
            .toList();
      }
    } catch (_) {
      // Keep safe defaults
    }

    return (stats: stats, badges: badges);
  }

  static Future<String> askAiTutor({
    required String moduleTitle,
    required String message,
  }) async {
    try {
      final res = await NexedApiClient.dio.post<Map<String, dynamic>>(
        '/api/modul/chat',
        data: {
          'moduleTitle': moduleTitle,
          'message': message,
          'moduleOverview': 'Pembelajaran adaptif mobile NexedAI untuk topik $moduleTitle.',
        },
      );
      final body = res.data ?? {};
      final reply = (body['reply'] ?? body['answer'] ?? body['response'] ?? '').toString();

      // Log activity so XP & streak sync with Web
      NexedApiClient.dio.post(
        '/api/activities',
        data: {
          'type': 'ai_tutor_chat',
          'title': 'Mobile AI Tutor: $moduleTitle',
          'description': message,
          'xpEarned': 15,
        },
      ).catchError((_) => Response(requestOptions: RequestOptions(path: '')));

      if (reply.isNotEmpty) return reply;
      return 'AI Tutor belum mengembalikan jawaban. Coba ulangi pertanyaan Anda.';
    } on DioException catch (e) {
      final errMsg = e.response?.data is Map
          ? (e.response?.data['error']?.toString() ?? 'Gagal menghubungi AI Tutor.')
          : 'Koneksi ke AI Tutor terputus. Pastikan server Next.js berjalan.';
      throw Exception(errMsg);
    }
  }

  static Future<({String summary, List<AdaptiveStage> stages})> analyzeTopic({
    required String title,
    required String prompt,
  }) async {
    try {
      final res = await NexedApiClient.dio.post<Map<String, dynamic>>(
        '/api/modul/analyze',
        data: {
          'title': title,
          'content': prompt,
          'userFocus': prompt,
        },
      );
      final body = res.data ?? {};
      final summary = (body['summary'] ?? body['overview'] ?? 'Peta belajar adaptif siap dipelajari.').toString();

      final rawStages = body['learningPath'] ?? body['stages'] ?? body['roadmap'];
      final List<AdaptiveStage> stages = [];
      if (rawStages is List) {
        for (final item in rawStages) {
          if (item is Map<String, dynamic>) {
            final points = (item['keyPoints'] as List?)?.map((e) => e.toString()).toList() ?? [];
            stages.add(
              AdaptiveStage(
                title: (item['title'] ?? 'Tahap Belajar').toString(),
                summary: (item['description'] ?? item['summary'] ?? '').toString(),
                keyPoints: points,
              ),
            );
          }
        }
      }

      return (summary: summary, stages: stages);
    } on DioException catch (_) {
      throw Exception('Gagal menganalisis topik dengan AI. Pastikan server NexedAI aktif.');
    }
  }
}
