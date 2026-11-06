import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/new_transaction_sheet.dart';
import '../networks/networks_tab.dart';
import '../profile/profile_tab.dart';
import '../transactions/transactions_tab.dart';
import 'home_tab.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const List<Widget> _pages = <Widget>[
    HomeTab(),
    TransactionsTab(),
    NetworksTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final currentIdx = provider.dashboardTabIndex.clamp(0, _pages.length - 1);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _pages[currentIdx],
      ),
      floatingActionButton: currentIdx == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const NewTransactionSheet(),
                );
              },
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Opération',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: currentIdx,
          onDestinationSelected: provider.setDashboardTab,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primary.withValues(alpha: 0.12),
          height: 68,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon:
                  Icon(Icons.storefront_rounded, color: AppColors.primary),
              label: 'Guichet',
            ),
            const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon:
                  Icon(Icons.receipt_long_rounded, color: AppColors.primary),
              label: 'Registre',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: provider.lowBalanceNetworks.isNotEmpty,
                child: const Icon(Icons.sim_card_outlined),
              ),
              selectedIcon:
                  const Icon(Icons.sim_card_rounded, color: AppColors.primary),
              label: 'Réseaux',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon:
                  Icon(Icons.person_rounded, color: AppColors.primary),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
