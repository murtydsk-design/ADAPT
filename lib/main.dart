import 'package:flutter/material.dart';
import 'core/theme/spatial_theme.dart';
import 'presentation/home/spatial_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UniAccessApp());
}

class UniAccessApp extends StatelessWidget {
  const UniAccessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ADAPT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: SpatialColors.warmBackground,
        colorScheme: const ColorScheme.light(
          primary: SpatialColors.primaryGreen,
          secondary: SpatialColors.deepGreen,
          surface: SpatialColors.whiteSurface,
          error: SpatialColors.criticalRed,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: SpatialColors.deepGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleSpacing: 16,
        ),
        cardTheme: CardThemeData(
          color: SpatialColors.whiteSurface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: SpatialColors.softBorder, width: 1.0),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: SpatialColors.primaryGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: SpatialColors.deepGreen,
            side: const BorderSide(color: SpatialColors.softBorder),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
      home: const SpatialHomeScreen(),
    );
  }
}
