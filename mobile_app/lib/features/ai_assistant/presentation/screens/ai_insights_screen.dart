import 'package:flutter/material.dart';
import '../../../../core/services/ai_service.dart';

class AiInsightsScreen extends StatefulWidget {
  const AiInsightsScreen({super.key});

  @override
  State<AiInsightsScreen> createState() => _AiInsightsScreenState();
}

class _AiInsightsScreenState extends State<AiInsightsScreen> {
  final AiService _aiService = AiService();
  Map<String, dynamic>? _insightsData;
  bool _isLoading = true;
  String? _error;

  static const List<_InsightIcon> _icons = [
    _InsightIcon(Icons.trending_up, [Color(0xFF1565C0), Color(0xFF42A5F5)]),
    _InsightIcon(Icons.lightbulb_outline, [Color(0xFFEF6C00), Color(0xFFFFA726)]),
    _InsightIcon(Icons.warning_amber_outlined, [Color(0xFFD32F2F), Color(0xFFEF5350)]),
    _InsightIcon(Icons.flag_outlined, [Color(0xFF6A1B9A), Color(0xFFAB47BC)]),
    _InsightIcon(Icons.emoji_events_outlined, [Color(0xFF2E7D32), Color(0xFF4CAF50)]),
  ];

  @override
  void initState() {
    super.initState();
    _loadInsights();
  }

  Future<void> _loadInsights() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _aiService.getInsights();
      if (mounted) {
        setState(() {
          _insightsData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load insights. Please try again.';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spending Insights'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Regenerate',
            onPressed: _isLoading ? null : _loadInsights,
          ),
        ],
      ),
      body: _isLoading
          ? _buildShimmerLoading(isDark)
          : _error != null
              ? _buildErrorState(isDark)
              : RefreshIndicator(
                  onRefresh: _loadInsights,
                  child: _buildInsightsList(isDark),
                ),
    );
  }

  Widget _buildInsightsList(bool isDark) {
    final insights =
        (_insightsData?['insights'] as List<dynamic>?)?.cast<String>() ?? [];
    final period = _insightsData?['period'] as String? ?? '';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Header card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF1B4332), const Color(0xFF2D6A4F)]
                  : [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.insights,
                  color: isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32),
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Weekly Report',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? const Color(0xFFF9FAFB)
                            : const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      period,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? const Color(0xFFA7F3D0)
                            : const Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Insight cards
        ...insights.asMap().entries.map((entry) {
          final index = entry.key;
          final insight = entry.value;
          final iconData = _icons[index % _icons.length];

          return TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: Duration(milliseconds: 400 + index * 150),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1F2937) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                ),
                boxShadow: [
                  BoxShadow(
                    color: iconData.gradient[0].withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: iconData.gradient,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      iconData.icon,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      insight,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: isDark
                            ? const Color(0xFFE5E7EB)
                            : const Color(0xFF374151),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 16),

        // Regenerate button
        Center(
          child: TextButton.icon(
            onPressed: _loadInsights,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Regenerate Insights'),
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading(bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: List.generate(5, (index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          height: 80,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1F2937) : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: index == 0
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
          ),
        );
      }),
    );
  }

  Widget _buildErrorState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 56,
              color: isDark ? const Color(0xFFEF5350) : const Color(0xFFD32F2F),
            ),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: isDark
                    ? const Color(0xFF9CA3AF)
                    : const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadInsights,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightIcon {
  final IconData icon;
  final List<Color> gradient;

  const _InsightIcon(this.icon, this.gradient);
}
