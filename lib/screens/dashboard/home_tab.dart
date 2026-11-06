import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/transaction.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/action_card.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/new_transaction_sheet.dart';
import '../../widgets/transaction_details_sheet.dart';
import '../../widgets/transaction_tile.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    if (appProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final recentTransactions = appProvider.transactions.take(6).toList();
    final lowNetworks = appProvider.lowBalanceNetworks;
    final firstName =
        (appProvider.currentUser?.name ?? 'Gérant').split(' ').first;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête chaleureux personnalisé
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppFormatters.greeting()}, $firstName ☀️',
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppFormatters.friendlyDayMood(
                        appProvider.todayTransactions.length,
                      ),
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => appProvider.setDashboardTab(3),
                borderRadius: BorderRadius.circular(24),
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  child: Text(
                    appProvider.currentUser?.initials ?? 'G',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),

          // Alerte douce si une flotte UV est basse
          if (lowNetworks.isNotEmpty) ...[
            GestureDetector(
              onTap: () => appProvider.setDashboardTab(2),
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: AppColors.withdrawalSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.withdrawal.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.tips_and_updates_outlined,
                      color: AppColors.withdrawal,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Flotte ${lowNetworks.map((n) => n.shortName).join(", ")} basse — prévenez la supervision pour recharge.',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF92400E),
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Carte Trésorerie (Cash + UV + Orange/Moov/Telecel)
          const BalanceCard(),
          const SizedBox(height: 32),

          // Deux boutons principaux métier ultra-intuitifs
          const Text(
            'Accueillir un client',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: PrimaryOperationButton(
                  title: 'Dépôt client',
                  helperText: 'Il remet des espèces, vous envoyez le solde',
                  icon: Icons.south_west_rounded,
                  color: AppColors.deposit,
                  softColor: AppColors.depositSoft,
                  onTap: () => _openTransactionSheet(
                    context,
                    TransactionType.deposit,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: PrimaryOperationButton(
                  title: 'Retrait client',
                  helperText: 'Il envoie le solde, vous remettez les espèces',
                  icon: Icons.north_east_rounded,
                  color: AppColors.withdrawal,
                  softColor: AppColors.withdrawalSoft,
                  onTap: () => _openTransactionSheet(
                    context,
                    TransactionType.withdrawal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Raccourcis du quotidien agent
          Row(
            children: [
              Expanded(
                child: ActionCard(
                  title: 'Pointage',
                  subtitle: 'Fin de journée',
                  icon: Icons.fact_check_outlined,
                  color: AppColors.orangeBrand,
                  onTap: () => _showCashCheckSheet(context, appProvider),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ActionCard(
                  title: 'Bilan du jour',
                  subtitle: '${appProvider.todayTransactions.length} client(s)',
                  icon: Icons.summarize_outlined,
                  color: AppColors.cashVault,
                  onTap: () => _showQuickSummarySheet(context, appProvider),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ActionCard(
                  title: 'Synchroniser',
                  subtitle: appProvider.lastSyncAt != null ? 'À jour ✓' : 'Vers le Web',
                  icon: Icons.cloud_sync_outlined,
                  color: AppColors.primaryBright,
                  onTap: () => _triggerWebSync(context, appProvider),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Dernières opérations
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Derniers clients servis',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              TextButton(
                onPressed: () => appProvider.setDashboardTab(1),
                child: const Text(
                  'Tout ouvrir',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (recentTransactions.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.waving_hand_outlined,
                    size: 36,
                    color: AppColors.inkSubtle,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Aucune opération enregistrée pour l\'instant.',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Appuyez sur "Dépôt Client" ou "Retrait Client" dès votre premier client.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: AppColors.inkMuted),
                  ),
                ],
              ),
            )
          else
            Column(
              children: recentTransactions.map((tx) {
                final network = appProvider.getNetworkById(tx.networkId);
                return TransactionTile(
                  title: tx.displayCustomer,
                  subtitle:
                      '${network?.name ?? ""} • ${AppFormatters.humanDate(tx.date)}',
                  amount: AppFormatters.fcfa(tx.amount),
                  isCredit: tx.isDeposit,
                  networkColor: AppColors.networkColor(tx.networkId),
                  networkInitial: network?.initial ?? '?',
                  hasKyc: tx.hasKyc,
                  isCancelled: tx.isCancelled,
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => TransactionDetailsSheet(
                        transaction: tx,
                        network: network,
                      ),
                    );
                  },
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  void _openTransactionSheet(BuildContext context, TransactionType type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NewTransactionSheet(initialType: type),
    );
  }

  Future<void> _triggerWebSync(
    BuildContext context,
    AppProvider provider,
  ) async {
    try {
      final msg = await provider.syncWithWebAdmin();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.cashVault, content: Text(msg)),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Serveur Admin Web non joint (${provider.adminServerUrl}). Mode local actif.',
          ),
          action: SnackBarAction(
            label: 'Configurer',
            textColor: const Color(0xFFFBBF24),
            onPressed: () => provider.setDashboardTab(3),
          ),
        ),
      );
    }
  }

  void _showCashCheckSheet(BuildContext context, AppProvider provider) {
    final countedCtrl = TextEditingController(
      text: provider.cashBalance.round().toString(),
    );
    final notesCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final counted = double.tryParse(countedCtrl.text.trim()) ?? 0.0;
          final diff = counted - provider.cashBalance;
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pointage Caisse de Fin de Service',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Espèces attendues en caisse : ${AppFormatters.fcfa(provider.cashBalance)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: countedCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setModalState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Billets comptés dans le tiroir (FCFA)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: diff.abs() < 1
                          ? AppColors.cashVaultSoft
                          : AppColors.withdrawalSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      diff.abs() < 1
                          ? '✓ Votre caisse est parfaitement juste !'
                          : 'Écart constaté : ${diff > 0 ? "+" : ""}${AppFormatters.fcfa(diff)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Note pour l\'administration (optionnel)',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        await provider.recordCashClosure(
                          countedCash: counted,
                          notes: notesCtrl.text,
                        );
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Pointage enregistré avec succès ✓'),
                          ),
                        );
                      },
                      child: const Text('Valider mon pointage'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showQuickSummarySheet(BuildContext context, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Résumé de ma Journée',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _buildRow(
                    'Clients servis aujourd\'hui',
                    '${provider.todayTransactions.length}',
                  ),
                  const SizedBox(height: 10),
                  _buildRow(
                    'Total Dépôts (+Cash)',
                    AppFormatters.fcfa(provider.totalDepositsToday),
                  ),
                  const SizedBox(height: 10),
                  _buildRow(
                    'Total Retraits (-Cash)',
                    AppFormatters.fcfa(provider.totalWithdrawalsToday),
                  ),
                  const Divider(height: 22),
                  _buildRow(
                    'Commissions générées',
                    '+${AppFormatters.fcfa(provider.commissionsToday)}',
                    highlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(
                      text: provider.generateHumanReadableReport(),
                    ),
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Bilan du jour copié ! Prêt à envoyer au superviseur ✓',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copier le rapport WhatsApp'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.inkMuted, fontSize: 13.5),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14.5,
            color: highlight ? AppColors.cashVault : AppColors.ink,
          ),
        ),
      ],
    );
  }
}
