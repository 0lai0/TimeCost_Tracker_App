// lib/screens/color_theme_screen.dart
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/settings_service.dart';

class ColorThemeScreen extends StatefulWidget {
  final ThemeType currentTheme;
  final Function(ThemeType) onThemeChanged;

  const ColorThemeScreen({
    super.key,
    required this.currentTheme,
    required this.onThemeChanged,
  });

  @override
  State<ColorThemeScreen> createState() => _ColorThemeScreenState();
}

class _ColorThemeScreenState extends State<ColorThemeScreen> {
  late ThemeType _selectedTheme;
  final SettingsService _settingsService = SettingsService();

  @override
  void initState() {
    super.initState();
    _selectedTheme = widget.currentTheme;
  }

  void _selectTheme(ThemeType theme) {
    setState(() {
      _selectedTheme = theme;
    });
    
    // 立即應用主題
    AppTheme.setTheme(theme);
    widget.onThemeChanged(theme);
    
    // 儲存設定
    _settingsService.saveColorTheme(theme);
    
    // 顯示確認訊息
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已切換至${AppTheme.getScheme(theme).name}'),
        backgroundColor: AppTheme.getScheme(theme).primaryColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildThemePreview(ThemeType themeType) {
    final scheme = AppTheme.getScheme(themeType);
    final isSelected = themeType == _selectedTheme;

    return GestureDetector(
      onTap: () => _selectTheme(themeType),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? scheme.primaryColor : Colors.grey.withOpacity(0.3),
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: scheme.primaryColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ] : [],
        ),
        child: Card(
          margin: EdgeInsets.zero,
          elevation: isSelected ? 8 : 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                // 主題圖示
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    scheme.icon,
                    color: scheme.primaryColor,
                    size: 28,
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // 主題資訊
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        scheme.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '顏色預覽：',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildColorDot(scheme.primaryColor),
                          const SizedBox(width: 4),
                          _buildColorDot(scheme.secondaryColor),
                          const SizedBox(width: 4),
                          _buildColorDot(scheme.successColor),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // 選中指示器
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildColorDot(Color color) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('選擇顏色主題', style: TextStyle(color: Colors.white)),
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
                        Row(
                          children: [
                            Icon(Icons.palette, color: AppTheme.primaryColor),
                            const SizedBox(width: 8),
                            Text(
                              '個人化設定',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '選擇您喜愛的顏色主題，讓應用更符合您的喜好。選擇後會立即應用到整個應用程式。',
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
                
                // 主題選擇列表
                Expanded(
                  child: ListView(
                    children: AppTheme.availableThemes
                        .map((theme) => _buildThemePreview(theme))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}