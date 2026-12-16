# CONTRATO Y REGLAS PRINCIPALES - APLICACIÓN CNT COTOPAXI & CHIMBORAZO

Este documento define el **contrato estricto** y las reglas que rigen el desarrollo, validación y prueba de la aplicación móvil de rescate y monitoreo satelital CNT.

---

## 1. Contexto Ficticio
* **Empresa:** CNT (Corporación Nacional de Telecomunicaciones).
* **Servicio:** Planes móviles con conexión satelital Starlink y datos móviles en refugios y rutas de ascenso de los volcanes **Cotopaxi** y **Chimborazo**.
* **Usuarios (Dos roles):**
  1. **Andinista:** Sube la montaña, comparte su posición, su teléfono detecta caídas mediante el acelerómetro y puede chatear con el rescatista.
  2. **Rescatista:** Guardia en el refugio, visualiza la posición del andinista en un mapa, consulta el clima en tiempo real en la ubicación del andinista, conversa mediante chat y recibe alertas automáticas en caso de caídas (si no son canceladas en 20 segundos).

---

## 2. El Contrato (Regla de Oro)
* **Los escenarios son el contrato:** Si algo no está escrito, no se pide. Si se implementa algo distinto a lo escrito, el escenario no se cumple.
* Cualquier modificación o nueva característica debe ceñirse estrictamente a los requerimientos descritos en este documento.

---

## 3. Especificaciones Funcionales por Módulo

### A. Roles y Autenticación
* **Sin Supabase Auth:** No se requiere gestión completa de usuarios. Se trabaja con datos quemados (mock data) y dos roles definidos directamente en la app.
* **Escenario 1: Entrar con un rol**
  * *Dado que* la app muestra la pantalla de inicio con los botones "Entrar como andinista" y "Entrar como rescatista",
  * *Cuando* el usuario presiona uno de los botones,
  * *Entonces* se abre la pantalla correspondiente a ese rol.
* **Escenario 2: Salir del rol**
  * *Dado que* el usuario está en la pantalla de su rol,
  * *Cuando* presiona salir,
  * *Entonces* vuelve a la pantalla de inicio y la app deja de enviar posiciones.

### B. Detección de Caídas (Acelerómetro y Simulador)
* **Lectura normal:** El teléfono quieto sobre una mesa o en uso normal registra una aceleración que incluye la gravedad rondando **9,8 m/s²**. Al moverse, la lectura se actualiza en pantalla con indicación de si es real o simulada.
* **Patrón de caída real:** Durante un instante el teléfono casi no registra aceleración (caída libre / cerca de 0 m/s²), y enseguida recibe un golpe fuerte (pico de aceleración alta). Vale con sensor real o con el botón "Simular caida".
* **Ventana de gracia (20 segundos):** Si se detecta una posible caída aparece cuenta regresiva de **20 segundos** con botón **"Estoy bien"**. Si se presiona: **no se avisa al rescatista** y el chat muestra un mensaje del sistema que dice que el andinista está bien. Si llega a cero: se guarda el **evento con la posición**, el rescatista ve un aviso en su pantalla y el chat muestra un mensaje del sistema con la alerta.
* **Simulación Obligatoria:**
  * Debe incluir un **interruptor visible** para pasar del sensor real al modo simulado.
  * Debe incluir un **control deslizante (slider)** para variar la lectura de aceleración manualmente.
  * Debe incluir un botón **"Simular caída"** que produzca el evento completo de manera automatizada.
  * **Indicador:** En pantalla siempre debe verse claramente si la lectura es **Real** o **Simulada**.
  * **Aislamiento visual:** La interfaz de la pantalla no debe cambiar de diseño ni de estructura según la fuente; el cambio entre sensor real y simulador se gestiona fuera de los componentes principales de visualización de datos (indicador sutil/permanente).

### C. Posición en el Mapa
* **Mapa sin costo:** Uso de `flutter_map` con OpenStreetMap (u otra alternativa libre de facturación).
* **Seguimiento:** Con permiso de ubicación concedido, cada **15 segundos** se guarda la posición y el marcador se mueve en el mapa del rescatista **sin recargar la pantalla**.
* **Permiso negado:** Se muestra un mensaje que explica para qué se necesita la ubicación y la app **no se cierra**.

### D. Clima en la Posición del Andinista
* API de clima con tier gratuita (ej. **Open-Meteo**).
* Al abrir la pantalla del rescatista o al presionar **Actualizar** se muestran **temperatura y viento** en la posición del andinista.
* Si falla la consulta: la tarjeta muestra exactamente **"No se pudo obtener el clima"** con botón **Reintentar** y la app no se cierra.

