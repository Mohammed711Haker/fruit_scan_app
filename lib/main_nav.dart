import 'package:flutter/material.dart';
import 'scan_page.dart';
import 'history_page.dart';
import 'stats_page.dart';
import 'profile_page.dart';

class MainNav extends StatefulWidget {
  const MainNav({super.key});
  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _idx = 0;
  final _historyKey = GlobalKey<State>();
  final _statsKey   = GlobalKey<State>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _idx,
        children: [
          const ScanPage(useCamera: false),
          HistoryPage(key: _historyKey),
          StatsPage(key: _statsKey),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) {
          setState(() => _idx = i);
          // Auto-refresh riwayat & statistik saat tab dipilih
          if (i == 1) {
            final s = _historyKey.currentState;
            if (s != null && s.mounted) (s as dynamic)._load();
          }
          if (i == 2) {
            final s = _statsKey.currentState;
            if (s != null && s.mounted) (s as dynamic)._load();
          }
        },
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFB7F5DC),
        elevation: 8,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon: Icon(Icons.qr_code_scanner,
                color: Color(0xFF00A86B)),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history,
                color: Color(0xFF00A86B)),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart,
                color: Color(0xFF00A86B)),
            label: 'Statistik',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person,
                color: Color(0xFF00A86B)),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}