import 'package:flutter/material.dart';
import '../../domain/entities/client.dart';

class ClientFormDialog extends StatefulWidget {
  final Client? initialClient;
  final Function(String nom, String telephone, String adresse) onSave;

  const ClientFormDialog({
    this.initialClient,
    required this.onSave,
    super.key,
  });

  @override
  State<ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends State<ClientFormDialog> {
  late TextEditingController nomController;
  late TextEditingController telephoneController;
  late TextEditingController adresseController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    nomController =
        TextEditingController(text: widget.initialClient?.nom ?? '');
    telephoneController =
        TextEditingController(text: widget.initialClient?.telephone ?? '');
    adresseController =
        TextEditingController(text: widget.initialClient?.adresse ?? '');
  }

  @override
  void dispose() {
    nomController.dispose();
    telephoneController.dispose();
    adresseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialClient == null
          ? 'Ajouter un client'
          : 'Modifier le client'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer un nom';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: telephoneController,
              decoration: const InputDecoration(labelText: 'Téléphone'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer un téléphone';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: adresseController,
              decoration: const InputDecoration(labelText: 'Adresse'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer une adresse';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onSave(
                nomController.text.trim(),
                telephoneController.text.trim(),
                adresseController.text.trim(),
              );
              Navigator.pop(context);
            }
          },
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
