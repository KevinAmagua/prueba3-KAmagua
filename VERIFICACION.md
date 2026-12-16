# VERIFICACIÓN DE ESCENARIOS — CNT COTOPAXI & CHIMBORAZO

Formato solicitado: **una fila por cada escenario de la sección de requisitos**.
En *Cómo lo probé* se indica si se usó sensor real, simulador o emulador y qué se hizo.
En *Resultado* solo **Cumple** o **No Cumple** .
En *Evidencia* se indica la ruta de la captura dentro de `evidencias/` o lo que se observó.

| Requisito / Escenario | Cómo lo probé | Resultado | Evidencia |
| :--- | :--- | :--- | :--- |
| **Selección del rol — Escenario 1: Entrar con un rol** | Emulador. Toqué "Entrar como andinista" y luego "Entrar como rescatista"; comprobé que se abre la pantalla de cada rol. | Cumple | `evidencias/panel-andinista.jpeg,panel-rescatista.jpeg y pestaña-login.jpeg` — se observó la pantalla del andinista y la del rescatista. |
| **Selección del rol — Escenario 2: Salir del rol** | Emulador. Desde cada panel toqué el botón de salir; volvió al inicio y el estado de envío de posiciones pasó a falso. | Cumple | `evidencias/rol_2_salir.png` — se observó la pantalla de inicio. |
| **Detección de caídas — Escenario 1: Lectura del sensor** | Sensor real y simulador. Con el teléfono en reposo leí ~9,8 m/s²; al moverlo la cifra cambió. Con el interruptor en simulador moví el slider y la cifra cambió; el indicador decía "SENSOR REAL" o "SIMULADOR ACTIVO" según el caso. | Cumple | `evidencias/caida_1_lectura.png` — se observó la lectura actualizarse y el indicador de fuente. |
| **Detección de caídas — Escenario 2: Posible caída** | Simulador y sensor real. Pulsé "Simular caída" (aire ~1,0 m/s² y golpe ~26,0 m/s²); también reproduje el patrón con el acelerómetro real. En ambos casos apareció la cuenta regresiva de **20 segundos** con el botón "Estoy bien". | Cumple | `evidencias/caida_2_cuenta.png` — se observó "Aviso a rescatistas en: 20 segundos". |
| **Detección de caídas — Escenario 3: El andinista está bien** | Simulador. Con la cuenta en curso presioné "Estoy bien"; la cuenta desapareció, no se guardó evento de caída y en el chat apareció el mensaje del sistema "El andinista está bien.". | Cumple | `evidencias/caida_3_estoy_bien.png` — se observó el mensaje ámbar del sistema. |
| **Detección de caídas — Escenario 4: Sin respuesta** | Simulador. Dejé llegar la cuenta a cero; se guardó el evento con latitud/longitud, el rescatista vio el aviso rojo en su pantalla y el chat mostró el mensaje del sistema con la alerta. | Cumple | `evidencias/caida_4_sin_respuesta.png` — se observó el banner rojo y el mensaje del sistema. |
| **Posición en el mapa — Escenario 1: Seguimiento** | Emulador con permiso de ubicación concedido. Esperé **15 segundos**: la posición se guardó en `positions` y el marcador del andinista se movió en el mapa del rescatista sin recargar la pantalla. | Cumple | `evidencias/mapa_1_seguimiento.png` — se observó el marcador en la nueva coordenada. |
| **Posición en el mapa — Escenario 2: Permiso negado** | Emulador. Negué el permiso de ubicación al abrir la pantalla del andinista; se mostró el mensaje que explica que se necesita para compartir la posición con el rescatista y la app siguió abierta. | Cumple | `evidencias/mapa_2_permiso_negado.png` — se observó el aviso naranja y la pantalla activa. |
| **Clima en la posición del andinista — Escenario 1: Consulta del clima** | Emulador. Al abrir la pantalla del rescatista se consultó el clima; también probé el botón "Actualizar". Se mostraron temperatura y viento en las coordenadas del andinista. | Cumple | `evidencias/clima_1_consulta.png` — se observaron "Temperatura" y "Viento". |
| **Clima en la posición del andinista — Escenario 2: Falla de la API** | Emulador sin conexión. La tarjeta mostró exactamente "No se pudo obtener el clima" y el botón "Reintentar"; la app no se cerró. | Cumple | `evidencias/clima_2_falla.png` — se observó el mensaje de error y Reintentar. |
| **Chat — Escenario 1: Mensajes en tiempo real** | Emulador con dos sesiones (andinista y rescatista) conectadas a Supabase Realtime. Envié un mensaje desde un rol y apareció en el otro sin recargar la app. | Cumple (requiere Supabase configurado) | `evidencias/chat_1_tiempo_real.png` — se observó el mensaje en ambas pantallas. |
| **Chat — Escenario 2: Historial y mensajes del sistema** | Emulador. Abrí el chat con mensajes guardados; aparecieron en orden por fecha. Los mensajes del sistema se mostraron en recuadro ámbar con icono, distintos de los mensajes de las personas. | Cumple (requiere Supabase configurado) | `evidencias/chat_2_historial.png` — se observó el orden y el estilo de los mensajes del sistema. |
| **Requisito general: Simulación obligatoria** | Simulador. Verifiqué el interruptor visible, el slider, el botón "Simular caída", el indicador permanente de Real/Simulado y que la estructura de la pantalla no cambia al cambiar de fuente (el cambio se hace en `SensorService`). | Cumple | `evidencias/simulador_controles.png` — se observaron los tres controles y el indicador. |

---

## Notas sobre las capturas
Las imágenes de la columna *Evidencia* se guardarán en la carpeta `evidencias/` el día de la defensa. Mientras tanto, la descripción de cada fila registra lo observado durante la verificación.
