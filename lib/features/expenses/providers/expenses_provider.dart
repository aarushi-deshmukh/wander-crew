import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/expense.dart';
import '../../../core/services/supabase_service.dart';

class ExpensesNotifier extends FamilyAsyncNotifier<List<Expense>, String> {
  @override
  Future<List<Expense>> build(String tripId) async => _fetchExpenses(tripId);

  Future<List<Expense>> _fetchExpenses(String tripId) async {
    final data = await SupabaseService.client
        .from('expenses')
        .select('''
          *,
          profiles!paid_by(id, username, full_name, profile_photo),
          expense_participants(
            id, expense_id, user_id, amount_owed, is_settled,
            profiles(id, username, full_name, profile_photo)
          )
        ''')
        .eq('trip_id', tripId)
        .order('created_at', ascending: false);

    return data.map((e) => Expense.fromJson(e)).toList();
  }

  Future<void> addExpense({
    required double amount,
    required String category,
    required String splitType,
    String? description,
    required List<Map<String, dynamic>> participants,
  }) async {
    final userId = SupabaseService.currentUserId!;

    final expense = await SupabaseService.client
        .from('expenses')
        .insert({
          'trip_id':    arg,
          'amount':     amount,
          'category':   category,
          'paid_by':    userId,
          'split_type': splitType,
          'description': description,
        })
        .select()
        .single();

    // Insert participants
    final expenseId = expense['id'] as String;
    for (final p in participants) {
      await SupabaseService.client.from('expense_participants').insert({
        'expense_id':  expenseId,
        'user_id':     p['user_id'],
        'amount_owed': p['amount_owed'],
      });
    }

    ref.invalidateSelf();
  }

  Future<void> deleteExpense(String expenseId) async {
    await SupabaseService.client.from('expenses').delete().eq('id', expenseId);
    ref.invalidateSelf();
  }
}

final expensesProvider =
    AsyncNotifierProviderFamily<ExpensesNotifier, List<Expense>, String>(
        ExpensesNotifier.new);

// ── Settlements ───────────────────────────────────────────────
final settlementsProvider =
    FutureProvider.family<List<Settlement>, String>((ref, tripId) async {
  final data = await SupabaseService.client.rpc(
    'calculate_settlements',
    params: {'p_trip_id': tripId},
  );
  return (data as List).map((e) => Settlement.fromJson(e)).toList();
});

// ── Trip total spend ──────────────────────────────────────────
final tripTotalSpendProvider =
    Provider.family<double, List<Expense>>((ref, expenses) {
  return expenses.fold(0.0, (sum, e) => sum + e.amount);
});
