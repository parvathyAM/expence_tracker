import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/firestore_expense_provider.dart';
import '../providers/auth_provider.dart';
import '../models/expense.dart';
import '../widgets/savings_highlight_widget.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  DateTime _selectedDate = DateTime.now();

  void _changeMonth(int offset) {
    setState(() {
      _selectedDate = DateTime(
        _selectedDate.year,
        _selectedDate.month + offset,
      );
    });
  }

  void _handleSignOut() {
    context.read<AuthProvider>().logout();
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      body: SafeArea(
        child: Consumer<FirestoreExpenseProvider>(
          builder: (context, provider, child) {
            final expenses = provider.getExpensesByMonth(_selectedDate);
            final balance = provider.getBalanceForMonth(_selectedDate);
            final income = provider.getIncomeForMonth(_selectedDate);
            final expense = provider.getExpenseForMonth(_selectedDate);
            final groupedTransactions = provider.getGroupedTransactions(
              _selectedDate,
            );
            final dailyData = provider.getDailyDataForMonth(_selectedDate);

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header / Date Selector
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Overview',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  DateFormat('MMMM yyyy').format(_selectedDate),
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF2C2C2E),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.chevron_left,
                                      color: Colors.white,
                                    ),
                                    onPressed: () => _changeMonth(-1),
                                    splashRadius: 20,
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.chevron_right,
                                      color: Colors.white,
                                    ),
                                    onPressed: () => _changeMonth(1),
                                    splashRadius: 20,
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.logout,
                                      color: Colors.white,
                                    ),
                                    onPressed: _handleSignOut,
                                    splashRadius: 20,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Balance Card
                        _BalanceCard(
                          balance: balance,
                          income: income,
                          expense: expense,
                        ),
                        const SizedBox(height: 24),

                        // Savings Highlight Widget
                        const SavingsHighlightWidget(),
                        const SizedBox(height: 24),

                        // Chart Section
                        if (expenses.isNotEmpty) ...[
                          Text(
                            'Analytics',
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            height: 280,
                            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2C2C2E),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: _ActivityChart(dailyData: dailyData),
                          ),
                          const SizedBox(height: 32),
                        ],

                        // Recent Transactions Header
                        if (groupedTransactions.isNotEmpty)
                          Text(
                            'Transactions',
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Transaction List
                if (groupedTransactions.isEmpty)
                  SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Column(
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 64,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No transactions found',
                              style: TextStyle(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final dateStr = groupedTransactions.keys.elementAt(index);
                      final dayExpenses = groupedTransactions[dateStr]!;
                      final date = DateTime.parse(dateStr);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            child: Text(
                              _getDateLabel(date),
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          ...dayExpenses.map(
                            (expense) => _TransactionItem(expense: expense),
                          ),
                          const SizedBox(height: 8),
                        ],
                      );
                    }, childCount: groupedTransactions.length),
                  ),

                const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
              ],
            );
          },
        ),
      ),
    );
  }

  String _getDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final compareDate = DateTime(date.year, date.month, date.day);

    if (compareDate == today) return 'TODAY';
    if (compareDate == yesterday) return 'YESTERDAY';
    return DateFormat('MMM dd, yyyy').format(date).toUpperCase();
  }
}

class _BalanceCard extends StatelessWidget {
  final double balance;
  final double income;
  final double expense;

