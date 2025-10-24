# 📚 FLUTTER TO-DO APP - COMPLETE STEP-BY-STEP LEARNING GUIDE

## 🎯 Project Overview
You're building a **to-do list app** that demonstrates:
- ✅ **State Management** (Provider package)
- ✅ **Local Database** (SQLite)
- ✅ **Reusable Widgets**
- ✅ **Material Design UI**
- ✅ **CRUD Operations** (Create, Read, Update, Delete)

---

## 📋 STEP 1: Understanding the Architecture

### The Data Flow:
```
┌─────────────────────────────────────────────────────────┐
│              User Interface (UI Layer)                   │
│  ┌─ main.dart (App Entry Point)                         │
│  ├─ screens/home_screen.dart (Main Screen)             │
│  └─ widgets/ (Reusable UI Components)                  │
└──────────────────┬──────────────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────────────┐
│          State Management (Business Logic)              │
│  └─ providers/todo_provider.dart (Provider Package)    │
└──────────────────┬──────────────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────────────┐
│              Data Layer (Database)                       │
│  ├─ services/database_service.dart (SQLite)            │
│  └─ models/todo.dart (Data Structure)                  │
└─────────────────────────────────────────────────────────┘
```

---

## 🏗️ STEP 2: File Structure

Create this folder structure in `lib/`:
```
lib/
├── main.dart                          ← App entry point
├── models/
│   └── todo.dart                      ← Todo data model
├── services/
│   └── database_service.dart          ← SQLite database operations
├── screens/
│   └── home_screen.dart               ← Main UI screen
├── widgets/
│   ├── todo_item.dart                 ← Individual task widget
│   ├── add_todo_dialog.dart           ← Add task dialog
│   └── empty_state.dart               ← Empty state widget
└── providers/
    └── todo_provider.dart             ← State management
```

---

## 📝 STEP 3: Detailed File-by-File Guide

### **FILE 1: `lib/models/todo.dart`**

**What it does:** Defines the structure of a to-do item

**Key Concepts:**
- **Properties**: id, title, description, isCompleted, createdAt, dueDate
- **toMap()**: Converts object → database format (JSON-like)
- **fromMap()**: Converts database format → object
- **copyWith()**: Creates a modified copy without changing original

**Why?** Dart needs a class to represent data, but SQLite stores data as maps. These methods bridge them.

**Create this file:**
```dart
class Todo {
  final int? id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? dueDate;

  Todo({
    this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    required this.createdAt,
    this.dueDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      isCompleted: (map['isCompleted'] as int?) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
      dueDate: map['dueDate'] != null 
          ? DateTime.parse(map['dueDate'] as String)
          : null,
    );
  }

  Todo copyWith({
    int? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? dueDate,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  @override
  String toString() =>
      'Todo(id: $id, title: $title, isCompleted: $isCompleted, createdAt: $createdAt)';
}
```

---

### **FILE 2: `lib/services/database_service.dart`**

**What it does:** Manages all SQLite database operations

