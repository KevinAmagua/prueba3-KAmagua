# CONFIGURACIÓN EXTERNA (.env)

La app no guarda credenciales en el código. Todas se leen de `.env` en tiempo de compilación.

## 1. Preparar el archivo

```powershell
copy .env.example .env
```

Editar `.env` con este formato (**sin comillas ni espacios alrededor de `=`**):

```env
SUPABASE_URL=https://TU_PROYECTO.supabase.co
SUPABASE_ANON_KEY=TU_ANON_O_PUBLISHABLE_KEY
SUPABASE_PUBLISHABLE_KEY=
```

- **SUPABASE_URL** y una de las dos claves son obligatorias para que funcionen el chat Realtime, el historial, el guardado de posiciones y de eventos.
- Si usas `SUPABASE_ANON_KEY`, deja `SUPABASE_PUBLISHABLE_KEY` vacío (y al revés).
- **Open-Meteo** y **OpenStreetMap** no necesitan clave: deja sus variables comentadas.
- `.env` está excluido en `.gitignore`; `.env.example` es la plantilla documentada.

## 2. Ejecutar con el archivo

```powershell
flutter pub get
flutter run --dart-define-from-file=.env
```

Para dos dispositivos (andinista y rescatista), ejecutar el mismo comando en ambos con el mismo `.env`.

También se puede compilar:

```powershell
flutter build apk --dart-define-from-file=.env
```

## 3. Supabase (una sola vez)

1. Crear proyecto en Supabase. **No activar Auth**: los roles van quemados en la app.
2. En *SQL Editor*, ejecutar `supabase/schema.sql`. Eso crea:
   - `positions` (con `is_simulated`),
   - `chat_messages`,
   - `events` (con `latitude` y `longitude`),
   - las tres tablas en la publicación `supabase_realtime`.
3. Copiar la URL y la key desde *Project Settings > API* al `.env`.

Las políticas RLS del SQL son de acceso anónimo **solo para la demostración**.

## 4. Sin `.env`

Si los valores están vacíos, la app abre igual: sensor, simulador, mapa, clima, roles y chat local funcionan, pero no hay persistencia ni Realtime entre dispositivos.

## 5. MCP de Supabase (solo para desarrollo, en OpenCode)

El servidor MCP quedó configurado en **`opencode.json`** (proyecto local, V2: `mcp.servers`). No requiere `npm`/`pip`: OpenCode v2 ya trae el transporte HTTP remoto.

Estado actual: `opencode mcp list` muestra `supabase  needs authentication`.

Para autorizarlo:
1. Abrir OpenCode en este proyecto.
2. Ejecutar `/mcps`.
3. Seleccionar `supabase` y completar el inicio de sesión OAuth en el navegador.

Hasta que diga `connected`, el MCP no expone herramientas. **El MCP es una ayuda para desarrollar; la app no lo usa**: ella se conecta a Supabase con las claves del `.env` y el SDK `supabase_flutter`.

## 6. Estado verificado en este equipo

- `.env`: URL del proyecto y `SUPABASE_PUBLISHABLE_KEY` presentes (no se imprimen aquí). La URL coincide con la reportada por el MCP (`get_project_url`).
- Esquema aplicado en Supabase mediante migración `cnt_rescue_schema` (MCP). Tablas confirmadas: `positions`, `chat_messages`, `events`, con sus columnas.
- Las 3 tablas figuran en la publicación `supabase_realtime` y tienen su política `demo_anon_*` (RLS activo).
- Prueba de ida y vuelta por REST con la key del `.env`: `insert → select → delete OK` en las 3 tablas; quedan 0 filas.
- `GET /rest/v1/positions`, `/chat_messages` y `/events` responden `HTTP 200 []`.
- `flutter analyze`: sin issues.
- `flutter test --dart-define-from-file=.env`: 5/5 en verde. Los tests desactivan Supabase (`AppConfig.enableSupabase = false`) para que GoTrue/Realtime no dejen timers pendientes al desmontar el árbol.

## 7. Generar el APK (credenciales incluidas)

El error clásico “en Android Studio funciona pero en el APK no” ocurre por dos causas, ya corregidas aquí:

1. **Permiso INTERNET**: el manifest de `debug` lo agregaba, pero el de `release` no. Ahora está en `android/app/src/main/AndroidManifest.xml`, así que Supabase/Open-Meteo/OSM funcionan también en Release.
2. **Variables de entorno**: `String.fromEnvironment` solo toma los valores que se pasan **al compilar**. Por eso hay que usar `--dart-define-from-file=.env` también al generar el APK; si se compila sin esa bandera, las credenciales quedan vacías.

Comando directo:

```powershell
flutter build apk --release --dart-define-from-file=.env
```

O con el script que valida que `.env` esté completo:

```powershell
powershell -ExecutionPolicy Bypass -File .\build_apk.ps1
```

Resultado: `build\app\outputs\flutter-apk\app-release.apk`.

Firma: si no hay `android/key.properties`, se usa la firma debug (sirve para instalar el APK en pruebas). Para Play Store, copiar `android/key.properties.example` a `android/key.properties`, generar un keystore y rellenar los valores; el build detecta el archivo automáticamente. `key.properties` y los `*.jks` están excluidos en `android/.gitignore`.

APK generado y verificado en este equipo: `app-release.apk` (51,1 MB).

- `aapt dump badging`: contiene `INTERNET`, `ACCESS_FINE_LOCATION` y `ACCESS_COARSE_LOCATION`.
- Inspección de `libapp.so`: la URL de Supabase y el prefijo de la key están dentro del binario → las credenciales quedaron incrustadas.
- `apksigner verify`: firmado con `CN=Android Debug` (sirve para instalar; para Play Store hace falta `key.properties` con firma propia).

Checklist rápido tras instalar el APK:

- Abrir la app → seleccionar andinista → aceptar permiso de ubicación.
- “Simular caída” → cuenta de 20 s → “ESTOY BIEN (Cancelar)”.
- Panel rescatista → mapa OSM y clima (o el texto exacto de error + Reintentar).
- Enviar un mensaje desde un dispositivo y verificar que aparece en el otro sin recargar.
