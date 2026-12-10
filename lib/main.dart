import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'firebase_options.dart'; // <-- BARU
import 'providers/auth_provider.dart';
import 'screens/auth/landing_page.dart';
import 'screens/auth/login_page.dart';
import 'screens/auth/register_page.dart';
import 'screens/main_shell.dart';
import 'screens/profil/profil_page.dart';
import 'providers/bahan_provider.dart';
import 'providers/produksi_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // DIUBAH: pakai options dari firebase_options.dart, tanpa try/catch
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('id_ID');
  runApp(const SibakuApp());
}

class SibakuApp extends StatelessWidget {
  const SibakuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, BahanProvider>(
          create: (_) => BahanProvider(),
          update: (_, auth, prov) => prov!..perbarui(auth.user),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ProduksiProvider>(
          create: (_) => ProduksiProvider(),
          update: (_, auth, prov) => prov!..perbarui(auth.user),
        ),
      ],

      child: MaterialApp(
        title: AppConfig.namaApp,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialRoute: '/',
        routes: {
          '/login': (context) => const LoginPage(),
          '/register': (context) => const RegisterPage(),
          '/profil': (context) => const ProfilPage(),
        },
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.memuat) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (auth.user == null) return const LandingPage();
    return const MainShell();
  }
}
