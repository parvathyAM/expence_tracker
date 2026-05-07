import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/savings.dart';
import '../models/expense.dart';

class SavingsProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Savings> _savings = [];
  bool _isLoading = false;

  List<Savings> get savings => _savings;
  bool get isLoading => _isLoading;

  double get totalSavings =>
      _savings.fold(0, (sum, saving) => sum + saving.currentAmount);

  double get totalSavingsTarget =>
      _savings.fold(0, (sum, saving) => sum + saving.targetAmount);

  double get averageProgressPercentage {
    if (_savings.isEmpty) return 0;
    final totalProgress = _savings.fold(
      0.0,
      (sum, saving) => sum + saving.progressPercentage,
    );
    return totalProgress / _savings.length;
  }

  Future<void> loadSavings() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      if (user == null) {
        _savings = [];
        _isLoading = false;
        notifyListeners();
        return;
      }

      final snapshot =
          await _firestore
              .collection('savings')
              .where('uid', isEqualTo: user.uid)
              .get();

      _savings =
          snapshot.docs.map((doc) {
            return Savings(
              id: doc['id'] ?? doc.id,
              title: doc['title'] ?? '',
              targetAmount: (doc['targetAmount'] ?? 0).toDouble(),
              currentAmount: (doc['currentAmount'] ?? 0).toDouble(),
              createdDate: (doc['createdDate'] as Timestamp).toDate(),
              category: doc['category'] ?? 'General',
            );
          }).toList();
          
      // Sort locally to avoid requiring Firebase composite indexes
      _savings.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    } catch (e) {
      debugPrint('Error loading savings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addSavings(Savings saving) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _firestore.collection('savings').doc(saving.id).set({
        'id': saving.id,
        'uid': user.uid,
        'title': saving.title,
        'targetAmount': saving.targetAmount,
        'currentAmount': saving.currentAmount,
        'createdDate': saving.createdDate,
        'category': saving.category,
      });

      _savings.add(saving);
      _savings.sort((a, b) => b.createdDate.compareTo(a.createdDate));
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding savings: $e');
      rethrow;
    }
  }

  Future<void> updateSavings(Savings saving) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _firestore.collection('savings').doc(saving.id).update({
        'title': saving.title,
        'targetAmount': saving.targetAmount,
        'currentAmount': saving.currentAmount,
        'category': saving.category,
      });

      final index = _savings.indexWhere((s) => s.id == saving.id);
      if (index != -1) {
        _savings[index] = saving;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating savings: $e');
      rethrow;
    }
  }

  Future<void> deleteSavings(String id) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _firestore.collection('savings').doc(id).delete();
      _savings.removeWhere((s) => s.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting savings: $e');
      rethrow;
    }
  }

  double calculateMonthlySavings(List<Expense> expenses) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);

    final monthlyIncome = expenses
        .where(
          (e) =>
              e.isIncome &&
              e.date.isAfter(currentMonth) &&
              e.date.isBefore(nextMonth),
        )
        .fold(0.0, (sum, e) => sum + e.amount);

    final monthlyExpense = expenses
        .where(
          (e) =>
              !e.isIncome &&
              e.date.isAfter(currentMonth) &&
              e.date.isBefore(nextMonth),
        )
        .fold(0.0, (sum, e) => sum + e.amount);

    return (monthlyIncome - monthlyExpense).clamp(0, double.infinity);
  }
}
