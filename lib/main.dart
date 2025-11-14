import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// AppState: singleton en memoria. Los datos aquí existen mientras la app
// esté en ejecución y se pierden al cerrar la app (comportamiento deseado).
class AppState {
  AppState._internal();
  static final AppState _instance = AppState._internal();
  static AppState get instance => _instance;

  String name = 'Usuario';
  String occupation = '';

  final List<Map<String, dynamic>> tasks = [
    {'title': 'Trabajo 1', 'desc': 'Entregar informe', 'priority': 'Alta'},
    {'title': 'Trabajo 2', 'desc': 'Revisar código', 'priority': 'Alta'},
    {'title': 'Acarreo', 'desc': 'Llevar materiales', 'priority': 'Baja'},
    {'title': 'Comprar', 'desc': 'Comprar cuadernos', 'priority': 'Normal'},
  ];

  void addTask(Map<String, dynamic> t) => tasks.add(t);
  void updateTask(int i, Map<String, dynamic> t) => tasks[i] = t;
  void removeTask(int i) => tasks.removeAt(i);

  void setProfile(String n, String o) {
    name = n;
    occupation = o;
  }
}

/// MyApp: configura el Tema Global y las rutas (navegación)
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestor de Tareas - Ejemplo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(centerTitle: true),

        cardColor: Colors.grey[50],
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal, 
            foregroundColor: Colors.white,
          ),
        ),
      ),
      // Rutas nombradas. Usamos onGenerateRoute para poder recibir argumentos.
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const WelcomePage());
          case '/register':
            final args = settings.arguments as Map<String, String>?;
            return MaterialPageRoute(
                builder: (_) => RegisterPage(
                      initialName: args?['name'],
                      initialOccupation: args?['occupation'],
                    ));
          case '/menu':
            final args = settings.arguments as Map<String, String>?;
            return MaterialPageRoute(
                builder: (_) => MenuPage(
                      name: args?['name'] ?? 'Usuario',
                      occupation: args?['occupation'] ?? '',
                    ));
          case '/profile':
            final args = settings.arguments as Map<String, String>?;
            return MaterialPageRoute(
                builder: (_) => ProfilePage(
                      name: args?['name'] ?? 'Usuario',
                      occupation: args?['occupation'] ?? '',
                    ));
          case '/tasks':
            final args = settings.arguments as Map<String, String>?;
            return MaterialPageRoute(
                builder: (_) => TasksPage(
                      name: args?['name'] ?? 'Usuario',
                    ));
          default:
            return MaterialPageRoute(
                builder: (_) => const Scaffold(
                      body: Center(child: Text('Ruta desconocida')),
                    ));
        }
      },
    );
  }
}

/// WelcomePage: pantalla inicial sencilla con un botón "Entrar".
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Gestor de Tareas',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  // Al presionar 'Entrar' vamos directamente al menú de elección
                  // (no redirigimos al perfil/registro por defecto)
                  Navigator.pushNamed(context, '/menu', arguments: {'name': 'Usuario', 'occupation': ''});
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Text('Entrar', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// RegisterPage: formulario simple para pedir Nombre y Ocupación.
class RegisterPage extends StatefulWidget {
  // Permitir valores iniciales cuando se usa para editar el perfil
  final String? initialName;
  final String? initialOccupation;

  const RegisterPage({super.key, this.initialName, this.initialOccupation});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _occCtrl;

  @override
  void initState() {
    super.initState();
    // Si se pasaron valores iniciales, los ponemos en los controllers
    _nameCtrl = TextEditingController(text: widget.initialName ?? '');
    _occCtrl = TextEditingController(text: widget.initialOccupation ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _occCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de Usuario')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: _occCtrl,
              decoration: const InputDecoration(labelText: 'Ocupación'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Guardamos el perfil en AppState (persistencia en memoria mientras la app está abierta)
                AppState.instance.setProfile(_nameCtrl.text.trim().isEmpty ? 'Usuario' : _nameCtrl.text.trim(), _occCtrl.text.trim());
                // Navegamos al menú (no necesitamos pasar argumentos porque Menu lee AppState)
                Navigator.pushNamed(context, '/menu');
              },
              child: const Text('Continuar'),
            )
          ],
        ),
      ),
    );
  }
}

