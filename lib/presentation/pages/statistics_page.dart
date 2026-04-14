import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../utils/constants/app_constants.dart';
import '../../utils/extensions/currency_utils.dart';
import '../../utils/extensions/date_utils.dart' as app_date;
import '../providers/providers.dart';
import '../widgets/month_selector.dart';
import '../widgets/category_stat_tile.dart';

class StatisticsPage extends ConsumerStatefulWidget {
  const StatisticsPage({super.key});

  @override
  ConsumerState<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends ConsumerState<StatisticsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Expenses'),
            Tab(text: 'Income'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildMonthSelector(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildExpenseTab(isWideScreen),
                _buildIncomeTab(isWideScreen),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    final selectedMonth = ref.watch(selectedMonthProvider);

    return MonthSelector(
      selectedMonth: selectedMonth,
      onPrevious: () {
        ref.read(selectedMonthProvider.notifier).state = DateTime(
          selectedMonth.year,
          selectedMonth.month - 1,
        );
      },
      onNext: () {
        ref.read(selectedMonthProvider.notifier).state = DateTime(
          selectedMonth.year,
          selectedMonth.month + 1,
        );
      },
      onTap: () => _showMonthPicker(),
    );
  }

  Widget _buildExpenseTab(bool isWideScreen) {
    final params = ref.watch(currentMonthParamsProvider);
    final stats = ref.watch(expenseStatsProvider(params));
    final summary = ref.watch(summaryReportProvider(params));
    final dailyTotals = ref.watch(dailyTotalsProvider(params));
    final currencySymbol = ref.watch(currencySymbolProvider);

    if (stats.isEmpty) {
      return _buildEmptyState('No expense data for this month');
    }

    if (isWideScreen) {
      return Row(
        children: [
          Expanded(
            flex: 3,
            child: _buildPieChart(stats, currencySymbol, false),
          ),
          Container(width: 1, color: AppColors.divider),
          Expanded(
            flex: 2,
            child: _buildCategoryList(stats, currencySymbol, false),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      child: Column(
        children: [
          _buildSummaryCard(summary.totalExpense, currencySymbol, 'Total Expenses', AppColors.expense),
          const SizedBox(height: AppDimensions.paddingM),
          SizedBox(
            height: 250,
            child: _buildPieChart(stats, currencySymbol, false),
          ),
          const SizedBox(height: AppDimensions.paddingL),
          _buildTrendChart(dailyTotals, currencySymbol),
          const SizedBox(height: AppDimensions.paddingL),
          _buildCategoryList(stats, currencySymbol, false),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildIncomeTab(bool isWideScreen) {
    final params = ref.watch(currentMonthParamsProvider);
    final stats = ref.watch(incomeStatsProvider(params));
    final summary = ref.watch(summaryReportProvider(params));
    final dailyTotals = ref.watch(dailyTotalsProvider(params));
    final currencySymbol = ref.watch(currencySymbolProvider);

    if (stats.isEmpty) {
      return _buildEmptyState('No income data for this month');
    }

    if (isWideScreen) {
      return Row(
        children: [
          Expanded(
            flex: 3,
            child: _buildPieChart(stats, currencySymbol, true),
          ),
          Container(width: 1, color: AppColors.divider),
          Expanded(
            flex: 2,
            child: _buildCategoryList(stats, currencySymbol, true),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      child: Column(
        children: [
          _buildSummaryCard(summary.totalIncome, currencySymbol, 'Total Income', AppColors.income),
          const SizedBox(height: AppDimensions.paddingM),
          SizedBox(
            height: 250,
            child: _buildPieChart(stats, currencySymbol, true),
          ),
          const SizedBox(height: AppDimensions.paddingL),
          _buildTrendChart(dailyTotals, currencySymbol),
          const SizedBox(height: AppDimensions.paddingL),
          _buildCategoryList(stats, currencySymbol, true),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(double amount, String currencySymbol, String title, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        child: Column(
          children: [
            Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 8),
            Text(
              CurrencyUtils.format(amount, symbol: currencySymbol),
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieChart(List<CategoryStats> stats, String currencySymbol, bool isIncome) {
    return PieChart(
      PieChartData(
        pieTouchData: PieTouchData(
          touchCallback: (FlTouchEvent event, pieTouchResponse) {
            setState(() {
              if (!event.isInterestedForInteractions ||
                  pieTouchResponse == null ||
                  pieTouchResponse.touchedSection == null) {
                _touchedIndex = -1;
                return;
              }
              _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
            });
          },
        ),
        borderData: FlBorderData(show: false),
        sectionsSpace: 2,
        centerSpaceRadius: 60,
        sections: _buildPieSections(stats, currencySymbol),
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections(List<CategoryStats> stats, String currencySymbol) {
    return stats.asMap().entries.map((entry) {
      final index = entry.key;
      final stat = entry.value;
      final isTouched = index == _touchedIndex;
      final radius = isTouched ? 100.0 : 80.0;
      final fontSize = isTouched ? 16.0 : 12.0;

      return PieChartSectionData(
        color: Color(stat.category.color),
        value: stat.amount,
        title: '${stat.percentage.toStringAsFixed(1)}%',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _buildTrendChart(Map<DateTime, ({double income, double expense})> dailyTotals, String currencySymbol) {
    if (dailyTotals.isEmpty) return const SizedBox();

    final sortedDates = dailyTotals.keys.toList()..sort();
    if (sortedDates.isEmpty) return const SizedBox();

    final maxY = dailyTotals.values.fold<double>(0, (max, v) {
      final m = v.income > v.expense ? v.income : v.expense;
      return m > max ? m : max;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Daily Trend', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: AppDimensions.paddingM),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(show: true, drawVerticalLine: false),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= sortedDates.length) return const Text('');
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          sortedDates[index].day.toString(),
                          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 50,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        CurrencyUtils.formatCompact(value, symbol: ''),
                        style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: (sortedDates.length - 1).toDouble(),
              minY: 0,
              maxY: maxY * 1.2,
              lineBarsData: [
                LineChartBarData(
                  spots: sortedDates.asMap().entries.map((entry) {
                    return FlSpot(entry.key.toDouble(), entry.value.income);
                  }).toList(),
                  isCurved: true,
                  color: AppColors.income,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(show: false),
                ),
                LineChartBarData(
                  spots: sortedDates.asMap().entries.map((entry) {
                    return FlSpot(entry.key.toDouble(), entry.value.expense);
                  }).toList(),
                  isCurved: true,
                  color: AppColors.expense,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(show: false),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendItem(AppColors.income, 'Income'),
            const SizedBox(width: AppDimensions.paddingL),
            _buildLegendItem(AppColors.expense, 'Expense'),
          ],
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildCategoryList(List<CategoryStats> stats, String currencySymbol, bool isIncome) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return CategoryStatTile(
          stat: stat,
          currencySymbol: currencySymbol,
          isIncome: isIncome,
        );
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.pie_chart_outline, size: 80, color: AppColors.textHint),
          const SizedBox(height: AppDimensions.paddingM),
          Text(message, style: const TextStyle(fontSize: 18, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  void _showMonthPicker() {
    final now = DateTime.now();
    final selectedMonth = ref.read(selectedMonthProvider);

    showModalBottomSheet(
      context: context,
      builder: (context) => SizedBox(
        height: 320,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Text('Select Month', style: Theme.of(context).textTheme.titleLarge),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(AppDimensions.paddingM),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 1.5,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  final month = DateTime(now.year, index + 1);
                  final isSelected = month.month == selectedMonth.month && month.year == selectedMonth.year;

                  return Card(
                    color: isSelected ? AppColors.primary : null,
                    child: InkWell(
                      onTap: () {
                        ref.read(selectedMonthProvider.notifier).state = month;
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                      child: Center(
                        child: Text(
                          app_date.DateUtils.formatMonthShort(month),
                          style: TextStyle(
                            color: isSelected ? Colors.white : null,
                            fontWeight: isSelected ? FontWeight.bold : null,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
