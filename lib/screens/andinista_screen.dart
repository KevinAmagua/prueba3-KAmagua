import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_widgets.dart';

class AndinistaScreen extends StatefulWidget {
  const AndinistaScreen({super.key});

  @override
  State<AndinistaScreen> createState() => _AndinistaScreenState();
}

class _AndinistaScreenState extends State<AndinistaScreen> {
  final TextEditingController _msgController = TextEditingController();

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  void _sendMessage(AppProvider provider) {
    provider.sendMessage('andinista', _msgController.text);
    _msgController.clear();
  }

  Widget _cardTitle(String text, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.amber.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.amber, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel del Andinista - CNT Starlink'),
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
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Indicador permanente de la fuente (real / simulada).
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          provider.isSimulated ? Icons.science : Icons.sensors,
                          color: provider.isSimulated
                              ? AppColors.amber
                              : AppColors.teal,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            provider.isSimulated
                                ? 'Modo: SIMULADOR ACTIVO'
                                : 'Modo: SENSOR REAL (Acelerómetro)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: provider.isSimulated
                                  ? AppColors.amber
                                  : AppColors.success,
                            ),
                          ),
                        ),
                        Switch(
                          value: provider.isSimulated,
                          onChanged: (val) => provider.toggleSimulation(val),
                        ),
                      ],
                    ),
                  ),
                ),

                // Simulador obligatorio: slider + botón de caída completa.
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cardTitle(
                          'Controles de Simulación de Sensor',
                          Icons.tune,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Lectura actual de aceleración: '
                          '${provider.currentMagnitude.toStringAsFixed(2)} m/s² (Reposo ~9.8)',
                          style: const TextStyle(color: AppColors.navyMid),
                        ),
                        const SizedBox(height: 10),
                        Slider(
                          value: provider.simulatedMagnitude,
                          min: 0,
                          max: 30,
                          divisions: 300,
                          label:
                              '${provider.simulatedMagnitude.toStringAsFixed(1)} m/s²',
                          // La pantalla no cambia según la fuente.
                          onChanged: (val) {
                            provider.updateSimulatedMagnitude(val);
                          },
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => provider.triggerSimulatedFall(),
                          icon: const Icon(Icons.warning_amber),
                          label: const Text(
                            'Simular caída (Caída libre + Golpe)',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Posición y clima.
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cardTitle(
                          'Estado de Posición y Clima Satelital',
                          Icons.cloud_sync,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Lat: ${provider.latitude.toStringAsFixed(4)}, '
                          'Lon: ${provider.longitude.toStringAsFixed(4)}',
                        ),
                        Text(
                          'Ubicación: ${provider.locationStatus == LocationStatus.granted ? 'permiso concedido (envío cada 15 s)' : 'sin permiso activo'}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.navySoft,
                          ),
                        ),
                        const Divider(),
                        if (provider.weatherData.isNotEmpty) ...[
                          Text(
                            'Clima en punto actual: '
                            '${provider.weatherData['condition'] ?? 'Desconocido'}',
                          ),
                          Text(
                            'Temperatura: ${provider.weatherData['temperature'] ?? '--'} °C | '
                            'Viento: ${provider.weatherData['windSpeed'] ?? '--'} km/h',
                          ),
                        ] else
                          const Text('Cargando clima...'),
                      ],
                    ),
                  ),
                ),

                // Permiso negado: explicación, sin cerrar la app.
                if (provider.locationMessage != null)
                  Card(
                    color: AppColors.amberLight.withValues(alpha: 0.45),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_off,
                            color: AppColors.amber,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              provider.locationMessage!,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Chat con el rescatista.
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ChatHeader(
                          title: 'Chat con Rescate Refugio',
                          role: 'rescatista',
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 320,
                          decoration: BoxDecoration(
                            color: AppColors.canvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.tealSoft),
                          ),
                          child: ListView.builder(
                            itemCount: provider.messages.length,
                            itemBuilder: (context, index) {
                              final msg = provider.messages[index];
                              return ChatMessageBubble(
                                sender: msg['sender']!,
                                message: msg['message']!,
                                currentRole: 'andinista',
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _msgController,
                                decoration: const InputDecoration(
                                  hintText: 'Escribir mensaje...',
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
          ),

          // Ventana de gracia de 20 segundos ante posible caída.
          if (provider.isFallAlertActive)
            Container(
              color: AppColors.navy.withValues(alpha: 0.72),
              child: Center(
                child: Card(
                  margin: const EdgeInsets.all(28),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.warning,
                          size: 58,
                          color: AppColors.danger,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          '¡Posible caída detectada!',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.danger,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Aviso a rescatistas en: ${provider.graceCountdown} segundos',
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 22),
                        ElevatedButton.icon(
                          onPressed: () => provider.confirmIAmOk(),
                          icon: const Icon(Icons.check_circle),
                          label: const Text('ESTOY BIEN (Cancelar)'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
