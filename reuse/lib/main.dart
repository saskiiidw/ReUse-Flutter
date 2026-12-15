import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'navigation/app_router.dart';
import 'providers/product_provider.dart';
import 'services/hive_service.dart';
import 'services/supabase_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final hiveService = HiveService();
  await hiveService.init();

  if (SupabaseConfig.url.isNotEmpty && SupabaseConfig.anonKey.isNotEmpty) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.anonKey,
    );
  }

  final supabaseService = SupabaseService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductProvider(supabaseService, hiveService),
        ),
      ],
      child: const ReUseApp(),
    ),
  );
}

class ReUseApp extends StatefulWidget {
  const ReUseApp({super.key});

  @override
  State<ReUseApp> createState() => _ReUseAppState();
}

class _ReUseAppState extends State<ReUseApp> {
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  String? _lastShownMessage;

  @override
  Widget build(BuildContext context) {
    final snackbarMessage = context.watch<ProductProvider>().snackbarMessage;
    if (snackbarMessage != null && snackbarMessage != _lastShownMessage) {
      _lastShownMessage = snackbarMessage;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scaffoldMessengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(snackbarMessage)));
        _lastShownMessage = null;
        context.read<ProductProvider>().clearSnackbar();
      });
    }

    return MaterialApp.router(
      title: 'ReUse',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _scaffoldMessengerKey,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: AppRouter.router,
    );
  }
}
