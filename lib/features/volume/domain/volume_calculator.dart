import '../../../core/error/failures.dart';

class VolumeCalculator {
  /// Rectangular volume in m³.
  static double box(double length, double width, double height) {
    if (length <= 0 || width <= 0 || height <= 0) {
      throw const InvalidInputFailure('Dimensions must be greater than zero');
    }
    return length * width * height;
  }
}
