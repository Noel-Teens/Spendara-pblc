import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../../core/services/dashboard_service.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../core/providers/currency_provider.dart';
import '../../../../core/config/app_theme.dart';

class DashboardHome extends ConsumerStatefulWidget {
  const DashboardHome({super.key});

  @override
  ConsumerState<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends ConsumerState<DashboardHome> {
  bool _isLoading = true;
  String? _error;
  String _userName = '';
  Map<String, dynamic> _summary = {};
  List<Map<String, dynamic>> _categoryBreakdown = [];
  List<Map<String, dynamic>> _monthlyTrend = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final email = await AuthService().getEmail();
    if (mounted) {
      setState(() {
        _userName = email?.split('@').first ?? '';
      });
    }
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        DashboardService().getSummary(),
        DashboardService().getCategoryBreakdown(),
        DashboardService().getMonthlyTrend(months: 6),
      ]);
      setState(() {
        _summary = results[0] as Map<String, dynamic>;
        _categoryBreakdown = results[1] as List<Map<String, dynamic>>;
        _monthlyTrend = results[2] as List<Map<String, dynamic>>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = ref.watch(currencyProvider);
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        displacement: 100,
        child: Skeletonizer(
          enabled: _isLoading,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── Premium App Bar ──
              SliverAppBar(
                floating: true,
                pinned: true,
                backgroundColor: Colors.transparent,
                title: Text('Spendara', style: theme.textTheme.displaySmall?.copyWith(fontSize: 18)),
                centerTitle: true,
              ),

              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // ── Greeting & Date ──
                    _buildHeader(theme),
                    const SizedBox(height: 24),

                    // ── Summary Cards (Grid) ──
                    _buildSummaryCards(theme, currency),
                    const SizedBox(height: 32),

                    // ── Pie Chart: Category Breakdown ──
                    if (_categoryBreakdown.isNotEmpty || _isLoading) ...[
                      _buildSectionTitle(theme, 'Spending by Category'),
                      const SizedBox(height: 16),
                      _buildPieChart(theme, currency),
                      const SizedBox(height: 32),
                    ],

                    // ── Bar Chart: Monthly Trends ──
                    if (_monthlyTrend.isNotEmpty || _isLoading) ...[
                      _buildSectionTitle(theme, 'Monthly Trends'),
                      const SizedBox(height: 16),
                      _buildBarChart(theme, currency),
                      const SizedBox(height: 32),
                    ],

                    // ── Line Chart: Spending Trend ──
                    if ((_monthlyTrend.length >= 2) || _isLoading) ...[
                      _buildSectionTitle(theme, 'Spending Velocity'),
                      const SizedBox(height: 16),
                      _buildLineChart(theme, currency),
                      const SizedBox(height: 40),
                    ],

                    if (_error != null && !_isLoading)
                       _buildErrorState(theme),

                    if (!_isLoading && _categoryBreakdown.isEmpty && _monthlyTrend.isEmpty)
                      _buildEmptyState(theme),
                  ]),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 120)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isLoading ? 'Good morning, User 👋' : _greeting(),
          style: theme.textTheme.displayMedium?.copyWith(fontSize: 26),
        ),
        const SizedBox(height: 6),
        Text(
          DateFormat('EEEE, MMMM d').format(DateTime.now()),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.primary.withOpacity(0.7),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.displaySmall?.copyWith(fontSize: 18),
    );
  }

  Widget _buildErrorState(ThemeData theme) {
    return Center(
      child: Column(
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text('Failed to sync data', style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _loadDashboard,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry Refresh'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return const Padding(
      padding: EdgeInsets.only(top: 40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.auto_awesome, size: 40, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Your financial journey starts here.\nAdd an expense to see insights.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF6B7280), height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    final name = _userName[0].toUpperCase() + _userName.substring(1);
    if (hour < 12) return 'Good morning, $name 👋';
    if (hour < 17) return 'Good afternoon, $name 👋';
    return 'Good evening, $name 👋';
  }

  Widget _buildSummaryCards(ThemeData theme, String currency) {
    final total = (_summary['monthly_total'] as num?)?.toDouble() ?? 0;
    final count = (_summary['expense_count'] as num?)?.toInt() ?? 0;
    final avg = (_summary['daily_average'] as num?)?.toDouble() ?? 0;
    final topCat = _summary['top_category'] as String? ?? '—';

    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.4,
          children: [
            _SummaryCard(icon: Icons.account_balance_wallet_rounded, label: 'Monthly Total', value: '$currency${total.toStringAsFixed(0)}', color: const Color(0xFF2E7D32)),
            _SummaryCard(icon: Icons.receipt_long_rounded, label: 'Expenses', value: '$count', color: const Color(0xFF3B82F6)),
            _SummaryCard(icon: Icons.trending_up_rounded, label: 'Daily Average', value: '$currency${avg.toStringAsFixed(0)}', color: const Color(0xFFF97316)),
            _SummaryCard(icon: Icons.category_rounded, label: 'Top Category', value: topCat, color: const Color(0xFFA855F7)),
          ],
        );
      }
    );
  }

  Widget _buildPieChart(ThemeData theme, String currency) {
    final grandTotal = _categoryBreakdown.fold<double>(
        0, (sum, cat) => sum + ((cat['total'] as num?)?.toDouble() ?? 0));

    return AppTheme.glassEffect(
      child: Container(
        decoration: AppTheme.glassDecoration(context: context, opacity: 0.03),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Skeleton.replace(
              width: 180,
              height: 180,
              child: SizedBox(
                height: 180,
                child: PieChart(
                  PieChartData(
                    sections: _isLoading 
                      ? [PieChartSectionData(value: 100, color: Colors.grey.withOpacity(0.2), radius: 60, showTitle: false)]
                      : _categoryBreakdown.map((cat) {
                        final total = (cat['total'] as num?)?.toDouble() ?? 0;
                        final pct = grandTotal > 0 ? (total / grandTotal * 100) : 0;
                        return PieChartSectionData(
                          value: total,
                          title: '${pct.toStringAsFixed(0)}%',
                          color: parseHexColor(cat['color'] as String?),
                          radius: 60,
                          titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                        );
                      }).toList(),
                    sectionsSpace: 4,
                    centerSpaceRadius: 40,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: _isLoading 
                ? List.generate(3, (i) => _buildPieLegendItem(Colors.grey.withOpacity(0.2), 'Category Name', currency, 0))
                : _categoryBreakdown.map((cat) {
                  return _buildPieLegendItem(
                    parseHexColor(cat['color'] as String?),
                    cat['name'] as String,
                    currency,
                    (cat['total'] as num?)?.toDouble() ?? 0
                  );
                }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieLegendItem(Color color, String name, String currency, double total) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text('$name ($currency${total.toStringAsFixed(0)})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildBarChart(ThemeData theme, String currency) {
    final maxVal = _isLoading ? 100.0 : _monthlyTrend.fold<double>(
        0, (m, t) => ((t['total'] as num?)?.toDouble() ?? 0) > m ? (t['total'] as num).toDouble() : m);

    return AppTheme.glassEffect(
      child: Container(
        decoration: AppTheme.glassDecoration(context: context, opacity: 0.03),
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
        child: SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxVal > 0 ? maxVal * 1.2 : 100,
              barTouchData: BarTouchData(
                enabled: !_isLoading,
                touchTooltipData: BarTouchTooltipData(
                  tooltipRoundedRadius: 8,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      '$currency${rod.toY.toStringAsFixed(0)}',
                      const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) => _monthLabel(value.toInt()),
                    reservedSize: 30,
                  ),
                ),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(show: false),
              barGroups: _isLoading
                ? List.generate(6, (i) => BarChartGroupData(x: i, barRods: [BarChartRodData(toY: 50 + (i * 10), color: Colors.grey.withOpacity(0.1), width: 16)]))
                : List.generate(_monthlyTrend.length, (i) {
                  final total = (_monthlyTrend[i]['total'] as num?)?.toDouble() ?? 0;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: total,
                        color: theme.colorScheme.primary,
                        width: 18,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  );
                }),
            ),
          ),
        ),
      ),
    );
  }

  /// Line chart showing spending trend over time (Phase 1 requirement)
  Widget _buildLineChart(ThemeData theme, String currency) {
    final maxVal = _isLoading ? 100.0 : _monthlyTrend.fold<double>(
        0, (m, t) => ((t['total'] as num?)?.toDouble() ?? 0) > m ? (t['total'] as num).toDouble() : m);

    return AppTheme.glassEffect(
      child: Container(
        decoration: AppTheme.glassDecoration(context: context, opacity: 0.03),
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
        child: SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              maxY: maxVal > 0 ? maxVal * 1.2 : 100,
              minY: 0,
              lineTouchData: LineTouchData(
                enabled: !_isLoading,
                touchTooltipData: LineTouchTooltipData(
                  tooltipRoundedRadius: 8,
                  getTooltipItems: (spots) => spots.map((spot) {
                    return LineTooltipItem(
                      '$currency${spot.y.toStringAsFixed(0)}',
                      const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    );
                  }).toList(),
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) => _monthLabel(value.toInt()),
                    reservedSize: 30,
                  ),
                ),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: theme.dividerColor.withOpacity(0.05),
                  strokeWidth: 1,
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: _isLoading
                    ? [const FlSpot(0, 30), const FlSpot(1, 60), const FlSpot(2, 45), const FlSpot(3, 80)]
                    : List.generate(_monthlyTrend.length, (i) {
                        final total = (_monthlyTrend[i]['total'] as num?)?.toDouble() ?? 0;
                        return FlSpot(i.toDouble(), total);
                      }),
                  isCurved: true,
                  preventCurveOverShooting: true,
                  color: theme.colorScheme.primary,
                  barWidth: 3,
                  dotData: FlDotData(
                    show: !_isLoading,
                    getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                      radius: 4,
                      color: theme.colorScheme.primary,
                      strokeWidth: 2,
                      strokeColor: theme.scaffoldBackgroundColor,
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        theme.colorScheme.primary.withOpacity(0.2),
                        theme.colorScheme.primary.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _monthLabel(int idx) {
    if (idx < 0 || idx >= _monthlyTrend.length) return const SizedBox.shrink();
    final monthStr = _monthlyTrend[idx]['month'] as String;
    final parts = monthStr.split('-');
    final monthNum = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    final label = DateFormat('MMM').format(DateTime(2000, monthNum));
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppTheme.glassEffect(
      child: Container(
        decoration: AppTheme.glassDecoration(context: context, opacity: 0.05),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.w800, 
                color: color,
                letterSpacing: -0.5,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label, 
              style: TextStyle(
                fontSize: 11, 
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.6),
              )
            ),
          ],
        ),
      ),
    );
  }
}