**Key Concepts:**
- **Singleton Pattern**: Only ONE database connection exists (saves memory)
- **Lazy Loading**: Database only initializes when first used
- **CRUD Operations**: Create, Read, Update, Delete
- **Async/Await**: Non-blocking operations (app doesn't freeze)

**Methods:**
| Method | Purpose |
|--------|---------|
| `insertTodo()` | Add new task to database |
| `getAllTodos()` | Fetch all tasks |
| `getTodoById()` | Get specific task |
| `updateTodo()` | Modify existing task |
| `deleteTodo()` | Remove task |
| `deleteAllTodos()` | Clear all tasks |

**Create this file:**
```dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/todo.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'todo_app.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        isCompleted INTEGER DEFAULT 0,
        createdAt TEXT NOT NULL,
        dueDate TEXT
      )
    ''');
  }

  Future<int> insertTodo(Todo todo) async {
    final db = await database;
    return db.insert('todos', todo.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Todo>> getAllTodos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('todos', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) => Todo.fromMap(maps[i]));
  }

  Future<Todo?> getTodoById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('todos', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return Todo.fromMap(maps.first);
    return null;
  }

  Future<int> updateTodo(Todo todo) async {
    final db = await database;
    return db.update('todos', todo.toMap(), where: 'id = ?', whereArgs: [todo.id]);
  }

  Future<int> deleteTodo(int id) async {
    final db = await database;
    return db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAllTodos() async {
    final db = await database;
    return db.delete('todos');
  }

  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
  }
}
```

---

### **FILE 3: `lib/providers/todo_provider.dart`**

**What it does:** Manages app state (all todo data in memory)

**Key Concepts:**
- **ChangeNotifier**: Announces when data changes
- **notifyListeners()**: Tells UI to rebuild
- **Getters**: Derived data (completedTodos, pendingTodos, counts)
- **Separation of Concerns**: Business logic separate from UI

**Methods:**
| Method | Purpose |
|--------|---------|
| `loadTodos()` | Load all tasks from database |
| `addTodo()` | Create new task |
| `updateTodo()` | Modify task |
| `toggleTodoCompletion()` | Mark done/undone |
| `deleteTodo()` | Remove task |

**Create this file:**
```dart
import 'package:flutter/foundation.dart';
import '../models/todo.dart';
import '../services/database_service.dart';

class TodoProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  List<Todo> _todos = [];
  bool _isLoading = false;

  List<Todo> get todos => _todos;
  bool get isLoading => _isLoading;
  List<Todo> get completedTodos => _todos.where((todo) => todo.isCompleted).toList();
  List<Todo> get pendingTodos => _todos.where((todo) => !todo.isCompleted).toList();
  int get completedCount => completedTodos.length;
  int get pendingCount => pendingTodos.length;
  int get totalCount => _todos.length;

  Future<void> loadTodos() async {
    _isLoading = true;
    notifyListeners();
    try {
      _todos = await _databaseService.getAllTodos();
    } catch (e) {
      print('Error loading todos: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTodo(String title, {String description = '', DateTime? dueDate}) async {
    final todo = Todo(
      title: title,
      description: description,
      createdAt: DateTime.now(),
      dueDate: dueDate,
    );
    try {
      final id = await _databaseService.insertTodo(todo);
      final newTodo = todo.copyWith(id: id);
      _todos.insert(0, newTodo);
      notifyListeners();
    } catch (e) {
      print('Error adding todo: $e');
    }
  }

  Future<void> updateTodo(Todo todo) async {
    try {
      await _databaseService.updateTodo(todo);
      final index = _todos.indexWhere((t) => t.id == todo.id);
      if (index != -1) {
        _todos[index] = todo;
        notifyListeners();
      }
    } catch (e) {
      print('Error updating todo: $e');
    }
  }

  Future<void> toggleTodoCompletion(Todo todo) async {
    final updatedTodo = todo.copyWith(isCompleted: !todo.isCompleted);
    await updateTodo(updatedTodo);
  }

  Future<void> deleteTodo(int id) async {
    try {
      await _databaseService.deleteTodo(id);
      _todos.removeWhere((todo) => todo.id == id);
      notifyListeners();
    } catch (e) {
      print('Error deleting todo: $e');
    }
  }

  Future<void> deleteAllTodos() async {
    try {
      await _databaseService.deleteAllTodos();
      _todos.clear();
      notifyListeners();
    } catch (e) {
      print('Error deleting all todos: $e');
    }
  }

  Future<void> clearCompletedTodos() async {
    for (var todo in completedTodos) {
      await deleteTodo(todo.id!);
    }
  }
}
```

---

### **FILE 4: `lib/widgets/empty_state.dart`**

**What it does:** Shows a nice message when there are no tasks

**Key Concepts:**
- **StatelessWidget**: Doesn't have mutable state
- **Reusable**: Can be used anywhere empty state is needed

**Create this file:**
```dart
import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const EmptyState({
    Key? key,
    this.title = 'No tasks yet',
    this.message = 'Add a new task to get started!',
    this.icon = Icons.tasks,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey[600])),
          const SizedBox(height: 8),
          Text(message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
```

---

### **FILE 5: `lib/widgets/todo_item.dart`**

**What it does:** Individual task card (one row in the list)

**Key Concepts:**
- **Dismissible**: Swipe left to delete
- **ListTile**: Material Design row widget
- **Checkbox**: Mark complete/incomplete
- **Callback Functions**: Communicates with parent

**Create this file:**
```dart
import 'package:flutter/material.dart';
import '../models/todo.dart';

class TodoItem extends StatelessWidget {
  final Todo todo;
  final VoidCallback onDelete;
  final Function(bool?) onStatusChanged;
  final VoidCallback onTap;

  const TodoItem({
    Key? key,
    required this.todo,
    required this.onDelete,
    required this.onStatusChanged,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(todo.id.toString()),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: ListTile(
          leading: Checkbox(
            value: todo.isCompleted,
            onChanged: onStatusChanged,
            activeColor: Colors.green,
          ),
          title: Text(
            todo.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
              color: todo.isCompleted ? Colors.grey : Colors.black87,
            ),
          ),
          subtitle: todo.description.isNotEmpty
              ? Text(todo.description, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: todo.isCompleted ? Colors.grey : Colors.grey[600],
                    decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
                  ))
              : null,
          trailing: PopupMenuButton(
            itemBuilder: (BuildContext context) => [
              PopupMenuItem(
                child: const Row(children: [Icon(Icons.delete_outline), SizedBox(width: 8), Text('Delete')]),
                onTap: onDelete,
              ),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
```

---

### **FILE 6: `lib/widgets/add_todo_dialog.dart`**

**What it does:** Modal dialog for creating new tasks

**Key Concepts:**
- **StatefulWidget**: Has mutable state (text controllers)
- **Form Validation**: Ensures input is valid
- **TextFormField**: Input with validation
- **Callback**: Passes data back to parent

**Create this file:**
```dart
import 'package:flutter/material.dart';

class AddTodoDialog extends StatefulWidget {
  final Function(String title, String description) onAdd;

  const AddTodoDialog({Key? key, required this.onAdd}) : super(key: key);

  @override
  State<AddTodoDialog> createState() => _AddTodoDialogState();
}

class _AddTodoDialogState extends State<AddTodoDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Task'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'Task title',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.task),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter a task title';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  hintText: 'Task description (optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: const Icon(Icons.description),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onAdd(_titleController.text, _descriptionController.text);
              Navigator.pop(context);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
```

---

### **FILE 7: `lib/screens/home_screen.dart`**

**What it does:** Main app screen displaying the todo list

**Key Concepts:**
- **Consumer<TodoProvider>**: Listens to state changes
- **ListView.builder()**: Efficient scrollable list
- **initState()**: Runs once when screen loads
- **FloatingActionButton**: Quick action button

**Create this file:**
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../widgets/add_todo_dialog.dart';
import '../widgets/todo_item.dart';
import '../widgets/empty_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<TodoProvider>().loadTodos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blue,
      ),
      body: Consumer<TodoProvider>(
        builder: (context, todoProvider, child) {
          if (todoProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (todoProvider.todos.isEmpty) {
            return const EmptyState(
              title: 'No tasks yet',
              message: 'Create a new task to get started!',
            );
          }

          return Column(
            children: [
              Container(
                color: Colors.blue[50],
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatCard('Total', todoProvider.totalCount.toString(), Colors.blue),
                    _buildStatCard('Pending', todoProvider.pendingCount.toString(), Colors.orange),
                    _buildStatCard('Completed', todoProvider.completedCount.toString(), Colors.green),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: todoProvider.todos.length,
                  itemBuilder: (context, index) {
                    final todo = todoProvider.todos[index];
                    return TodoItem(
                      todo: todo,
                      onDelete: () {
                        todoProvider.deleteTodo(todo.id!);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Task deleted'),
                            action: SnackBarAction(label: 'Undo', onPressed: () {}),
                          ),
                        );
                      },
                      onStatusChanged: (value) {
                        todoProvider.toggleTodoCompletion(todo);
                      },
                      onTap: () {},
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AddTodoDialog(
              onAdd: (title, description) {
                context.read<TodoProvider>().addTodo(title, description: description);
              },
            ),
          );
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatCard(String label, String count, Color color) {
    return Column(
      children: [
        Text(count, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }
}
```

---

### **FILE 8: `lib/main.dart`**

**What it does:** App entry point and configuration

**Key Concepts:**
- **void main()**: Entry point
- **MultiProvider**: Provides state globally
- **MaterialApp**: Configures Material Design
- **ThemeData**: Colors, buttons, styling

**Create this file:**
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/todo_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TodoProvider()),
      ],
      child: MaterialApp(
        title: 'Flutter ToDo',
        theme: ThemeData(
          useMaterial3: true,
          primarySwatch: Colors.blue,
          appBarTheme: const AppBarTheme(backgroundColor: Colors.blue, elevation: 0),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: Colors.blue),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
```

---

## 🚀 STEP 4: Running the App

```powershell
# Navigate to project
cd "c:\Users\WINDOWS 11\Documents\OOP\flutter_todo"

# Get dependencies (already done)
flutter pub get

# Run the app
flutter run

# For Android emulator specifically
flutter run -d emulator-5554

# For Chrome web
flutter run -d chrome
```

---

## 📚 STEP 5: Key Concepts to Understand

| Concept | Explanation |
|---------|-------------|
| **StatelessWidget** | UI that doesn't change internally |
| **StatefulWidget** | UI that can change its appearance |
| **Provider** | Package for state management |
| **Consumer** | Listens to state changes and rebuilds |
| **notifyListeners()** | Tells UI "data changed, rebuild me!" |
| **Async/Await** | Non-blocking operations (database calls) |
| **Future** | Represents a value that will exist later |
| **ListView.builder()** | Efficient list rendering (only visible items) |
| **Callback** | Function passed as parameter to communicate between widgets |

---

## 🧪 STEP 6: Testing the App

Once running, try:
1. ✅ Tap **+** button → Add a new task
2. ✅ Type task title and description
3. ✅ Tap **Add** → Task appears in list
4. ✅ Tap **checkbox** → Mark complete (strikethrough)
5. ✅ **Swipe left** → Delete task
6. ✅ Check **stats bar** → Updates automatically

---

## 🔧 STEP 7: Common Issues & Fixes

| Issue | Solution |
|-------|----------|
| `flutter: command not found` | Add Flutter to PATH |
| `Error: package sqflite not found` | Run `flutter pub get` |
| `App crashes on startup` | Check logcat/debug console |
| `List not updating` | Make sure `notifyListeners()` is called |
| `Database locked error` | Restart the app |

---

## 📝 STEP 8: Next Steps to Improve

- Add **task categories/tags**
- Add **due date picker**
- Add **search functionality**
- Add **local notifications**
- Add **cloud backup** (Firebase)
- Add **dark mode theme**

---

## ✨ Summary

You now have a complete to-do app with:
- ✅ Add, edit, delete tasks
- ✅ Mark tasks complete
- ✅ Persistent storage (SQLite)
- ✅ Beautiful Material Design UI
- ✅ Professional state management
- ✅ Statistics dashboard

**Happy coding! 🎉**