### E. Chat en Tiempo Real e Historial
* Comunicación bidireccional entre roles mediante **Supabase Realtime**: el mensaje aparece en el otro dispositivo sin recargar.
* **Historial:** al abrir el chat se ven los mensajes anteriores **en orden**, y los **mensajes del sistema se distinguen** de los escritos por las personas.

---

## 4. Arquitectura y Separación de Responsabilidades
* **Patrón de Arquitectura:** Clean Architecture / MVVM o Repository Pattern con estricta separación de capas.
* **Regla estricta:** La interfaz gráfica (UI / Widgets) **NUNCA** debe acceder directamente a:
  1. El sensor físico del dispositivo (acelerómetro).
  2. La base de datos o servicios de Supabase (Base de datos / Realtime).
  3. La API externa de clima.
* *Nota sobre la arquitectura implementada:* Se utiliza **Repository / Service Pattern** con **State Management (ChangeNotifier / Provider)**, donde la UI interactúa únicamente con ViewModels/Providers, los cuales llaman a Repositorios/Servicios aislados.

---

## 5. Estructura de Datos en Base de Datos (Supabase)
Tablas mínimas requeridas:
1. **`positions`** (id, role, latitude, longitude, timestamp, is_simulated)
2. **`chat_messages`** (id, sender_role, message, timestamp)
3. **`events`** (id, event_type, description, latitude, longitude, timestamp, resolved) — el evento de caída se guarda **con la posición**.

---

## 6. Documentación y Verificación
* Se generará el archivo **`VERIFICACION.md`** con la matriz de pruebas y escenarios.
* Se mantendrá la carpeta **`evidencias/`** para albergar las capturas de pantalla de validación.

---

## 7. Arquitectura implementada (elección)
**Repository / Service Pattern + ChangeNotifier (Provider).**
* `lib/screens/*` → solo llama a `AppProvider`.
* `lib/providers/app_provider.dart` → orquesta roles, permiso y envío de posiciones cada 15 s, ventana de gracia de 20 s, chat con historial y mensajes del sistema, clima con error/reintento y la detección de caída en dos fases (aire → golpe).
* `lib/data/services/sensor_service.dart` → único acceso al acelerómetro y al simulador (incluye gravedad, reposo ≈ 9,8 m/s²).
* `lib/data/services/supabase_service.dart` → único acceso a Supabase (tablas `positions`, `chat_messages`, `events` y Realtime).
* `lib/data/services/weather_service.dart` → único acceso a Open-Meteo (tier gratuito).
* `lib/data/config/app_config.dart` → credenciales inyectables desde `.env` con `--dart-define-from-file=.env` (`SUPABASE_URL`, `SUPABASE_ANON_KEY` o `SUPABASE_PUBLISHABLE_KEY`). Plantilla en `.env.example`, instrucciones en `CONFIGURACION.md`. Sin credenciales la app corre con datos quemados.
* `supabase/schema.sql` → DDL de las tres tablas (eventos con lat/lon) y su publicación Realtime.
* Permisos nativos: `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` en Android y `NSLocationWhenInUseUsageDescription` en iOS.

---

## 8. Diseño visual (referencias del usuario)
* Paleta y estilo tomados de `icon.jpeg` y `login.jpeg`: azul noche (`#13253B`), cian (`#94CCCD`) y ámbar (`#E98C0B`). Definida en `lib/theme/app_theme.dart`.
* `assets/brand_icon.jpeg` (copia de `icon.jpeg`) es el logo usado en la pantalla de entrada (`lib/widgets/brand_logo.dart`).
* El icono de launcher de Android/iOS/web/macOS se genera directamente desde `icon.jpeg` de la raíz (mipmaps `android/app/src/main/res/mipmap-*/ic_launcher.png`, `ios/Runner/Assets.xcassets/AppIcon.appiconset`, `web/icons`, `web/favicon.png` y `macos/Runner/Assets.xcassets/AppIcon.appiconset`). No se usa el icono por defecto de Flutter.
* La pantalla de entrada conserva **solo** los dos botones que exige la lógica: “Entrar como andinista” y “Entrar como rescatista”. **No** se agregan los botones innecesarios visibles en `login.jpeg` (iniciar sesión, correo/contraseña, “¿Olvidaste tu contraseña?”, crear cuenta, invitado ni redes sociales).
* El resto de pantallas (andinista y rescatista) usa la misma paleta, sin modificar textos ni callbacks verificados en `VERIFICACION.md`.
