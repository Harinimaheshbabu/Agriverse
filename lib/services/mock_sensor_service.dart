import 'dart:async';
import 'dart:math';

class SensorData {
  final double moisture;
  final double temperature;
  final double humidity;
  final double soilPh;
  final double nitrogen;
  final double phosphorus;
  final double potassium;
  final double parLight;
  final double tankLevel;
  final bool pumpOn;
  final bool rainExpected;
  final String moistureTrend;
  final DateTime lastWatered;

  SensorData({
    required this.moisture,
    required this.temperature,
    required this.humidity,
    required this.soilPh,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.parLight,
    required this.tankLevel,
    required this.pumpOn,
    required this.rainExpected,
    required this.moistureTrend,
    required this.lastWatered,
  });
}

class MockSensorService {
  static final MockSensorService instance = MockSensorService._internal();
  MockSensorService._internal();

  final Random _rng = Random();
  final StreamController<SensorData> _controller =
      StreamController<SensorData>.broadcast();

  Stream<SensorData> get dataStream => _controller.stream;

  // Current values
  double _moisture = 68;
  double _temp = 28;
  double _humidity = 72;
  double _ph = 6.5;

  final double _nitrogen = 23;
  final double _phosphorus = 18;
  final double _potassium = 30;

  final double _parLight = 350;

  double _tankLevel = 40; // %
  bool _rainExpected = true;

  bool _pumpOn = false;
  DateTime _lastWatered = DateTime.now().subtract(const Duration(hours: 2));

  final List<double> _moistureHistory = [70, 69, 68, 67, 66];

  void start() {
    Timer.periodic(const Duration(seconds: 3), (_) => _updateValues());
  }

  void _updateValues() {
    // Simulate environment changes
    _temp += _rng.nextDouble() * 0.4 - 0.2;
    _humidity += _rng.nextDouble() * 1.2 - 0.6;
    _ph += _rng.nextDouble() * 0.1 - 0.05;

    // Moisture logic
    if (_pumpOn && _tankLevel > 5) {
      _moisture += 2 + _rng.nextDouble();
      _tankLevel -= 3;
      _lastWatered = DateTime.now();
    } else {
      _moisture -= 0.7 + _rng.nextDouble() * 0.5;
    }

    _moisture = _moisture.clamp(10, 90);

    // Update moisture trend
    _moistureHistory.removeAt(0);
    _moistureHistory.add(_moisture);

    String trend = "Stable";
    double last = _moistureHistory.last;
    double prev = _moistureHistory[_moistureHistory.length - 2];

    if (last < prev - 0.6) trend = "Falling";
    if (last > prev + 0.6) trend = "Rising";

    // Auto Mode smart logic
    if (_rainExpected) {
      if (_moisture < 30) {
        _pumpOn = true;
      } else {
        _pumpOn = false;
      }
    } else {
      if (_moisture < 40 && _tankLevel > 15) _pumpOn = true;
      if (_moisture > 70) _pumpOn = false;
    }

    // Fill stream
    _controller.add(SensorData(
      moisture: _moisture,
      temperature: _temp,
      humidity: _humidity,
      soilPh: _ph,
      nitrogen: _nitrogen,
      phosphorus: _phosphorus,
      potassium: _potassium,
      parLight: _parLight,
      tankLevel: _tankLevel,
      pumpOn: _pumpOn,
      rainExpected: _rainExpected,
      moistureTrend: trend,
      lastWatered: _lastWatered,
    ));
  }

  // Manual override
  void simulateRain(bool val) => _rainExpected = val;

  void refillTank() => _tankLevel = 100;

  void forcePump(bool val) => _pumpOn = val;
}