/// ProfilePage: al entrar permite editar directamente el nombre y ocupación.
/// Al guardar, regresa al menú pasando los datos actualizados.
class ProfilePage extends StatefulWidget {
  final String name;
  final String occupation;

  const ProfilePage({super.key, required this.name, required this.occupation});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _occCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.name);
    _occCtrl = TextEditingController(text: widget.occupation);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _occCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() {
    final newName = _nameCtrl.text.trim().isEmpty ? 'Usuario' : _nameCtrl.text.trim();
    final newOcc = _occCtrl.text.trim();
    // Guardamos en AppState y volvemos al menú (los datos persisten en memoria)
    AppState.instance.setProfile(newName, newOcc);
    Navigator.pushNamedAndRemoveUntil(context, '/menu', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Edita tu perfil', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _occCtrl,
              decoration: const InputDecoration(labelText: 'Ocupación'),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton(onPressed: _saveProfile, child: const Text('Guardar')),
                const SizedBox(width: 12),
                    TextButton(
                      onPressed: () {
                        // Cancelar: volver al menú sin cambios
                        Navigator.pushNamedAndRemoveUntil(context, '/menu', (route) => false);
                      },
                      child: const Text('Cancelar'),
                    )
              ],
            )
          ],
        ),
      ),
    );
  }
}

/// MenuPage: muestra un menú simple con tres opciones.
class MenuPage extends StatelessWidget {
  final String name;
  final String occupation;

  const MenuPage({super.key, required this.name, required this.occupation});

