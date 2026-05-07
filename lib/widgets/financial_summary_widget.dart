import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/firestore_expense_provider.dart';

class FinancialSummaryWidget extends StatelessWidget {
  final DateTime? month;

  const FinancialSummaryWidget({super.key, this.month});

  @override
  Widget build(BuildContext context) {
    return Consumer<FirestoreExpenseProvider>(
      builder: (context, provider, child) {
        final summary =
            month != null
                ? provider.getFinancialSummaryForMonth(month!)
                : provider.getFinancialSummary();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2C2C2E),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Financial Summary',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _SummaryRow(
                label: 'Income',
                amount: summary.income,
                color: Colors.green,
              ),
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'Expense',
                amount: summary.expense,
                color: Colors.red,
              ),
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'Net Balance',
                amount: summary.netBalance,
                color:
                    summary.netBalance >= 0
                        ? const Color(0xFFB2DFDB)
                        : Colors.red,
              ),
              const Divider(color: Colors.white24, height: 24),
              _SummaryRow(
                label: 'Savings Deposits',
                amount: summary.savingsDeposits,
                color: Colors.blue,
              ),
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'Savings Withdrawals',
                amount: summary.savingsWithdrawals,
                color: Colors.orange,
              ),
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'Savings Balance',
                amount: summary.savingsBalance,
                color: const Color(0xFFB2DFDB),
                isBold: true,
              ),
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'Available Balance',
                amount: summary.availableBalance,
                color:
                    summary.availableBalance >= 0
                        ? Colors.greenAccent
                        : Colors.redAccent,
                isBold: true,
              ),
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'Total Savings (Lifetime)',
                amount: summary.totalSavingsLifetime,
                color: const Color(0xFFB2DFDB),
                isBold: true,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.amount,
    required this.color,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 13,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        Text(
          '₹${amount.toStringAsFixed(2)}',
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
