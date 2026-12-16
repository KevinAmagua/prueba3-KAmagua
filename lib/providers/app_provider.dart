import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../data/services/sensor_service.dart';
import '../data/services/supabase_service.dart';
import '../data/services/weather_service.dart';

enum UserRole { none, andinista, rescatista }
enum LocationStatus { unknown, granted, denied, serviceDisabled, unavailable }

/// Capa intermedia: la UI solo habla con este Provider.
/// Aquí se orquestan sensor, ubicación, Supabase y API externa.
class AppProvider extends ChangeNotifier {
  final SensorService _sensorService = SensorService();
  final SupabaseService _supabaseService = SupabaseService();
  final WeatherService _weatherService = WeatherService();

  UserRole _currentRole = UserRole.none;
  UserRole get currentRole => _currentRole;

  // ---------- Lectura del acelerómetro ----------
  double _currentMagnitude = 9.8;
  double get currentMagnitude => _currentMagnitude;
  bool get isSimulated => _sensorService.isSimulated;
  double get simulatedMagnitude => _sensorService.simulatedMagnitude;

  // ---------- Detección de caída: 20 segundos de gracia ----------
  bool _isFallAlertActive = false;
  bool get isFallAlertActive => _isFallAlertActive;
  int _graceCountdown = 20;
  int get graceCountdown => _graceCountdown;
  Timer? _graceTimer;
  bool _freeFallPending = false;
  Timer? _freeFallWindow;
  String? _latestFallAlert;
  String? get latestFallAlert => _latestFallAlert;

  // ---------- Posición (cada 15 s con permiso concedido) ----------
  double _latitude = -0.6845;
  double _longitude = -78.4367;
  double get latitude => _latitude;
  double get longitude => _longitude;
  bool get isSendingPositions => _positionTimer?.isActive ?? false;
  Timer? _positionTimer;
  LocationStatus _locationStatus = LocationStatus.unknown;
  LocationStatus get locationStatus => _locationStatus;
  String? _locationMessage;
  String? get locationMessage => _locationMessage;

  // ---------- Clima ----------
  Map<String, dynamic> _weatherData = {};
  Map<String, dynamic> get weatherData => _weatherData;
  bool _isWeatherLoading = false;
  bool get isWeatherLoading => _isWeatherLoading;
  bool get hasWeatherError => _weatherData['error'] != null;

  // ---------- Chat ----------
  final List<Map<String, String>> _messages = [
    {'sender': 'rescatista', 'message': 'Refugio CNT Cotopaxi en línea. Monitoreando ruta.'},
  ];
  List<Map<String, String>> get messages => _messages;

  // ---------- Eventos detectados ----------
  final List<String> _eventsLog = [];
  List<String> get eventsLog => _eventsLog;

  StreamSubscription<double>? _sensorSub;
  StreamSubscription<Map<String, dynamic>>? _chatSub;
  StreamSubscription<Map<String, dynamic>>? _positionSub;
  StreamSubscription<Map<String, dynamic>>? _eventSub;

  AppProvider() {
    _initServices();
  }

  Future<void> _initServices() async {
    await _supabaseService.init();
    await _loadChatHistory();

    _chatSub = _supabaseService.chatStream.listen((record) {
      final sender = record['sender_role']?.toString() ?? 'sistema';
      final text = record['message']?.toString() ?? '';
      if (text.isNotEmpty &&
          (_messages.isEmpty ||
              _messages.last['sender'] != sender ||
              _messages.last['message'] != text)) {
        _messages.add({'sender': sender, 'message': text});
        notifyListeners();
      }
    });

    _positionSub = _supabaseService.positionStream.listen((record) {
      final lat = record['latitude'];
      final lon = record['longitude'];
      if (lat is num && lon is num) {
        _latitude = lat.toDouble();
        _longitude = lon.toDouble();
        notifyListeners();
      }
    });

    _eventSub = _supabaseService.eventStream.listen((record) {
      final desc = record['description']?.toString() ?? '';
      if (desc.isNotEmpty && !_eventsLog.contains(desc)) {
        _eventsLog.add(desc);
        _latestFallAlert = desc;
        notifyListeners();
      }
    });

    _sensorService.initSensor();
    _sensorSub = _sensorService.magnitudeStream.listen((magnitude) {
      _currentMagnitude = magnitude;
      _checkFallDetection(magnitude);
      notifyListeners();
    });

    fetchWeather();
  }

  Future<void> _loadChatHistory() async {
    final history = await _supabaseService.getChatHistory();
    if (history.isEmpty) return;
    _messages.clear();
    for (final row in history) {
      _messages.add({
        'sender': row['sender_role']?.toString() ?? 'sistema',
        'message': row['message']?.toString() ?? '',
      });
    }
    notifyListeners();
  }

  // ---------- Roles ----------
  void setRole(UserRole role) {
    _currentRole = role;
    if (role == UserRole.andinista) {
      requestLocationPermission();
    } else {
      _stopPositionSharing();
    }
    notifyListeners();
  }

  void logout() {
    _currentRole = UserRole.none;
    _stopPositionSharing(); // La app deja de enviar posiciones.
    _graceTimer?.cancel();
    _freeFallWindow?.cancel();
    _isFallAlertActive = false;
    _freeFallPending = false;
    notifyListeners();
  }

