import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_provider.dart';
import '../models/transaction.dart';
import '../models/network.dart';
import '../theme/app_theme.dart';

class NewTransactionSheet extends StatefulWidget {
  final TransactionType initialType;
  final String? initialNetworkId;

  const NewTransactionSheet({
    super.key,
    this.initialType = TransactionType.deposit,
    this.initialNetworkId,
  });

  @override
  State<NewTransactionSheet> createState() => _NewTransactionSheetState();
}

class _NewTransactionSheetState extends State<NewTransactionSheet> {
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _cnibNumberController = TextEditingController();
  final _referenceController = TextEditingController();

  late TransactionType _selectedType;
  String? _selectedNetworkId;
  String? _cnibImagePath;
  bool _launchUssdAfterSave = true;
  bool _recognizedReturningClient = false;
  bool _autoDetectedNetwork = false;
  bool _showExtraDetails = false;

  final ImagePicker _picker = ImagePicker();
  static const List<int> _quickAmounts = [
    1000,
    2000,
    5000,
    10000,
    25000,
    50000,
    100000,
  ];

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
    _selectedNetworkId = widget.initialNetworkId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = Provider.of<AppProvider>(context, listen: false);
      setState(() {
        _launchUssdAfterSave = provider.autoLaunchUssd;
        if (_selectedNetworkId == null && provider.networks.isNotEmpty) {
          final firstActive = provider.networks.firstWhere(
            (n) => n.isActive,
            orElse: () => provider.networks.first,
          );
          _selectedNetworkId = firstActive.id;
        }
      });
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    _amountController.dispose();
    _cnibNumberController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _onPhoneChanged(String value) {
    final provider = Provider.of<AppProvider>(context, listen: false);

    // 1. Auto-détection intelligente du réseau (Orange / Moov / Telecel)
    final detected = AppColors.detectNetworkFromPhone(value);
    if (detected != null) {
      final net = provider.getNetworkById(detected);
      if (net != null && net.isActive && _selectedNetworkId != detected) {
        setState(() {
          _selectedNetworkId = detected;
          _autoDetectedNetwork = true;
        });
      }
    }

    // 2. Reconnaissance client fidèle
    final previous = provider.findLastTransactionByPhone(value);
    if (previous != null) {
      setState(() {
        _recognizedReturningClient = true;
        if (_nameController.text.trim().isEmpty &&
            previous.customerName.isNotEmpty) {
          _nameController.text = previous.customerName;
        }
        if (_cnibNumberController.text.trim().isEmpty &&
            previous.cnibNumber != null) {
          _cnibNumberController.text = previous.cnibNumber!;
        }
      });
    } else if (_recognizedReturningClient) {
      setState(() {
        _recognizedReturningClient = false;
      });
    }
  }

  Future<void> _pickCnibImage(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (photo != null && mounted) {
        setState(() {
          _cnibImagePath = photo.path;
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appareil photo ou galerie indisponible sur cet appareil.'),
        ),
      );
    }
  }

  Future<void> _submit() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final rawAmount =
        _amountController.text.replaceAll(RegExp(r'[^0-9.]'), '');
    final amount = double.tryParse(rawAmount);

