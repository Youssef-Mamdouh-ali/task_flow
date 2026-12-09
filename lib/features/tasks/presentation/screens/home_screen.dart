import 'package:flutter/material.dart';
import 'package:task_flow/features/tasks/presentation/widgets/task_details_sheet.dart';

import '../../../../core/app_colors.dart';
import '../../../../core/database/database_helper.dart';
import '../../models/task_model.dart';
import '../widgets/add_task_sheet.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/home_header.dart';
import '../widgets/task_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNavIndex = 0;
  List<TaskModel> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await DatabaseHelper.instance.getAllTasks();
    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
  }

  Future<void> _openAddTaskSheet() async {
    final newTask = await AddTaskSheet.show(context);
    if (newTask != null) {
      final savedTask = await DatabaseHelper.instance.insertTask(newTask);
      setState(() {
        _tasks.insert(0, savedTask);
      });
    }
  }

  Future<void> _toggleTask(int index) async {
    final updatedTask = _tasks[index].copyWith(
      isCompleted: !_tasks[index].isCompleted,
    );
    await DatabaseHelper.instance.updateTask(updatedTask);
    setState(() {
      _tasks[index] = updatedTask;
    });
  }

  Future<void> _openTaskDetails(int index) async {
    final result = await TaskDetailsSheet.show(context, _tasks[index]);
    if (result == null) return;

    if (result.action == TaskSheetAction.updated) {
      await DatabaseHelper.instance.updateTask(result.task);
      setState(() {
        _tasks[index] = result.task;
      });
    } else if (result.action == TaskSheetAction.deleted) {
      if (result.task.id != null) {
        await DatabaseHelper.instance.deleteTask(result.task.id!);
      }
      setState(() {
        _tasks.removeAt(index);
      });
    }
  }

  int get _completedCount => _tasks.where((t) => t.isCompleted).length;

  int get _remainingCount => _tasks.where((t) => !t.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            HomeHeader(onSettingsTap: () {}),
            DailyProgressCard(
              completedCount: _completedCount,
              totalCount: _tasks.length,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tasks ($_remainingCount left)',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMain,
                    ),
                  ),
                  const Text(
                    'All Tasks',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : _tasks.isEmpty
                  ? const Center(
                      child: Text(
                        'No tasks yet. Tap + to add your first task!',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                      itemCount: _tasks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return TaskCard(
                          task: _tasks[index],
                          onToggleComplete: () => _toggleTask(index),
                          onTap: () => _openTaskDetails(index),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: CustomBottomNav(
          currentIndex: _selectedNavIndex,
          onTabChanged: (index) => setState(() => _selectedNavIndex = index),
          onAddTap: _openAddTaskSheet,
        ),
      ),
    );
  }
}
