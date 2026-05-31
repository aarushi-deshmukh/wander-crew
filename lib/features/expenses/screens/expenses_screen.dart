import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/expense.dart';
import '../../../shared/widgets/wc_card.dart';
import '../../../shared/widgets/wc_button.dart';
import '../providers/expenses_provider.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  final String tripId;
  const ExpensesScreen({super.key, required this.tripId});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  String _selectedCategory = 'all';

  static const _categories = [
    ('all', 'All', ''),
    ('food', 'Food', '🍽️'),
    ('travel', 'Travel', '✈️'),
    ('stay', 'Stay', '🏨'),
    ('shopping', 'Shopping', '🛍️'),
    ('activities', 'Activities', '🎯'),
    ('misc', 'Misc', '📦'),
  ];

  static String _categoryEmoji(String cat) {
    for (final c in _categories) {
      if (c.$1 == cat) return c.$3;
    }
    return '📦';
  }

  @override
  Widget build(BuildContext context) {
    final expensesAsync = ref.watch(expensesProvider(widget.tripId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('Expenses', style: AppTypography.headlineSm),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/trip/${widget.tripId}/expenses/add'),
            icon: const Icon(Icons.add_rounded, color: AppColors.accent),
            label: Text('Add', style: AppTypography.titleSm.copyWith(color: AppColors.accent)),
          ),
        ],
      ),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, _) => Center(child: Text('Error: $e', style: AppTypography.bodyMd)),
        data: (expenses) {
          final filtered = _selectedCategory == 'all'
              ? expenses
              : expenses.where((e) => e.category == _selectedCategory).toList();

          final total = expenses.fold(0.0, (s, e) => s + e.amount);
          final myShare = total / (expenses.isEmpty ? 1 : 2);

          return CustomScrollView(
            slivers: [
              // Summary card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.pagePadding, AppSizes.md,
                    AppSizes.pagePadding, AppSizes.sm,
                  ),
                  child: _SummaryCard(
                    total: total,
                    myShare: myShare,
                    othersOwe: myShare * 0.6,
                  ),
                ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2),
              ),

              // Category filter chips
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
                    itemBuilder: (context, i) {
                      final cat = _categories[i];
                      final isSelected = _selectedCategory == cat.$1;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat.$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.md, vertical: AppSizes.xs + 2,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : AppColors.surface,
                            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          child: Text(
                            cat.$3.isEmpty ? cat.$2 : '${cat.$3} ${cat.$2}',
                            style: AppTypography.labelMd.copyWith(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSizes.md)),

              // Expense list
              filtered.isEmpty
                  ? SliverFillRemaining(
                      child: WCEmptyState(
                        emoji: '💸',
                        title: 'No expenses yet',
                        subtitle: 'Tap + Add to log your first expense',
                        actionLabel: 'Add Expense',
                        onAction: () => context.push('/trip/${widget.tripId}/expenses/add'),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          final expense = filtered[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.pagePadding,
                              vertical: AppSizes.xs,
                            ),
                            child: _ExpenseTile(
                              expense: expense,
                              onDelete: () => _confirmDelete(context, expense.id),
                            ),
                          ).animate(delay: (i * 50).ms).fadeIn().slideX(begin: 0.1);
                        },
                        childCount: filtered.length,
                      ),
                    ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSizes.xl)),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String expenseId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
        title: Text('Delete Expense', style: AppTypography.headlineSm),
        content: Text(
          'Are you sure you want to delete this expense? This action cannot be undone.',
          style: AppTypography.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: AppTypography.bodyMd.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(expensesProvider(widget.tripId).notifier).deleteExpense(expenseId);
    }
  }
}

class _SummaryCard extends StatelessWidget {
  final double total;
  final double myShare;
  final double othersOwe;

  const _SummaryCard({
    required this.total,
    required this.myShare,
    required this.othersOwe,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Text('Total Spend', style: AppTypography.onDarkBody),
          const SizedBox(height: AppSizes.xs),
          Text(
            '₹${total.toStringAsFixed(0)}',
            style: AppTypography.displayMd.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSizes.md),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'Your Share',
                  value: '₹${myShare.toStringAsFixed(0)}',
                  icon: Icons.person_outline_rounded,
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white24),
              Expanded(
                child: _StatItem(
                  label: 'Others Owe',
                  value: '₹${othersOwe.toStringAsFixed(0)}',
                  icon: Icons.group_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.titleMd.copyWith(color: Colors.white)),
        Text(label, style: AppTypography.bodyXs.copyWith(color: Colors.white60)),
      ],
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  final Expense expense;
  final VoidCallback onDelete;

  const _ExpenseTile({required this.expense, required this.onDelete});

  static const _categoryEmojis = {
    'food': '🍽️',
    'travel': '✈️',
    'stay': '🏨',
    'shopping': '🛍️',
    'activities': '🎯',
    'misc': '📦',
  };

  @override
  Widget build(BuildContext context) {
    final emoji = _categoryEmojis[expense.category] ?? '📦';
    final catColor = AppColors.categoryColor(expense.category);
    final payerName = expense.payer?.fullName ?? 'Someone';
    final participantCount = expense.participants?.length ?? 1;

    return GestureDetector(
      onLongPress: onDelete,
      child: WCCard(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Row(
          children: [
            // Category icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: catColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: AppSizes.md),
            // Description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.description ?? expense.category,
                    style: AppTypography.titleSm,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Paid by $payerName • Split $participantCount ways',
                    style: AppTypography.bodyXs,
                  ),
                  Text(
                    _formatDate(expense.createdAt),
                    style: AppTypography.bodyXs.copyWith(color: AppColors.textTertiary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            // Amount
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${expense.amount.toStringAsFixed(0)}',
                  style: AppTypography.titleMd.copyWith(color: AppColors.primary),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: catColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  ),
                  child: Text(
                    expense.category,
                    style: AppTypography.bodyXs.copyWith(color: catColor, fontSize: 10),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${months[dt.month - 1]}';
  }
}
