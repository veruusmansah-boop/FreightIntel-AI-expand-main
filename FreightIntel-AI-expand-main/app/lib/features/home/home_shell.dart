import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../dashboard/dashboard_screen.dart';
import '../combined/combined_screen.dart';
import '../insight/insight_screen.dart';

class HomeShell extends StatefulWidget {
  final int initialIndex;
  const HomeShell({super.key, this.initialIndex = 0});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index = widget.initialIndex;
  late final List<int> _allowedIndices;

  static const List<Widget> _screens = [
    DashboardScreen(),
    CombinedScreen(), // Gabungan Shipments & Finance
    InsightScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _setupAllowedIndices();
  }

  void _setupAllowedIndices() {
    final role = ApiClient.instance.currentUser?['role'] as String? ?? 'Staff';

    final allowed = <int>[0, 1, 2]; // Semua role bisa akses Dashboard, Combined, Insight

    _allowedIndices = allowed;

    if (!_allowedIndices.contains(widget.initialIndex)) {
      _index = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: AppBottomNav(
        index: _index,
        allowedIndices: _allowedIndices,
        onSelect: (v) {
          if (_allowedIndices.contains(v)) {
            setState(() => _index = v);
          }
        },
      ),
    );
  }
}