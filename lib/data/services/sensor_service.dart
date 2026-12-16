import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

/// Único acceso al acelerómetro. La UI nunca lo consulta directamente.
class SensorService {
  bool _isSimulated = false;
  double _simulatedMagnitude = 9.8;

  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  final StreamController<double> _magnitudeController = StreamController<double>.broadcast();

  Stream<double> get magnitudeStream => _magnitudeController.stream;
  bool get isSimulated => _isSimulated;
  double get simulatedMagnitude => _simulatedMagnitude;

  /// El cambio de fuente ocurre aquí, fuera de la pantalla.
  void setSimulationMode(bool simulated) {
    _isSimulated = simulated;
    if (_isSimulated) {
      _accelerometerSubscription?.pause();
      _magnitudeController.add(_simulatedMagnitude);
    } else {
      _accelerometerSubscription?.resume();
    }
  }

  void setSimulatedMagnitude(double value) {
    _simulatedMagnitude = value;
    if (_isSimulated) {
      _magnitudeController.add(_simulatedMagnitude);
    }
  }

  /// Evento completo: instante en el aire (casi 0 m/s²) y golpe fuerte.
  void simulateFallEvent() {
    _simulatedMagnitude = 1.0;
    _magnitudeController.add(_simulatedMagnitude);

    Future.delayed(const Duration(milliseconds: 300), () {
      _simulatedMagnitude = 26.0;
      _magnitudeController.add(_simulatedMagnitude);

      Future.delayed(const Duration(milliseconds: 600), () {
        _simulatedMagnitude = 9.8;
        _magnitudeController.add(_simulatedMagnitude);
      });
    });
  }

  void initSensor() {
    _accelerometerSubscription = accelerometerEventStream().listen((event) {
      if (!_isSimulated) {
        // Lectura INCLUYENDO gravedad: en reposo ronda 9,8 m/s².
        final magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
        _magnitudeController.add(magnitude);
      }
    });
  }

  void dispose() {
    _accelerometerSubscription?.cancel();
    _magnitudeController.close();
  }
}