  // ---------- Permiso y seguimiento ----------
  Future<void> requestLocationPermission() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _locationStatus = LocationStatus.serviceDisabled;
        _locationMessage =
            'El servicio de ubicación del dispositivo está desactivado. La app sigue abierta.';
        _stopPositionSharing();
        notifyListeners();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _locationStatus = LocationStatus.denied;
        _locationMessage =
            'El permiso de ubicación se necesita para compartir tu posición con el '
            'rescatista del refugio y para que pueda verte en el mapa. '
            'Puedes activarlo en los ajustes del dispositivo. La app sigue funcionando.';
        _stopPositionSharing();
        notifyListeners();
        return;
      }

      _locationStatus = LocationStatus.granted;
      _locationMessage = null;
      _startPositionSharing();
      notifyListeners();
    } catch (_) {
      _locationStatus = LocationStatus.unavailable;
      _locationMessage =
          'La ubicación no está disponible en este dispositivo. La app sigue abierta '
          'y conserva la posición de referencia del refugio.';
      notifyListeners();
    }
  }

  void _startPositionSharing() {
    _positionTimer?.cancel();
    _positionTimer = Timer.periodic(const Duration(seconds: 15), (_) async {
      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
        _latitude = position.latitude;
        _longitude = position.longitude;
        _supabaseService.sendPosition(
          lat: _latitude,
          lon: _longitude,
          isSimulated: isSimulated,
        );
        notifyListeners();
      } catch (_) {
        // No se cierra la app: se conserva la última posición conocida.
      }
    });
  }

  void _stopPositionSharing() {
    _positionTimer?.cancel();
  }

  // ---------- Fuente del sensor (cambio fuera de la pantalla) ----------
  void toggleSimulation(bool simulated) {
    _sensorService.setSimulationMode(simulated);
    notifyListeners();
  }

  void updateSimulatedMagnitude(double value) {
    _sensorService.setSimulatedMagnitude(value);
    notifyListeners();
  }

  void triggerSimulatedFall() {
    _sensorService.setSimulationMode(true);
    notifyListeners();
    _sensorService.simulateFallEvent();
  }

  /// Caída = instante casi sin aceleración (aire) + golpe fuerte a continuación.
  void _checkFallDetection(double magnitude) {
    if (_currentRole != UserRole.andinista || _isFallAlertActive) return;

    if (magnitude < 2.0) {
      _freeFallPending = true;
      _freeFallWindow?.cancel();
      _freeFallWindow = Timer(const Duration(milliseconds: 1200), () {
        _freeFallPending = false;
      });
      return;
    }

    if (_freeFallPending && magnitude > 20.0) {
      _freeFallPending = false;
      _freeFallWindow?.cancel();
      _triggerFallAlert();
    }
  }

  void _triggerFallAlert() {
    _isFallAlertActive = true;
    _graceCountdown = 20;
    notifyListeners();

    _graceTimer?.cancel();
    _graceTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _graceCountdown--;
      if (_graceCountdown <= 0) {
        timer.cancel();
        _confirmFallToRescuer();
      } else {
        notifyListeners();
      }
    });
  }

  /// Escenario 3: el andinista está bien → NO se avisa al rescatista.
  void confirmIAmOk() {
    _graceTimer?.cancel();
    _isFallAlertActive = false;
    const message = 'El andinista está bien.';
    _messages.add({'sender': 'sistema', 'message': message});
    _supabaseService.sendChatMessage('sistema', message);
    notifyListeners();
  }

  /// Escenario 4: sin respuesta → evento con posición, aviso y mensaje del sistema.
  void _confirmFallToRescuer() {
    _isFallAlertActive = false;
    final description = 'ALERTA DE CAÍDA DETECTADA en ($_latitude, $_longitude)';
    if (!_eventsLog.contains(description)) {
      _eventsLog.add(description);
    }
    _latestFallAlert = description;

    _supabaseService.reportEvent(
      eventType: 'POSIBLE_CAIDA',
      description: description,
      latitude: _latitude,
      longitude: _longitude,
    );

    final message =
        '⚠️ Alerta de caída: el andinista no respondió. Posición ($_latitude, $_longitude).';
    _messages.add({'sender': 'sistema', 'message': message});
    _supabaseService.sendChatMessage('sistema', message);
    notifyListeners();
  }

  // ---------- Clima en la posición del andinista ----------
  Future<void> fetchWeather() async {
    _isWeatherLoading = true;
    notifyListeners();
    _weatherData = await _weatherService.getWeather(_latitude, _longitude);
    _isWeatherLoading = false;
    notifyListeners();
  }

  // ---------- Chat ----------
  void sendMessage(String sender, String text) {
    if (text.trim().isEmpty) return;
    _messages.add({'sender': sender, 'message': text.trim()});
    _supabaseService.sendChatMessage(sender, text.trim());
    notifyListeners();
  }

  @override
  void dispose() {
    _sensorSub?.cancel();
    _chatSub?.cancel();
    _positionSub?.cancel();
    _eventSub?.cancel();
    _sensorService.dispose();
    _supabaseService.dispose();
    _positionTimer?.cancel();
    _graceTimer?.cancel();
    _freeFallWindow?.cancel();
    super.dispose();
  }
}
