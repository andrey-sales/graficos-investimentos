import 'dart:math' as math;

class AxisScale {
  const AxisScale._(this.min, this.max, this.interval);

  factory AxisScale.including(Iterable<double> values, {int divisions = 4}) {
    final low = values.fold(0.0, math.min);
    final high = values.fold(0.0, math.max);
    final span = high - low;
    if (span == 0) return const AxisScale._(-1, 1, 1);

    final rough = span / divisions;
    final magnitude = math.pow(10, (math.log(rough) / math.ln10).floor());
    final factor = [
      1,
      2,
      5,
      10,
    ].firstWhere((step) => step * magnitude >= rough, orElse: () => 10);
    final interval = (factor * magnitude).toDouble();

    return AxisScale._(
      (low / interval).floor() * interval,
      (high / interval).ceil() * interval,
      interval,
    );
  }

  final double min;
  final double max;
  final double interval;
}
