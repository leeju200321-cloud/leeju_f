import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/album_provider.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  final provider = AlbumProvider();
  await provider.load();

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const LeejuFApp(),
    ),
  );
}

class LeejuFApp extends StatelessWidget {
  const LeejuFApp({super.key});

  @override
  Widget build(BuildContext context) {
    const pastelPink = Color(0xFFFFB7D5);
    const cyberPink = Color(0xFFFF5FA2);
    const deepSpace = Color(0xFF1A1025);

    return MaterialApp(
      title: 'leeju_f',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: deepSpace,
        colorScheme: const ColorScheme.dark(
          primary: cyberPink,
          secondary: pastelPink,
          surface: Color(0xFF281838),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
