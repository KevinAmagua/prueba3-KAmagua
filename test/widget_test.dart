import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:prueba3_ka_version_a/data/config/app_config.dart';
import 'package:prueba3_ka_version_a/main.dart';
import 'package:prueba3_ka_version_a/providers/app_provider.dart';
import 'package:prueba3_ka_version_a/widgets/chat_widgets.dart';

AppProvider _providerOf(WidgetTester tester) {
  final context = tester.element(find.byType(Scaffold).last);
  return Provider.of<AppProvider>(context, listen: false);
}

Future<void> _pumpRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() {
    // Los tests validan UI/estado local; Supabase Realtime deja timers
    // pendientes que el framework de tests reporta como error.
    AppConfig.enableSupabase = false;
  });

  testWidgets('Pantalla de inicio con ambos roles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CntRescueApp());

    expect(find.text('Entrar como andinista'), findsOneWidget);
    expect(find.text('Entrar como rescatista'), findsOneWidget);
  });

  testWidgets('Escenario 1: entrar como andinista abre su pantalla', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CntRescueApp());

    await tester.tap(find.text('Entrar como andinista'));
    await _pumpRoute(tester);

    expect(find.textContaining('Panel del Andinista'), findsOneWidget);
    expect(find.text('Salir'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ChatHeader),
        matching: find.byWidgetPredicate(
          (widget) => widget is ChatRoleAvatar && widget.role == 'rescatista',
        ),
      ),
      findsOneWidget,
    );
    expect(_providerOf(tester).currentRole, UserRole.andinista);
  });

  testWidgets('Escenario 1: entrar como rescatista abre su pantalla', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CntRescueApp());

    await tester.tap(find.text('Entrar como rescatista'));
    await _pumpRoute(tester);

    expect(find.textContaining('Panel de Guardia'), findsOneWidget);
    expect(find.text('Salir'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ChatHeader),
        matching: find.byWidgetPredicate(
          (widget) => widget is ChatRoleAvatar && widget.role == 'andinista',
        ),
      ),
      findsOneWidget,
    );
    expect(_providerOf(tester).isSendingPositions, isFalse);
  });

  testWidgets(
    'Escenario 2: salir vuelve al inicio y deja de enviar posiciones',
    (WidgetTester tester) async {
      await tester.pumpWidget(const CntRescueApp());

      await tester.tap(find.text('Entrar como andinista'));
      await _pumpRoute(tester);

      await tester.tap(find.text('Salir'));
      await _pumpRoute(tester);

      final provider = _providerOf(tester);
      expect(find.text('Entrar como andinista'), findsOneWidget);
      expect(provider.currentRole, UserRole.none);
      expect(provider.isSendingPositions, isFalse);
    },
  );

  testWidgets('El chat muestra avatar del rol que escribe', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CntRescueApp());

    await tester.tap(find.text('Entrar como andinista'));
    await _pumpRoute(tester);

    await tester.enterText(
      find.byType(TextField),
      'Estoy pendiente de tu ruta',
    );
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();

    expect(find.text('Estoy pendiente de tu ruta'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ChatRoleAvatar && widget.role == 'rescatista',
      ),
      findsAtLeastNWidgets(2),
    );
  });

  testWidgets(
    'Caída simulada muestra 20 segundos y "Estoy bien" avisa al chat',
    (WidgetTester tester) async {
      await tester.pumpWidget(const CntRescueApp());

      await tester.tap(find.text('Entrar como andinista'));
      await _pumpRoute(tester);

      await tester.tap(find.text('Simular caída (Caída libre + Golpe)'));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.textContaining('20 segundos'), findsOneWidget);
      expect(find.text('ESTOY BIEN (Cancelar)'), findsOneWidget);

      await tester.tap(find.text('ESTOY BIEN (Cancelar)'));
      await tester.pump();

      expect(_providerOf(tester).isFallAlertActive, isFalse);
      expect(find.textContaining('El andinista está bien.'), findsOneWidget);

      // Cerrar el temporizador de retorno a reposo del simulador.
      await tester.pump(const Duration(milliseconds: 700));
    },
  );
}
