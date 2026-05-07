import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/models/financial_summary.dart';
import 'package:expense_tracker/models/transaction_type.dart';

void main() {
  group('FinancialSummary Calculations', () {
    test('Basic income and expense calculation', () {
      final summary = FinancialSummary.calculate(
        income: 10000,
        expense: 2000,
        savingsDeposits: 0,
        savingsWithdrawals: 0,
      );

      expect(summary.income, 10000);
      expect(summary.expense, 2000);
      expect(summary.netBalance, 8000);
      expect(summary.availableBalance, 8000);
      expect(summary.savingsBalance, 0);
    });

    test('Savings deposit calculation', () {
      final summary = FinancialSummary.calculate(
        income: 10000,
        expense: 2000,
        savingsDeposits: 3000,
        savingsWithdrawals: 0,
      );

      expect(summary.netBalance, 8000);
      expect(summary.savingsDeposits, 3000);
      expect(summary.savingsBalance, 3000);
      expect(summary.availableBalance, 5000); // 8000 - 3000
      expect(summary.totalSavingsLifetime, 3000);
    });

    test('Savings withdrawal calculation', () {
      final summary = FinancialSummary.calculate(
        income: 10000,
        expense: 2000,
        savingsDeposits: 3000,
        savingsWithdrawals: 1000,
      );

      expect(summary.savingsDeposits, 3000);
      expect(summary.savingsWithdrawals, 1000);
      expect(summary.savingsBalance, 2000); // 3000 - 1000
      expect(summary.availableBalance, 6000); // 8000 - 3000 + 1000
      expect(summary.totalSavingsLifetime, 3000); // Unchanged
    });

    test('Savings balance never goes below zero', () {
      final summary = FinancialSummary.calculate(
        income: 10000,
        expense: 2000,
        savingsDeposits: 3000,
        savingsWithdrawals: 5000, // More than deposits
      );

      expect(summary.savingsBalance, 0); // Clamped to 0
      expect(summary.savingsBalance >= 0, true);
    });

    test('Negative net balance scenario', () {
      final summary = FinancialSummary.calculate(
        income: 5000,
        expense: 8000,
        savingsDeposits: 2000,
        savingsWithdrawals: 0,
      );

      expect(summary.netBalance, -3000); // Negative
      expect(summary.availableBalance, -5000); // -3000 - 2000
      expect(summary.savingsBalance, 2000); // Still positive
    });

    test('Complex scenario with all transaction types', () {
      final summary = FinancialSummary.calculate(
        income: 50000,
        expense: 15000,
        savingsDeposits: 10000,
        savingsWithdrawals: 3000,
      );

      expect(summary.income, 50000);
      expect(summary.expense, 15000);
      expect(summary.savingsDeposits, 10000);
      expect(summary.savingsWithdrawals, 3000);
      expect(summary.netBalance, 35000); // 50000 - 15000
      expect(summary.savingsBalance, 7000); // 10000 - 3000
      expect(summary.availableBalance, 25000); // 35000 - 10000
      expect(summary.totalSavingsLifetime, 10000);
    });

    test('Zero values scenario', () {
      final summary = FinancialSummary.calculate(
        income: 0,
        expense: 0,
        savingsDeposits: 0,
        savingsWithdrawals: 0,
      );

      expect(summary.income, 0);
      expect(summary.expense, 0);
      expect(summary.netBalance, 0);
      expect(summary.savingsBalance, 0);
      expect(summary.availableBalance, 0);
      expect(summary.totalSavingsLifetime, 0);
    });

    test('Large numbers handling', () {
      final summary = FinancialSummary.calculate(
        income: 1000000,
        expense: 250000,
        savingsDeposits: 500000,
        savingsWithdrawals: 100000,
      );

      expect(summary.netBalance, 750000);
      expect(summary.savingsBalance, 400000);
      expect(summary.availableBalance, 250000);
    });
  });

  group('TransactionType Enum', () {
    test('TransactionType values are correct', () {
      expect(TransactionType.income.value, 'income');
      expect(TransactionType.expense.value, 'expense');
      expect(TransactionType.savingsDeposit.value, 'savings_deposit');
      expect(TransactionType.savingsWithdrawal.value, 'savings_withdrawal');
    });

    test('TransactionType display names are correct', () {
      expect(TransactionType.income.displayName, 'Income');
      expect(TransactionType.expense.displayName, 'Expense');
      expect(TransactionType.savingsDeposit.displayName, 'Savings Deposit');
      expect(
        TransactionType.savingsWithdrawal.displayName,
        'Savings Withdrawal',
      );
    });

    test('TransactionType fromString conversion', () {
      expect(TransactionType.fromString('income'), TransactionType.income);
      expect(TransactionType.fromString('expense'), TransactionType.expense);
      expect(
        TransactionType.fromString('savings_deposit'),
        TransactionType.savingsDeposit,
      );
      expect(
        TransactionType.fromString('savings_withdrawal'),
        TransactionType.savingsWithdrawal,
      );
      expect(
        TransactionType.fromString('invalid'),
        TransactionType.expense,
      ); // Default
    });
  });
}