    if (_phoneController.text.trim().isEmpty ||
        amount == null ||
        amount <= 0 ||
        _selectedNetworkId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Renseignez le numéro client, le réseau et un montant valide.'),
        ),
      );
      return;
    }

    try {
      final savedTx = await provider.addTransaction(
        type: _selectedType,
        amount: amount,
        networkId: _selectedNetworkId!,
        customerPhone: _phoneController.text.trim(),
        customerName: _nameController.text.trim(),
        cnibNumber: _cnibNumberController.text.trim(),
        cnibImagePath: _cnibImagePath,
        customReference: _referenceController.text.trim(),
      );

      if (!mounted) return;
      final network = provider.getNetworkById(_selectedNetworkId!);
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.cashVault,
          content: Text(
            '${savedTx.typeLabel} ${network?.shortName ?? ""} de ${AppFormatters.fcfa(amount)} enregistré ✓',
          ),
        ),
      );

      if (_launchUssdAfterSave && network != null) {
        final ussd = network.buildUssd(
          isDeposit: _selectedType == TransactionType.deposit,
          phone: _phoneController.text.trim(),
          amount: amount,
        );
        final encodedUssd = ussd.replaceAll('#', '%23');
        final Uri uri = Uri.parse('tel:$encodedUssd');
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(e.toString().replaceAll('Exception: ', '')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final networks = provider.networks;
    final selectedNet = _selectedNetworkId != null
        ? provider.getNetworkById(_selectedNetworkId!)
        : null;
    final parsedAmount = double.tryParse(
          _amountController.text.replaceAll(RegExp(r'[^0-9.]'), ''),
        ) ??
        0.0;
    final needsKycWarning = parsedAmount >= provider.cnibRequiredThreshold &&
        _cnibNumberController.text.trim().isEmpty &&
        _cnibImagePath == null;

    final isDeposit = _selectedType == TransactionType.deposit;
    final afterCash = isDeposit
        ? provider.cashBalance + parsedAmount
        : provider.cashBalance - parsedAmount;
    final afterUv = selectedNet == null
        ? 0.0
        : (isDeposit
            ? selectedNet.currentBalance - parsedAmount
            : selectedNet.currentBalance + parsedAmount);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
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

              // Titre & Sous-titre humain
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nouvelle opération client',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Enregistrez un dépôt ou un retrait en toute simplicité',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // 1. Choix Dépôt / Retrait avec sens des flux expliqué humainement
              Row(
                children: [
                  Expanded(
                    child: _buildTypeCard(
                      title: 'Dépôt client',
                      flowHint: 'Entrée espèces • Sortie puce',
                      icon: Icons.south_west_rounded,
                      color: AppColors.deposit,
                      softColor: AppColors.depositSoft,
                      selected: isDeposit,
                      onTap: () =>
                          setState(() => _selectedType = TransactionType.deposit),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildTypeCard(
                      title: 'Retrait client',
                      flowHint: 'Sortie espèces • Entrée puce',
                      icon: Icons.north_east_rounded,
                      color: AppColors.withdrawal,
                      softColor: AppColors.withdrawalSoft,
                      selected: !isDeposit,
                      onTap: () => setState(
                        () => _selectedType = TransactionType.withdrawal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 2. Sélection visuelle des opérateurs : Orange, Moov, Telecel
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Opérateur télécom',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.ink,
                    ),
                  ),
                  if (_autoDetectedNetwork && selectedNet != null)
                    Text(
                      '✨ ${selectedNet.shortName} reconnu automatiquement',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.networkColor(selectedNet.id),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: networks.map((net) {
                  final selected = _selectedNetworkId == net.id;
                  final brand = AppColors.networkColor(net.id);
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: net.id != networks.last.id ? 10 : 0,
                      ),
                      child: GestureDetector(
                        onTap: net.isActive
                            ? () => setState(() {
                                  _selectedNetworkId = net.id;
                                  _autoDetectedNetwork = false;
                                })
                            : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 10,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.networkSoftColor(net.id)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected ? brand : AppColors.border,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Opacity(
                            opacity: net.isActive ? 1.0 : 0.45,
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 19,
                                  backgroundColor:
                                      brand.withValues(alpha: 0.14),
                                  child: Text(
                                    net.initial,
                                    style: TextStyle(
                                      color: brand,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 9),
                                Text(
                                  net.shortName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    color: selected ? brand : AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  net.isActive
                                      ? AppFormatters.compactFcfa(
                                          net.currentBalance,
                                        )
                                      : 'Suspendu',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: net.isLowBalance
                                        ? AppColors.danger
                                        : AppColors.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // 3. Numéro client + reconnaissance client fidèle
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                onChanged: _onPhoneChanged,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Numéro de téléphone du client',
                  hintText: 'Ex : 76 45 12 89',
                  prefixIcon: const Icon(Icons.phone_iphone_rounded),
                  suffixIcon: _recognizedReturningClient
                      ? const Tooltip(
                          message: 'Client habitué reconnu',
                          child: Icon(
                            Icons.verified_user_rounded,
                            color: AppColors.deposit,
                          ),
                        )
                      : null,
                ),
              ),
              if (_recognizedReturningClient) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.depositSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 17,
                        color: AppColors.deposit,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Client habitué reconnu : son nom et sa pièce ont été pré-remplis.',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deposit,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Nom du client (humanise le registre)
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(fontSize: 16),
                decoration: const InputDecoration(
                  labelText: 'Nom et prénom du client',
                  hintText: 'Ex : Salif Kaboré',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 18),

              // 4. Montant + Puces de saisie rapide FCFA
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
                decoration: const InputDecoration(
                  labelText: 'Montant en francs CFA',
                  prefixIcon: Icon(Icons.payments_outlined),
                  suffixText: 'FCFA',
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _quickAmounts.map((amt) {
                    final active = parsedAmount.round() == amt;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ActionChip(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        label: Text(
                          '${amt >= 1000 ? "${amt ~/ 1000} 000" : amt} F',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            color: active ? Colors.white : AppColors.ink,
                          ),
                        ),
                        backgroundColor:
                            active ? AppColors.primary : AppColors.surface,
                        side: BorderSide(
                          color: active ? AppColors.primary : AppColors.border,
                        ),
                        onPressed: () {
                          setState(() {
                            _amountController.text = amt.toString();
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Aperçu trésorerie en direct si montant saisi
              if (parsedAmount > 0 && selectedNet != null) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: (afterCash < 0 || afterUv < 0)
                        ? AppColors.dangerSoft
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: (afterCash < 0 || afterUv < 0)
                          ? AppColors.danger
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Soldes estimés après opération',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkMuted,
                            ),
                          ),
                          Text(
                            'Gain : +${AppFormatters.fcfa(selectedNet.computeCommission(parsedAmount))}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cashVault,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Espèces : ${AppFormatters.fcfa(afterCash)}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: afterCash < 0
                                    ? AppColors.danger
                                    : AppColors.ink,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Puce ${selectedNet.shortName} : ${AppFormatters.fcfa(afterUv)}',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: afterUv < 0
                                    ? AppColors.danger
                                    : AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (afterCash < 0 || afterUv < 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          afterUv < 0
                              ? '⚠️ Solde de la puce ${selectedNet.shortName} insuffisant pour ce dépôt.'
                              : '⚠️ Espèces en caisse insuffisantes pour ce retrait.',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 18),

              // 5. Conformité CNIB & Pièce d'identité
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: needsKycWarning
                      ? AppColors.withdrawalSoft
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: needsKycWarning
                        ? AppColors.withdrawal
                        : AppColors.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          color: needsKycWarning
                              ? AppColors.withdrawal
                              : AppColors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            needsKycWarning
                                ? 'Pièce CNIB recommandée (dès ${AppFormatters.fcfa(provider.cnibRequiredThreshold)})'
                                : 'Pièce d\'identité (CNIB) et référence',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(
                            () => _showExtraDetails = !_showExtraDetails,
                          ),
                          child: Text(
                            _showExtraDetails ? 'Réduire' : 'Compléter',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                    if (_showExtraDetails ||
                        needsKycWarning ||
                        _cnibNumberController.text.isNotEmpty ||
                        _cnibImagePath != null) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _cnibNumberController,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Numéro CNIB ou Passeport',
                          hintText: 'Ex : B14829104',
                          prefixIcon: Icon(Icons.credit_card_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _pickCnibImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined, size: 19),
                              label: Text(
                                _cnibImagePath == null
                                    ? 'Photo de la pièce'
                                    : 'Photo jointe ✓',
                              ),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: () =>
                                _pickCnibImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined, size: 19),
                            label: const Text('Galerie'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                          if (_cnibImagePath != null)
                            IconButton(
                              onPressed: () =>
                                  setState(() => _cnibImagePath = null),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.danger,
                              ),
                            ),
                        ],
                      ),
                      if (_showExtraDetails) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _referenceController,
                          decoration: const InputDecoration(
                            labelText: 'Référence SMS opérateur (facultatif)',
                            hintText: 'Créée automatiquement si laissé vide',
                            prefixIcon: Icon(Icons.tag_rounded),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Switch USSD
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                value: _launchUssdAfterSave,
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _launchUssdAfterSave = v),
                title: const Text(
                  'Lancer le code USSD automatiquement',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                subtitle: Text(
                  selectedNet == null
                      ? 'Ouvre le clavier téléphonique après validation'
                      : selectedNet.buildUssd(
                          isDeposit: isDeposit,
                          phone: _phoneController.text.isEmpty
                              ? 'NUMERO'
                              : _phoneController.text,
                          amount: parsedAmount > 0 ? parsedAmount : 0,
                        ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.inkMuted,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Validation
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isDeposit ? AppColors.deposit : AppColors.withdrawal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: Icon(
                    isDeposit
                        ? Icons.check_circle_outline_rounded
                        : Icons.outbox_rounded,
                  ),
                  label: Text(
                    isDeposit
                        ? 'Valider le dépôt client'
                        : 'Valider le retrait client',
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeCard({
    required String title,
    required String flowHint,
    required IconData icon,
    required Color color,
    required Color softColor,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected ? softColor : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: selected ? color : AppColors.inkMuted, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                      color: selected ? color : AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              flowHint,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: selected ? color.withValues(alpha: 0.9) : AppColors.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
