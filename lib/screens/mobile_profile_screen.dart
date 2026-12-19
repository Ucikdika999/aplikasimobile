import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../services/nexed_mobile_service.dart';

class MobileProfileScreen extends StatelessWidget {
  final NexedUser user;
  final NexedUserStats stats;
  final VoidCallback onLogout;

  const MobileProfileScreen({
    super.key,
    required this.user,
    required this.stats,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final initials = user.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .map((s) => s[0].toUpperCase())
        .take(2)
        .join();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Identity Bento Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface(isDark),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderColor(isDark)),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.buttonPrimary(isDark),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials.isEmpty ? 'NX' : initials,
                  style: TextStyle(
                    color: AppColors.buttonText(isDark),
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary(isDark),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _chip(isDark, user.role.toUpperCase()),
                        if (user.nimOrNip != null && user.nimOrNip!.isNotEmpty)
                          _chip(isDark, 'ID: ${user.nimOrNip}'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Academic & Sync Info Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface(isDark),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderColor(isDark)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informasi Akun & Sinkronisasi',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 14),
              _infoRow(isDark, 'Program Studi', user.prodi ?? 'D3 Teknik Informatika'),
              _infoRow(isDark, 'Semester', '${user.semester ?? 4}'),
              _infoRow(isDark, 'Level & XP', '${stats.level} (${stats.totalXp} XP)'),
              _infoRow(isDark, 'Endpoint Server', AppConstants.apiBaseUrl),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Preferences: Dark/Light Mode
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface(isDark),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderColor(isDark)),
          ),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: isDark,
            onChanged: (_) => AppTheme.toggleTheme(),
            title: Text(
              'Mode Gelap',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary(isDark),
              ),
            ),
            subtitle: Text(
              'Selaraskan tampilan dengan tema web NexedAI',
              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary(isDark)),
            ),
            secondary: Icon(
              isDark ? Icons.nightlight_round : Icons.wb_sunny_rounded,
              color: isDark ? AppColors.amberBadge : AppColors.textPrimary(isDark),
            ),
          ),
        ),
        const SizedBox(height: 24),

        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: onLogout,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: BorderSide(color: AppColors.error.withValues(alpha: 0.4)),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Keluar dari Akun'),
          ),
        ),
      ],
    );
  }

  Widget _chip(bool isDark, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.pillBg(isDark),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderColor(isDark)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary(isDark),
        ),
      ),
    );
  }

  Widget _infoRow(bool isDark, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary(isDark)),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary(isDark),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
