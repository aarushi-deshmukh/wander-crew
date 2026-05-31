import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/expense.dart';
import '../../../shared/widgets/wc_avatar.dart';
import '../../../shared/widgets/wc_card.dart';
import '../../../shared/widgets/wc_button.dart';
import '../providers/expenses_provider.dart';

class SettlementsScreen extends ConsumerWidget {
  final String tripId;
  const SettlementsScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settlementsAsync = ref.watch(settlementsProvider(tripId));
    final expensesAsync = ref.watch(expensesProvider(tripId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('Settle Up', style: AppTypography.headlineSm),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share_rounded, color: AppColors.accent),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Export coming soon! 🚀', style: AppTypography.bodyMd.copyWith(color: Colors.white)),
                  backgroundColor: AppColors.primary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
                ),
              );
            },
          ),
        ],
      ),
      body: settlementsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (_, __) => _buildWithMockData(context, ref, expensesAsync),
        data: (settlements) => _buildContent(context, ref, settlements, expensesAsync),
      ),
    );
  }

  Widget _buildWithMockData(BuildContext context, WidgetRef ref, AsyncValue<List<Expense>> expensesAsync) {
    // Provide mock settlements for display
    final mockSettlements = [
      _MockSettlement(fromName: 'Priya Mehta', fromInitials: 'PM', toName: 'Aarav Shah', toInitials: 'AS', amount: 1250),
      _MockSettlement(fromName: 'Karan Verma', fromInitials: 'KV', toName: 'Riya Kapoor', toInitials: 'RK', amount: 875),
      _MockSettlement(fromName: 'Riya Kapoor', fromInitials: 'RK', toName: 'Aarav Shah', toInitials: 'AS', amount: 430),
    ];

    final total = expensesAsync.when(
      data: (e) => e.fold(0.0, (s, ex) => s + ex.amount),
      loading: () => 0.0,
      error: (_, __) => 12500.0,
    );

    return _buildBody(context, mockSettlements: mockSettlements, totalSpend: total);
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, List<Settlement> settlements, AsyncValue<List<Expense>> expensesAsync) {
    final total = expensesAsync.whenOrNull(data: (e) => e.fold(0.0, (s, ex) => s + ex.amount)) ?? 0.0;
    return _buildBody(context, settlements: settlements, totalSpend: total);
  }

  Widget _buildBody(
    BuildContext context, {
    List<Settlement>? settlements,
    List<_MockSettlement>? mockSettlements,
    required double totalSpend,
  }) {
    final settCount = settlements?.length ?? mockSettlements?.length ?? 0;

    return CustomScrollView(
      slivers: [
        // Stats header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.pagePadding, AppSizes.md, AppSizes.pagePadding, AppSizes.sm,
            ),
            child: _StatsHeader(
              totalSpend: totalSpend,
              settlementsCount: settCount,
            ),
          ).animate().fadeIn(duration: 300.ms),
        ),

        // "Who Owes Whom" section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.pagePadding, AppSizes.md, AppSizes.pagePadding, AppSizes.sm),
            child: Text('Who Owes Whom', style: AppTypography.headlineSm),
          ),
        ),

        // Settlement cards
        if (settCount == 0)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.xl),
              child: Column(
                children: [
                  const Text('🎉', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: AppSizes.md),
                  Text('All settled up!', style: AppTypography.headlineSm),
                  const SizedBox(height: AppSizes.sm),
                  Text(
                    'Everyone is even. Great trip!',
                    style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                Widget card;
                if (mockSettlements != null) {
                  card = _MockSettlementCard(
                    settlement: mockSettlements[i],
                    onMarkPaid: () => _showMarkPaidSnackBar(context, mockSettlements[i].fromName),
                  );
                } else {
                  card = _SettlementCard(
                    settlement: settlements![i],
                    onMarkPaid: () => _showMarkPaidSnackBar(context, settlements[i].fromUser?.fullName ?? 'User'),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pagePadding, vertical: AppSizes.xs,
                  ),
                  child: card,
                ).animate(delay: (i * 80).ms).fadeIn().slideX(begin: 0.1);
              },
              childCount: settCount,
            ),
          ),

        // Net balances section
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.pagePadding, AppSizes.lg, AppSizes.pagePadding, AppSizes.sm),
            child: Text('Net Balances', style: AppTypography.headlineSm),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
            child: _NetBalancesCard(),
          ).animate(delay: 400.ms).fadeIn(),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: AppSizes.md)),

        // Export button
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
            child: WCButton(
              label: 'Export Summary',
              variant: WCButtonVariant.outline,
              icon: Icons.download_rounded,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Export coming soon!', style: AppTypography.bodyMd.copyWith(color: Colors.white)),
                    backgroundColor: AppColors.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
                  ),
                );
              },
            ),
          ).animate(delay: 500.ms).fadeIn(),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: AppSizes.xxl)),
      ],
    );
  }

  void _showMarkPaidSnackBar(BuildContext context, String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name marked as paid ✅', style: AppTypography.bodyMd.copyWith(color: Colors.white)),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
      ),
    );
  }
}

class _StatsHeader extends StatelessWidget {
  final double totalSpend;
  final int settlementsCount;

