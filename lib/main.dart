import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'screens/translator_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  // ChangeNotifierProvider로 앱을 감싸서 ThemeProvider를 주입
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    // Provider를 통해 현재 테마 모드를 가져옴
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Azure Translator',
      // 테마 설정 부분
      themeMode: themeProvider.themeMode, // provider의 themeMode를 사용
      theme: ThemeData( // 밝은 모드 테마
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData( // 어두운 모드 테마
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const TranslatorScreen(),
    );
  }
}