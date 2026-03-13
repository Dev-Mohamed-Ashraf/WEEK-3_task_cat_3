import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:week_tow/bloc/cubit/todo_cubit/todo_cubit.dart';
import 'package:week_tow/models/task_model.dart';
import 'package:week_tow/screens/home_screens/widget/task_dialog.dart';
import 'package:week_tow/screens/widget/app_text.dart';
import 'package:week_tow/theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/logo1.png", width: 30, color: AppColors.red),
            const SizedBox(width: 8),
            AppText(
              text: "My Tasks",
              color: AppColors.text(context),
              fontWeight: FontWeight.bold,
              size: 22,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(context),
        backgroundColor: AppColors.red,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          _buildFilters(context),
          Expanded(child: _buildTaskList(context)),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      builder: (context, state) {
        String currentFilter = 'all';
        if (state is TodoLoaded) currentFilter = state.filter;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _filterChip(context, "All", 'all', currentFilter),
              const SizedBox(width: 8),
              _filterChip(context, "Active", 'uncompleted', currentFilter),
              const SizedBox(width: 8),
              _filterChip(context, "Completed", 'completed', currentFilter),
            ],
          ),
        );
      },
    );
  }

  Widget _filterChip(BuildContext context, String label, String filterValue, String current) {
    bool isSelected = current == filterValue;
    return GestureDetector(
      onTap: () => context.read<TodoCubit>().setFilter(filterValue),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.red : AppColors.surface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.red : Colors.grey.withAlpha(50)),
        ),
        child: AppText(
          text: label,
          color: isSelected ? Colors.white : AppColors.subText(context),
          fontWeight: isSelected ? FontWeight.bold : null,
          size: 14,
        ),
      ),
    );
  }

  Widget _buildTaskList(BuildContext context) {
    return BlocBuilder<TodoCubit, TodoState>(
      builder: (context, state) {
        if (state is TodoLoading) return const Center(child: CircularProgressIndicator());
        if (state is TodoError) return Center(child: Text(state.message));
        if (state is TodoLoaded) {
          final tasks = state.tasks;
          if (tasks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task_alt, size: 80, color: Colors.grey.withAlpha(50)),
                  const SizedBox(height: 16),
                  AppText(text: "No tasks found", color: Colors.grey, fontWeight: null, size: 18),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tasks.length,
            itemBuilder: (context, index) => _taskItem(context, tasks[index]),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _taskItem(BuildContext context, TaskModel task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.card(context),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Checkbox(
          value: task.isCompleted,
          activeColor: AppColors.red,
          onChanged: (_) => context.read<TodoCubit>().toggleTaskStatus(task),
        ),
        title: AppText(
          text: task.title,
          color: AppColors.text(context),
          fontWeight: FontWeight.bold,
          size: 18,
          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description.isNotEmpty)
              AppText(
                text: task.description,
                color: AppColors.subText(context),
                fontWeight: null,
                size: 14,
              ),
            if (task.dueDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 12, color: AppColors.red),
                    const SizedBox(width: 4),
                    AppText(
                      text: "${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}",
                      color: AppColors.red,
                      fontWeight: FontWeight.w500,
                      size: 12,
                    ),
                  ],
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onPressed: () => context.read<TodoCubit>().deleteTask(task.id),
        ),
      ),
    );
  }

  void _showTaskDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const TaskDialog(),
    );
  }
}
