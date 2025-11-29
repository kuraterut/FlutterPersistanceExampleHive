import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:persistence_example_1/todo_item.dart';
import 'package:persistence_example_1/todo_repository_hive.dart';

import 'add_todo_page.dart';

// ЗАДАНИЕ
// 1. Реализуйте интерфейс TodoRepository используя любую БД (на выбор – Shared Preferences, File System, Hive, Drift).
// 2. Реализуйте экран добавления задачи (AddTodoPage) и навигацию к нему.
// 3. Реализуйте удаление задачи с подтверждением (Dialog).



void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(TodoItemAdapter());

  final repository = TodoRepositoryHive();
  await repository.init();

  runApp(TaskApp(repository: repository));
}

class TaskApp extends StatelessWidget {
  final TodoRepositoryHive repository;

  const TaskApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Persistence Task',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: HomePage(repository: repository),
    );
  }
}

class HomePage extends StatelessWidget {
  final TodoRepositoryHive repository;

  const HomePage({super.key, required this.repository});

  Future<void> _showDeleteConfirmation(BuildContext context, TodoItem todo) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Удалить задачу?'),
          content: Text('Вы уверены, что хотите удалить задачу "${todo.title}"?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () {
                repository.deleteTodo(todo.id);
                Navigator.of(context).pop();
              },
              child: const Text('Удалить', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Tasks')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddTodoPage(repository: repository),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<TodoItem>>(
        stream: repository.getTodos(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No tasks yet. Add one!'));
          }

          final todos = snapshot.data!;
          return ListView.builder(
            itemCount: todos.length,
            itemBuilder: (context, index) {
              final todo = todos[index];
              return ListTile(
                leading: Checkbox(
                  value: todo.isCompleted,
                  onChanged: (_) {
                    repository.toggleTodo(todo.id);
                  },
                ),
                title: Text(
                  todo.title,
                  style: TextStyle(
                    decoration: todo.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                subtitle: Text('Due: ${todo.dueDate.toString().split(' ')[0]}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    _showDeleteConfirmation(context, todo);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}