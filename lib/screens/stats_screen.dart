import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense_model.dart';
import '../services/settings_service.dart';
import '../app_theme.dart';

class StatsScreen extends StatefulWidget {
  final List<Expense> expenses;
  final bool isWorkHourMode; // 接收新參數
  
  const StatsScreen({
    super.key, 
    required this.expenses,
    required this.isWorkHourMode, // 加入建構子
  });

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool isWeeklyView = false; // false = 本月, true = 本週
  DateTime selectedDate = DateTime.now(); // 選中的日期
  double _hourlyRate = 200.0; // 用於工時計算

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settingsService = SettingsService();
    _hourlyRate = await settingsService.getHourlyRate();
    setState(() {});
  }

  // 獲取當前期間的顯示文字
  String get periodDisplayText {
    if (isWeeklyView) {
      final weekStart = selectedDate.subtract(Duration(days: selectedDate.weekday - 1));
      final weekEnd = weekStart.add(const Duration(days: 6));
      return '${DateFormat('M/d').format(weekStart)} - ${DateFormat('M/d').format(weekEnd)}';
    } else {
      return DateFormat('yyyy年M月').format(selectedDate);
    }
  }

  // 切換到上一個期間
  void _goToPreviousPeriod() {
    setState(() {
      if (isWeeklyView) {
        selectedDate = selectedDate.subtract(const Duration(days: 7));
      } else {
        selectedDate = DateTime(selectedDate.year, selectedDate.month - 1, 1);
      }
    });
  }

  // 切換到下一個期間
  void _goToNextPeriod() {
    setState(() {
      if (isWeeklyView) {
        selectedDate = selectedDate.add(const Duration(days: 7));
      } else {
        selectedDate = DateTime(selectedDate.year, selectedDate.month + 1, 1);
      }
    });
  }

  // 計算並分組資料
  Map<String, double> get categorySpending {
    final Map<String, double> spending = {};
    
    // 根據當前檢視模式過濾資料
    final filteredExpenses = widget.expenses.where((expense) {
      if (isWeeklyView) {
        // 本週：計算選中日期所在週的週一到週日
        final selectedWeekStart = selectedDate.subtract(Duration(days: selectedDate.weekday - 1));
        final selectedWeekEnd = selectedWeekStart.add(const Duration(days: 6));
        return expense.date.isAfter(selectedWeekStart.subtract(const Duration(days: 1))) &&
               expense.date.isBefore(selectedWeekEnd.add(const Duration(days: 1)));
      } else {
        // 本月：計算選中日期所在月份
        final monthStart = DateTime(selectedDate.year, selectedDate.month, 1);
        final monthEnd = DateTime(selectedDate.year, selectedDate.month + 1, 0);
        return expense.date.isAfter(monthStart.subtract(const Duration(days: 1))) &&
               expense.date.isBefore(monthEnd.add(const Duration(days: 1)));
      }
    }).toList();

    for (var expense in filteredExpenses) {
      // 用 description 的第一個詞當作分類，如果沒有就用 "其他"
      final words = expense.description.trim().split(' ');
      final category = words.isNotEmpty ? words[0] : '其他';
      spending.update(category, (value) => value + expense.amount, ifAbsent: () => expense.amount);
    }
    return spending;
  }

  List<Expense> get filteredExpenses {
    return widget.expenses.where((expense) {
      if (isWeeklyView) {
        // 本週：計算選中日期所在週的週一到週日
        final selectedWeekStart = selectedDate.subtract(Duration(days: selectedDate.weekday - 1));
        final selectedWeekEnd = selectedWeekStart.add(const Duration(days: 6));
        return expense.date.isAfter(selectedWeekStart.subtract(const Duration(days: 1))) &&
               expense.date.isBefore(selectedWeekEnd.add(const Duration(days: 1)));
      } else {
        // 本月：計算選中日期所在月份
        final monthStart = DateTime(selectedDate.year, selectedDate.month, 1);
        final monthEnd = DateTime(selectedDate.year, selectedDate.month + 1, 0);
        return expense.date.isAfter(monthStart.subtract(const Duration(days: 1))) &&
               expense.date.isBefore(monthEnd.add(const Duration(days: 1)));
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final totalSpending = filteredExpenses.fold(0.0, (sum, item) => sum + item.amount);
    final totalHours = _hourlyRate > 0 ? totalSpending / _hourlyRate : 0.0; // 計算總工時
    final categoryData = categorySpending;

    return Scaffold(
      appBar: AppBar(
        title: const Text('統計分析', style: TextStyle(color: Colors.white)),
        elevation: 0,
        backgroundColor: AppTheme.primaryColor,
        // 添加切換按鈕
        actions: [
          Container(
            margin: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildToggleButton('本月', !isWeeklyView),
                _buildToggleButton('本週', isWeeklyView),
              ],
            ),
          ),
        ],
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
          child: Column(
            children: [
              // 期間導航控制器
              Container(
                margin: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left, size: 28),
                        onPressed: _goToPreviousPeriod,
                        color: AppTheme.primaryColor,
                      ),
                      Text(
                        periodDisplayText,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right, size: 28),
                        onPressed: _goToNextPeriod,
                        color: AppTheme.primaryColor,
                      ),
                    ],
                  ),
                ),
              ),
              // 內容區域
              Expanded(
                child: categoryData.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.pie_chart_outline, size: 64, color: Colors.white.withOpacity(0.5)),
                            const SizedBox(height: 16),
                            Text(
                              '${isWeeklyView ? '本週' : '本月'}沒有支出記錄',
                              style: const TextStyle(color: Colors.white, fontSize: 18),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '新增一些支出來查看統計分析！',
                              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 總支出卡片
                            Card(
                              elevation: 8,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.isWorkHourMode 
                                        ? '${isWeeklyView ? '本週' : '本月'}需工時'
                                        : '${isWeeklyView ? '本週' : '本月'}總支出',
                                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      widget.isWorkHourMode
                                        ? '${totalHours.toStringAsFixed(1)} 小時'
                                        : 'NT\$ ${totalSpending.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        color: AppTheme.primaryColor, 
                                        fontSize: 36, 
                                        fontWeight: FontWeight.bold
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '共 ${filteredExpenses.length} 筆記錄',
                                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 24),
                            
                            // 圓餅圖卡片
                            Card(
                              elevation: 8,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '支出分類分析',
                                      style: TextStyle(
                                        color: AppTheme.textPrimary, 
                                        fontSize: 20, 
                                        fontWeight: FontWeight.bold
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    SizedBox(
                                      height: 300,
                                      child: PieChart(
                                        PieChartData(
                                          sections: categoryData.entries.map((entry) {
                                            final index = categoryData.keys.toList().indexOf(entry.key);
                                            final percentage = (entry.value / totalSpending) * 100;
                                            return PieChartSectionData(
                                              color: _getColorForIndex(index),
                                              value: entry.value,
                                              title: '${percentage.toStringAsFixed(1)}%',
                                              radius: 120,
                                              titleStyle: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                              titlePositionPercentageOffset: 0.55,
                                            );
                                          }).toList(),
                                          centerSpaceRadius: 50,
                                          sectionsSpace: 2,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    // 圖例
                                    Wrap(
                                      spacing: 12.0,
                                      runSpacing: 8.0,
                                      children: categoryData.entries.map((entry) {
                                        final colorIndex = categoryData.keys.toList().indexOf(entry.key);
                                        return Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: _getColorForIndex(colorIndex).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(color: _getColorForIndex(colorIndex).withOpacity(0.3)),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 12,
                                                height: 12,
                                                decoration: BoxDecoration(
                                                  color: _getColorForIndex(colorIndex),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                widget.isWorkHourMode
                                                  ? '${entry.key}: ${(_hourlyRate > 0 ? entry.value / _hourlyRate : 0).toStringAsFixed(1)} h'
                                                  : '${entry.key}: NT\$ ${entry.value.toStringAsFixed(0)}',
                                                style: const TextStyle(fontWeight: FontWeight.w500),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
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
    );
  }

  Widget _buildToggleButton(String text, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isWeeklyView = text == '本週';
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? AppTheme.primaryColor : Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Color _getColorForIndex(int index) {
    final colors = [
      AppTheme.primaryColor,
      AppTheme.successColor,
      AppTheme.warningColor,
      AppTheme.dangerColor,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
      Colors.brown,
    ];
    return colors[index % colors.length];
  }
}