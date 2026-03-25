import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_provider.dart';
import '../../models/network.dart';
import '../../widgets/transaction_tile.dart';
import '../../widgets/transaction_details_sheet.dart';

class TransactionsTab extends StatefulWidget {
  const TransactionsTab({super.key});

  @override
  State<TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends State<TransactionsTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final formatter = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);

    // Filtrer les transactions
    final filteredTransactions = appProvider.transactions.where((tx) {
      if (_searchQuery.isEmpty) return true;
      final queryLower = _searchQuery.toLowerCase();
      // Permet de filtrer par numéro, montant ou type (dépôt/retrait)
      final phoneMatch = tx.customerPhone.toLowerCase().contains(queryLower);
      final amountMatch = tx.amount.toString().contains(queryLower);
      final typeMatch = (tx.isCredit ? 'dépôt depot' : 'retrait').contains(queryLower);
      return phoneMatch || amountMatch || typeMatch;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Historique Complet', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher par numéro, montant...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: _searchQuery.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          
          Expanded(
            child: filteredTransactions.isEmpty
                ? Center(
                    child: Text(
                      _searchQuery.isEmpty 
                        ? "Aucune transaction enregistrée."
                        : "Aucun résultat trouvé pour '$_searchQuery'",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final tx = filteredTransactions[index];
                      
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
                    },
                  ),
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
