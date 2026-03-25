import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_provider.dart';

class NetworksTab extends StatelessWidget {
  const NetworksTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final formatter = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Réseaux et Soldes', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appProvider.networks.length,
        itemBuilder: (context, index) {
          final n = appProvider.networks[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[200]!),
              boxShadow: [
                BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: _getColorForNetwork(n.id).withOpacity(0.2),
                  child: Text(n.initial, style: TextStyle(color: _getColorForNetwork(n.id), fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const Text('Solde électronique', style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
                Text(
                  appProvider.isBalanceVisible ? formatter.format(n.currentBalance) : '••••••',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Theme.of(context).colorScheme.primary),
                )
              ],
            ),
          );
        },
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
