import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';

import 'providers/event_provider.dart';
import 'screens/event_setup_screen.dart';
import 'widgets/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize web database factory for sqflite on web
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Style the system UI overlay
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.backgroundDark,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const EventCheckinApp());
}

/// Root widget of the Smart Event Check-in App.
class EventCheckinApp extends StatelessWidget {
  const EventCheckinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EventProvider(),
      child: MaterialApp(
        title: 'EventFlow - Smart Check-in',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const EventSetupScreen(),
      ),
    );
  }
}
