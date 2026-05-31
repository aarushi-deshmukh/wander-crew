import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../providers/expenses_provider.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  final String tripId;
  const AddExpenseScreen({super.key, required this.tripId});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedCategory = 'food';
  String _selectedSplitType = 'equal';
  bool _isLoading = false;

  final _selectedMembers = <String>{};

  static const _categories = [
    ('food', '🍽️', 'Food'),
    ('travel', '✈️', 'Travel'),
    ('stay', '🏨', 'Stay'),
    ('shopping', '🛍️', 'Shopping'),
    ('activities', '🎯', 'Activities'),
    ('misc', '📦', 'Misc'),
  ];

  static const _splitTypes = [
    ('equal', 'Equal'),
    ('custom', 'Custom'),
    ('percentage', 'Percentage'),
    ('selected', 'Selected'),
  ];

  // Mock members for UI
  static const _mockMembers = [
    ('u1', 'Aarav Shah', 'AS'),
    ('u2', 'Priya Mehta', 'PM'),
    ('u3', 'Riya Kapoor', 'RK'),
    ('u4', 'Karan Verma', 'KV'),
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  double get _amount => double.tryParse(_amountController.text) ?? 0.0;
  double get _perPerson {
    final count = _showMemberList ? (_selectedMembers.isEmpty ? 1 : _selectedMembers.length) : _mockMembers.length;
    return _amount / count;
  }

  bool get _showMemberList => _selectedSplitType == 'selected' || _selectedSplitType == 'custom';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('Add Expense', style: AppTypography.headlineSm),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Amount input
            _AmountInput(controller: _amountController, onChanged: (_) => setState(() {}))
                .animate().fadeIn(duration: 300.ms).slideY(begin: -0.15),

            const SizedBox(height: AppSizes.lg),

            // Description
            Text('Description', style: AppTypography.titleSm),
            const SizedBox(height: AppSizes.sm),
            TextField(
              controller: _descController,
              style: AppTypography.bodyMd,
              decoration: InputDecoration(
                hintText: 'What was this expense for?',
                hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textHint),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                ),
                prefixIcon: const Icon(Icons.notes_rounded, color: AppColors.textTertiary),
              ),
            ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1),

            const SizedBox(height: AppSizes.lg),

            // Category selector
            Text('Category', style: AppTypography.titleSm),
            const SizedBox(height: AppSizes.sm),
            SizedBox(
              height: 70,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
                itemBuilder: (context, i) {
                  final cat = _categories[i];
                  final isSelected = _selectedCategory == cat.$1;
                  final color = AppColors.categoryColor(cat.$1);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 70,
                      decoration: BoxDecoration(
                        color: isSelected ? color.withOpacity(0.15) : AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(
                          color: isSelected ? color : AppColors.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(cat.$2, style: const TextStyle(fontSize: 22)),
                          const SizedBox(height: 2),
                          Text(
                            cat.$3,
                            style: AppTypography.bodyXs.copyWith(
                              color: isSelected ? color : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ).animate(delay: 150.ms).fadeIn(),

            const SizedBox(height: AppSizes.lg),

            // Split type
            Text('Split Type', style: AppTypography.titleSm),
            const SizedBox(height: AppSizes.sm),
            Row(
              children: _splitTypes.map((st) {
                final isSelected = _selectedSplitType == st.$1;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedSplitType = st.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: AppSizes.xs),
                      padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Text(
                        st.$2,
                        textAlign: TextAlign.center,
                        style: AppTypography.labelMd.copyWith(
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ).animate(delay: 200.ms).fadeIn(),

            // Member checklist
            if (_showMemberList) ...[
              const SizedBox(height: AppSizes.lg),
              Text('Select Members', style: AppTypography.titleSm),
              const SizedBox(height: AppSizes.sm),
              ..._mockMembers.map((m) {
                final isChecked = _selectedMembers.contains(m.$1);
                final amtOwed = _selectedSplitType == 'equal' && isChecked
                    ? '₹${(_amount / (_selectedMembers.isEmpty ? 1 : _selectedMembers.length)).toStringAsFixed(0)}'
                    : '';
                return CheckboxListTile(
                  value: isChecked,
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _selectedMembers.add(m.$1);
                    } else {
                      _selectedMembers.remove(m.$1);
                    }
                  }),
                  title: Text(m.$2, style: AppTypography.bodyMd),
                  secondary: CircleAvatar(
                    backgroundColor: AppColors.accent.withOpacity(0.2),
                    child: Text(m.$3, style: AppTypography.labelSm.copyWith(color: AppColors.accent)),
                  ),
                  subtitle: amtOwed.isNotEmpty
                      ? Text(amtOwed, style: AppTypography.bodyXs.copyWith(color: AppColors.success))
                      : null,
                  activeColor: AppColors.primary,
                  contentPadding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusSm)),
                );
              }),
            ],

            // Per-person note for equal split
            if (_selectedSplitType == 'equal' && _amount > 0) ...[
              const SizedBox(height: AppSizes.md),
              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.accent, size: 18),
                    const SizedBox(width: AppSizes.sm),
                    Text(
                      '₹${_perPerson.toStringAsFixed(0)} per person (${_mockMembers.length} members)',
                      style: AppTypography.bodySm.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSizes.xl),

            // Add button
            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              child: TextButton(
                onPressed: _isLoading ? null : _submitExpense,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text('Add Expense', style: AppTypography.buttonLg),
              ),
            ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.2),

            const SizedBox(height: AppSizes.xxl),
          ],
        ),
      ),
    );
  }

  Future<void> _submitExpense() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a valid amount', style: AppTypography.bodyMd.copyWith(color: Colors.white)),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final memberIds = _showMemberList && _selectedMembers.isNotEmpty
          ? _selectedMembers.toList()
          : _mockMembers.map((m) => m.$1).toList();

      final perAmount = amount / memberIds.length;
      final participants = memberIds
          .map((id) => {'user_id': id, 'amount_owed': perAmount})
          .toList();

      await ref.read(expensesProvider(widget.tripId).notifier).addExpense(
        amount: amount,
        category: _selectedCategory,
        splitType: _selectedSplitType,
        description: _descController.text.trim().isNotEmpty ? _descController.text.trim() : null,
        participants: participants,
      );

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class _AmountInput extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _AmountInput({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.xl, horizontal: AppSizes.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        boxShadow: [
          BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '₹',
            style: AppTypography.headlineLg.copyWith(
              color: AppColors.accent,
              fontSize: 36,
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          Flexible(
            child: IntrinsicWidth(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                style: AppTypography.displayLg.copyWith(
                  fontSize: 48,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
                decoration: const InputDecoration(
                  hintText: '0',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
