import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../providers/savings_provider.dart';
import '../providers/firestore_expense_provider.dart';
import '../models/savings.dart';
import '../models/expense.dart';
import '../models/transaction_type.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<SavingsProvider>().loadSavings());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Savings Goals',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Consumer<SavingsProvider>(
        builder: (context, savingsProvider, child) {
          if (savingsProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFB2DFDB)),
            );
          }

          if (savingsProvider.savings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🎯', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  const Text(
                    'No savings goals yet',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create your first savings goal to get started',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SavingsSummary(savingsProvider: savingsProvider),
                const SizedBox(height: 24),
                const Text(
                  'Your Goals',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: savingsProvider.savings.length,
                  itemBuilder: (context, index) {
                    final saving = savingsProvider.savings[index];
                    return _SavingsGoalCard(
                      saving: saving,
                      onEdit: () => _showEditDialog(context, saving),
                      onDelete: () => _showDeleteDialog(context, saving.id),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_add_savings',
        backgroundColor: const Color(0xFFB2DFDB),
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => _AddSavingsDialog(
            onSave: (title, target, current) async {
              final saving = Savings(
                id: _generateId(),
                title: title,
                targetAmount: target,
                currentAmount: current,
                createdDate: DateTime.now(),
              );

              // Add savings goal
              await context.read<SavingsProvider>().addSavings(saving);

              // If current amount > 0, create a savings deposit transaction
              if (current > 0) {
                final savingsTransaction = Expense(
                  id: _generateId(),
                  title: 'Savings: $title',
                  amount: current,
                  date: DateTime.now(),
                  category: 'Savings',
                  isIncome: false,
                  type: TransactionType.savingsDeposit,
                );

                // Add transaction to deduct from total balance
                await context.read<FirestoreExpenseProvider>().addExpense(
                  savingsTransaction,
                );
              }
            },
          ),
    );
  }

  void _showEditDialog(BuildContext context, Savings saving) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => _EditSavingsDialog(
            saving: saving,
            onSave: (title, target, current) async {
              final updatedSaving = Savings(
                id: saving.id,
                title: title,
                targetAmount: target,
                currentAmount: current,
                createdDate: saving.createdDate,
              );

              // Update savings goal
              await context.read<SavingsProvider>().updateSavings(
                updatedSaving,
              );

              // If current amount changed, create a transaction for the difference
              final amountDifference = current - saving.currentAmount;
              if (amountDifference != 0) {
                final transactionTitle =
                    amountDifference > 0
                        ? 'Savings Deposit: $title'
                        : 'Savings Withdrawal: $title';

                final savingsTransaction = Expense(
                  id: _generateId(),
                  title: transactionTitle,
                  amount: amountDifference.abs(),
                  date: DateTime.now(),
                  category: 'Savings',
                  isIncome:
                      amountDifference <
                      0, // Withdrawal is income (adds back to balance)
                  type:
                      amountDifference > 0
                          ? TransactionType.savingsDeposit
                          : TransactionType.savingsWithdrawal,
                );

                // Add transaction
                await context.read<FirestoreExpenseProvider>().addExpense(
                  savingsTransaction,
                );
              }
            },
          ),
    );
  }

  void _showDeleteDialog(BuildContext context, String id) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF2C2C2E),
            title: const Text(
              'Delete Goal?',
              style: TextStyle(color: Colors.white),
            ),
            content: const Text(
              'This action cannot be undone.',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              TextButton(
                onPressed: () async {
                  await context.read<SavingsProvider>().deleteSavings(id);
                  if (mounted) Navigator.pop(context);
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  String _generateId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random();
    return List.generate(
      16,
      (index) => chars[random.nextInt(chars.length)],
    ).join();
  }
}

class _SavingsSummary extends StatelessWidget {
  final SavingsProvider savingsProvider;

  const _SavingsSummary({required this.savingsProvider});

  @override
  Widget build(BuildContext context) {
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
            'Summary',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Saved',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${savingsProvider.totalSavings.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFFB2DFDB),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Target',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${savingsProvider.totalSavingsTarget.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SavingsGoalCard extends StatelessWidget {
  final Savings saving;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SavingsGoalCard({
    required this.saving,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  saving.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              PopupMenuButton(
                color: const Color(0xFF2C2C2E),
                itemBuilder:
                    (context) => [
                      PopupMenuItem(
                        onTap: onEdit,
                        child: const Text(
                          'Edit',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      PopupMenuItem(
                        onTap: onDelete,
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${saving.currentAmount.toStringAsFixed(0)} / ₹${saving.targetAmount.toStringAsFixed(0)}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              Text(
                '${saving.progressPercentage.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Color(0xFFB2DFDB),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (saving.progressPercentage / 100).clamp(0, 1),
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                saving.progressPercentage >= 100
                    ? Colors.greenAccent
                    : const Color(0xFFB2DFDB),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Separate StatefulWidget for Add Dialog - Controllers declared in State
class _AddSavingsDialog extends StatefulWidget {
  final Future<void> Function(String title, double target, double current)
  onSave;

  const _AddSavingsDialog({required this.onSave});

  @override
  State<_AddSavingsDialog> createState() => _AddSavingsDialogState();
}

class _AddSavingsDialogState extends State<_AddSavingsDialog> {
  late TextEditingController titleController;
  late TextEditingController targetController;
  late TextEditingController currentController;
  late GlobalKey<FormState> formKey;

  @override
  void initState() {
    super.initState();
    // Controllers declared in State, initialized once
    titleController = TextEditingController();
    targetController = TextEditingController();
    currentController = TextEditingController();
    formKey = GlobalKey<FormState>();
  }

  @override
  void dispose() {
    // Controllers disposed in dispose() method
    titleController.dispose();
    targetController.dispose();
    currentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2C2C2E),
      title: const Text(
        'Add Savings Goal',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Goal title (e.g., Vacation)',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  prefixIcon: const Icon(Icons.label, color: Color(0xFFB2DFDB)),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFB2DFDB)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a goal title';
                  }
                  if (value.length < 3) {
                    return 'Title must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: targetController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Target amount (₹)',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  prefixIcon: const Icon(Icons.flag, color: Color(0xFFB2DFDB)),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFB2DFDB)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter target amount';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null) {
                    return 'Please enter a valid number';
                  }
                  if (amount <= 0) {
                    return 'Amount must be greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: currentController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Current amount (₹) - Optional',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  prefixIcon: const Icon(
                    Icons.savings,
                    color: Color(0xFFB2DFDB),
                  ),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFB2DFDB)),
                  ),
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final amount = double.tryParse(value);
                    if (amount == null) {
                      return 'Please enter a valid number';
                    }
                    if (amount < 0) {
                      return 'Amount cannot be negative';
                    }
                    final target = double.tryParse(targetController.text);
                    if (target != null && amount > target) {
                      return 'Current amount cannot exceed target';
                    }
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFB2DFDB),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () async {
            if (!formKey.currentState!.validate()) {
              return;
            }

            try {
              final currentAmount =
                  double.tryParse(currentController.text) ?? 0;
              final targetAmount = double.parse(targetController.text);

              if (currentAmount > targetAmount) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Current amount cannot exceed target amount',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
                return;
              }

              await widget.onSave(
                titleController.text.trim(),
                targetAmount,
                currentAmount,
              );

              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Savings goal added successfully!'),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
          child: const Text(
            'Add',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

// Separate StatefulWidget for Edit Dialog - Controllers declared in State
class _EditSavingsDialog extends StatefulWidget {
  final Savings saving;
  final Future<void> Function(String title, double target, double current)
  onSave;

  const _EditSavingsDialog({required this.saving, required this.onSave});

  @override
  State<_EditSavingsDialog> createState() => _EditSavingsDialogState();
}

class _EditSavingsDialogState extends State<_EditSavingsDialog> {
  late TextEditingController titleController;
  late TextEditingController targetController;
  late TextEditingController currentController;
  late GlobalKey<FormState> formKey;

  @override
  void initState() {
    super.initState();
    // Controllers declared in State, initialized once with existing values
    titleController = TextEditingController(text: widget.saving.title);
    targetController = TextEditingController(
      text: widget.saving.targetAmount.toString(),
    );
    currentController = TextEditingController(
      text: widget.saving.currentAmount.toString(),
    );
    formKey = GlobalKey<FormState>();
  }

  @override
  void dispose() {
    // Controllers disposed in dispose() method
    titleController.dispose();
    targetController.dispose();
    currentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2C2C2E),
      title: const Text(
        'Edit Savings Goal',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Goal title',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  prefixIcon: const Icon(Icons.label, color: Color(0xFFB2DFDB)),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFB2DFDB)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a goal title';
                  }
                  if (value.length < 3) {
                    return 'Title must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: targetController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Target amount (₹)',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  prefixIcon: const Icon(Icons.flag, color: Color(0xFFB2DFDB)),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFB2DFDB)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter target amount';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null) {
                    return 'Please enter a valid number';
                  }
                  if (amount <= 0) {
                    return 'Amount must be greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: currentController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Current amount (₹)',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  prefixIcon: const Icon(
                    Icons.savings,
                    color: Color(0xFFB2DFDB),
                  ),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFB2DFDB)),
                  ),
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final amount = double.tryParse(value);
                    if (amount == null) {
                      return 'Please enter a valid number';
                    }
                    if (amount < 0) {
                      return 'Amount cannot be negative';
                    }
                    final target = double.tryParse(targetController.text);
                    if (target != null && amount > target) {
                      return 'Current amount cannot exceed target';
                    }
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFB2DFDB),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () async {
            if (!formKey.currentState!.validate()) {
              return;
            }

            try {
              final currentAmount =
                  double.tryParse(currentController.text) ?? 0;
              final targetAmount = double.parse(targetController.text);

              if (currentAmount > targetAmount) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Current amount cannot exceed target amount',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
                return;
              }

              await widget.onSave(
                titleController.text.trim(),
                targetAmount,
                currentAmount,
              );

              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Savings goal updated successfully!'),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
          child: const Text(
            'Update',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
