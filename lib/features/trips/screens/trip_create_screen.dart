import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../shared/widgets/wc_button.dart';
import '../../../shared/widgets/wc_text_field.dart';
import '../providers/trips_provider.dart';

class TripCreateScreen extends ConsumerStatefulWidget {
  const TripCreateScreen({super.key});

  @override
  ConsumerState<TripCreateScreen> createState() => _TripCreateScreenState();
}

class _TripCreateScreenState extends ConsumerState<TripCreateScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Step 1 controllers
  final _tripNameController = TextEditingController();
  final _destinationController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Step 2 state
  DateTime? _startDate;
  DateTime? _endDate;

  // Step 3 state (cover photo placeholder)
  bool _hasPhoto = false;

  final _dateFormatter = DateFormat('MMM d, yyyy');

  @override
  void dispose() {
    _tripNameController.dispose();
    _destinationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart ? (_startDate ?? now) : (_endDate ?? (_startDate ?? now).add(const Duration(days: 1)));
    final first = isStart ? now : (_startDate ?? now).add(const Duration(days: 1));
    final last = DateTime(now.year + 5);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(picked)) _endDate = null;
      } else {
        _endDate = picked;
      }
    });
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _tripNameController.text.trim().isNotEmpty &&
            _destinationController.text.trim().isNotEmpty;
      case 1:
        return _startDate != null && _endDate != null;
      case 2:
        return true; // photo optional
      case 3:
        return true;
      default:
        return false;
    }
  }

  Future<void> _handleNext() async {
    if (_currentStep < 3) {
      setState(() => _currentStep++);
    } else {
      await _createTrip();
    }
  }

  Future<void> _createTrip() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(tripsProvider.notifier).createTrip(
            tripName: _tripNameController.text.trim(),
            destination: _destinationController.text.trim(),
            description: _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
            startDate: _startDate!,
            endDate: _endDate!,
          );
      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create trip: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.primary),
          onPressed: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            } else {
              context.pop();
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Create Trip',
              style: AppTypography.titleLg.copyWith(color: AppColors.primary),
            ),
            Text(
              'Step ${_currentStep + 1} of 4',
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Progress Indicator
          _buildProgressBar(),

          // Step Content
          Expanded(
            child: Form(
              key: _formKey,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _buildCurrentStep(),
              ),
            ),
          ),

          // Navigation Buttons
          _buildNavButtons(),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding, vertical: AppSizes.md),
      child: Column(
        children: [
          Row(
            children: List.generate(4, (index) {
              final isCompleted = index < _currentStep;
              final isCurrent = index == _currentStep;
              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 4,
                        decoration: BoxDecoration(
                          color: isCompleted || isCurrent
                              ? AppColors.accent
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                        ),
                      ),
                    ),
                    if (index < 3) const SizedBox(width: AppSizes.xs),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: AppSizes.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final label in ['Info', 'Dates', 'Photo', 'Review'])
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: ['Info', 'Dates', 'Photo', 'Review'].indexOf(label) <= _currentStep
                        ? AppColors.accent
                        : AppColors.textTertiary,
                    fontWeight: ['Info', 'Dates', 'Photo', 'Review'].indexOf(label) == _currentStep
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      case 2:
        return _buildStep3();
      case 3:
        return _buildStep4();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      key: const ValueKey('step1'),
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSizes.md),
          Text('✈️ Basic Info', style: AppTypography.headlineMd)
              .animate().fadeIn(duration: 300.ms).slideY(begin: -0.2),
          const SizedBox(height: AppSizes.xs),
          Text(
            'Tell us about your adventure!',
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ).animate().fadeIn(duration: 300.ms, delay: 50.ms),
          const SizedBox(height: AppSizes.lg),
          WCTextField(
            label: 'Trip Name',
            hint: 'e.g. Bali Summer Vibes',
            controller: _tripNameController,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
          ).animate().fadeIn(duration: 300.ms, delay: 100.ms).slideY(begin: 0.2),
          const SizedBox(height: AppSizes.md),
          WCTextField(
            label: 'Destination',
            hint: 'e.g. Bali, Indonesia',
            controller: _destinationController,
            prefixIcon: Icons.location_on_outlined,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
          ).animate().fadeIn(duration: 300.ms, delay: 150.ms).slideY(begin: 0.2),
          const SizedBox(height: AppSizes.md),
          WCTextField(
            label: 'Description (optional)',
            hint: 'What\'s this trip all about?',
            controller: _descriptionController,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
          ).animate().fadeIn(duration: 300.ms, delay: 200.ms).slideY(begin: 0.2),
          const SizedBox(height: AppSizes.xl),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      key: const ValueKey('step2'),
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSizes.md),
          Text('📅 Trip Dates', style: AppTypography.headlineMd)
              .animate().fadeIn(duration: 300.ms).slideY(begin: -0.2),
          const SizedBox(height: AppSizes.xs),
          Text(
            'When are you going?',
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ).animate().fadeIn(duration: 300.ms, delay: 50.ms),
          const SizedBox(height: AppSizes.lg),
          _buildDateCard(
            label: 'Start Date',
            date: _startDate,
            icon: Icons.flight_takeoff_rounded,
            onTap: () => _pickDate(isStart: true),
          ).animate().fadeIn(duration: 300.ms, delay: 100.ms).slideY(begin: 0.2),
          const SizedBox(height: AppSizes.md),
          _buildDateCard(
            label: 'End Date',
            date: _endDate,
            icon: Icons.flight_land_rounded,
            onTap: () => _pickDate(isStart: false),
          ).animate().fadeIn(duration: 300.ms, delay: 150.ms).slideY(begin: 0.2),
          if (_startDate != null && _endDate != null) ...[
            const SizedBox(height: AppSizes.lg),
            Container(
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Row(
                children: [
                  const Text('🗓️', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: AppSizes.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Trip Duration', style: AppTypography.labelLg),
                      Text(
                        '${_endDate!.difference(_startDate!).inDays + 1} days',
                        style: AppTypography.headlineSm.copyWith(color: AppColors.accent),
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms, delay: 200.ms).scale(begin: const Offset(0.9, 0.9)),
          ],
        ],
      ),
    );
  }

  Widget _buildDateCard({
    required String label,
    required DateTime? date,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final hasDate = date != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: hasDate ? AppColors.primary.withValues(alpha: 0.05) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: hasDate ? AppColors.primary : AppColors.border,
            width: hasDate ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: hasDate ? AppColors.primary : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: Icon(icon, color: hasDate ? Colors.white : AppColors.textSecondary, size: 20),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTypography.caption),
                  const SizedBox(height: 2),
                  Text(
                    hasDate ? _dateFormatter.format(date!) : 'Tap to select date',
                    style: AppTypography.titleMd.copyWith(
                      color: hasDate ? AppColors.textPrimary : AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: hasDate ? AppColors.primary : AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3() {
    return SingleChildScrollView(
      key: const ValueKey('step3'),
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSizes.md),
          Text('📸 Cover Photo', style: AppTypography.headlineMd)
              .animate().fadeIn(duration: 300.ms).slideY(begin: -0.2),
          const SizedBox(height: AppSizes.xs),
          Text(
            'Add a beautiful cover for your trip',
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ).animate().fadeIn(duration: 300.ms, delay: 50.ms),
          const SizedBox(height: AppSizes.lg),
          GestureDetector(
            onTap: () => setState(() => _hasPhoto = !_hasPhoto),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 260,
              decoration: BoxDecoration(
                color: _hasPhoto ? AppColors.primary : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(
                  color: _hasPhoto ? AppColors.primary : AppColors.border,
                  width: 2,
                  style: _hasPhoto ? BorderStyle.solid : BorderStyle.solid,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: _hasPhoto
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppSizes.radiusLg - 2),
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,
                            ),
                            child: const Center(
                              child: Text('🏔️', style: TextStyle(fontSize: 80)),
                            ),
                          ),
                        ),
                        Positioned(
                          top: AppSizes.md,
                          right: AppSizes.md,
                          child: Container(
                            padding: const EdgeInsets.all(AppSizes.sm),
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                            ),
                            child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                          ),
                        ),
                        Positioned(
                          bottom: AppSizes.md,
                          left: AppSizes.md,
                          right: AppSizes.md,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.md,
                              vertical: AppSizes.sm,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black38,
                              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                            ),
                            child: Text(
                              'Photo selected ✓',
                              style: AppTypography.labelMd.copyWith(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: AppColors.shadow, blurRadius: 8),
                            ],
                          ),
                          child: const Icon(
                            Icons.add_a_photo_rounded,
                            size: 32,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.md),
                        Text(
                          'Tap to add cover photo',
                          style: AppTypography.titleMd.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          'From gallery or camera',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
            ),
          ).animate().fadeIn(duration: 400.ms, delay: 100.ms).scale(begin: const Offset(0.95, 0.95)),
          const SizedBox(height: AppSizes.lg),
          Container(
            padding: const EdgeInsets.all(AppSizes.md),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.info, size: 18),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: Text(
                    'You can always add or change the cover photo later.',
                    style: AppTypography.caption.copyWith(color: AppColors.info),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms, delay: 200.ms),
        ],
      ),
    );
  }

  Widget _buildStep4() {
    return SingleChildScrollView(
      key: const ValueKey('step4'),
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSizes.md),
          Text('🎉 Review & Create', style: AppTypography.headlineMd)
              .animate().fadeIn(duration: 300.ms).slideY(begin: -0.2),
          const SizedBox(height: AppSizes.xs),
          Text(
            'Everything look good?',
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
          ).animate().fadeIn(duration: 300.ms, delay: 50.ms),
          const SizedBox(height: AppSizes.lg),
          _buildReviewCard().animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.2),
          const SizedBox(height: AppSizes.xl),
        ],
      ),
    );
  }

  Widget _buildReviewCard() {
    final duration = (_startDate != null && _endDate != null)
        ? '${_endDate!.difference(_startDate!).inDays + 1} days'
        : 'N/A';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover photo preview
          Container(
            height: 160,
            decoration: BoxDecoration(
              gradient: _hasPhoto ? AppColors.primaryGradient : const LinearGradient(
                colors: [AppColors.khaki, AppColors.camel],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Text('🌍', style: TextStyle(fontSize: 64)),
                Positioned(
                  bottom: AppSizes.md,
                  left: AppSizes.md,
                  child: Text(
                    _tripNameController.text.isNotEmpty
                        ? _tripNameController.text
                        : 'Your Trip',
                    style: AppTypography.headlineMd.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _reviewRow(Icons.location_on_rounded, 'Destination',
                    _destinationController.text.isNotEmpty ? _destinationController.text : 'Not set'),
                const Divider(color: AppColors.divider, height: AppSizes.lg),
                _reviewRow(Icons.calendar_today_rounded, 'Start Date',
                    _startDate != null ? _dateFormatter.format(_startDate!) : 'Not set'),
                const Divider(color: AppColors.divider, height: AppSizes.lg),
                _reviewRow(Icons.flag_rounded, 'End Date',
                    _endDate != null ? _dateFormatter.format(_endDate!) : 'Not set'),
                const Divider(color: AppColors.divider, height: AppSizes.lg),
                _reviewRow(Icons.timelapse_rounded, 'Duration', duration),
                if (_descriptionController.text.isNotEmpty) ...[
                  const Divider(color: AppColors.divider, height: AppSizes.lg),
                  _reviewRow(Icons.description_rounded, 'Description', _descriptionController.text),
                ],
                const Divider(color: AppColors.divider, height: AppSizes.lg),
                _reviewRow(
                  _hasPhoto ? Icons.photo_rounded : Icons.photo_outlined,
                  'Cover Photo',
                  _hasPhoto ? 'Added ✓' : 'No photo (can add later)',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accent, size: 18),
        const SizedBox(width: AppSizes.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.caption),
            Text(value, style: AppTypography.titleMd),
          ],
        ),
      ],
    );
  }

  Widget _buildNavButtons() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        AppSizes.md,
        AppSizes.pagePadding,
        AppSizes.pagePadding + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: WCButton(
                label: 'Back',
                variant: WCButtonVariant.outline,
                onPressed: () => setState(() => _currentStep--),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: AppSizes.md),
          Expanded(
            flex: 2,
            child: WCButton(
              label: _currentStep == 3 ? '🚀 Create Trip' : 'Next →',
              isLoading: _isLoading,
              onPressed: _canProceed() ? _handleNext : null,
            ),
          ),
        ],
      ),
    );
  }
}
