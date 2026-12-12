import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/sync_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/transactions_provider.dart';
import '../../utils/constants.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final allTxns = ref.watch(transactionsProvider);
    final totalIncome = allTxns
        .where((t) => t.isIncome)
        .fold<double>(0, (s, t) => s + t.amount);
    final totalExpenses = allTxns
        .where((t) => t.isExpense)
        .fold<double>(0, (s, t) => s + t.amount);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.surface,
        title: Text('Profile',
            style: TextStyle(color: context.textPrimary)),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        children: [
          // ── Avatar + name + edit ─────────────────────
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingL),
            decoration: BoxDecoration(
              color: context.surface,
              borderRadius:
                  BorderRadius.circular(AppConstants.radiusL),
              boxShadow: [
                BoxShadow(
                    color: context.cardShadow, blurRadius: 10)
              ],
            ),
            child: Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 36,
                  backgroundColor:
                      AppConstants.primaryColor.withValues(alpha: 0.15),
                  child: Text(
                    _initials(user?.displayName),
                    style: const TextStyle(
                      color: AppConstants.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: AppConstants.fontSizeXL,
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.displayName ?? 'User',
                        style: TextStyle(
                          fontSize: AppConstants.fontSizeL,
                          fontWeight: FontWeight.bold,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '',
                        style: TextStyle(
                          fontSize: AppConstants.fontSizeS,
                          color: context.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppConstants.accentColor
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(
                              AppConstants.radiusXXL),
                        ),
                        child: const Text(
                          '✓ Verified',
                          style: TextStyle(
                            fontSize: AppConstants.fontSizeXS,
                            color: AppConstants.accentColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Task #2: Edit button
                IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      color: AppConstants.primaryColor),
                  onPressed: () =>
                      _showEditNameDialog(context, ref, user),
                  tooltip: 'Edit name',
                ),
              ],
            ),
          ),

          const SizedBox(height: AppConstants.spacingL),

          // ── Stats ────────────────────────────────────
          Row(
            children: [
              _StatCard(
                  label: 'Transactions',
                  value: '${allTxns.length}'),
              const SizedBox(width: AppConstants.spacingM),
              _StatCard(
                  label: 'Total Income',
                  value: '₹${_fmt(totalIncome)}'),
              const SizedBox(width: AppConstants.spacingM),
              _StatCard(
                  label: 'Total Spent',
                  value: '₹${_fmt(totalExpenses)}'),
            ],
          ),

          const SizedBox(height: AppConstants.spacingL),

          // ── Preferences ──────────────────────────────
          _SectionHeader(title: 'Preferences'),
          _SettingsTile(
            icon: Icons.dark_mode_outlined,
            title: 'Appearance',
            subtitle: ref.watch(themeProvider) == ThemeMode.dark
                ? 'Dark theme'
                : 'Light theme',
            trailing: Switch(
              value: ref.watch(themeProvider) == ThemeMode.dark,
              onChanged: (_) =>
                  ref.read(themeProvider.notifier).toggle(),
              activeThumbColor: AppConstants.primaryColor,
            ),
            onTap: () => ref.read(themeProvider.notifier).toggle(),
          ),
          _SettingsTile(
            icon: Icons.currency_rupee,
            title: 'Currency',
            subtitle: 'Indian Rupee (₹)',
            onTap: () => _showComingSoon(context),
          ),
          _SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Manage alerts',
            onTap: () => _showComingSoon(context),
          ),

          const SizedBox(height: AppConstants.spacingM),
          _SectionHeader(title: 'Data'),
          _SettingsTile(
            icon: Icons.download_outlined,
            title: 'Export Data',
            subtitle: 'Coming in Phase 2',
            onTap: () => _showComingSoon(context),
          ),
          _SettingsTile(
            icon: Icons.backup_outlined,
            title: 'Backup & Sync',
            subtitle: 'Data is saved to your account',
            onTap: () => _syncNow(context, ref),
          ),
          _SettingsTile(
            icon: Icons.delete_outline,
            title: 'Clear All Data',
            subtitle: 'Permanently delete all transactions',
            onTap: () => _confirmClearData(context, ref),
            isDestructive: true,
          ),

          const SizedBox(height: AppConstants.spacingM),
          _SectionHeader(title: 'About'),
          _SettingsTile(
            icon: Icons.info_outline,
            title: 'About Chillara',
            subtitle: 'Version 1.0.0  •  Phase 1 MVP',
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () => _showComingSoon(context),
          ),

          const SizedBox(height: AppConstants.spacingL),

          // ── Logout ───────────────────────────────────
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context, ref),
            icon: const Icon(Icons.logout,
                color: AppConstants.errorColor),
            label: const Text(
              'Logout',
              style: TextStyle(
                color: AppConstants.errorColor,
                fontWeight: FontWeight.w600,
                fontSize: AppConstants.fontSizeM,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                  vertical: AppConstants.spacingM),
              side: const BorderSide(color: AppConstants.errorColor),
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(AppConstants.radiusM),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingXXL),
        ],
      ),
    );
  }

  // Task #2: Edit display name dialog
  void _showEditNameDialog(
      BuildContext context, WidgetRef ref, fb.User? user) {
    final controller =
        TextEditingController(text: user?.displayName ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Display name',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isEmpty) return;
              Navigator.pop(ctx);
              try {
                await user?.updateDisplayName(newName);
                // Reload Firebase user so Riverpod stream emits the update
                await ref.read(authServiceProvider).reloadUser();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Name updated'),
                      backgroundColor: AppConstants.accentColor,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text('Save',
                style: TextStyle(
                    color: AppConstants.primaryColor,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Logout',
                style:
                    TextStyle(color: AppConstants.errorColor)),
          ),
        ],
      ),
    );
  }

  void _confirmClearData(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
            'This will permanently delete all your transactions '
            'from this device and your cloud account. '
            'This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref
                  .read(transactionsNotifierProvider.notifier)
                  .deleteAll();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All data cleared')),
              );
            },
            child: const Text('Delete All',
                style: TextStyle(
                    color: AppConstants.errorColor)),
          ),
        ],
      ),
    );
  }

  Future<void> _syncNow(BuildContext context, WidgetRef ref) async {
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to sync your data')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Syncing with cloud…')),
    );

    try {
      await ref.read(syncServiceProvider).fullSync(uid);
      ref.invalidate(categoryBudgetsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your data is synced to your account'),
            backgroundColor: AppConstants.accentColor,
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sync failed. Check your internet connection.'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coming in a future update')),
    );
  }

  static String _initials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  static String _fmt(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }
}