  @override
  Widget build(BuildContext context) {
    // Lista simple que demuestra uso de List (Listas) y Map (Mapas)
    final menuItems = [
      {'title': 'Home', 'route': '/'},
      {'title': 'Profile', 'route': null},
      {'title': 'Tareas', 'route': '/tasks'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('MENÚ')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hola, ${AppState.instance.name}', style: const TextStyle(fontSize: 20)),
            if (AppState.instance.occupation.isNotEmpty)
              Text('Ocupación: ${AppState.instance.occupation}', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),

            // ListView dentro de Column: usamos Expanded para que ocupe el espacio restante.
            Expanded(
              child: ListView.builder(
                itemCount: menuItems.length,
                itemBuilder: (context, index) {
                  final item = menuItems[index];
                  return Card(
                    child: ListTile(
                      title: Text(item['title'] as String),
                      onTap: () {
                        final title = item['title'] as String;
                        final route = item['route'];
                        if (title == 'Profile') {
                          // Abrir perfil con datos actuales (desde AppState)
                          Navigator.pushNamed(context, '/profile', arguments: {'name': AppState.instance.name, 'occupation': AppState.instance.occupation});
                        } else if (route == '/tasks') {
                          // Navegamos a /tasks pasando el nombre como argumento
                          Navigator.pushNamed(context, '/tasks', arguments: {'name': name});
                        } else if (route == '/') {
                          Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
                        } else {
                          // Ruta no implementada (ejercicio sencillo)
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text('Opción no implementada en este ejemplo')));
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// TasksPage: ejemplo de uso de ListView, ListTile, Cards y filtrado con Dropdown
class TasksPage extends StatefulWidget {
  final String name;

  const TasksPage({super.key, required this.name});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  // Valor seleccionado en el Dropdown para filtrar
  String _filter = 'Todas';

  // Devuelve la lista filtrada según _filter (usa AppState en memoria)
  List<Map<String, dynamic>> get _filteredTasks {
    final tasks = AppState.instance.tasks;
    if (_filter == 'Todas') return tasks;
    return tasks.where((t) => t['priority'] == _filter).toList();
  }

  // Color para la prioridad
  Color _priorityColor(String p) {
    switch (p) {
      case 'Alta':
        return Colors.red;
      case 'Baja':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de Tareas')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Fila con Dropdown para seleccionar el filtro
            Row(
              children: [
                const Text('Filtrar: '),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _filter,
                  items: const [
                    DropdownMenuItem(value: 'Todas', child: Text('Todas')),
                    DropdownMenuItem(value: 'Alta', child: Text('Alta')),
                    DropdownMenuItem(value: 'Normal', child: Text('Normal')),
                    DropdownMenuItem(value: 'Baja', child: Text('Baja')),
                  ],
                  onChanged: (v) {
                    setState(() {
                      _filter = v!;
                    });
                  },
                ),
                const Spacer(),
                // Mostrar quién está usando la app (desde el registro)
                Text('Usuario: ${AppState.instance.name}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 12),

            // ListView que muestra tarjetas (Cards) con ListTile dentro.
            // ListView.builder es eficiente para listas largas.
            Expanded(
              child: ListView.builder(
                itemCount: _filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = _filteredTasks[index];
                  // Encontrar el índice real en la lista original para operaciones
                  final realIndex = AppState.instance.tasks.indexOf(task);
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.task_outlined),
                      title: Text(task['title']),
                      subtitle: Text(task['desc']),
                      // Trailing muestra la prioridad con color
                      trailing: Text(
                        task['priority'],
                        style: TextStyle(color: _priorityColor(task['priority'] as String), fontWeight: FontWeight.bold),
                      ),
                      onTap: () {
                        // Mostrar dialog con opciones: ver detalle, editar o borrar
                        showDialog(
                          context: context,
                          builder: (ctx) {
                            return AlertDialog(
                              title: Text(task['title']),
                              content: Text('Descripción: ${task['desc']}\nPrioridad: ${task['priority']}'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Cerrar'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _showTaskFormDialog(context: context, task: task, index: realIndex);
                                  },
                                  child: const Text('Editar'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    // Confirmar eliminación
                                    showDialog(
                                      context: context,
                                      builder: (c2) => AlertDialog(
                                        title: const Text('Eliminar tarea'),
                                        content: const Text('¿Estás seguro que deseas eliminar esta tarea?'),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(c2), child: const Text('Cancelar')),
                                          TextButton(
                                            onPressed: () {
                                              setState(() {
                                                AppState.instance.removeTask(realIndex);
                                              });
                                              Navigator.pop(c2);
                                            },
                                            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  child: const Text('Borrar', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
      // Botón flotante para añadir una nueva tarea
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskFormDialog(context: context),
        child: const Icon(Icons.add),
      ),
    );
  }

  // Muestra un dialog con formulario para crear o editar una tarea.
  // Si `task` es null -> crear nueva; si `index` no es null -> editar la tarea en _tasks[index].
  void _showTaskFormDialog({required BuildContext context, Map<String, dynamic>? task, int? index}) {
    final titleCtrl = TextEditingController(text: task != null ? task['title'] as String : '');
    final descCtrl = TextEditingController(text: task != null ? task['desc'] as String : '');
    String priority = task != null ? (task['priority'] as String) : 'Normal';

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(task == null ? 'Nueva tarea' : 'Editar tarea'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Título')),
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Descripción')),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  value: priority,
                  items: const [
                    DropdownMenuItem(value: 'Alta', child: Text('Alta')),
                    DropdownMenuItem(value: 'Normal', child: Text('Normal')),
                    DropdownMenuItem(value: 'Baja', child: Text('Baja')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      priority = v;
                      // Necesitamos actualizar el diálogo; usar setState del dialog no es trivial,
                      // por simplicidad cerramos y reabrimos el diálogo con el nuevo valor.
                      Navigator.pop(ctx);
                      _showTaskFormDialog(context: context, task: {'title': titleCtrl.text, 'desc': descCtrl.text, 'priority': priority}, index: index);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
                onPressed: () {
                final newTitle = titleCtrl.text.trim().isEmpty ? 'Sin título' : titleCtrl.text.trim();
                final newDesc = descCtrl.text.trim();
                setState(() {
                  if (index != null && index >= 0 && index < AppState.instance.tasks.length) {
                    AppState.instance.updateTask(index, {'title': newTitle, 'desc': newDesc, 'priority': priority});
                  } else {
                    AppState.instance.addTask({'title': newTitle, 'desc': newDesc, 'priority': priority});
                  }
                });
                Navigator.pop(ctx);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }
}

