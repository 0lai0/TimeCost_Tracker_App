import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/main_shell.dart';
import 'app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TimeCost Tracker',
      // 添加本地化支持
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('zh', 'TW'), // 繁體中文
        Locale('en', 'US'), // 英文
      ],
      locale: const Locale('zh', 'TW'), // 預設使用繁體中文
      theme: ThemeData(
        primarySwatch: Colors.indigo, // 選擇一個接近的色系
        scaffoldBackgroundColor: AppTheme.bgPrimary, // 設定預設背景色
        fontFamily: 'Segoe UI', // 如果您有字體檔，可以在此設定
        textTheme: Theme.of(context).textTheme.apply(
              bodyColor: AppTheme.textPrimary,
              displayColor: AppTheme.textPrimary,
            ),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false, // 關閉右上角的 Debug 標籤
      home: const MainShell(),
    );
  }
}

  // This widget is the home page of your application. It is stateful, meaning
// MyHomePage and its state have been removed.
// ...existing code...