// ── Sub-widgets ───────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label, value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: AppConstants.spacingM,
            horizontal: AppConstants.spacingS),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          boxShadow: [
            BoxShadow(
                color: context.cardShadow, blurRadius: 6)
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: AppConstants.fontSizeM,
                fontWeight: FontWeight.bold,
                color: AppConstants.primaryColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: AppConstants.fontSizeXS,
                color: context.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          vertical: AppConstants.spacingS),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: AppConstants.fontSizeXS,
          fontWeight: FontWeight.w700,
          color: context.textSecondary,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isDestructive;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.isDestructive = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? AppConstants.errorColor
        : context.textPrimary;

    return Container(
      margin:
          const EdgeInsets.only(bottom: AppConstants.spacingS),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: ListTile(
        leading: Icon(icon, color: color, size: 22),
        title: Text(title,
            style: TextStyle(
                fontSize: AppConstants.fontSizeM,
                color: color,
                fontWeight: FontWeight.w500)),
        subtitle: subtitle != null
            ? Text(subtitle!,
                style: TextStyle(
                    fontSize: AppConstants.fontSizeXS,
                    color: context.textSecondary))
            : null,
        trailing: trailing ??
            Icon(Icons.chevron_right,
                color: context.textSecondary, size: 20),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(AppConstants.radiusM),
        ),
      ),
    );
  }
}
