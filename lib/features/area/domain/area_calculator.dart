import '../../../core/error/failures.dart';

class AreaCalculator {
  /// Rectangular area in m².
  static double rectangle(double length, double width) {
    if (length <= 0 || width <= 0) {
      throw const InvalidInputFailure('Dimensions must be greater than zero');
    }
    return length * width;
  }
}
