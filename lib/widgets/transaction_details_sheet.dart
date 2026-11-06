import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/transaction.dart';
import '../models/network.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class TransactionDetailsSheet extends StatelessWidget {
  final TransactionModel transaction;
  final NetworkModel? network;

  const TransactionDetailsSheet({
    super.key,
    required this.transaction,
    this.network,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final brandColor = AppColors.networkColor(transaction.networkId);
    final statusColor = transaction.isCancelled
        ? AppColors.danger
        : (transaction.isDeposit ? AppColors.deposit : AppColors.withdrawal);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 46,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // En-tête Reçu
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: brandColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          network?.name ?? transaction.networkId.toUpperCase(),
                          style: TextStyle(
                            color: brandColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          transaction.isCancelled
                              ? 'Opération annulée'
                              : '${transaction.typeLabel} validé',
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppFormatters.fcfa(transaction.amount),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: transaction.isCancelled
                          ? AppColors.inkSubtle
                          : AppColors.ink,
                      decoration: transaction.isCancelled
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Commission boutique : +${AppFormatters.fcfa(transaction.commission)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cashVault,
                    ),
                  ),
                  if (transaction.isCancelled &&
                      transaction.cancelReason != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.dangerSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Motif d\'annulation : ${transaction.cancelReason}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Détails complets
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _buildRow(
                    'Client',
                    transaction.customerName.isNotEmpty
                        ? transaction.customerName
                        : 'Client de passage',
                  ),
                  _buildRow('Téléphone', transaction.customerPhone),
                  if (transaction.cnibNumber != null &&
                      transaction.cnibNumber!.isNotEmpty)
                    _buildRow('Pièce d\'identité (CNIB)', transaction.cnibNumber!),
                  _buildRow(
                    'Espèces en caisse',
                    '${transaction.cashImpact >= 0 ? "+" : ""}${AppFormatters.fcfa(transaction.cashImpact)}',
                  ),
                  _buildRow(
                    'Solde puce opérateur',
                    '${transaction.uvImpact >= 0 ? "+" : ""}${AppFormatters.fcfa(transaction.uvImpact)}',
                  ),
                  _buildRow(
                    'Date et heure',
                    DateFormat('dd/MM/yyyy à HH\'h\'mm').format(transaction.date),
                  ),
                  _buildRow(
                    'Référence',
                    transaction.reference ?? transaction.id,
                  ),
                  _buildRow(
                    'Servi par',
                    transaction.agentName,
                    isLast: true,
                  ),
                ],
              ),
            ),

            if (transaction.cnibImagePath != null &&
                transaction.cnibImagePath!.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text(
                'Justificatif CNIB joint',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.file(
                  File(transaction.cnibImagePath!),
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 90,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Center(
                      child: Text('Aperçu image indisponible sur ce support'),
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 18),

            // Actions rapides sur le reçu
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final receipt =
                          'Reçu ${provider.shopName}\n'
                          '${transaction.typeLabel} ${network?.name ?? ""}\n'
                          'Montant : ${AppFormatters.fcfa(transaction.amount)}\n'
                          'Client : ${transaction.displayCustomer} (${transaction.customerPhone})\n'
                          'Réf : ${transaction.reference ?? transaction.id}\n'
                          'Date : ${DateFormat("dd/MM/yyyy HH:mm").format(transaction.date)}';
                      Clipboard.setData(ClipboardData(text: receipt));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reçu copié dans le presse-papier ✓'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copier reçu'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                if (network != null && !transaction.isCancelled) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final ussd = network!.buildUssd(
                          isDeposit: transaction.isDeposit,
                          phone: transaction.customerPhone,
                          amount: transaction.amount,
                        );
                        final uri = Uri.parse(
                          'tel:${ussd.replaceAll('#', '%23')}',
                        );
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      icon: const Icon(Icons.dialpad_rounded, size: 18),
                      label: const Text('Relancer USSD'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            // Bouton Extourne / Annulation réservé à l'Administrateur
            if (provider.isAdmin && !transaction.isCancelled) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () => _confirmCancelDialog(context, provider),
                  icon: const Icon(
                    Icons.undo_rounded,
                    color: AppColors.danger,
                    size: 18,
                  ),
                  label: const Text(
                    'Extourner / Annuler cette opération (Admin)',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fermer'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.inkMuted, fontSize: 14.5),
          ),
          const SizedBox(width: 14),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14.5,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmCancelDialog(BuildContext context, AppProvider provider) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Extourner l\'opération ?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Les soldes Espèces Caisse et Flotte UV seront automatiquement rétablis à leur état avant l\'opération.',
              style: TextStyle(fontSize: 13, color: AppColors.inkMuted),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'Motif de l\'annulation',
                hintText: 'Ex: Erreur de saisie montant / échec USSD',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Garder valide'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              await provider.cancelTransaction(
                transactionId: transaction.id,
                reason: reasonCtrl.text,
              );
              if (!dialogCtx.mounted) return;
              Navigator.pop(dialogCtx);
              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Opération extournée et soldes restaurés ✓'),
                ),
              );
            },
            child: const Text('Confirmer l\'extourne'),
          ),
        ],
      ),
    );
  }
}
