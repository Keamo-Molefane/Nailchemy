import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pages/add_appointment_page.dart';
import 'pages/calendar_page.dart';
import 'pages/history_page.dart';
import 'pages/home_page.dart';
import 'pages/supply_list_page.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://dzyyysefgrhwnauslxvi.supabase.co',
    publishableKey: 'sb_publishable_XoFFOPiuf3TqbbOimgFurQ_JZXZKkZa',
  );

  await NotificationService.instance.init();

  runApp(const NailchemyApp());
}

class NailchemyApp extends StatelessWidget {
  const NailchemyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nailchemy',
      theme: AppTheme.lightTheme,
      home: const NailchemyRoot(),
    );
  }
}

class NailchemyRoot extends StatefulWidget {
  const NailchemyRoot({super.key});

  @override
  State<NailchemyRoot> createState() => _NailchemyRootState();
}

class _NailchemyRootState extends State<NailchemyRoot> {
  int _index = 0;

  final _homeKey = GlobalKey<HomePageState>();
  final _calendarKey = GlobalKey<CalendarPageState>();
  final _historyKey = GlobalKey<HistoryPageState>();

  static const _titles = ['Calendar', 'History', 'Restock List'];

  @override
  void initState() {
    super.initState();
    final check = NotificationService.instance.checkAppointmentId;
    check.addListener(_openCheckedAppointment);
    // The app may have been launched by tapping the prompt.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openCheckedAppointment());
  }

  @override
  void dispose() {
    NotificationService.instance.checkAppointmentId
        .removeListener(_openCheckedAppointment);
    super.dispose();
  }

  /// "Was this appointment completed?" was tapped: show it on Home.
  void _openCheckedAppointment() {
    final check = NotificationService.instance.checkAppointmentId;
    final id = check.value;
    if (id == null) return;
    check.value = null;
    setState(() => _index = 0);
    _homeKey.currentState?.openAppointment(id);
  }

  Future<void> _refreshAll() async {
    await Future.wait([
      _homeKey.currentState?.refresh() ?? Future.value(),
      _calendarKey.currentState?.refresh() ?? Future.value(),
      _historyKey.currentState?.refresh() ?? Future.value(),
    ]);
  }

  Future<void> _addAppointment() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddAppointmentPage()),
    );
    if (saved == true) {
      await _refreshAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(key: _homeKey, onDataChanged: _refreshAll),
      CalendarPage(key: _calendarKey, onDataChanged: _refreshAll),
      HistoryPage(key: _historyKey),
      const SupplyListPage(),
    ];

    return Scaffold(
      appBar: _index == 0 ? null : AppBar(title: Text(_titles[_index - 1])),
      body: SafeArea(
        child: IndexedStack(index: _index, children: pages),
      ),
      floatingActionButton: _index == 3
          ? null
          : FloatingActionButton.extended(
              onPressed: _addAppointment,
              icon: const Icon(Icons.add),
              label: const Text('Add appointment'),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Stock',
          ),
        ],
      ),
    );
  }
}
