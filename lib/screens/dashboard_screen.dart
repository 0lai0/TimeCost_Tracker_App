import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense_model.dart';
import '../services/settings_service.dart';
import 'add_expense_screen.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart'; 
import '../app_theme.dart';

class DashboardScreen extends StatefulWidget {
  final List<Expense> expenses;
  final bool isWorkHourMode; // 接收新參數
  final Function(String) onDeleteExpense;
  final Function(Expense) onAddOrUpdateExpense;

  const DashboardScreen({
    Key? key,
    required this.expenses,
    required this.isWorkHourMode, // 加入建構子
    required this.onDeleteExpense,
    required this.onAddOrUpdateExpense,
  }) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final SettingsService _settingsService = SettingsService();
  double _hourlyRate = 200.0;
  double _totalMonthlyHours = 176.0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _hourlyRate = await _settingsService.getHourlyRate();
    _totalMonthlyHours = await _settingsService.getTotalMonthlyHours();
    setState(() {});
  }

  double get _totalHoursSpent {
    if (_hourlyRate == 0) return 0;
    final double totalAmount = widget.expenses.fold(0, (sum, item) => sum + item.amount);
    return totalAmount / _hourlyRate;
  }

  double _getHoursSpentForExpense(Expense expense) {
    if (_hourlyRate == 0) return 0;
    return expense.amount / _hourlyRate;
  }

  String get _statusEmoji {
    final double ratio = _totalHoursSpent / _totalMonthlyHours;
    if (ratio < 0.3) return '😊';
    if (ratio < 0.7) return '😓';
    return '😴';
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          widget.isWorkHourMode ? 'TimeCost Tracker' : 'TimeCost Tracker',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            shadows: [Shadow(blurRadius: 4.0, color: Colors.black26, offset: Offset(0, 2))]
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.isWorkHourMode 
            ? '以工時單位查看您的支出，更直觀地了解消費成本'
            : '追蹤您的支出，掌握財務狀況',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    final ratio = _totalMonthlyHours > 0 ? _totalHoursSpent / _totalMonthlyHours : 0.0;
    final totalAmount = widget.expenses.fold(0.0, (sum, item) => sum + item.amount);

    String moodText;
    if (widget.isWorkHourMode) {
      if (ratio < 0.3) moodText = '目前工作負擔輕鬆';
      else if (ratio < 0.7) moodText = '支出已耗費一半工時，請謹慎';
      else moodText = '警告：花費即將或已超過本月需總工時！';
    } else {
      moodText = '本月總支出統計';
    }

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            if (widget.isWorkHourMode) Text(_statusEmoji, style: const TextStyle(fontSize: 60)),
            if (widget.isWorkHourMode) const SizedBox(height: 10),
            Text(moodText, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16, color: AppTheme.textPrimary)),
            const SizedBox(height: 20),
            
            if (widget.isWorkHourMode) ...[
              // 工時模式：顯示進度條
              LinearProgressIndicator(
                value: ratio.clamp(0, 1), // 確保值在 0 到 1 之間
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                backgroundColor: AppTheme.borderColor,
                valueColor: AlwaysStoppedAnimation<Color>(
                  ratio < 0.3 ? AppTheme.successColor : (ratio < 0.7 ? AppTheme.warningColor : AppTheme.dangerColor),
                ),
              ),
              const SizedBox(height: 15),
              Text(
                '${_totalHoursSpent.toStringAsFixed(1)} / $_totalMonthlyHours 小時',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
              ),
            ] else ...[
              // 金額模式：顯示總金額
              Text(
                'NT\$ ${totalAmount.toStringAsFixed(0)}',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
              ),
              const SizedBox(height: 8),
              Text(
                '共 ${widget.expenses.length} 筆記錄',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildExpenseList() {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 卡片標題
            Row(
              children: [
                FaIcon(FontAwesomeIcons.history, color: AppTheme.primaryColor),
                const SizedBox(width: 10),
                const Text('最近支出記錄', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 15),
            // 列表
            widget.expenses.isEmpty
              ? const Center(child: Text('尚無支出記錄', style: TextStyle(color: Colors.grey)))
              : ListView.separated(
                  physics: const NeverScrollableScrollPhysics(), // 讓它不要自己滾動
                  shrinkWrap: true, // 根據內容調整高度
                  itemCount: widget.expenses.length,
                  itemBuilder: (ctx, index) {
                    final expense = widget.expenses[index];
                    final hoursSpent = _getHoursSpentForExpense(expense);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        foregroundColor: AppTheme.primaryColor,
                        child: Text(
                          widget.isWorkHourMode 
                            ? '${hoursSpent.toStringAsFixed(1)}h'
                            : '💰',
                          style: TextStyle(
                            fontWeight: FontWeight.bold, 
                            fontSize: widget.isWorkHourMode ? 12 : 16,
                          ),
                        ),
                      ),
                      title: Text(expense.description, style: const TextStyle(fontWeight: FontWeight.w500)),
                      subtitle: Text(DateFormat('M月d日 HH:mm').format(expense.date)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.isWorkHourMode
                              ? '${hoursSpent.toStringAsFixed(1)} h'
                              : 'NT\$ ${expense.amount.toStringAsFixed(0)}',
                            style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.dangerColor, fontSize: 16),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () async {
                              final result = await Navigator.of(context).push<Expense>(
                                MaterialPageRoute(
                                  builder: (ctx) => AddExpenseScreen(expense: expense),
                                ),
                              );
                              if (result != null) {
                                widget.onAddOrUpdateExpense(result);
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('確認刪除'),
                                  content: const Text('確定要刪除這筆支出記錄嗎？'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: const Text('取消'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        widget.onDeleteExpense(expense.id);
                                        Navigator.of(ctx).pop();
                                      },
                                      child: const Text('刪除'),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                  separatorBuilder: (ctx, index) => const Divider(),
                ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // 漸層背景
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea( // 確保內容不會被系統 UI (如瀏海) 擋住
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 30),
                _buildStatusCard(),
                const SizedBox(height: 30),
                _buildExpenseList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}