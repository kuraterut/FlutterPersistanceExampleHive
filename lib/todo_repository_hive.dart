import 'package:hive/hive.dart';
import 'package:persistence_example_1/todo_item.dart';

class TodoRepositoryHive implements TodoRepository {
  static const String _boxName = 'todos';
  late Box<TodoItem> _box;

  @override
  Future<void> init() async {
    _box = await Hive.openBox<TodoItem>(_boxName);
  }

  @override
  Stream<List<TodoItem>> getTodos() {
    return _box.watch().map((_) => _box.values.toList());
  }

  @override
  Future<void> addTodo(String title, DateTime dueDate) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final todo = TodoItem(
      id: id,
      title: title,
      dueDate: dueDate,
    );
    await _box.put(id, todo);
  }

  @override
  Future<void> deleteTodo(String id) async {
    await _box.delete(id);
  }

  @override
  Future<void> toggleTodo(String id) async {
    final todo = _box.get(id);
    if (todo != null) {
      final updatedTodo = todo.copyWith(isCompleted: !todo.isCompleted);
      await _box.put(id, updatedTodo);
    }
  }
}

abstract class TodoRepository {
  Future<void> init();
  Stream<List<TodoItem>> getTodos();
  Future<void> addTodo(String title, DateTime dueDate);
  Future<void> deleteTodo(String id);
  Future<void> toggleTodo(String id);
}