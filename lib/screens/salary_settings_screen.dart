// lib/screens/salary_settings_screen.dart
import 'package:flutter/material.dart';
import '../services/settings_service.dart';
import '../app_theme.dart';

class SalarySettingsScreen extends StatefulWidget {
  const SalarySettingsScreen({super.key});

  @override
  State<SalarySettingsScreen> createState() => _SalarySettingsScreenState();
}

class _SalarySettingsScreenState extends State<SalarySettingsScreen> {
  final _settingsService = SettingsService();
  final _monthlySalaryController = TextEditingController();
  final _workDaysController = TextEditingController(text: '22');
  final _workHoursController = TextEditingController(text: '8');

  @override
  void initState() {
    super.initState();
    _loadCurrentSettings();
  }

  Future<void> _loadCurrentSettings() async {
    // 從服務載入當前設定（如果有的話）
    final hourlyRate = await _settingsService.getHourlyRate();
    if (hourlyRate > 0) {
      // 如果有時薪資料，可以反推月薪（這裡使用預設值作為範例）
      final workDays = double.parse(_workDaysController.text);
      final workHours = double.parse(_workHoursController.text);
      final estimatedMonthlySalary = hourlyRate * workDays * workHours;
      _monthlySalaryController.text = estimatedMonthlySalary.toStringAsFixed(0);
    }
    setState(() {});
  }

  void _saveSettings() {
    final double monthlySalary = double.tryParse(_monthlySalaryController.text) ?? 50000;
    final double workDays = double.tryParse(_workDaysController.text) ?? 22;
    final double workHours = double.tryParse(_workHoursController.text) ?? 8;

    // 核心計算邏輯
    final double totalMonthlyHours = workDays * workHours;
    final double hourlyRate = monthlySalary / totalMonthlyHours;

    _settingsService.saveSalarySettings(hourlyRate, totalMonthlyHours).then((_) {
      // 顯示儲存成功訊息
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('設定已儲存！您的時薪約為 ${hourlyRate.toStringAsFixed(2)} 元'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      Navigator.of(context).pop(); // 儲存後返回上一頁
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('薪資設定', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 說明卡片
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '薪資計算說明',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '設定您的薪資資訊後，系統會自動計算每小時的時薪，並可將支出轉換為需要工作的時間。',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // 薪資設定表單
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '薪資資訊',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        TextField(
                          controller: _monthlySalaryController,
                          decoration: InputDecoration(
                            labelText: '月薪 (元)',
                            hintText: '請輸入您的月薪',
                            prefixIcon: const Icon(Icons.attach_money),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        TextField(
                          controller: _workDaysController,
                          decoration: InputDecoration(
                            labelText: '每月工作天數',
                            hintText: '通常為22天',
                            prefixIcon: const Icon(Icons.calendar_today),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        TextField(
                          controller: _workHoursController,
                          decoration: InputDecoration(
                            labelText: '每日工作小時數',
                            hintText: '通常為8小時',
                            prefixIcon: const Icon(Icons.access_time),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        
                        const SizedBox(height: 24),
                        
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _saveSettings,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 4,
                            ),
                            child: const Text(
                              '儲存設定',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _monthlySalaryController.dispose();
    _workDaysController.dispose();
    _workHoursController.dispose();
    super.dispose();
  }
}