import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/firestore_expense_provider.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, // Ensure no back button
        title: const Text(
          'Statistics',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Consumer<FirestoreExpenseProvider>(
        builder: (context, provider, child) {
          final totalExpense = provider.totalExpense;
          final totalIncome = provider.totalIncome;

          final categoryExpenses = provider.getCategoryExpenses();
          // Sort categories by amount (descending) for better pie chart display
          final sortedEntries =
              categoryExpenses.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));
          final categories = sortedEntries.map((e) => e.key).toList();
          final amounts = sortedEntries.map((e) => e.value).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Donut Chart
                Container(
                  height: 300,
                  width: 300,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C2C2E),
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 100,
                          sections: _buildPieChartSections(
                            categories,
                            amounts,
                            totalExpense,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '₹${totalExpense.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'Total Expenses',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${categories.length} Categories',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Category Legend
                if (categories.isEmpty)
                  const Text(
                    'No expenses yet',
                    style: TextStyle(color: Colors.grey),
                  )
                else
                  ...List.generate(
                    categories.length,
                    (index) => _CategoryLegendItem(
                      category: categories[index],
                      amount: amounts[index],
                      color: _getCategoryColor(index),
                    ),
                  ),

                const SizedBox(height: 20),

                // Income/Expense Summary
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        label: 'Income',
                        amount: totalIncome,
                        color: Colors.pink,
                        icon: Icons.arrow_downward,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        label: 'Expense',
                        amount: totalExpense,
                        color: Colors.purple,
                        icon: Icons.arrow_upward,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 80), // Bottom padding
              ],
            ),
          );
        },
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(
    List<String> categories,
    List<double> amounts,
    double total,
  ) {
    if (categories.isEmpty || total == 0) {
      return [
        PieChartSectionData(value: 100, color: Colors.grey[800], radius: 80),
      ];
    }

    final colors = [
      Colors.purpleAccent,
      Colors.pinkAccent,
      Colors.blueAccent,
      Colors.orangeAccent,
      Colors.tealAccent,
      Colors.amberAccent,
      Colors.indigoAccent,
      Colors.redAccent,
    ];

    return List.generate(categories.length, (index) {
      final percentage = (amounts[index] / total * 100);
      final color = colors[index % colors.length];

      // Only show percentage if section is large enough (>5%)
      final showPercentage = percentage > 5;

      return PieChartSectionData(
        value: amounts[index],
        color: color,
        radius: 80,
        title: showPercentage ? '${percentage.toStringAsFixed(0)}%' : '',
        titleStyle: const TextStyle(
          // Use constant contrasting color for text in colored sections
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    });
  }

  Color _getCategoryColor(int index) {
    // Use same color order as pie chart for consistency
    final colors = [
      Colors.purpleAccent,
      Colors.pinkAccent,
      Colors.blueAccent,
      Colors.orangeAccent,
      Colors.tealAccent,
      Colors.amberAccent,
      Colors.indigoAccent,
      Colors.redAccent,
    ];
    return colors[index % colors.length];
  }

  Color _getContrastingColor(Color color) {
    // Calculate luminance to determine if text should be white or black
    final luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}

class _CategoryLegendItem extends StatelessWidget {
  final String category;
  final double amount;
  final Color color;

  const _CategoryLegendItem({
    required this.category,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              category,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.8), color.withOpacity(0.6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
