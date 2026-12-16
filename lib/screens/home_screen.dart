import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';

/// Pantalla de entrada inspirada en `login.jpeg`.
/// Solo se conservan los dos botones necesarios para la lógica (los roles);
/// no se agregan login, registro, "olvide mi contraseña" ni invitado.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.navy, AppColors.navyMid, AppColors.navySoft],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const BrandLogo(size: 108),
                  const SizedBox(height: 24),
                  const Text(
                    'ANDINISMO',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tu cumbre te espera',
                    style: TextStyle(
                      fontSize: 17,
                      color: AppColors.teal,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'CNT · Cotopaxi & Chimborazo',
                    style: TextStyle(fontSize: 12, color: AppColors.tealSoft),
                  ),
                  const SizedBox(height: 44),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        appProvider.setRole(UserRole.andinista);
                        Navigator.pushNamed(context, '/andinista');
                      },
                      icon: const Icon(Icons.hiking, size: 26),
                      label: const Text('Entrar como andinista'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        appProvider.setRole(UserRole.rescatista);
                        Navigator.pushNamed(context, '/rescatista');
                      },
                      icon: const Icon(Icons.security, size: 24),
                      label: const Text('Entrar como rescatista'),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    height: 3,
                    width: 56,
                    decoration: BoxDecoration(
                      color: AppColors.amber,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Seleccione su rol en la expedición',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.tealSoft),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
