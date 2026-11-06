import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/transaction_details_sheet.dart';
import '../../widgets/transaction_tile.dart';

class TransactionsTab extends StatefulWidget {
  const TransactionsTab({super.key});

  @override
  State<TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends State<TransactionsTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedNetwork = 'all'; // 'all', 'orange', 'moov', 'telecel'
  String _selectedType = 'all'; // 'all', 'deposit', 'withdrawal'
  String _selectedPeriod = 'all'; // 'today', 'week', 'all'

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final now = DateTime.now();

    final filtered = appProvider.transactions.where((tx) {
      if (_selectedNetwork != 'all' && tx.networkId != _selectedNetwork) {
        return false;
      }
      if (_selectedType == 'deposit' && !tx.isDeposit) return false;
      if (_selectedType == 'withdrawal' && !tx.isWithdrawal) return false;

      if (_selectedPeriod == 'today') {
        final sameDay = tx.date.year == now.year &&
            tx.date.month == now.month &&
            tx.date.day == now.day;
        if (!sameDay) return false;
      } else if (_selectedPeriod == 'week') {
        if (tx.date.isBefore(now.subtract(const Duration(days: 7)))) {
          return false;
        }
      }

      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase().trim();
        final matchPhone = tx.customerPhone.toLowerCase().contains(q);
        final matchName = tx.customerName.toLowerCase().contains(q);
        final matchRef = (tx.reference ?? '').toLowerCase().contains(q);
        final matchCnib = (tx.cnibNumber ?? '').toLowerCase().contains(q);
        final matchAmt = tx.amount.round().toString().contains(q);
        if (!(matchPhone || matchName || matchRef || matchCnib || matchAmt)) {
          return false;
        }
      }
      return true;
    }).toList();

    final activeFiltered = filtered.where((t) => t.isActive);
    final sumDep = activeFiltered
        .where((t) => t.isDeposit)
        .fold(0.0, (s, t) => s + t.amount);
    final sumWit = activeFiltered
        .where((t) => t.isWithdrawal)
        .fold(0.0, (s, t) => s + t.amount);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cahier des opérations'),
      ),
      body: Column(
        children: [
          // Barre de recherche multi-critères
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un client, numéro, CNIB ou montant...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),

          // Filtres rapides par réseau & type
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
            child: Row(
              children: [
                _buildChip(
                  label: 'Tous les opérateurs',
                  active: _selectedNetwork == 'all',
                  color: AppColors.primary,
                  onTap: () => setState(() => _selectedNetwork = 'all'),
                ),
                const SizedBox(width: 8),
                _buildChip(
                  label: 'Orange',
                  active: _selectedNetwork == 'orange',
                  color: AppColors.orangeBrand,
                  onTap: () => setState(() => _selectedNetwork = 'orange'),
                ),
                const SizedBox(width: 8),
                _buildChip(
                  label: 'Moov',
                  active: _selectedNetwork == 'moov',
                  color: AppColors.moovBrand,
                  onTap: () => setState(() => _selectedNetwork = 'moov'),
                ),
                const SizedBox(width: 8),
                _buildChip(
                  label: 'Telecel',
                  active: _selectedNetwork == 'telecel',
                  color: AppColors.telecelBrand,
                  onTap: () => setState(() => _selectedNetwork = 'telecel'),
                ),
                const SizedBox(width: 12),
                _buildChip(
                  label: 'Dépôts',
                  active: _selectedType == 'deposit',
                  color: AppColors.deposit,
                  onTap: () => setState(
                    () => _selectedType =
                        _selectedType == 'deposit' ? 'all' : 'deposit',
                  ),
                ),
                const SizedBox(width: 8),
                _buildChip(
                  label: 'Retraits',
                  active: _selectedType == 'withdrawal',
                  color: AppColors.withdrawal,
                  onTap: () => setState(
                    () => _selectedType =
                        _selectedType == 'withdrawal' ? 'all' : 'withdrawal',
                  ),
                ),
                const SizedBox(width: 8),
                _buildChip(
                  label: "Aujourd'hui",
                  active: _selectedPeriod == 'today',
                  color: AppColors.adminAccent,
                  onTap: () => setState(
                    () => _selectedPeriod =
                        _selectedPeriod == 'today' ? 'all' : 'today',
                  ),
                ),
              ],
            ),
          ),

          // Bandeau récapitulatif dynamique
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${filtered.length} opération${filtered.length > 1 ? "s" : ""}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    'Dépôts : ${AppFormatters.compactFcfa(sumDep)}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deposit,
                    ),
                  ),
                  Text(
                    'Retraits : ${AppFormatters.compactFcfa(sumWit)}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.withdrawal,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'Aucune opération ne correspond à votre recherche.',
                      style: TextStyle(fontSize: 15, color: AppColors.inkMuted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 30),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final tx = filtered[index];
                      final network = appProvider.getNetworkById(tx.networkId);

                      return TransactionTile(
                        title:
                            '${tx.typeLabel} ${network?.shortName ?? ""} • ${tx.displayCustomer}',
                        subtitle:
                            '${AppFormatters.humanDate(tx.date)} • ${tx.customerPhone}',
                        amount: AppFormatters.fcfa(tx.amount),
                        isCredit: tx.isDeposit,
                        networkColor: AppColors.networkColor(tx.networkId),
                        networkInitial: network?.initial ?? '?',
                        hasKyc: tx.hasKyc,
                        isCancelled: tx.isCancelled,
                        badgeText: tx.reference,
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
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool active,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          color: active ? color : AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: active ? color : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
