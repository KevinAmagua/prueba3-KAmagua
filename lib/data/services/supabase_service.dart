import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

/// Único acceso a Supabase (Base de datos + Realtime). La UI nunca lo consulta.
class SupabaseService {
  bool _isInitialized = false;
  RealtimeChannel? _channel;

  final StreamController<Map<String, dynamic>> _chatController = StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _positionController = StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<Map<String, dynamic>> _eventController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get chatStream => _chatController.stream;
  Stream<Map<String, dynamic>> get positionStream => _positionController.stream;
  Stream<Map<String, dynamic>> get eventStream => _eventController.stream;

  Future<void> init() async {
    if (!AppConfig.hasSupabase) return;

    try {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabaseKey,
      );
      _isInitialized = true;

      _channel = Supabase.instance.client.channel('cnt-cotopaxi-chimborazo');
      _channel!.onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'chat_messages',
        callback: (payload) => _chatController.add(payload.newRecord),
      );
      _channel!.onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'positions',
        callback: (payload) => _positionController.add(payload.newRecord),
      );
      _channel!.onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'events',
        callback: (payload) => _eventController.add(payload.newRecord),
      );
      _channel!.subscribe();
    } catch (_) {
      // Credenciales inválidas o tablas aún no creadas: la app sigue abierta.
      _isInitialized = false;
    }
  }

  Future<void> sendPosition({
    required double lat,
    required double lon,
    required bool isSimulated,
  }) async {
    if (!_isInitialized) return;
    try {
      await Supabase.instance.client.from('positions').insert({
        'role': 'andinista',
        'latitude': lat,
        'longitude': lon,
        'is_simulated': isSimulated,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  Future<void> sendChatMessage(String sender, String message) async {
    if (!_isInitialized) return;
    try {
      await Supabase.instance.client.from('chat_messages').insert({
        'sender_role': sender,
        'message': message,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  Future<void> reportEvent({
    required String eventType,
    required String description,
    required double latitude,
    required double longitude,
  }) async {
    if (!_isInitialized) return;
    try {
      await Supabase.instance.client.from('events').insert({
        'event_type': eventType,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': DateTime.now().toIso8601String(),
        'resolved': false,
      });
    } catch (_) {}
  }

  /// Historial ordenado para el Escenario 2 del chat.
  Future<List<Map<String, dynamic>>> getChatHistory() async {
    if (!_isInitialized) return [];
    try {
      final rows = await Supabase.instance.client
          .from('chat_messages')
          .select()
          .order('timestamp', ascending: true);
      return List<Map<String, dynamic>>.from(rows);
    } catch (_) {
      // Tabla aún no creada: se conserva el mensaje quemado inicial.
      return [];
    }
  }

  void dispose() {
    if (_isInitialized && _channel != null) {
      Supabase.instance.client.removeChannel(_channel!);
    }
    _chatController.close();
    _positionController.close();
    _eventController.close();
  }
}
