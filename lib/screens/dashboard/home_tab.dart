import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/action_card.dart';
import '../../widgets/transaction_tile.dart';
import '../../widgets/new_transaction_sheet.dart';
import '../../widgets/transaction_details_sheet.dart';
import '../../providers/app_provider.dart';
import '../../models/network.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final formatter = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);

    if (appProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Afficher les 5 dernières transactions
    final recentTransactions = appProvider.transactions.take(5).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour, ${appProvider.currentUser?.name ?? 'Utilisateur'} 👋',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Gérez votre boutique aujourd\'hui',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              CircleAvatar(
                radius: 20,
                backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                child: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
              )
            ],
          ),
          const SizedBox(height: 24),
          const BalanceCard(),
          const SizedBox(height: 24),
          Text(
            'Actions Rapides',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ActionCard(
                title: 'Nouveau', 
                icon: Icons.add_circle, 
                color: Theme.of(context).colorScheme.primary,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const NewTransactionSheet(),
                  );
                },
              ),
              ActionCard(
                title: 'Rapports', 
                icon: Icons.analytics, 
                color: Colors.orange,
                onTap: () {},
              ),
              ActionCard(
                title: 'Sync Cloud', 
                icon: Icons.cloud_sync, 
                color: Colors.green,
                onTap: () {}, // Plus tard pour Firebase
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Transactions Récentes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('Voir tout'),
              )
            ],
          ),
          const SizedBox(height: 8),
          recentTransactions.isEmpty 
          ? const Center(child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Aucune transaction pour le moment.'),
          ))
          : Column(
            children: recentTransactions.map((tx) {
              // Trouver le bon réseau pour l'initiale
              NetworkModel? network;
              try {
                network = appProvider.networks.firstWhere((n) => n.id == tx.networkId);
              } catch (_) {}

              return TransactionTile(
                title: "${tx.isCredit ? 'Dépôt' : 'Retrait'} ${network?.name ?? 'Inconnu'}",
                subtitle: "${DateFormat('dd/MM/yyyy HH:mm').format(tx.date)} • Tel: ${tx.customerPhone}",
                amount: "${tx.isCredit ? '+' : '-'}${formatter.format(tx.amount)}",
                isCredit: tx.isCredit,
                networkColor: _getColorForNetwork(tx.networkId),
                networkInitial: network?.initial ?? '?',
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => TransactionDetailsSheet(transaction: tx, network: network),
                  );
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _getColorForNetwork(String id) {
    if (id == 'orange') return Colors.deepOrange;
    if (id == 'moov') return Colors.blue[800]!;
    if (id == 'telecel') return Colors.yellow[700]!;
    return Colors.grey;
  }
}
