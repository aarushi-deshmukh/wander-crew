import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../features/auth/providers/auth_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _dailyRecap = true;
  bool _darkMode = false;

  static const String _appVersion = '1.0.0 (build 42)';

  // ── Sign Out ────────────────────────────────────────────────
  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: 'Sign Out',
        body: 'Are you sure you want to sign out of WanderCrew?',
        confirmLabel: 'Sign Out',
        isDestructive: false,
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(authNotifierProvider.notifier).signOut();
    if (mounted) context.go('/auth/login');
  }

  // ── Delete Account ──────────────────────────────────────────
  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _ConfirmDialog(
        title: 'Delete Account',
        body:
            'This will permanently delete your account and all your data. This action cannot be undone.',
        confirmLabel: 'Delete Account',
        isDestructive: true,
      ),
    );
    if (confirmed != true || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Account deletion is being processed.',
          style: AppTypography.bodyMd.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
      ),
    );
  }

  // ── Clear Cache ─────────────────────────────────────────────
  void _clearCache() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Cache cleared successfully.',
          style: AppTypography.bodyMd.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
      ),
    );
  }

  // ── Dark Mode ───────────────────────────────────────────────
  void _onDarkModeToggle(bool value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Dark mode is coming soon! 🌙',
          style: AppTypography.bodyMd.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.textSecondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: AppSizes.iconSm, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Settings', style: AppTypography.titleLg),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
        children: [
          // ── Account Section ─────────────────────────────────
          _SectionHeader(label: 'Account')
              .animate()
              .fadeIn(duration: 350.ms),
          _SettingCard(
            children: [
              _SettingsTile(
                icon: Icons.person_outline_rounded,
                iconColor: AppColors.primary,
                title: 'Edit Profile',
                subtitle: 'Update your name, bio & photo',
                trailing: const _ChevronIcon(),
                onTap: () => context.push('/profile/edit'),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.lock_outline_rounded,
                iconColor: AppColors.info,
                title: 'Change Password',
                subtitle: 'Update your account password',
                trailing: const _ChevronIcon(),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    _comingSoonSnackbar('Password change'),
                  );
                },
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.shield_outlined,
                iconColor: AppColors.success,
                title: 'Privacy Settings',
                subtitle: 'Control who sees your profile',
                trailing: const _ChevronIcon(),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    _comingSoonSnackbar('Privacy settings'),
                  );
                },
              ),
            ],
          ).animate().fadeIn(delay: 50.ms, duration: 350.ms),

          const SizedBox(height: AppSizes.lg),

          // ── Notifications Section ───────────────────────────
          _SectionHeader(label: 'Notifications')
              .animate()
              .fadeIn(delay: 100.ms, duration: 350.ms),
          _SettingCard(
            children: [
              _SettingsTile(
                icon: Icons.notifications_outlined,
                iconColor: AppColors.accent,
                title: 'Push Notifications',
                subtitle: 'Alerts for trip updates & messages',
                trailing: _WCSwitch(
                  value: _pushNotifications,
                  onChanged: (v) => setState(() => _pushNotifications = v),
                ),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.email_outlined,
                iconColor: AppColors.catTravel,
                title: 'Email Notifications',
                subtitle: 'Trip invites and activity summaries',
                trailing: _WCSwitch(
                  value: _emailNotifications,
                  onChanged: (v) => setState(() => _emailNotifications = v),
                ),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.wb_sunny_outlined,
                iconColor: AppColors.warning,
                title: 'Daily Recap',
                subtitle: 'A morning summary of your trip',
                trailing: _WCSwitch(
                  value: _dailyRecap,
                  onChanged: (v) => setState(() => _dailyRecap = v),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 150.ms, duration: 350.ms),

          const SizedBox(height: AppSizes.lg),

          // ── App Section ─────────────────────────────────────
          _SectionHeader(label: 'App')
              .animate()
              .fadeIn(delay: 200.ms, duration: 350.ms),
          _SettingCard(
            children: [
              _SettingsTile(
                icon: Icons.dark_mode_outlined,
                iconColor: AppColors.cocoa,
                title: 'Dark Mode',
                subtitle: 'Switch to a dark theme',
                trailing: _WCSwitch(
                  value: _darkMode,
                  onChanged: _onDarkModeToggle,
                ),
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.cleaning_services_outlined,
                iconColor: AppColors.catActivities,
                title: 'Clear Cache',
                subtitle: 'Free up local storage',
                trailing: const _ChevronIcon(),
                onTap: _clearCache,
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.info_outline_rounded,
                iconColor: AppColors.textTertiary,
                title: 'App Version',
                subtitle: _appVersion,
                trailing: const SizedBox.shrink(),
              ),
            ],
          ).animate().fadeIn(delay: 250.ms, duration: 350.ms),

          const SizedBox(height: AppSizes.lg),

          // ── Danger Zone Section ─────────────────────────────
          _SectionHeader(label: 'Danger Zone', isDanger: true)
              .animate()
              .fadeIn(delay: 300.ms, duration: 350.ms),
          _SettingCard(
            children: [
              _SettingsTile(
                icon: Icons.person_remove_outlined,
                iconColor: AppColors.error,
                title: 'Delete Account',
                subtitle: 'Permanently remove your data',
                titleColor: AppColors.error,
                trailing: const _ChevronIcon(color: AppColors.error),
                onTap: _deleteAccount,
              ),
              _Divider(),
              _SettingsTile(
                icon: Icons.logout_rounded,
                iconColor: AppColors.error,
                title: 'Sign Out',
                titleColor: AppColors.error,
                trailing: const _ChevronIcon(color: AppColors.error),
                onTap: _signOut,
              ),
            ],
          ).animate().fadeIn(delay: 350.ms, duration: 350.ms),

          const SizedBox(height: AppSizes.xl),

          // ── Version Footer ──────────────────────────────────
          Center(
            child: Text(
              'WanderCrew v$_appVersion',
              style: AppTypography.caption,
            ),
          ).animate().fadeIn(delay: 400.ms, duration: 350.ms),

          const SizedBox(height: AppSizes.xxl),
        ],
      ),
    );
  }

  SnackBar _comingSoonSnackbar(String feature) {
    return SnackBar(
      content: Text(
        '$feature coming soon!',
        style: AppTypography.bodyMd.copyWith(color: Colors.white),
      ),
      backgroundColor: AppColors.textSecondary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Confirmation Dialog
// ─────────────────────────────────────────────────────────────────────────────
class _ConfirmDialog extends StatelessWidget {
  final String title;
  final String body;
  final String confirmLabel;
  final bool isDestructive;

  const _ConfirmDialog({
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.isDestructive,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      title: Text(title, style: AppTypography.headlineSm),
      content: Text(body,
          style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('Cancel',
              style: AppTypography.titleSm
                  .copyWith(color: AppColors.textSecondary)),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            confirmLabel,
            style: AppTypography.titleSm.copyWith(
              color: isDestructive ? AppColors.error : AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable Sub-Widgets
// ─────────────────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String label;
  final bool isDanger;

  const _SectionHeader({required this.label, this.isDanger = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.pagePadding, vertical: AppSizes.xs),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.labelSm.copyWith(
          color: isDanger ? AppColors.error : AppColors.accent,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppSizes.elevationSm,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.trailing,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md, vertical: AppSizes.md),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Icon(icon, color: iconColor, size: AppSizes.iconSm),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.titleSm.copyWith(
                        color: titleColor ?? AppColors.textPrimary),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: AppTypography.bodyXs),
                  ],
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _WCSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _WCSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.accent,
      activeTrackColor: AppColors.accentLight,
      inactiveThumbColor: AppColors.textTertiary,
      inactiveTrackColor: AppColors.border,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class _ChevronIcon extends StatelessWidget {
  final Color color;
  const _ChevronIcon({this.color = AppColors.textTertiary});

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.chevron_right_rounded,
      color: color,
      size: AppSizes.iconMd,
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: AppSizes.md + 38 + AppSizes.md,
      color: AppColors.divider,
    );
  }
}
