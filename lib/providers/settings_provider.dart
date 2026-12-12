import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';
import '../utils/format.dart';

/// App-wide settings: temperature unit, distance unit, clock format, daily
/// step goal, and the user's body stats (for accurate distance & calories).
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage)
      : _useFahrenheit = _storage.useFahrenheit,
        _useMiles = _storage.useMiles,
        _clock24h = _storage.clock24h,
        _stepGoal = _storage.stepGoal,
        _heightCm = _storage.heightCm,
        _weightKg = _storage.weightKg;

  final StorageService _storage;

  bool _useFahrenheit;
  bool _useMiles;
  bool _clock24h;
  int _stepGoal;
  double _heightCm;
  double _weightKg;

  bool get useFahrenheit => _useFahrenheit;
  bool get useMiles => _useMiles;
  bool get clock24h => _clock24h;
  int get stepGoal => _stepGoal;
  double get heightCm => _heightCm;
  double get weightKg => _weightKg;
  String get unitLabel => tempUnitLabel(_useFahrenheit);

  /// Format a °C value for display using the current unit.
  String temp(double celsius, {bool degree = true}) =>
      formatTemp(celsius, useFahrenheit: _useFahrenheit, degree: degree);

  /// Format a distance given in km using the current unit.
  String distance(double km) => formatDistance(km, miles: _useMiles);

  /// Stride length in metres, estimated from height (~0.415 × height).
  double get strideMetres => _heightCm * 0.415 / 100;

  Future<void> toggleUnit() async {
    _useFahrenheit = !_useFahrenheit;
    notifyListeners();
    await _storage.setUseFahrenheit(_useFahrenheit);
  }

  Future<void> setUseFahrenheit(bool v) async {
    _useFahrenheit = v;
    notifyListeners();
    await _storage.setUseFahrenheit(v);
  }

  Future<void> setUseMiles(bool v) async {
    _useMiles = v;
    notifyListeners();
    await _storage.setUseMiles(v);
  }

  Future<void> setClock24h(bool v) async {
    _clock24h = v;
    notifyListeners();
    await _storage.setClock24h(v);
  }

  Future<void> setStepGoal(int goal) async {
    _stepGoal = goal.clamp(1000, 50000);
    notifyListeners();
    await _storage.setStepGoal(_stepGoal);
  }

  Future<void> setHeightCm(double v) async {
    _heightCm = v.clamp(120, 230);
    notifyListeners();
    await _storage.setHeightCm(_heightCm);
  }

  Future<void> setWeightKg(double v) async {
    _weightKg = v.clamp(30, 250);
    notifyListeners();
    await _storage.setWeightKg(_weightKg);
  }
}
