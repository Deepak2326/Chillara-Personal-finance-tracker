// profile_screen.dart — User settings and profile.
// Full implementation in Phase 1. Scaffold for now.

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Avatar
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.primaryLight,
                  child: Text(
                    'D',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Deepak', style: theme.textTheme.titleLarge),
                Text(
                  'deepak@example.com',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Divider(),

          // Settings items
          const _SettingsItem(icon: Icons.person_outline_rounded, title: 'Edit Profile'),
          const _SettingsItem(icon: Icons.notifications_none_rounded, title: 'Notifications'),
          const _SettingsItem(icon: Icons.dark_mode_outlined, title: 'Appearance'),
          const _SettingsItem(icon: Icons.lock_outline_rounded, title: 'Security'),
          const _SettingsItem(icon: Icons.help_outline_rounded, title: 'Help & Support'),
          const _SettingsItem(icon: Icons.info_outline_rounded, title: 'About Chillara'),
          const Divider(),
          _SettingsItem(
            icon: Icons.logout_rounded,
            title: 'Sign Out',
            color: AppColors.error,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  const _SettingsItem({
    required this.icon,
    required this.title,
    this.color,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.onSurface;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Icon(icon, color: effectiveColor),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: effectiveColor,
            ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.grey400,
        size: 20,
      ),
      onTap: onTap ?? () {},
    );
  }
}
