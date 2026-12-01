import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Shares of a whole, with the total in the hole. `holeRatio: 0` makes a
/// pie.
class ChartsDonutExample extends StatelessWidget {
  const ChartsDonutExample({super.key});

  static const browsers = [
    UnaChartSegment(label: 'Chrome', value: 275),
    UnaChartSegment(label: 'Safari', value: 200),
    UnaChartSegment(label: 'Firefox', value: 187),
    UnaChartSegment(label: 'Edge', value: 173),
    UnaChartSegment(label: 'Other', value: 90),
  ];

  static const storage = [
    UnaChartSegment(label: 'Photos', value: 28),
    UnaChartSegment(label: 'Apps', value: 19),
    UnaChartSegment(label: 'Messages', value: 11),
    UnaChartSegment(label: 'System', value: 6),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final total = browsers.fold<double>(0, (sum, s) => sum + s.value);
    return Wrap(
      spacing: 24,
      runSpacing: 24,
      alignment: WrapAlignment.center,
      children: [
        SizedBox(
          width: 280,
          child: UnaCard(
            title: const Text('Browsers'),
            description: const Text('Visitors this month'),
            child: UnaColumn(
              gap: GapSize.lg,
              children: [
                SizedBox(
                  height: 200,
                  child: UnaDonutChart(
                    segments: browsers,
                    semanticLabel: 'Visitors by browser',
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          NumberFormat.decimalPattern().format(total),
                          style: theme.textTheme.h3,
                        ),
                        Text('Visitors', style: theme.textTheme.caption),
                      ],
                    ),
                  ),
                ),
                const UnaChartLegend(entries: browsers),
              ],
            ),
          ),
        ),
        const SizedBox(
          width: 280,
          child: UnaCard(
            title: Text('Storage'),
            description: Text('64 GB used'),
            child: UnaColumn(
              gap: GapSize.lg,
              children: [
                SizedBox(
                  height: 200,
                  child: UnaDonutChart(
                    holeRatio: 0,
                    segments: storage,
                    semanticLabel: 'Storage by kind',
                  ),
                ),
                UnaChartLegend(entries: storage),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
