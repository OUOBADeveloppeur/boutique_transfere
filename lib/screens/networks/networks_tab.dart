import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/transaction.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/new_transaction_sheet.dart';

class NetworksTab extends StatelessWidget {
  const NetworksTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final visible = appProvider.isBalanceVisible;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Ma Caisse & Mes Puces'),
        actions: [
          IconButton(
            onPressed: appProvider.toggleBalanceVisibility,
            icon: Icon(
              visible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 40),
        children: [
          // Carte Caisse Espèces aérée
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cashVaultSoft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.payments_outlined,
                    color: AppColors.cashVault,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Espèces dans le tiroir-caisse',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        visible
                            ? AppFormatters.fcfa(appProvider.cashBalance)
                            : '•••••• FCFA',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          const Text(
            'Vos trois puces marchandes',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Disponibilité actuelle pour servir vos clients en toute sérénité',
            style: TextStyle(fontSize: 14.5, color: AppColors.inkMuted),
          ),
          const SizedBox(height: 18),

          ...appProvider.networks.map((n) {
            final brand = AppColors.networkColor(n.id);
            final softBrand = AppColors.networkSoftColor(n.id);
            final todayNetTxs = appProvider.todayTransactions
                .where((t) => t.networkId == n.id)
                .toList();
            final depToday = todayNetTxs
                .where((t) => t.isDeposit)
                .fold(0.0, (s, t) => s + t.amount);
            final witToday = todayNetTxs
                .where((t) => t.isWithdrawal)
                .fold(0.0, (s, t) => s + t.amount);

            return Container(
              margin: const EdgeInsets.only(bottom: 22),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: softBrand,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Text(
                                n.initial,
                                style: TextStyle(
                                  color: brand,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                n.name,
                                style: const TextStyle(
                                  color: AppColors.ink,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppColors.networkTagline(n.id),
                                style: const TextStyle(
                                  color: AppColors.inkMuted,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: !n.isActive
                              ? AppColors.dangerSoft
                              : (n.isLowBalance
                                  ? AppColors.withdrawalSoft
                                  : AppColors.cashVaultSoft),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          !n.isActive
                              ? 'En pause'
                              : (n.isLowBalance ? 'À recharger' : 'Disponible'),
                          style: TextStyle(
                            color: !n.isActive
                                ? AppColors.danger
                                : (n.isLowBalance
                                    ? AppColors.withdrawal
                                    : AppColors.cashVault),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  const Text(
                    'Solde disponible sur la puce',
                    style: TextStyle(color: AppColors.inkMuted, fontSize: 14.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    visible
                        ? AppFormatters.fcfa(n.currentBalance)
                        : '•••••• FCFA',
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: n.healthRatio,
                      minHeight: 8,
                      backgroundColor: AppColors.surfaceWarm,
                      valueColor: AlwaysStoppedAnimation<Color>(brand),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Dépôts : ${AppFormatters.compactFcfa(depToday)}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deposit,
                          ),
                        ),
                        Text(
                          'Retraits : ${AppFormatters.compactFcfa(witToday)}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.withdrawal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: n.isActive
                              ? () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => NewTransactionSheet(
                                      initialType: TransactionType.deposit,
                                      initialNetworkId: n.id,
                                    ),
                                  );
                                }
                              : null,
                          icon: const Icon(Icons.south_west_rounded, size: 18),
                          label: const Text(
                            'Faire un dépôt',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: brand,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(
                              color: brand.withValues(alpha: 0.35),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: n.isActive
                              ? () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => NewTransactionSheet(
                                      initialType: TransactionType.withdrawal,
                                      initialNetworkId: n.id,
                                    ),
                                  );
                                }
                              : null,
                          icon: const Icon(Icons.north_east_rounded, size: 18),
                          label: const Text(
                            'Faire un retrait',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: brand,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(
                              color: brand.withValues(alpha: 0.35),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
