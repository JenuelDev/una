import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Turns a chart's value into the text a tooltip, an axis or assistive
/// technology shows for it: a currency, a unit, a percentage.
typedef UnaChartValueFormatter = String Function(double value);

/// Something a chart draws in one colour and names in its tooltip and
/// legend: a [UnaChartSeries] of a line or bar chart, or a [UnaChartSegment] of
/// a donut.
@immutable
sealed class UnaChartEntry {
  const UnaChartEntry({required this.label, this.color});

  /// What the entry is, as the tooltip, the legend and assistive technology
  /// name it.
  final String label;

  /// The entry's colour. Null takes the next colour of the chart theme's
  /// palette — the colour scheme's `chart1`…`chart5` — by the entry's place
  /// in its chart.
  final Color? color;
}

/// One series of a `UnaLineChart` or `UnaBarChart`: a value per category.
///
/// ```dart
/// const UnaChartSeries(
///   label: 'Desktop',
///   values: [186, 305, 237, 73, 209, 214],
/// )
/// ```
///
/// [values] has a value per x position of its chart, in order: per label,
/// or per `xValues` entry of a line chart.
class UnaChartSeries extends UnaChartEntry {
  /// Creates a series named [label] with a value per category.
  const UnaChartSeries({
    required super.label,
    required this.values,
    super.color,
  });

  /// The values, one per x position, in order. Every value is finite.
  final List<double> values;

  @override
  bool operator ==(Object other) =>
      other is UnaChartSeries &&
      other.label == label &&
      other.color == color &&
      listEquals(other.values, values);

  @override
  int get hashCode => Object.hash(label, color, Object.hashAll(values));

  @override
  String toString() => 'UnaChartSeries($label, $values)';
}

/// One segment of a `UnaDonutChart`: a part of the whole.
///
/// ```dart
/// const UnaChartSegment(label: 'Chrome', value: 275)
/// ```
class UnaChartSegment extends UnaChartEntry {
  /// Creates a segment named [label] worth [value].
  const UnaChartSegment({
    required super.label,
    required this.value,
    super.color,
  }) : assert(value >= 0, 'A segment is not worth less than nothing');

  /// What the segment is worth. The donut gives each segment its share of
  /// the sum of all of them.
  final double value;

  @override
  bool operator ==(Object other) =>
      other is UnaChartSegment &&
      other.label == label &&
      other.color == color &&
      other.value == value;

  @override
  int get hashCode => Object.hash(label, color, value);

  @override
  String toString() => 'UnaChartSegment($label, $value)';
}

/// How a `UnaLineChart` or `UnaSparkline` joins its points.
enum UnaLineInterpolation {
  /// A smooth curve through every point that never overshoots it: between
  /// two points it stays between their values (a monotone cubic).
  monotone,

  /// Straight lines from point to point.
  linear,

  /// A step at each point, halfway between it and its neighbours.
  step,
}
