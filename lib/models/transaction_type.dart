enum TransactionType {
  income,
  expense,
  savingsDeposit,
  savingsWithdrawal;

  String get displayName {
    switch (this) {
      case TransactionType.income:
        return 'Income';
      case TransactionType.expense:
        return 'Expense';
      case TransactionType.savingsDeposit:
        return 'Savings Deposit';
      case TransactionType.savingsWithdrawal:
        return 'Savings Withdrawal';
    }
  }

  String get value {
    switch (this) {
      case TransactionType.income:
        return 'income';
      case TransactionType.expense:
        return 'expense';
      case TransactionType.savingsDeposit:
        return 'savings_deposit';
      case TransactionType.savingsWithdrawal:
        return 'savings_withdrawal';
    }
  }

  static TransactionType fromString(String value) {
    switch (value) {
      case 'income':
        return TransactionType.income;
      case 'expense':
        return TransactionType.expense;
      case 'savings_deposit':
        return TransactionType.savingsDeposit;
      case 'savings_withdrawal':
        return TransactionType.savingsWithdrawal;
      default:
        return TransactionType.expense;
    }
  }
}
