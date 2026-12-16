import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_widgets.dart';

class RescatistaScreen extends StatefulWidget {
  const RescatistaScreen({super.key});

  @override
  State<RescatistaScreen> createState() => _RescatistaScreenState();
}

class _RescatistaScreenState extends State<RescatistaScreen> {
  final TextEditingController _msgController = TextEditingController();

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  void _sendMessage(AppProvider provider) {
    provider.sendMessage('rescatista', _msgController.text);
    _msgController.clear();
  }

  @override
  void initState() {
    super.initState();
    // Escenario 1 del clima: al abrir la pantalla se consulta el clima.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<AppProvider>(context, listen: false).fetchWeather();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final climberLatLng = LatLng(provider.latitude, provider.longitude);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Guardia - Rescate CNT'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton.icon(
            onPressed: () {
              provider.logout();
              Navigator.pop(context);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Salir'),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          // Aviso rojo visible tras una caída sin respuesta.
          if (provider.latestFallAlert != null)
            Container(
              width: double.infinity,
              color: AppColors.danger,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'AVISO: ${provider.latestFallAlert}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Mapa OSM: el marcador se mueve sin recargar.
          Expanded(
            flex: 4,
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.teal, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: climberLatLng,
                  initialZoom: 14,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.cnt.rescate.cotopaxi',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: climberLatLng,
                        width: 80,
                        height: 80,
                        child: const Column(
                          children: [
                            Icon(
                              Icons.hiking,
                              color: AppColors.danger,
                              size: 38,
                            ),
                            Text(
                              'Andinista',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Clima y registro de eventos.
          Expanded(
            flex: 3,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.tealSoft),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.cloud,
                          color: AppColors.amber,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: Text(
                            'Clima en la posición del andinista',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        Text(
                          provider.isSimulated
                              ? 'Fuente: SIMULADA'
                              : 'Fuente: REAL',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.navySoft,
                          ),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton.icon(
                          onPressed: () => provider.fetchWeather(),
                          icon: const Icon(Icons.refresh, size: 15),
                          label: const Text('Actualizar'),
                          style: ElevatedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Coordenadas: ${climberLatLng.latitude.toStringAsFixed(4)}, '
                      '${climberLatLng.longitude.toStringAsFixed(4)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.navySoft,
                      ),
                    ),
                    if (provider.isWeatherLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else if (provider.hasWeatherError)
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'No se pudo obtener el clima',
                              style: TextStyle(color: AppColors.danger),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => provider.fetchWeather(),
                            icon: const Icon(Icons.replay),
                            label: const Text('Reintentar'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.amber,
                            ),
                          ),
                        ],
                      )
                    else if (provider.weatherData.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.thermostat,
                            color: AppColors.amber,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Temperatura: ${provider.weatherData['temperature']} °C',
                          ),
                          const SizedBox(width: 16),
                          const Icon(
                            Icons.air,
                            color: AppColors.navySoft,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Viento: ${provider.weatherData['windSpeed']} km/h',
                          ),
                        ],
                      ),
                      Text('Condición: ${provider.weatherData['condition']}'),
                    ],
                    const Divider(),
                    const Text(
                      'Registro de Alertas y Eventos:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    SizedBox(
                      height: 60,
                      child: ListView.builder(
                        itemCount: provider.eventsLog.length,
                        itemBuilder: (context, index) {
                          return Text(
                            '• ${provider.eventsLog[index]}',
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 13,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Chat Realtime con el andinista.
          Expanded(
            flex: 7,
            child: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.tealSoft),
              ),
              child: Column(
                children: [
                  const ChatHeader(
                    title: 'Chat con Andinista',
                    role: 'andinista',
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: provider.messages.length,
                      itemBuilder: (context, index) {
                        final msg = provider.messages[index];
                        return ChatMessageBubble(
                          sender: msg['sender']!,
                          message: msg['message']!,
                          currentRole: 'rescatista',
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgController,
                          decoration: const InputDecoration(
                            hintText: 'Mensaje de rescate...',
                            prefixIcon: Icon(Icons.message_outlined),
                            isDense: true,
                          ),
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(provider),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        tooltip: 'Enviar mensaje',
                        icon: const Icon(Icons.send_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.amber,
                          foregroundColor: AppColors.navy,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () => _sendMessage(provider),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
