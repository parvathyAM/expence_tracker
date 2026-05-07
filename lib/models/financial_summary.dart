class FinancialSummary {
  final double income;
  final double expense;
  final double savingsDeposits;
  final double savingsWithdrawals;
  final double savingsBalance;
  final double netBalance;
  final double availableBalance;
  final double totalSavingsLifetime;

  FinancialSummary({
    required this.income,
    required this.expense,
    required this.savingsDeposits,
    required this.savingsWithdrawals,
    required this.savingsBalance,
    required this.netBalance,
    required this.availableBalance,
    required this.totalSavingsLifetime,
  });

  factory FinancialSummary.calculate({
    required double income,
    required double expense,
    required double savingsDeposits,
    required double savingsWithdrawals,
  }) {
    // Validate savings balance doesn't go below zero
    final savingsBalance = (savingsDeposits - savingsWithdrawals).clamp(
      0.0,
      double.infinity,
    );

    // Net Balance = Income - Expense
    final netBalance = income - expense;

    // Available Balance = Net Balance - Savings Deposits
    final availableBalance = netBalance - savingsDeposits;

    // Total Savings (Lifetime) = Savings Deposits
    final totalSavingsLifetime = savingsDeposits;

    return FinancialSummary(
      income: income,
      expense: expense,
      savingsDeposits: savingsDeposits,
      savingsWithdrawals: savingsWithdrawals,
      savingsBalance: savingsBalance,
      netBalance: netBalance,
      availableBalance: availableBalance,
      totalSavingsLifetime: totalSavingsLifetime,
    );
  }

  @override
  String toString() {
    return '''
FinancialSummary:
  Income: ₹$income
  Expense: ₹$expense
  Savings Deposits: ₹$savingsDeposits
  Savings Withdrawals: ₹$savingsWithdrawals
  Savings Balance: ₹$savingsBalance
  Net Balance: ₹$netBalance
  Available Balance: ₹$availableBalance
  Total Savings (Lifetime): ₹$totalSavingsLifetime
    ''';
  }
}
