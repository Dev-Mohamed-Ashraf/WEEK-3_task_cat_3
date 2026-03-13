import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:week_tow/models/task_model.dart';
import 'package:week_tow/services/database_helper.dart';

abstract class TodoState {}

class TodoInitial extends TodoState {}
class TodoLoading extends TodoState {}
class TodoLoaded extends TodoState {
  final List<TaskModel> tasks;
  final String filter; 
  TodoLoaded(this.tasks, {this.filter = 'all'});
}
class TodoError extends TodoState {
  final String message;
  TodoError(this.message);
}

class TodoCubit extends Cubit<TodoState> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String _currentFilter = 'all';

  TodoCubit() : super(TodoInitial());

  String get _userId => _auth.currentUser?.uid ?? 'local_user';

  Future<void> loadTasks() async {
    emit(TodoLoading());
    try {
      final tasks = await _dbHelper.queryAllTasks(_userId);
      final filteredTasks = _applyFilter(tasks, _currentFilter);
      emit(TodoLoaded(filteredTasks, filter: _currentFilter));
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  void setFilter(String filter) {
    _currentFilter = filter;
    loadTasks();
  }

  List<TaskModel> _applyFilter(List<TaskModel> tasks, String filter) {
    if (filter == 'completed') {
      return tasks.where((t) => t.isCompleted).toList();
    } else if (filter == 'uncompleted') {
      return tasks.where((t) => !t.isCompleted).toList();
    }
    return tasks;
  }

  Future<void> addTask(String title, String description, DateTime? dueDate) async {
    try {
      final task = TaskModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        isCompleted: false,
        dueDate: dueDate,
        createdAt: DateTime.now(),
        userId: _userId,
      );
      await _dbHelper.insertTask(task);
      loadTasks();
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  Future<void> toggleTaskStatus(TaskModel task) async {
    try {
      final updatedTask = TaskModel(
        id: task.id,
        title: task.title,
        description: task.description,
        isCompleted: !task.isCompleted,
        dueDate: task.dueDate,
        createdAt: task.createdAt,
        userId: task.userId,
      );
      await _dbHelper.updateTask(updatedTask);
      loadTasks();
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _dbHelper.deleteTask(id);
      loadTasks();
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }
}
