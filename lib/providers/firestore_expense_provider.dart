import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../models/expense.dart';
import '../models/transaction_type.dart';
import '../models/financial_summary.dart';

class FirestoreExpenseProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Expense> _expenses = [];
  bool _isLoading = false;
  StreamSubscription? _authSubscription;

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;

  FirestoreExpenseProvider() {
    _setupAuthListener();
  }

  void _setupAuthListener() {
    _authSubscription?.cancel();
    _authSubscription = _auth.authStateChanges().listen((User? user) {
      debugPrint('Auth state changed: ${user?.email}');
      if (user != null) {
        debugPrint('User logged in, loading expenses...');
        loadExpenses();
      } else {
        debugPrint('User logged out, clearing expenses');
        _expenses = [];
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      debugPrint('=== Loading Expenses ===');
      debugPrint('User UID: ${user?.uid}');
      debugPrint('User Email: ${user?.email}');

      if (user == null) {
        debugPrint('No user - clearing expenses');
        _expenses = [];
        _isLoading = false;
        notifyListeners();
        return;
      }

      final snapshot =
          await _firestore
              .collection('expenses')
              .where('uid', isEqualTo: user.uid)
              .orderBy('date', descending: true)
              .get();

      debugPrint('Found ${snapshot.docs.length} expenses');

      _expenses =
          snapshot.docs.map((doc) {
            try {
              debugPrint('Expense: ${doc['title']} - ₹${doc['amount']}');
              final isIncome = doc['isIncome'] ?? false;
              final typeString = doc['type'] as String?;

              // If type field doesn't exist, infer from isIncome
              final type =
                  typeString != null
                      ? TransactionType.fromString(typeString)
                      : (isIncome
                          ? TransactionType.income
                          : TransactionType.expense);

              return Expense(
                id: doc['id'] ?? doc.id,
                title: doc['title'] ?? '',
                amount: (doc['amount'] ?? 0).toDouble(),
                date: (doc['date'] as Timestamp).toDate(),
                category: doc['category'] ?? 'Other',
                isIncome: isIncome,
                type: type,
              );
            } catch (e) {
              debugPrint('Error parsing expense: $e');
              // Return a default expense if parsing fails
              return Expense(
                id: doc['id'] ?? doc.id,
                title: doc['title'] ?? 'Unknown',
                amount: (doc['amount'] ?? 0).toDouble(),
                date: (doc['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
                category: doc['category'] ?? 'Other',
                isIncome: doc['isIncome'] ?? false,
                type: TransactionType.expense,
              );
            }
          }).toList();

      debugPrint('Total loaded: ${_expenses.length}');
    } catch (e) {
      debugPrint('Error loading expenses from Firestore: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  double get totalBalance {
    double balance = 0;
    for (var expense in _expenses) {
      if (expense.isIncome) {
        balance += expense.amount;
      } else {
        balance -= expense.amount;
      }
    }
    return balance;
  }

  double get totalIncome {
    return _expenses
        .where((e) => e.isIncome)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get totalExpense {
    return _expenses
        .where((e) => !e.isIncome)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  // Savings calculations
  double get totalSavingsDeposits {
    return _expenses
        .where((e) => e.type == TransactionType.savingsDeposit)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get totalSavingsWithdrawals {
    return _expenses
        .where((e) => e.type == TransactionType.savingsWithdrawal)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get savingsBalance {
    final balance = totalSavingsDeposits - totalSavingsWithdrawals;
    return balance.clamp(0, double.infinity);
  }

  // Get financial summary
  FinancialSummary getFinancialSummary() {
    return FinancialSummary.calculate(
      income: totalIncome,
      expense: totalExpense,
      savingsDeposits: totalSavingsDeposits,
      savingsWithdrawals: totalSavingsWithdrawals,
    );
  }

  // Get financial summary for a specific month
  FinancialSummary getFinancialSummaryForMonth(DateTime month) {
    final monthExpenses = getExpensesByMonth(month);

    final income = monthExpenses
        .where((e) => e.type == TransactionType.income)
        .fold(0.0, (sum, e) => sum + e.amount);

    final expense = monthExpenses
        .where((e) => e.type == TransactionType.expense)
        .fold(0.0, (sum, e) => sum + e.amount);

    final savingsDeposits = monthExpenses
        .where((e) => e.type == TransactionType.savingsDeposit)
        .fold(0.0, (sum, e) => sum + e.amount);

    final savingsWithdrawals = monthExpenses
        .where((e) => e.type == TransactionType.savingsWithdrawal)
        .fold(0.0, (sum, e) => sum + e.amount);

    return FinancialSummary.calculate(
      income: income,
      expense: expense,
      savingsDeposits: savingsDeposits,
      savingsWithdrawals: savingsWithdrawals,
    );
  }

  List<Expense> getRecentExpenses() {
    final sorted = List<Expense>.from(_expenses);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(10).toList();
  }

  Map<String, double> getCategoryExpenses() {
    Map<String, double> categoryMap = {};
    for (var expense in _expenses.where((e) => !e.isIncome)) {
      categoryMap[expense.category] =
          (categoryMap[expense.category] ?? 0) + expense.amount;
    }
    return categoryMap;
  }

  List<Expense> getExpensesByMonth(DateTime month) {
    return _expenses.where((expense) {
      return expense.date.year == month.year &&
          expense.date.month == month.month;
    }).toList();
  }

  List<Expense> getCurrentMonthExpenses() {
    final now = DateTime.now();
    return getExpensesByMonth(now);
  }

  List<Expense> getLastMonthExpenses() {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1);
    return getExpensesByMonth(lastMonth);
  }

  Map<DateTime, Map<String, double>> getDailyDataForMonth(DateTime month) {
    final monthExpenses = getExpensesByMonth(month);
    final Map<DateTime, Map<String, double>> dailyData = {};

    for (var expense in monthExpenses) {
      final day = DateTime(
        expense.date.year,
        expense.date.month,
        expense.date.day,
      );

      if (!dailyData.containsKey(day)) {
        dailyData[day] = {'income': 0.0, 'expense': 0.0};
      }

      if (expense.isIncome) {
        dailyData[day]!['income'] = dailyData[day]!['income']! + expense.amount;
      } else {
        dailyData[day]!['expense'] =
            dailyData[day]!['expense']! + expense.amount;
      }
    }

    return dailyData;
  }

  double getBalanceForMonth(DateTime month) {
    final monthExpenses = getExpensesByMonth(month);
    double balance = 0;
    for (var expense in monthExpenses) {
      if (expense.isIncome) {
        balance += expense.amount;
      } else {
        balance -= expense.amount;
      }
    }
    return balance;
  }

  double getIncomeForMonth(DateTime month) {
    return getExpensesByMonth(
      month,
    ).where((e) => e.isIncome).fold(0.0, (sum, e) => sum + e.amount);
  }

  double getExpenseForMonth(DateTime month) {
    return getExpensesByMonth(
      month,
    ).where((e) => !e.isIncome).fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<String, List<Expense>> getGroupedTransactions(DateTime month) {
    final expenses = getExpensesByMonth(month);
    expenses.sort((a, b) => b.date.compareTo(a.date));

    final Map<String, List<Expense>> grouped = {};
    for (var expense in expenses) {
      final dateKey =
          DateTime(
            expense.date.year,
            expense.date.month,
            expense.date.day,
          ).toIso8601String();
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(expense);
    }
    return grouped;
  }

  Future<void> addExpense(Expense expense) async {
    try {
      final user = _auth.currentUser;
      debugPrint('=== Adding Expense ===');
      debugPrint('User UID: ${user?.uid}');
      debugPrint('Expense: ${expense.title} - ₹${expense.amount}');

      if (user == null) {
        throw Exception('User not authenticated');
      }

      final docRef = await _firestore.collection('expenses').add({
        'id': expense.id,
        'uid': user.uid,
        'title': expense.title,
        'amount': expense.amount,
        'date': Timestamp.fromDate(expense.date),
        'category': expense.category,
        'isIncome': expense.isIncome,
        'type': expense.type.value,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('Expense saved with ID: ${docRef.id}');

      _expenses.add(expense);
      _expenses.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();

      debugPrint('Expense added to local list. Total: ${_expenses.length}');
    } catch (e) {
      debugPrint('Error adding expense to Firestore: $e');
      rethrow;
    }
  }

  Future<void> deleteExpense(String id) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      await _firestore
          .collection('expenses')
          .where('id', isEqualTo: id)
          .where('uid', isEqualTo: user.uid)
          .get()
          .then((snapshot) {
            for (var doc in snapshot.docs) {
              doc.reference.delete();
            }
          });

      _expenses.removeWhere((e) => e.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting expense from Firestore: $e');
      rethrow;
    }
  }
}
