import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/firestore_expense_provider.dart';
import '../models/expense.dart';

class CategoryBreakdownScreen extends StatefulWidget {
  const CategoryBreakdownScreen({super.key});

  @override
  State<CategoryBreakdownScreen> createState() =>
      _CategoryBreakdownScreenState();
}

class _CategoryBreakdownScreenState extends State<CategoryBreakdownScreen> {
  String _selectedCategory = 'Bills';
  DateTime _selectedDate = DateTime.now();

  // Categories mapping to mimic the "Subscriptions", "Bills", "Rents" from the image, but mapped to our app's categories
  final List<String> _displayCategories = [
    'Bills',
    'Food',
    'Transport',
    'Shopping',
    'Entertainment',
    'Health',
    'Other',
  ];

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food':
        return Icons.lunch_dining;
      case 'Transport':
        return Icons.directions_car_filled;
      case 'Shopping':
        return Icons.shopping_bag;
      case 'Bills':
        return Icons.receipt_long;
      case 'Entertainment':
        return Icons.movie_filter;
      case 'Health':
        return Icons.medical_services;
      case 'Other':
        return Icons.widgets;
      default:
        return Icons.category;
    }
  }

  // Pastel colors for the icons backgrounds
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food':
        return const Color(0xFFFFCCBC); // Pastel Orange
      case 'Transport':
        return const Color(0xFFB3E5FC); // Pastel Blue
      case 'Shopping':
        return const Color(0xFFE1BEE7); // Pastel Purple
      case 'Bills':
        return const Color(0xFFC8E6C9); // Pastel Green
      case 'Entertainment':
        return const Color(0xFFFFF9C4); // Pastel Yellow
      case 'Health':
        return const Color(0xFFB2DFDB); // Pastel Teal
      case 'Other':
        return const Color(0xFFCFD8DC); // Pastel Grey
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedDate = DateTime(
        _selectedDate.year,
        _selectedDate.month + offset,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E), // Darker, premium grey-black
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, // Navigate via bottom bar
        title: const Text(
          'Breakdown',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month, color: Colors.white70),
            onPressed: () {
              // Could add date picker here
            },
          ),
        ],
      ),
      body: Consumer<FirestoreExpenseProvider>(
        builder: (context, provider, child) {
          final monthExpenses = provider.getExpensesByMonth(_selectedDate);

          // Filter expenses for current category
          final categoryExpenses =
              monthExpenses
                  .where((e) => e.category == _selectedCategory && !e.isIncome)
                  .toList();

          categoryExpenses.sort((a, b) => b.date.compareTo(a.date));

          final totalAmount = categoryExpenses.fold(
            0.0,
            (sum, e) => sum + e.amount,
          );

          return Column(
            children: [
              // 1. Grand Gradient Card
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Container(
                  width: double.infinity,
                  height: 180,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFE0F7FA), // Very pale cyan
                        Color(0xFFFFEBEE), // Very pale pink
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black, // High contrast icon bg
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.receipt_long,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          // Month Picker inside card
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.keyboard_arrow_up,
                                    size: 20,
                                  ),
                                  onPressed: () => _changeMonth(-1),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Text(
                                    DateFormat('MMM').format(_selectedDate),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 20,
                                  ),
                                  onPressed: () => _changeMonth(1),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '₹${totalAmount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w900, // Very bold
                              color: Colors.black,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your monthly expense for ${_selectedCategory.toLowerCase()}',
                            style: TextStyle(
                              color: Colors.black.withOpacity(0.6),
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Pill Tabs
              SizedBox(
                height: 45,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _displayCategories.length,
                  itemBuilder: (context, index) {
                    final category = _displayCategories[index];
                    final isSelected = category == _selectedCategory;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = category),
                      child: Container(
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? const Color(0xFFB2DFDB)
                                  : const Color(0xFF2C2C2E),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          category,
                          style: TextStyle(
                            color: isSelected ? Colors.black : Colors.grey[400],
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 30),

              // 3. List Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${DateFormat('MMMM').format(_selectedDate)} ${_selectedCategory.toLowerCase()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Left ₹${(10000 - totalAmount).clamp(0, 10000).toStringAsFixed(0)}', // Dummy budget logic
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 4. Monthly Expenses List
              Expanded(
                child:
                    categoryExpenses.isEmpty
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inbox,
                                size: 48,
                                color: Colors.grey[800],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No expenses',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        )
                        : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: categoryExpenses.length,
                          itemBuilder: (context, index) {
                            final expense = categoryExpenses[index];
                            return _ExpenseItem(
                              expense: expense,
                              icon: _getCategoryIcon(expense.category),
                              color: _getCategoryColor(expense.category),
                            );
                          },
                        ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ExpenseItem extends StatelessWidget {
  final Expense expense;
  final IconData icon;
  final Color color;

  const _ExpenseItem({
    required this.expense,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          // Large Colored Icon Box
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: Colors.black87, size: 28),
          ),
          const SizedBox(width: 20),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  DateFormat('MMM dd, h:mm a').format(expense.date),
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Amount
          Text(
            '₹${expense.amount.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
