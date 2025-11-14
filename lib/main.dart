import 'package:flutter/cupertino.dart';
import 'package:flutter/widgets.dart';

// Estilos y helpers para dar un aspecto más iOS
const double _kCardRadius = 12.0;
// Usamos gris claro para las cards para evitar texto/blanco sobre blanco
final BoxDecoration _kCardDecoration = BoxDecoration(
  color: CupertinoColors.systemGrey6,
  borderRadius: BorderRadius.circular(_kCardRadius),
  boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 8, offset: Offset(0, 2))],
);

Widget _buildAvatar(String name) {
  final initials = name.trim().isEmpty
      ? 'U'
      : name.trim().split(' ').where((s) => s.isNotEmpty).map((s) => s[0]).take(2).join();
  return Container(
    width: 64,
    height: 64,
    decoration: BoxDecoration(color: CupertinoColors.systemGrey5, shape: BoxShape.circle),
    child: Center(
      child: Text(initials.toUpperCase(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: CupertinoColors.black)),
    ),
  );
}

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
    return CupertinoApp(
      title: 'Gestor de Tareas - iOS',
      debugShowCheckedModeBanner: false,
      theme: const CupertinoThemeData(
        primaryColor: CupertinoColors.activeBlue,
        scaffoldBackgroundColor: CupertinoColors.systemBackground,
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return CupertinoPageRoute(builder: (_) => const WelcomePage());
          case '/register':
            final args = settings.arguments as Map<String, String>?;
            return CupertinoPageRoute(
                builder: (_) => RegisterPage(
                      initialName: args?['name'],
                      initialOccupation: args?['occupation'],
                    ));
          case '/menu':
            return CupertinoPageRoute(builder: (_) => const MenuPage());
          case '/profile':
            final args = settings.arguments as Map<String, String>?;
            return CupertinoPageRoute(
                builder: (_) => ProfilePage(
                      name: args?['name'] ?? AppState.instance.name,
                      occupation: args?['occupation'] ?? AppState.instance.occupation,
                    ));
          case '/tasks':
            return CupertinoPageRoute(builder: (_) => const TasksPage());
          default:
            return CupertinoPageRoute(builder: (_) => const Center(child: Text('Ruta desconocida')));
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
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('Bienvenido')),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(color: CupertinoColors.systemGrey5, borderRadius: BorderRadius.circular(24)),
             child: const Icon(CupertinoIcons.check_mark_circled_solid, size: 72, color: CupertinoColors.activeBlue),
              ),
              const SizedBox(height: 18),
              const Text('Gestor de Tareas', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Organiza tus tareas fácilmente', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 14)),
              const SizedBox(height: 28),
              SizedBox(
                width: 220,
                child: CupertinoButton.filled(
                  onPressed: () => Navigator.pushNamed(context, '/menu'),
                  borderRadius: BorderRadius.circular(12),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: const Text('Entrar', style: TextStyle(fontSize: 18)),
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
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('Registro de Usuario')),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: _kCardDecoration,
                child: Row(
                  children: [
                    _buildAvatar(_nameCtrl.text),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Nuevo usuario', style: TextStyle(fontWeight: FontWeight.w600, color: CupertinoColors.label)),
                          SizedBox(height: 4),
                          Text('Ingresa tu nombre y ocupación', style: TextStyle(color: CupertinoColors.secondaryLabel, fontSize: 12)),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 16),
              CupertinoTextField(controller: _nameCtrl, placeholder: 'Nombre', padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12), style: const TextStyle(color: CupertinoColors.label)),
              const SizedBox(height: 12),
              CupertinoTextField(controller: _occCtrl, placeholder: 'Ocupación', padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12), style: const TextStyle(color: CupertinoColors.label)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: CupertinoButton.filled(
                  onPressed: () {
                    AppState.instance.setProfile(_nameCtrl.text.trim().isEmpty ? 'Usuario' : _nameCtrl.text.trim(), _occCtrl.text.trim());
                    Navigator.pushNamed(context, '/menu');
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: const Text('Continuar'),
                ),
              )
            ],
          ),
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
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('Perfil')),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Edita tu perfil', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              CupertinoTextField(controller: _nameCtrl, placeholder: 'Nombre'),
              const SizedBox(height: 8),
              CupertinoTextField(controller: _occCtrl, placeholder: 'Ocupación'),
              const SizedBox(height: 20),
              Row(
                children: [
                  CupertinoButton.filled(onPressed: _saveProfile, child: const Text('Guardar')),
                  const SizedBox(width: 12),
                  CupertinoButton(onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/menu', (route) => false), child: const Text('Cancelar')),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

/// MenuPage: muestra un menú simple con tres opciones.
class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final menuItems = [
      {'title': 'Home', 'route': '/'},
      {'title': 'Profile', 'route': null},
      {'title': 'Tareas', 'route': '/tasks'},
    ];
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('MENÚ'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.person_crop_circle_badge_plus),
          onPressed: () => Navigator.pushNamed(context, '/register'),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: _kCardDecoration,
                child: Row(
                  children: [
                    _buildAvatar(AppState.instance.name),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppState.instance.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: CupertinoColors.label)),
                          const SizedBox(height: 4),
                          Text(AppState.instance.occupation.isEmpty ? 'Sin ocupación' : AppState.instance.occupation, style: const TextStyle(color: CupertinoColors.secondaryLabel)),
                        ],
                      ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Icon(CupertinoIcons.chevron_forward),
                      onPressed: () => Navigator.pushNamed(context, '/profile', arguments: {'name': AppState.instance.name, 'occupation': AppState.instance.occupation}),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemCount: menuItems.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = menuItems[index];
                    return GestureDetector(
                      onTap: () {
                        final title = item['title'] as String;
                        final route = item['route'];
                        if (title == 'Profile') {
                          Navigator.pushNamed(context, '/profile', arguments: {'name': AppState.instance.name, 'occupation': AppState.instance.occupation});
                        } else if (route == '/tasks') {
                          Navigator.pushNamed(context, '/tasks');
                        } else if (route == '/') {
                          Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
                        } else {
                          showCupertinoDialog(
                            context: context,
                            builder: (_) => const CupertinoAlertDialog(
                              title: Text('Info'),
                              content: Text('Opción no implementada en este ejemplo'),
                            ),
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                        margin: EdgeInsets.zero,
                        decoration: BoxDecoration(color: CupertinoColors.systemGrey6, borderRadius: BorderRadius.circular(10)),
                        child: Row(
                          children: [
                            Expanded(child: Text(item['title'] as String, style: const TextStyle(fontSize: 16, color: CupertinoColors.black, fontWeight: FontWeight.w500))),
                            const Icon(CupertinoIcons.chevron_forward, size: 20, color: CupertinoColors.systemGrey),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// TasksPage: ejemplo de uso de ListView, ListTile, Cards y filtrado con Dropdown
class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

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
        return CupertinoColors.systemRed;
      case 'Baja':
        return CupertinoColors.systemGreen;
      default:
        return CupertinoColors.systemOrange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Registro de Tareas'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.add),
          onPressed: () => _showTaskFormDialog(context: context),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Filtro con CupertinoSegmentedControl
            Row(
              children: [
                const Text('Filtrar: ', style: TextStyle(color: CupertinoColors.label)),
                const SizedBox(width: 8),
                Expanded(
                  child: CupertinoSegmentedControl<String>(
                    groupValue: _filter,
                    children: const {
                      'Todas': Padding(padding: EdgeInsets.all(6), child: Text('Todas')),
                      'Alta': Padding(padding: EdgeInsets.all(6), child: Text('Alta')),
                      'Normal': Padding(padding: EdgeInsets.all(6), child: Text('Normal')),
                      'Baja': Padding(padding: EdgeInsets.all(6), child: Text('Baja')),
                    },
                    onValueChanged: (v) => setState(() => _filter = v),
                  ),
                ),
                const SizedBox(width: 8),
                // Mostrar quién está usando la app (desde el registro)
                Text('Usuario: ${AppState.instance.name}', style: const TextStyle(fontSize: 12, color: CupertinoColors.secondaryLabel)),
              ],
            ),
            const SizedBox(height: 12),

            Expanded(
              child: CupertinoScrollbar(
                thumbVisibility: true,
                child: ListView.builder(
                  itemCount: _filteredTasks.length,
                  itemBuilder: (context, index) {
                    final task = _filteredTasks[index];
                    final realIndex = AppState.instance.tasks.indexOf(task);
                    return GestureDetector(
                      onTap: () {
                        showCupertinoDialog(
                          context: context,
                          builder: (ctx) => CupertinoAlertDialog(
                            title: Text(task['title']),
                            content: Text('Descripción: ${task['desc']}\nPrioridad: ${task['priority']}'),
                            actions: [
                              CupertinoDialogAction(child: const Text('Cerrar'), onPressed: () => Navigator.pop(ctx)),
                              CupertinoDialogAction(
                                child: const Text('Editar'),
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  _showTaskFormDialog(context: context, task: task, index: realIndex);
                                },
                              ),
                              CupertinoDialogAction(
                                isDestructiveAction: true,
                                child: const Text('Eliminar'),
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  showCupertinoDialog(
                                    context: context,
                                    builder: (c2) => CupertinoAlertDialog(
                                      title: const Text('Eliminar tarea'),
                                      content: const Text('¿Estás seguro que deseas eliminar esta tarea?'),
                                      actions: [
                                        CupertinoDialogAction(child: const Text('Cancelar'), onPressed: () => Navigator.pop(c2)),
                                        CupertinoDialogAction(
                                          isDestructiveAction: true,
                                          child: const Text('Eliminar'),
                                          onPressed: () {
                                            setState(() {
                                              AppState.instance.removeTask(realIndex);
                                            });
                                            Navigator.pop(c2);
                                          },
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
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                         decoration: BoxDecoration(color: CupertinoColors.systemGrey5, borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                               decoration: BoxDecoration(color: CupertinoColors.systemGrey5, borderRadius: BorderRadius.circular(8)),
                              child: const Icon(CupertinoIcons.doc_text, size: 22, color: CupertinoColors.activeBlue),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(task['title'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: CupertinoColors.label)),
                                  const SizedBox(height: 4),
                                  Text(task['desc'], style: const TextStyle(fontSize: 13, color: CupertinoColors.secondaryLabel)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(task['priority'], style: TextStyle(color: _priorityColor(task['priority'] as String), fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                const Icon(CupertinoIcons.chevron_forward, color: CupertinoColors.systemGrey, size: 18),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // Muestra un dialog con formulario para crear o editar una tarea.
  // Si `task` es null -> crear nueva; si `index` no es null -> editar la tarea en _tasks[index].
  void _showTaskFormDialog({required BuildContext context, Map<String, dynamic>? task, int? index}) {
    final titleCtrl = TextEditingController(text: task != null ? task['title'] as String : '');
    final descCtrl = TextEditingController(text: task != null ? task['desc'] as String : '');
    String priority = task != null ? (task['priority'] as String) : 'Normal';

    showCupertinoDialog(
      context: context,
      builder: (ctx) {
        // Use StatefulBuilder to manage local state (priority) inside the dialog
        return StatefulBuilder(builder: (context2, setState2) {
          return CupertinoAlertDialog(
            title: Text(task == null ? 'Nueva tarea' : 'Editar tarea'),
            content: Column(
              children: [
                const SizedBox(height: 8),
                CupertinoTextField(controller: titleCtrl, placeholder: 'Título'),
                const SizedBox(height: 8),
                CupertinoTextField(controller: descCtrl, placeholder: 'Descripción'),
                const SizedBox(height: 12),
                CupertinoSegmentedControl<String>(
                  groupValue: priority,
                  children: const {
                    'Alta': Padding(padding: EdgeInsets.all(6), child: Text('Alta')),
                    'Normal': Padding(padding: EdgeInsets.all(6), child: Text('Normal')),
                    'Baja': Padding(padding: EdgeInsets.all(6), child: Text('Baja')),
                  },
                  onValueChanged: (v) => setState2(() => priority = v),
                ),
              ],
            ),
            actions: [
              CupertinoDialogAction(child: const Text('Cancelar'), onPressed: () => Navigator.pop(ctx)),
              CupertinoDialogAction(
                child: const Text('Guardar'),
                onPressed: () {
                  final newTitle = titleCtrl.text.trim().isEmpty ? 'Sin título' : titleCtrl.text.trim();
                  final newDesc = descCtrl.text.trim();
                  if (index != null && index >= 0 && index < AppState.instance.tasks.length) {
                    AppState.instance.updateTask(index, {'title': newTitle, 'desc': newDesc, 'priority': priority});
                  } else {
                    AppState.instance.addTask({'title': newTitle, 'desc': newDesc, 'priority': priority});
                  }
                  Navigator.pop(ctx);
                  setState(() {});
                },
              ),
            ],
          );
        });
      },
    );
  }
}

