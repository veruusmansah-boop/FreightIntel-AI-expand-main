 import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../shipments/shipments_screen.dart';
import '../finance/finance_screen.dart';
import '../reports/report_screen.dart';

class CombinedScreen extends StatelessWidget {
  const CombinedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = ApiClient.instance.currentUser?['role'] as String? ?? 'Staff';
    final isFinance = role == 'Finance' || role == 'Owner' || role == 'Super Admin';

    return DefaultTabController(
      length: isFinance ? 3 : 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Operasional & Keuangan'),
          bottom: TabBar(
            tabs: [
              const Tab(text: 'Shipments'),
              if (isFinance) const Tab(text: 'Finance'),
              if (isFinance) const Tab(text: 'Laporan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const ShipmentsScreen(),
            if (isFinance) const FinanceScreen(),
            if (isFinance) const ReportScreen(),
          ],
        ),
      ),
    );
  }
}