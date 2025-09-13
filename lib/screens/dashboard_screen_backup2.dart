import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense_model.dart';
import '../services/settings_service.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../app_theme.dart';
import 'add_expense_screen.dart';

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
  double _hourlyRate = 200.0;
  double _totalMonthlyHours = 176.0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settingsService = SettingsService();
    _hourlyRate = await settingsService.getHourlyRate();
    _totalMonthlyHours = await settingsService.getTotalMonthlyHours();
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
    return totalAmount / _hourlyRate;
  }

  String get _statusEmoji {
    final double ratio = _totalHoursSpent / _totalMonthlyHours;
    if (ratio < 0.3) return '😊';
    if (ratio < 0.7) return '😓';
    return '😴';
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Work-to-Spend',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            shadows: [Shadow(blurRadius: 4.0, color: Colors.black26, offset: Offset(0, 2))],
          ),
        ),
        SizedBox(height: 8),
        Text(
          '將支出轉換為工作時數，讓你更了解金錢的真實價值',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    final ratio = _totalMonthlyHours > 0 ? _totalHoursSpent / _totalMonthlyHours : 0.0;
    String moodText;
    if (ratio < 0.3) moodText = '目前工作負擔輕鬆';
    else if (ratio < 0.7) moodText = '支出已耗費一半工時，請謹慎';
    else moodText = '警告：花費即將或已超過本月需總工時！';
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Text(_statusEmoji, style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 10),
            Text(moodText, style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16, color: AppTheme.textPrimary)),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: ratio.clamp(0, 1),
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
            Row(
              children: [
                FaIcon(FontAwesomeIcons.history, color: AppTheme.primaryColor),
                const SizedBox(width: 10),
                const Text('最近支出記錄', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 15),
            widget.expenses.isEmpty
                ? const Center(child: Text('尚無支出記錄', style: TextStyle(color: Colors.grey)))
                : ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: widget.expenses.length,
                    itemBuilder: (ctx, index) {
                      final expense = widget.expenses[index];
                      final hoursSpent = _hourlyRate > 0 ? expense.amount / _hourlyRate : 0;
                      return Dismissible(
                        key: ValueKey(expense.id),
                        background: Container(
                          color: AppTheme.dangerColor,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        direction: DismissDirection.endToStart,
                        onDismissed: (direction) {
                          widget.onDeleteExpense(expense.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${expense.description} 已刪除')),
                          );
                        },
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                            foregroundColor: AppTheme.primaryColor,
                            child: Text(
                              '${hoursSpent.toStringAsFixed(1)}h',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                          title: Text(expense.description, style: const TextStyle(fontWeight: FontWeight.w500)),
                          subtitle: Text(DateFormat('M月d日 hh:mm').format(expense.date)),
                          trailing: Text(
                            'NT\$ ${expense.amount.toStringAsFixed(0)}',
                            style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.dangerColor, fontSize: 16),
                          ),
                          onTap: () async {
                            final result = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (ctx) => AddExpenseScreen(expense: expense),
                              ),
                            );
                            if (result != null && result is Expense) {
                              widget.onAddOrUpdateExpense(result);
                            }
                          },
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
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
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