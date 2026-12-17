import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SettingsApp());
}

class SettingsApp extends StatefulWidget {
  const SettingsApp({super.key});

  @override
  State<SettingsApp> createState() => _SettingsAppState();
}

class _SettingsAppState extends State<SettingsApp> {
  ThemeMode themeMode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Менеджер налаштувань',
      themeMode: themeMode,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: SettingsScreen(
        onThemeChanged: (mode) {
          setState(() => themeMode = mode);
        },
      ),
    );
  }
}

class SettingsService {
  static final SettingsService _instance =
      SettingsService._internal();

  factory SettingsService() => _instance;

  SettingsService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String getString(String key, String fallback) {
    return _prefs?.getString(key) ?? fallback;
  }

  int getInt(String key, int fallback) {
    return _prefs?.getInt(key) ?? fallback;
  }

  bool getBool(String key, bool fallback) {
    return _prefs?.getBool(key) ?? fallback;
  }

  List<String> getList(String key) {
    return _prefs?.getStringList(key) ?? [];
  }

  Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  Future<void> setInt(String key, int value) async {
    await _prefs?.setInt(key, value);
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  Future<void> setList(String key, List<String> value) async {
    await _prefs?.setStringList(key, value);
  }

  Future<void> reset() async {
    await _prefs?.clear();
  }
}

class SettingsScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService service = SettingsService();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  int age = 18;
  int fontSize = 16;
  String language = 'Українська';
  ThemeMode selectedTheme = ThemeMode.system;

  bool compactMode = false;
  bool pushNotifications = true;
  bool emailNotifications = true;
  bool soundNotifications = true;

  String reminderFrequency = 'Щодня';

  List<String> categories = [
    'Технології',
    'Спорт',
    'Музика',
    'Навчання',
    'Ігри',
  ];

  List<String> selectedCategories = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      await service.init();

      nameController.text =
          service.getString('name', 'Тарас');

      emailController.text =
          service.getString('email', 'user@example.com');

      age = service.getInt('age', 18);
      fontSize = service.getInt('fontSize', 16);
      language = service.getString('language', 'Українська');

      compactMode = service.getBool('compactMode', false);
      pushNotifications =
          service.getBool('pushNotifications', true);
      emailNotifications =
          service.getBool('emailNotifications', true);
      soundNotifications =
          service.getBool('soundNotifications', true);

      reminderFrequency =
          service.getString('reminderFrequency', 'Щодня');

      selectedCategories = service.getList('categories');

      String theme = service.getString('theme', 'system');

      selectedTheme = theme == 'light'
          ? ThemeMode.light
          : theme == 'dark'
              ? ThemeMode.dark
              : ThemeMode.system;

      widget.onThemeChanged(selectedTheme);

