import 'package:flutter/material.dart';

import '../app/theme_state.dart';

class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.data,
    required this.title,
    this.valueLabel = 'دقائق',
  });

  final List<({String label, double value})> data;
  final String title;
  final String valueLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = accentColorOf(themeStateOf(context).accent);
    final values = data.map((e) => e.value).toList();
    final maxVal = values.isEmpty
        ? 1.0
        : (values.every((v) => v == 0)
            ? 1.0
            : values.reduce((a, b) => a > b ? a : b) * 1.15);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const Spacer(),
                Text('الأسبوع ($valueLabel)', style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 130,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final item in data) _bar(item, maxVal, accent),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(({String label, double value}) item, double maxVal, Color accent) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: 8,
            child: Text(
              item.value == 0 ? '' : _fmt(item.value),
              style: const TextStyle(fontSize: 10, color: Color(0xFF8FA3C8)),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: 22,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      accent.withValues(alpha: 0.95),
                      accent.withValues(alpha: 0.45),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF5A6B8C)),
          ),
        ],
      ),
    );
  }

  String _fmt(double v) =>
      v >= 60 ? '${(v / 60).toStringAsFixed(1)}د' : v.toStringAsFixed(0);
}
