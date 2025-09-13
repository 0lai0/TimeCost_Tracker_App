import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'stats_screen.dart';
import 'settings_screen.dart';
import '../models/expense_model.dart';
import '../services/settings_service.dart';
import '../app_theme.dart';
import 'add_expense_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  // 狀態提升：expenses 列表和 CRUD 方法
  final List<Expense> _expenses = [];
  
  // ****** 狀態提升：工時模式和顏色主題 ******
  final SettingsService _settingsService = SettingsService();
  bool _isWorkHourMode = false;
  ThemeType _currentTheme = ThemeType.blue;

  @override
  void initState() {
    super.initState();
    _loadSettings(); // 在啟動時載入設定
  }

  Future<void> _loadSettings() async {
    _isWorkHourMode = await _settingsService.getWorkHourMode();
    _currentTheme = await _settingsService.getColorTheme();
    AppTheme.setTheme(_currentTheme); // 應用主題
    setState(() {});
  }

  void _toggleWorkHourMode(bool value) {
    setState(() {
      _isWorkHourMode = value;
    });
    _settingsService.saveWorkHourMode(value); // 儲存設定
  }

  void _changeTheme(ThemeType theme) {
    setState(() {
      _currentTheme = theme;
    });
    AppTheme.setTheme(theme); // 應用主題
    _settingsService.saveColorTheme(theme); // 儲存設定
  }
  // ****** 狀態提升結束 ******

  void _addOrUpdateExpense(Expense expense) {
  final existingIndex = _expenses.indexWhere((e) => e.id == expense.id);
    setState(() {
      if (existingIndex >= 0) {
        _expenses[existingIndex] = expense;
      } else {
        _expenses.insert(0, expense);
      }
    });
  }

  void _deleteExpense(String id) {
    setState(() {
      _expenses.removeWhere((e) => e.id == id);
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // 將頁面列表直接放在 build 方法中，確保狀態更新時能傳遞最新的值
    final List<Widget> pages = <Widget>[
      DashboardScreen(
        expenses: _expenses,
        isWorkHourMode: _isWorkHourMode, // 傳遞模式狀態
        onDeleteExpense: _deleteExpense,
        onAddOrUpdateExpense: _addOrUpdateExpense,
      ),
      StatsScreen(
        expenses: _expenses,
        isWorkHourMode: _isWorkHourMode, // 傳遞模式狀態
      ),
      SettingsScreen(
        isWorkHourMode: _isWorkHourMode, // 傳遞模式狀態
        currentTheme: _currentTheme, // 傳遞當前主題
        onToggleWorkHourMode: _toggleWorkHourMode, // 傳遞切換方法
        onThemeChanged: _changeTheme, // 傳遞主題切換方法
      ),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: '主頁',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: '統計',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: '設定',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor,
        onTap: _onItemTapped,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.of(context).push<Expense>(
            MaterialPageRoute(builder: (ctx) => const AddExpenseScreen()),
          );
          if (result != null) {
            _addOrUpdateExpense(result);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
