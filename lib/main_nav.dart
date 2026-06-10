import 'package:flutter/material.dart';
import 'scan_page.dart';
import 'history_page.dart';
import 'profile_page.dart';
 
class MainNav extends StatefulWidget {
  const MainNav({super.key});
  @override
  State<MainNav> createState() => _MainNavState();
}
 
class _MainNavState extends State<MainNav> {
  int _idx = 0;
 
  final List<Widget> _pages = const [
    ScanPage(useCamera: false),
    HistoryPage(),
    ProfilePage(),
  ];
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _idx, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFB7F5DC),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon: Icon(Icons.qr_code_scanner, color: Color(0xFF00A86B)),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history, color: Color(0xFF00A86B)),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: Color(0xFF00A86B)),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
 