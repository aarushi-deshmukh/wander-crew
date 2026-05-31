import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../shared/widgets/wc_button.dart';
import '../../../shared/widgets/wc_text_field.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;

  int _countriesVisited = 0;
  bool _isSaving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _initFromProfile() {
    if (_initialized) return;
    final profileAsync = ref.read(authNotifierProvider);
    profileAsync.whenData((profile) {
      if (profile != null) {
        _fullNameController = TextEditingController(text: profile.fullName);
        _usernameController = TextEditingController(text: profile.username);
        _bioController = TextEditingController(text: profile.bio ?? '');
        _countriesVisited = profile.countriesVisited;
      } else {
        _fullNameController = TextEditingController();
        _usernameController = TextEditingController();
        _bioController = TextEditingController();
      }
    });
    if (!profileAsync.hasValue) {
      _fullNameController = TextEditingController();
      _usernameController = TextEditingController();
      _bioController = TextEditingController();
    }
    _initialized = true;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(authNotifierProvider.notifier).updateProfile(
            fullName: _fullNameController.text.trim(),
            username: _usernameController.text.trim(),
            bio: _bioController.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Profile updated successfully!',
              style: AppTypography.bodyMd.copyWith(color: Colors.white),
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to update profile. Please try again.',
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
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    _initFromProfile();
    final profileAsync = ref.watch(authNotifierProvider);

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
        title: Text('Edit Profile', style: AppTypography.titleLg),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.accent,
                    ),
                  )
                : Text(
                    'Save',
                    style: AppTypography.titleSm
                        .copyWith(color: AppColors.accent),
                  ),
          ),
          const SizedBox(width: AppSizes.xs),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (e, _) => Center(
          child: Text('Error loading profile',
              style: AppTypography.bodyMd
                  .copyWith(color: AppColors.error)),
        ),
        data: (_) => Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.pagePadding, vertical: AppSizes.lg),
            children: [
              // ── Avatar Picker ─────────────────────────────────
              _AvatarPicker().animate().fadeIn(duration: 400.ms).slideY(
                    begin: -0.2,
                    end: 0,
                    duration: 400.ms,
                  ),

              const SizedBox(height: AppSizes.xl),

              // ── Section label ─────────────────────────────────
              _SectionLabel(label: 'Basic Info')
                  .animate()
                  .fadeIn(delay: 100.ms, duration: 350.ms),

              const SizedBox(height: AppSizes.md),

              // ── Full Name ─────────────────────────────────────
              WCTextField(
                label: 'Full Name',
                hint: 'Your full name',
                controller: _fullNameController,
                prefixIcon: Icons.person_outline_rounded,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ).animate().fadeIn(delay: 150.ms, duration: 350.ms),

              const SizedBox(height: AppSizes.md),

              // ── Username ──────────────────────────────────────
              WCTextField(
                label: 'Username',
                hint: '@your_handle',
                controller: _usernameController,
                prefixIcon: Icons.alternate_email_rounded,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Username is required';
                  }
                  if (v.contains(' ')) return 'No spaces allowed';
                  return null;
                },
              ).animate().fadeIn(delay: 200.ms, duration: 350.ms),

              const SizedBox(height: AppSizes.md),

              // ── Bio ───────────────────────────────────────────
              WCTextField(
                label: 'Bio',
                hint: 'Tell your crew about yourself…',
                controller: _bioController,
                prefixIcon: Icons.edit_note_rounded,
                maxLines: 4,
              ).animate().fadeIn(delay: 250.ms, duration: 350.ms),

              const SizedBox(height: AppSizes.xl),

              // ── Travel Stats Section ──────────────────────────
              _SectionLabel(label: 'Travel Stats')
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 350.ms),

              const SizedBox(height: AppSizes.md),

              // ── Countries Stepper ─────────────────────────────
              _CountryStepper(
                value: _countriesVisited,
                onChanged: (v) => setState(() => _countriesVisited = v),
              ).animate().fadeIn(delay: 350.ms, duration: 350.ms),

              const SizedBox(height: AppSizes.xxl),

              // ── Save Button ───────────────────────────────────
              WCButton(
                label: 'Save Changes',
                onPressed: _isSaving ? null : _save,
                isLoading: _isSaving,
                variant: WCButtonVariant.primary,
              ).animate().fadeIn(delay: 400.ms, duration: 350.ms),

              const SizedBox(height: AppSizes.lg),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Avatar Picker Widget
// ─────────────────────────────────────────────────────────────────────────────
class _AvatarPicker extends StatefulWidget {
  const _AvatarPicker();

  @override
  State<_AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends State<_AvatarPicker> {
  void _onTap() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Photo picker coming soon!',
          style: AppTypography.bodyMd.copyWith(color: Colors.white),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: _onTap,
        child: Stack(
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                border: Border.all(
                  color: AppColors.border,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.person_rounded,
                  size: 56,
                  color: Colors.white54,
                ),
              ),
            ),
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section Label
// ─────────────────────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.labelSm.copyWith(
            color: AppColors.accent,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Expanded(
          child: Container(
            height: 1,
            color: AppColors.divider,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Countries Visited Stepper
// ─────────────────────────────────────────────────────────────────────────────
class _CountryStepper extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _CountryStepper({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md, vertical: AppSizes.md),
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
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: const Icon(
              Icons.public_rounded,
              color: AppColors.accent,
              size: AppSizes.iconMd,
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Countries Visited', style: AppTypography.titleSm),
                Text(
                  'How many countries have you explored?',
                  style: AppTypography.bodyXs,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          _StepButton(
            icon: Icons.remove_rounded,
            onTap: value > 0 ? () => onChanged(value - 1) : null,
          ),
          const SizedBox(width: AppSizes.sm),
          SizedBox(
            width: 36,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTypography.headlineSm
                  .copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          _StepButton(
            icon: Icons.add_rounded,
            onTap: value < 195 ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : AppColors.disabledBg,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? Colors.white : AppColors.disabledText,
        ),
      ),
    );
  }
}
