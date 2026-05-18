import 'package:flutter/material.dart';

import 'data/academy_api.dart';
import 'data/mock_academy_api.dart';
import 'data/remote_academy_api.dart';
import 'state/academy_controller.dart';
import 'ui/theme/admin_dashboard_theme.dart';
import 'ui/admin_dashboard.dart';
import 'ui/home_screen.dart';
import 'ui/login_screen.dart';

class AcademyApp extends StatefulWidget {
  const AcademyApp({super.key});

  @override
  State<AcademyApp> createState() => _AcademyAppState();
}

class _AcademyAppState extends State<AcademyApp> {
  late final AcademyController _controller;
  bool _isReady = false;
  static const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const Duration _minimumSplashDuration = Duration(milliseconds: 2200);

  @override
  void initState() {
    super.initState();
    _controller = AcademyController(api: _createApi());
    _bootstrap();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    // Always start from login screen on fresh app launch.
    await Future<void>.delayed(_minimumSplashDuration);
    if (!mounted) {
      return;
    }
    setState(() {
      _isReady = true;
    });
  }

  AcademyApi _createApi() {
    if (_apiBaseUrl.trim().isEmpty) {
      return MockAcademyApi();
    }
    return RemoteAcademyApi(baseUrl: _apiBaseUrl.trim());
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      useMaterial3: true,
      extensions: <ThemeExtension<dynamic>>[
        AdminDashboardTheme.fromColorScheme(
          ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
      ],
    );

    if (!_isReady) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Academy',
        theme: theme,
        home: const _StartupSplashScreen(),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Academy',
      theme: theme,
      home: _AuthGate(controller: _controller),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate({required this.controller});

  final AcademyController controller;

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  late final AcademyController controller;

  @override
  void initState() {
    super.initState();
    controller = widget.controller;
    controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    // Only rebuild this small gate when auth/admin state changes.
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!controller.isAuthenticated) {
      return LoginScreen(controller: controller);
    }
    if (controller.isAdmin) {
      return AdminDashboard(controller: controller);
    }
    return HomeScreen(controller: controller);
  }
}

class _StartupSplashScreen extends StatelessWidget {
  const _StartupSplashScreen();

  @override
  Widget build(BuildContext context) {
    final TextStyle titleStyle =
        Theme.of(context).textTheme.displaySmall?.copyWith(
          color: const Color(0xFF2F3136),
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          fontSize: 36,
        ) ??
        const TextStyle(
          fontSize: 36,
          color: Color(0xFF2F3136),
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
        );

    final double logoCircleSize =
        MediaQuery.of(context).size.width < 420 ? 202 : 228;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFFF2E5CC),
              Color(0xFFD7E9DA),
              Color(0xFFEBCFE7),
              Color(0xFFD3D3F8),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: logoCircleSize,
                  height: logoCircleSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F5F8),
                    shape: BoxShape.circle,
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(logoCircleSize * 0.1),
                    child: ClipOval(
                      child: Image.asset('assets/logo.png', fit: BoxFit.cover),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Academy', style: titleStyle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
