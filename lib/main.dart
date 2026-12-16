import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/andinista_screen.dart';
import 'screens/rescatista_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CntRescueApp());
}

class CntRescueApp extends StatelessWidget {
  const CntRescueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'CNT Cotopaxi & Chimborazo Rescue',
        theme: buildAppTheme(),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/andinista': (context) => const AndinistaScreen(),
          '/rescatista': (context) => const RescatistaScreen(),
        },
      ),
    );
  }
}