      setState(() {
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });
      showMessage('Помилка завантаження налаштувань: $e');
    }
  }

  Future<void> saveSettings() async {
    try {
      await service.setString('name', nameController.text);
      await service.setString('email', emailController.text);
      await service.setInt('age', age);
      await service.setInt('fontSize', fontSize);
      await service.setString('language', language);

      await service.setBool('compactMode', compactMode);
      await service.setBool(
          'pushNotifications', pushNotifications);
      await service.setBool(
          'emailNotifications', emailNotifications);
      await service.setBool(
          'soundNotifications', soundNotifications);

      await service.setString(
          'reminderFrequency', reminderFrequency);

      await service.setList('categories', selectedCategories);

      String theme = selectedTheme == ThemeMode.light
          ? 'light'
          : selectedTheme == ThemeMode.dark
              ? 'dark'
              : 'system';

      await service.setString('theme', theme);
    } catch (e) {
      showMessage('Помилка збереження: $e');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> exportSettings() async {
    final Map<String, dynamic> data = {
      'name': nameController.text,
      'email': emailController.text,
      'age': age,
      'fontSize': fontSize,
      'language': language,
      'theme': selectedTheme.name,
      'compactMode': compactMode,
      'pushNotifications': pushNotifications,
      'emailNotifications': emailNotifications,
      'soundNotifications': soundNotifications,
      'reminderFrequency': reminderFrequency,
      'categories': selectedCategories,
    };

    final String json = const JsonEncoder.withIndent('  ')
        .convert(data);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Експорт налаштувань JSON'),
        content: SingleChildScrollView(
          child: SelectableText(json),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрити'),
          ),
        ],
      ),
    );
  }

  Future<void> resetSettings() async {
    try {
      await service.reset();

      setState(() {
        nameController.text = 'Тарас';
        emailController.text = 'user@example.com';
        age = 18;
        fontSize = 16;
        language = 'Українська';
        selectedTheme = ThemeMode.system;
        compactMode = false;
        pushNotifications = true;
        emailNotifications = true;
        soundNotifications = true;
        reminderFrequency = 'Щодня';
        selectedCategories = [];
      });

      widget.onThemeChanged(ThemeMode.system);
      await saveSettings();

      showMessage('Налаштування скинуто!');
    } catch (e) {
      showMessage('Помилка скидання: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мої налаштування'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Експорт JSON',
            onPressed: exportSettings,
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(compactMode ? 10 : 18),
        children: [
          sectionTitle('Профіль користувача', Icons.person),

          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: "Ім'я",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person_outline),
            ),
            onChanged: (_) => saveSettings(),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.email_outlined),
            ),
            onChanged: (_) => saveSettings(),
          ),

          const SizedBox(height: 12),

          ListTile(
            title: const Text('Вік'),
            subtitle: Text('$age років'),
            leading: const Icon(Icons.cake_outlined),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: age > 1
                      ? () {
                          setState(() => age--);
                          saveSettings();
                        }
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                IconButton(
                  onPressed: age < 120
                      ? () {
                          setState(() => age++);
                          saveSettings();
                        }
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),

          sectionTitle('Зовнішній вигляд', Icons.palette_outlined),

          DropdownButtonFormField<ThemeMode>(
            value: selectedTheme,
            decoration: const InputDecoration(
              labelText: 'Тема оформлення',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: ThemeMode.light,
                child: Text('Світла'),
              ),
              DropdownMenuItem(
                value: ThemeMode.dark,
                child: Text('Темна'),
              ),
              DropdownMenuItem(
                value: ThemeMode.system,
                child: Text('Системна'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => selectedTheme = value);
                widget.onThemeChanged(value);
                saveSettings();
              }
            },
          ),

          const SizedBox(height: 15),

          Text('Розмір шрифту: $fontSize'),

          Slider(
            value: fontSize.toDouble(),
            min: 12,
            max: 24,
            divisions: 12,
            label: '$fontSize',
            onChanged: (value) {
              setState(() => fontSize = value.round());
              saveSettings();
            },
          ),

          DropdownButtonFormField<String>(
            value: language,
            decoration: const InputDecoration(
              labelText: 'Мова інтерфейсу',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Українська',
                child: Text('Українська'),
              ),
              DropdownMenuItem(
                value: 'English',
                child: Text('English'),
              ),
              DropdownMenuItem(
                value: 'Polski',
                child: Text('Polski'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => language = value);
                saveSettings();
              }
            },
          ),

          SwitchListTile(
            title: const Text('Компактний режим'),
            secondary: const Icon(Icons.view_compact),
            value: compactMode,
            onChanged: (value) {
              setState(() => compactMode = value);
              saveSettings();
            },
          ),

          sectionTitle('Сповіщення', Icons.notifications_outlined),

          SwitchListTile(
            title: const Text('Push-сповіщення'),
            value: pushNotifications,
            onChanged: (value) {
              setState(() => pushNotifications = value);
              saveSettings();
            },
          ),

          SwitchListTile(
            title: const Text('Email-сповіщення'),
            value: emailNotifications,
            onChanged: (value) {
              setState(() => emailNotifications = value);
              saveSettings();
            },
          ),

          SwitchListTile(
            title: const Text('Звукові сповіщення'),
            value: soundNotifications,
            onChanged: (value) {
              setState(() => soundNotifications = value);
              saveSettings();
            },
          ),

          DropdownButtonFormField<String>(
            value: reminderFrequency,
            decoration: const InputDecoration(
              labelText: 'Частота нагадувань',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Щодня',
                child: Text('Щодня'),
              ),
              DropdownMenuItem(
                value: 'Щотижня',
                child: Text('Щотижня'),
              ),
              DropdownMenuItem(
                value: 'Щомісяця',
                child: Text('Щомісяця'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => reminderFrequency = value);
                saveSettings();
              }
            },
          ),

          sectionTitle('Улюблені категорії', Icons.favorite_outline),

          Wrap(
            spacing: 8,
            children: categories.map((category) {
              final selected =
                  selectedCategories.contains(category);

              return FilterChip(
                label: Text(category),
                selected: selected,
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      selectedCategories.add(category);
                    } else {
                      selectedCategories.remove(category);
                    }
                  });
                  saveSettings();
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 25),

          FilledButton.icon(
            onPressed: () {
              saveSettings();
              showMessage('Налаштування збережено!');
            },
            icon: const Icon(Icons.save),
            label: const Text('Зберегти налаштування'),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            onPressed: exportSettings,
            icon: const Icon(Icons.download),
            label: const Text('Експортувати JSON'),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            onPressed: resetSettings,
            icon: const Icon(Icons.restore),
            label: const Text('Скинути налаштування'),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }
}