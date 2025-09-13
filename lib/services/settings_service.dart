// lib/services/settings_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import '../app_theme.dart';

class SettingsService {
  // 儲存時薪和每月總工時
  Future<void> saveSalarySettings(double hourlyRate, double totalMonthlyHours) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('hourlyRate', hourlyRate);
    await prefs.setDouble('totalMonthlyHours', totalMonthlyHours);
  }

  // 讀取時薪
  Future<double> getHourlyRate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('hourlyRate') ?? 190.0; // 如果沒設定，預設 190
  }

  // 讀取每月總工時
  Future<double> getTotalMonthlyHours() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('totalMonthlyHours') ?? 190.0; // 如果沒設定，預設 190
  }

  // 新增儲存工時模式的方法
  Future<void> saveWorkHourMode(bool isEnabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('workHourMode', isEnabled);
  }

  // 新增讀取工時模式的方法
  Future<bool> getWorkHourMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('workHourMode') ?? false; // 預設為 false (顯示金額)
  }

  // 新增儲存顏色主題的方法
  Future<void> saveColorTheme(ThemeType theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('colorTheme', theme.name);
  }

  // 新增讀取顏色主題的方法
  Future<ThemeType> getColorTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeName = prefs.getString('colorTheme') ?? 'blue';
    return ThemeType.values.firstWhere(
      (theme) => theme.name == themeName,
      orElse: () => ThemeType.blue,
    );
  }
}