  const _BalanceCard({
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF4DB6AC), // vibrant teal
            Color(0xFF00897B), // darker teal
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00897B).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Total Balance',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '₹${balance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _BalanceSummaryItem(
                  label: 'Income',
                  amount: income,
                  icon: Icons.arrow_downward,
                  color: Colors.green,
                  bgColor: Colors.white.withOpacity(0.5),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _BalanceSummaryItem(
                  label: 'Expense',
                  amount: expense,
                  icon: Icons.arrow_upward,
                  color: Colors.redAccent,
                  bgColor: Colors.white.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceSummaryItem extends StatelessWidget {
  final String label;
  final double amount;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _BalanceSummaryItem({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '₹${amount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionItem extends StatelessWidget {
  final Expense expense;

  const _TransactionItem({required this.expense});

  @override
  Widget build(BuildContext context) {
    final isIncome = expense.isIncome;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            // Can show details or edit
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color:
                        isIncome
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    isIncome ? Icons.attach_money : Icons.shopping_bag_outlined,
                    color: isIncome ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        expense.category,
                        style: TextStyle(color: Colors.grey[500], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${isIncome ? "+" : "-"}₹${expense.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isIncome ? const Color(0xFFA5D6A7) : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityChart extends StatefulWidget {
  final Map<DateTime, Map<String, double>> dailyData;

  const _ActivityChart({required this.dailyData});

  @override
  State<_ActivityChart> createState() => _ActivityChartState();
}

class _ActivityChartState extends State<_ActivityChart> {
  @override
  Widget build(BuildContext context) {
    if (widget.dailyData.isEmpty) {
      return const Center(
        child: Text('No data available', style: TextStyle(color: Colors.grey)),
      );
    }

    final sortedDates = widget.dailyData.keys.toList()..sort();

    // Group logic
    final weekData = <int, Map<String, double>>{};
    final useWeeks = sortedDates.length > 10;

    if (useWeeks) {
      for (var date in sortedDates) {
        final weekNumber = (date.day - 1) ~/ 7;
        if (!weekData.containsKey(weekNumber)) {
          weekData[weekNumber] = {'income': 0.0, 'expense': 0.0};
        }
        weekData[weekNumber]!['income'] =
            (weekData[weekNumber]!['income'] ?? 0) +
            (widget.dailyData[date]!['income'] ?? 0);
        weekData[weekNumber]!['expense'] =
            (weekData[weekNumber]!['expense'] ?? 0) +
            (widget.dailyData[date]!['expense'] ?? 0);
      }
    }

    final chartKeys = useWeeks ? (weekData.keys.toList()..sort()) : sortedDates;

    double maxY = 0;
    if (useWeeks) {
      for (var week in weekData.values) {
        final inc = week['income']!;
        final exp = week['expense']!;
        if (inc > maxY) maxY = inc;
        if (exp > maxY) maxY = exp;
      }
    } else {
      for (var day in widget.dailyData.values) {
        final inc = day['income']!;
        final exp = day['expense']!;
        if (inc > maxY) maxY = inc;
        if (exp > maxY) maxY = exp;
      }
    }
    maxY = maxY == 0 ? 100 : maxY * 1.2;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendDot(color: const Color(0xFFB3E5FC), label: 'Income'),
            const SizedBox(width: 16),
            _LegendDot(color: const Color(0xFFFFCCBC), label: 'Expense'),
          ],
        ),
        const SizedBox(height: 24),
        Expanded(
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY,
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final value = rod.toY;
                    return BarTooltipItem(
                      '₹${value.toStringAsFixed(0)}',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= chartKeys.length)
                        return const SizedBox.shrink();

                      String text;
                      if (useWeeks) {
                        text = 'W ${(chartKeys[index] as int) + 1}';
                      } else {
                        final date = chartKeys[index] as DateTime;
                        text = '${date.day}';
                      }

                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          text,
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY / 5,
                getDrawingHorizontalLine:
                    (value) => FlLine(
                      color: Colors.grey.withOpacity(0.1),
                      strokeWidth: 1,
                    ),
              ),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(chartKeys.length, (index) {
                double income, expense;
                if (useWeeks) {
                  final key = chartKeys[index] as int;
                  income = weekData[key]!['income']!;
                  expense = weekData[key]!['expense']!;
                } else {
                  final key = chartKeys[index] as DateTime;
                  income = widget.dailyData[key]!['income']!;
                  expense = widget.dailyData[key]!['expense']!;
                }

                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: income,
                      color: const Color(0xFFB3E5FC),
                      width: useWeeks ? 12 : 6,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    BarChartRodData(
                      toY: expense,
                      color: const Color(0xFFFFCCBC),
                      width: useWeeks ? 12 : 6,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                  barsSpace: 4,
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
