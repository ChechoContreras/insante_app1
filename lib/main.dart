import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'controllers/auth_controller.dart';
import 'controllers/aviso_controller.dart';
import 'controllers/tarea_controller.dart';
import 'controllers/agenda_controller.dart';
import 'controllers/mensaje_controller.dart';
import 'controllers/notif_controller.dart';
import 'controllers/actividad_controller.dart';
import 'services/fcm_service.dart';
import 'utils/routes.dart';
import 'utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bloquear orientación vertical
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Estilo barra de estado
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: AppTheme.navy,
    statusBarIconBrightness: Brightness.light,
  ));

  // Inicializar Firebase
  try {
    await Firebase.initializeApp();
    await FcmService().init();
  } catch (_) {
    // Firebase opcional; continúa si no está configurado
  }

  // Internacionalización en español
  await initializeDateFormatting('es_CO', null);

  runApp(const InsanteApp());
}

class InsanteApp extends StatelessWidget {
  const InsanteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => AvisoController()),
        ChangeNotifierProvider(create: (_) => TareaController()),
        ChangeNotifierProvider(create: (_) => AgendaController()),
        ChangeNotifierProvider(create: (_) => MensajeController()),
        ChangeNotifierProvider(create: (_) => NotifController()),
        ChangeNotifierProvider(create: (_) => ActividadController()),
      ],
      child: const _AppRouter(),
    );
  }
}

class _AppRouter extends StatefulWidget {
  const _AppRouter();

  @override
  State<_AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<_AppRouter> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _tryAutoLogin();
  }

  Future<void> _tryAutoLogin() async {
    await context.read<AuthController>().tryAutoLogin();
    if (mounted) setState(() => _initialized = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _SplashScreen(),
      );
    }

    return Consumer<AuthController>(
      builder: (context, auth, _) {
        final router = AppRoutes.router(context);
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'INSANTE – Plataforma Pedagógica',
          theme: AppTheme.lightTheme,
          routerConfig: router,
        );
      },
    );
  }
}

// ─── Splash ──────────────────────────────────────────────────────────────────

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.navy,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logo institucional (ícono como placeholder)
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.gold,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.school_rounded,
                size: 60,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Plataforma Pedagógica',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'INSANTE somos todos',
              style: TextStyle(
                color: AppTheme.gold,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 48),
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                color: AppTheme.gold,
                strokeWidth: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}