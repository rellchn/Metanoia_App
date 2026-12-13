import 'package:material_ui/material_ui.dart';

import 'screen/beranda_utama/home_screen.dart';
import 'screen/login_screen.dart';
import 'screen/welcome_screen.dart';
import 'services/api_client.dart';
import 'services/auth_services.dart';
import 'services/token_storage.dart';
import 'utils/formatters.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppFormatters.ensureLocaleInitialized();

  ApiClient.onUnauthorizedHandler = () {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  };

  final token = await TokenStorage.instance.readToken();
  final Widget initialScreen = (token != null && token.isNotEmpty)
      ? const _StartupSessionScreen()
      : const WelcomeScreen();

  runApp(MetanoiaApp(home: initialScreen));
}

class MetanoiaApp extends StatelessWidget {
  final Widget home;

  const MetanoiaApp({super.key, this.home = const WelcomeScreen()});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Metanoia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter', // opsional, tambahkan di pubspec.yaml
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B8E8B)),
      ),
      home: home,
    );
  }
}

class _StartupSessionScreen extends StatefulWidget {
  const _StartupSessionScreen();

  @override
  State<_StartupSessionScreen> createState() => _StartupSessionScreenState();
}

class _StartupSessionScreenState extends State<_StartupSessionScreen> {
  static const Color teal = Color(0xFF5B8E8B);

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    setState(() {
      _errorMessage = null;
    });

    try {
      await AuthService.instance.fetchMe();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } on ApiException catch (e) {
      if (e.status == 401) {
        return;
      }
      if (!mounted) return;
      setState(() {
        _errorMessage = e.displayMessage;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Tidak dapat terhubung ke server.';
      });
    }
  }

  Future<void> _goToLogin() async {
    await AuthService.instance.clearLocalSession();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: _errorMessage == null
            ? const CircularProgressIndicator(color: teal)
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black87),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadSession,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: teal,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Coba Lagi'),
                    ),
                    TextButton(
                      onPressed: _goToLogin,
                      child: const Text(
                        'Masuk Ulang',
                        style: TextStyle(color: teal),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