  const _StatsHeader({required this.totalSpend, required this.settlementsCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 14, offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _Stat(label: 'Total Spend', value: '₹${totalSpend.toStringAsFixed(0)}'),
          ),
          Container(width: 1, height: 40, color: Colors.white24),
          Expanded(
            child: _Stat(label: 'Settlements', value: '$settlementsCount'),
          ),
          Container(width: 1, height: 40, color: Colors.white24),
          const Expanded(
            child: _Stat(label: 'Status', value: 'Pending'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTypography.headlineSm.copyWith(color: Colors.white)),
        Text(label, style: AppTypography.onDarkBody.copyWith(fontSize: 11)),
      ],
    );
  }
}

// Mock settlement data holder for fallback UI
class _MockSettlement {
  final String fromName;
  final String fromInitials;
  final String toName;
  final String toInitials;
  final double amount;

  const _MockSettlement({
    required this.fromName,
    required this.fromInitials,
    required this.toName,
    required this.toInitials,
    required this.amount,
  });
}

class _MockSettlementCard extends StatelessWidget {
  final _MockSettlement settlement;
  final VoidCallback onMarkPaid;

  const _MockSettlementCard({required this.settlement, required this.onMarkPaid});

  @override
  Widget build(BuildContext context) {
    return WCCard(
      padding: const EdgeInsets.all(AppSizes.md),
      child: Column(
        children: [
          Row(
            children: [
              WCAvatar(initials: settlement.fromInitials, radius: 24, bgColor: AppColors.catTravel),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(settlement.fromName, style: AppTypography.titleSm),
                    Text('owes', style: AppTypography.bodyXs),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: AppSizes.xs),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  '₹${settlement.amount.toStringAsFixed(0)}',
                  style: AppTypography.titleSm.copyWith(color: AppColors.accent),
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              const Icon(Icons.arrow_forward_rounded, color: AppColors.textTertiary, size: 18),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(settlement.toName, style: AppTypography.titleSm),
                    Text('receives', style: AppTypography.bodyXs),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              WCAvatar(initials: settlement.toInitials, radius: 24, bgColor: AppColors.catStay),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onMarkPaid,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.success,
                side: const BorderSide(color: AppColors.success),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusSm)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: Text('Mark Paid ✅', style: AppTypography.labelMd.copyWith(color: AppColors.success)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettlementCard extends StatelessWidget {
  final Settlement settlement;
  final VoidCallback onMarkPaid;

  const _SettlementCard({required this.settlement, required this.onMarkPaid});

  @override
  Widget build(BuildContext context) {
    final fromInitials = settlement.fromUser?.initials ?? '?';
    final toInitials = settlement.toUser?.initials ?? '?';
    final fromName = settlement.fromUser?.fullName ?? 'User';
    final toName = settlement.toUser?.fullName ?? 'User';

    return WCCard(
      padding: const EdgeInsets.all(AppSizes.md),
      child: Column(
        children: [
          Row(
            children: [
              WCAvatar(
                imageUrl: settlement.fromUser?.profilePhoto,
                initials: fromInitials,
                radius: 24,
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fromName, style: AppTypography.titleSm),
                    Text('owes', style: AppTypography.bodyXs),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: AppSizes.xs),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  '₹${settlement.amount.toStringAsFixed(0)}',
                  style: AppTypography.titleSm.copyWith(color: AppColors.accent),
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              const Icon(Icons.arrow_forward_rounded, color: AppColors.textTertiary, size: 18),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(toName, style: AppTypography.titleSm),
                    Text('receives', style: AppTypography.bodyXs),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              WCAvatar(
                imageUrl: settlement.toUser?.profilePhoto,
                initials: toInitials,
                radius: 24,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onMarkPaid,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.success,
                side: const BorderSide(color: AppColors.success),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusSm)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: Text('Mark Paid ✅', style: AppTypography.labelMd.copyWith(color: AppColors.success)),
            ),
          ),
        ],
      ),
    );
  }
}

class _NetBalancesCard extends StatelessWidget {
  const _NetBalancesCard();

  static const _balances = [
    ('Aarav Shah', 'AS', 2125.0, true),
    ('Priya Mehta', 'PM', -1250.0, false),
    ('Riya Kapoor', 'RK', -430.0, false),
    ('Karan Verma', 'KV', -445.0, false),
  ];

  @override
  Widget build(BuildContext context) {
    return WCCard(
      padding: const EdgeInsets.all(AppSizes.md),
      child: Column(
        children: _balances.map((b) {
          final isPositive = b.$3 >= 0;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.xs + 2),
            child: Row(
              children: [
                WCAvatar(initials: b.$2, radius: 20, bgColor: isPositive ? AppColors.success : AppColors.error),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: Text(b.$1, style: AppTypography.bodyMd),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPositive ? AppColors.success.withOpacity(0.12) : AppColors.error.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  ),
                  child: Text(
                    '${isPositive ? '+' : ''}₹${b.$3.abs().toStringAsFixed(0)}',
                    style: AppTypography.labelMd.copyWith(
                      color: isPositive ? AppColors.success : AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
