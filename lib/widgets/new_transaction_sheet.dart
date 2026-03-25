import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/app_provider.dart';
import '../../models/transaction.dart';
import '../../models/network.dart';

class NewTransactionSheet extends StatefulWidget {
  const NewTransactionSheet({super.key});

  @override
  State<NewTransactionSheet> createState() => _NewTransactionSheetState();
}

class _NewTransactionSheetState extends State<NewTransactionSheet> {
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();
  TransactionType _selectedType = TransactionType.deposit;
  String? _selectedNetworkId; 
  String? _cnibImagePath;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _takeCNIBPhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80, // Compresser un peu
      );
      if (photo != null) {
        setState(() {
          _cnibImagePath = photo.path;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible de prendre la photo')));
    }
  }

  Future<void> _submit() async {
    if (_phoneController.text.isEmpty || _amountController.text.isEmpty || _selectedNetworkId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez remplir les champs obligatoires')));
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Montant invalide')));
      return;
    }
    
    final phone = _phoneController.text;

    try {
      // Appeler le provider pour sauvegarder
      await Provider.of<AppProvider>(context, listen: false).addTransaction(
        type: _selectedType,
        amount: amount,
        networkId: _selectedNetworkId!,
        customerPhone: phone,
        cnibImagePath: _cnibImagePath,
      );

      if (!mounted) return;
      Navigator.pop(context); // Fermer le modal
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaction ajoutée avec succès !')));
      
      // Construire le code USSD selon le réseau et le type
      String ussd = '';
      int amt = amount.toInt();

      if (_selectedNetworkId == 'orange') {
        if (_selectedType == TransactionType.deposit) {
          // Exemple de code pour Dépôt Orange Burkina
          ussd = '*144*2*1*$phone*$amt#';
        } else {
          // Retrait Orange
          ussd = '*144*3*1*$phone*$amt#';
        }
      } else if (_selectedNetworkId == 'moov') {
        if (_selectedType == TransactionType.deposit) {
          // Exemple de code pour Dépôt Moov
          ussd = '*155*4*1*$phone*$amt#';
        } else {
          // Retrait Moov
          ussd = '*155*5*1*$phone*$amt#';
        }
      } else if (_selectedNetworkId == 'telecel') {
        if (_selectedType == TransactionType.deposit) {
          ussd = '*166*...*$phone*$amt#'; 
        } else {
          ussd = '*166*...*$phone*$amt#';
        }
      } else {
        ussd = phone;
      }

      // TRÈS IMPORTANT: il faut encoder le caractère '#' ('%23') pour lancer l'appel Android/iOS 
      String encodedUssd = ussd.replaceAll('#', '%23');
      final Uri uri = Uri.parse('tel:$encodedUssd');
      
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        debugPrint('Impossible de lancer l\'appel pour: $encodedUssd');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Récupérer les réseaux pour le Dropdown
    final networks = Provider.of<AppProvider>(context, listen: false).networks;
    if (_selectedNetworkId == null && networks.isNotEmpty) {
      _selectedNetworkId = networks.first.id;
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom, 
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Nouvelle Transaction',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedType = TransactionType.deposit),
                      child: _buildTypeButton(context, 'Dépôt', Icons.arrow_downward, Colors.green, _selectedType == TransactionType.deposit),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedType = TransactionType.withdrawal),
                      child: _buildTypeButton(context, 'Retrait', Icons.arrow_upward, Colors.orange, _selectedType == TransactionType.withdrawal),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Numéro de téléphone',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Montant (FCFA)',
                  prefixIcon: const Icon(Icons.money),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedNetworkId,
                decoration: InputDecoration(
                  labelText: 'Réseau',
                  prefixIcon: const Icon(Icons.cell_wifi),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                items: networks.map((NetworkModel network) {
                  return DropdownMenuItem(
                    value: network.id,
                    child: Text(network.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedNetworkId = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              
              // Widget pour la photo de CNIB (Optionnel)
              _buildCNIBCapture(),

              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Valider la transaction', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCNIBCapture() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                const Icon(Icons.badge, color: Colors.grey),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CNIB', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      _cnibImagePath == null ? 'Optionnel (pas de photo)' : 'Photo ajoutée ✓', 
                      style: TextStyle(
                        fontSize: 12, 
                        color: _cnibImagePath == null ? Colors.grey : Colors.green
                      )
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_cnibImagePath != null)
             IconButton(
               icon: const Icon(Icons.close, color: Colors.red),
               onPressed: () => setState(() => _cnibImagePath = null),
             ),
          OutlinedButton.icon(
            onPressed: _takeCNIBPhoto,
            icon: const Icon(Icons.camera_alt, size: 18),
            label: Text(_cnibImagePath == null ? 'Prendre' : 'Refaire'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeButton(BuildContext context, String title, IconData icon, Color color, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
        border: Border.all(
          color: isSelected ? color : Colors.grey[300]!,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isSelected ? color : Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              color: isSelected ? color : Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
