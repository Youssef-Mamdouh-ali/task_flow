import 'package:flutter/material.dart';

import '../../../../core/app_colors.dart';
import '../../models/task_model.dart';
import 'category_selector.dart';
import 'priority_selector.dart';

enum TaskSheetAction { updated, deleted }

class TaskSheetResult {
  final TaskSheetAction action;
  final TaskModel task;

  const TaskSheetResult({required this.action, required this.task});
}

class TaskDetailsSheet extends StatefulWidget {
  final TaskModel task;

  const TaskDetailsSheet({super.key, required this.task});

  static Future<TaskSheetResult?> show(BuildContext context, TaskModel task) {
    return showModalBottomSheet<TaskSheetResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SafeArea(child: TaskDetailsSheet(task: task)),
    );
  }

  @override
  State<TaskDetailsSheet> createState() => _TaskDetailsSheetState();
}

class _TaskDetailsSheetState extends State<TaskDetailsSheet> {
  bool _isEditing = false;
  late TextEditingController _titleController;
  late String _time;
  late String _category;
  late TaskPriority _priority;
  late bool _isCompleted;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _time = widget.task.time;
    _category = widget.task.category;
    _priority = widget.task.priority;
    _isCompleted = widget.task.isCompleted;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  String _priorityLabel(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return 'High Priority';
      case TaskPriority.medium:
        return 'Medium Priority';
      case TaskPriority.low:
        return 'Low Priority';
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _time = picked.format(context));
    }
  }

  void _saveChanges() {
    final trimmedTitle = _titleController.text.trim();
    if (trimmedTitle.isEmpty) return;

    final updated = widget.task.copyWith(
      title: trimmedTitle,
      time: _time,
      category: _category,
      priority: _priority,
      isCompleted: _isCompleted,
    );

    Navigator.of(
      context,
    ).pop(TaskSheetResult(action: TaskSheetAction.updated, task: updated));
  }

  void _toggleCompleteAndClose() {
    final updated = widget.task.copyWith(isCompleted: !_isCompleted);
    Navigator.of(
      context,
    ).pop(TaskSheetResult(action: TaskSheetAction.updated, task: updated));
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Task?',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textMain,
          ),
        ),
        content: const Text(
          'This task will be permanently removed from your list.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.highPriority,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Delete',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.of(context).pop(
        TaskSheetResult(action: TaskSheetAction.deleted, task: widget.task),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final priorityColor = _priority.color;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),

            // Top Action Bar (Status Badge + Edit & Delete Icons)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _isCompleted
                        ? AppColors.primarySoft
                        : priorityColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 14,
                        color: _isCompleted ? AppColors.primary : priorityColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isCompleted ? 'Completed' : 'Pending',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _isCompleted
                              ? AppColors.primary
                              : priorityColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    _IconAction(
                      icon: _isEditing
                          ? Icons.close_rounded
                          : Icons.edit_outlined,
                      color: AppColors.textMain,
                      bgColor: AppColors.background,
                      onTap: () => setState(() => _isEditing = !_isEditing),
                    ),
                    const SizedBox(width: 8),
                    _IconAction(
                      icon: Icons.delete_outline_rounded,
                      color: AppColors.highPriority,
                      bgColor: AppColors.highPriority.withValues(alpha: 0.1),
                      onTap: _confirmDelete,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),

            // View Mode vs Edit Mode
            if (!_isEditing) ...[
              Text(
                widget.task.title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMain,
                  decoration: _isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
              const SizedBox(height: 18),

              // Clean Info Grid
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.access_time_rounded,
                      label: 'Due Time',
                      value: _time,
                      valueColor: AppColors.textMain,
                    ),
                    const Divider(height: 20, color: AppColors.border),
                    _DetailRow(
                      icon: widget.task.categoryIcon,
                      label: 'Category',
                      value: _category,
                      valueColor: AppColors.primary,
                    ),
                    const Divider(height: 20, color: AppColors.border),
                    _DetailRow(
                      icon: Icons.flag_outlined,
                      label: 'Priority',
                      value: _priorityLabel(_priority),
                      valueColor: priorityColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Primary Action Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _toggleCompleteAndClose,
                  icon: Icon(
                    _isCompleted
                        ? Icons.refresh_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 20,
                  ),
                  label: Text(
                    _isCompleted ? 'Mark as Pending' : 'Mark as Completed',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isCompleted
                        ? AppColors.background
                        : AppColors.primary,
                    foregroundColor: _isCompleted
                        ? AppColors.textMain
                        : Colors.white,
                    elevation: 0,
                    side: _isCompleted
                        ? const BorderSide(color: AppColors.border)
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ] else ...[
              // Inline Edit Mode
              TextField(
                controller: _titleController,
                autofocus: true,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMain,
                ),
                decoration: InputDecoration(
                  labelText: 'Task Title',
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: _pickTime,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _time,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMain,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Priority',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMain,
                ),
              ),
              const SizedBox(height: 8),
              PrioritySelector(
                selectedPriority: _priority,
                onChanged: (val) => setState(() => _priority = val),
              ),
              const SizedBox(height: 16),
              const Text(
                'Category',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMain,
                ),
              ),
              const SizedBox(height: 8),
              CategorySelector(
                selectedCategory: _category,
                onChanged: (val) => setState(() => _category = val),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Save Changes',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _IconAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _IconAction({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
