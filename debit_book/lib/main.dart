import 'package:flutter/material.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'utils/permission_helper.dart';
import 'screens/loan_list_screen.dart';
import 'screens/stats_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dbService = DatabaseService();
  final notifService = NotificationService();
  final permissionHelper = PermissionHelper();

  // Initialize notifications, but DO NOT block startup on permission — the app
  // must reach the loan list even if reminders are denied (FR-008). The
  // permission request happens contextually on first loan creation.
  await notifService.init();

  runApp(DebitBookApp(
    databaseService: dbService,
    notificationService: notifService,
    permissionHelper: permissionHelper,
  ));
}

class DebitBookApp extends StatelessWidget {
  final DatabaseService databaseService;
  final NotificationService notificationService;
  final PermissionHelper permissionHelper;

  const DebitBookApp({
    super.key,
    required this.databaseService,
    required this.notificationService,
    required this.permissionHelper,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Debit Book',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(
        databaseService: databaseService,
        notificationService: notificationService,
        permissionHelper: permissionHelper,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final DatabaseService databaseService;
  final NotificationService notificationService;
  final PermissionHelper permissionHelper;

  const HomeScreen({
    super.key,
    required this.databaseService,
    required this.notificationService,
    required this.permissionHelper,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final _statsKey = GlobalKey<StatsScreenState>();

  @override
  Widget build(BuildContext context) {
    final screens = [
      LoanListScreen(
        databaseService: widget.databaseService,
        notificationService: widget.notificationService,
        permissionHelper: widget.permissionHelper,
      ),
      StatsScreen(
        key: _statsKey,
        databaseService: widget.databaseService,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
          // Refresh stats every time the Stats tab is opened so newly added,
          // edited, returned, or deleted loans are reflected immediately.
          if (index == 1) {
            _statsKey.currentState?.reload();
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list), label: 'Loans'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Stats'),
        ],
      ),
    );
  }
}
