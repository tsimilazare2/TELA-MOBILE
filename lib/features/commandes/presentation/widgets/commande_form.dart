import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../clients/presentation/providers/client_providers.dart';
import '../../../mesures/domain/entities/couture_type.dart';
import '../../../mesures/presentation/providers/referentiel_providers.dart';
import '../../../mesures/presentation/widgets/dynamic_mesure_fields.dart';
import '../../domain/entities/commande.dart';

/// Données saisies dans le formulaire de commande, transmises au parent
/// lors de l'enregistrement.
class CommandeFormData {
  final String clientId;
  final String clientNom;
  final String genre;
  final String categorie;
  final String typeCouture;
  final String tissu;
  final String couleur;
  final int quantite;
  final int prix;
  final int avance;
  final DateTime? dateLivraison;
  final String? photoPath;
  final String? notes;

  /// Valeurs des mesures saisies (mesureId -> valeur).
  final Map<String, double> mesures;

  const CommandeFormData({
    required this.clientId,
    required this.clientNom,
    required this.genre,
    required this.categorie,
    required this.typeCouture,
    required this.tissu,
    required this.couleur,
    required this.quantite,
    required this.prix,
    required this.avance,
    required this.dateLivraison,
    required this.photoPath,
    required this.notes,
    required this.mesures,
  });
}

/// Formulaire de création / modification d'une commande.
///
/// Les listes (genre, catégorie, type de couture, tissu) proviennent du
/// référentiel Hive, et la section des mesures est construite dynamiquement
/// selon le type de couture sélectionné.
class CommandeFormDialog extends ConsumerStatefulWidget {
  final Commande? initialCommande;

  /// Mesures existantes de la commande (mesureId -> valeur),
  /// pour pré-remplir le formulaire en modification.
  final Map<String, double> initialMesures;

  final Future<void> Function(CommandeFormData data) onSave;

  const CommandeFormDialog({
    this.initialCommande,
    this.initialMesures = const {},
    required this.onSave,
    super.key,
  });

  @override
  ConsumerState<CommandeFormDialog> createState() => _CommandeFormDialogState();
}

class _CommandeFormDialogState extends ConsumerState<CommandeFormDialog> {
  late TextEditingController clientNameController;
  late TextEditingController couleurController;
  late TextEditingController quantiteController;
  late TextEditingController prixController;
  late TextEditingController avanceController;
  late TextEditingController notesController;

  DateTime? selectedDate;
  String? selectedClientId;
  String clientSearchQuery = '';
  String? selectedGenre;
  String? selectedCategorie;
  String? selectedCoutureTypeId;
  String? selectedTissuNom;
  String? photoPath;
  bool _saving = false;

  final _formKey = GlobalKey<FormState>();
  final _mesureFieldsKey = GlobalKey<DynamicMesureFieldsState>();

  @override
  void initState() {
    super.initState();
    final commande = widget.initialCommande;
    selectedClientId = commande?.clientId;
    clientNameController = TextEditingController(text: commande?.clientNom ?? '');
    couleurController = TextEditingController(text: commande?.couleur ?? '');
    quantiteController =
        TextEditingController(text: (commande?.quantite ?? 1).toString());
    prixController =
        TextEditingController(text: commande?.prix.toString() ?? '');
    avanceController =
        TextEditingController(text: (commande?.avance ?? 0).toString());
    notesController = TextEditingController(text: commande?.description ?? '');
    selectedDate = commande?.dateLivraisonPrevue;
    selectedGenre = commande?.genre.isNotEmpty == true ? commande!.genre : null;
    selectedCategorie =
        commande?.categorie.isNotEmpty == true ? commande!.categorie : null;
    selectedTissuNom = commande?.tissu.isNotEmpty == true ? commande!.tissu : null;
    photoPath = commande?.photoPath;
  }

  @override
  void dispose() {
    clientNameController.dispose();
    couleurController.dispose();
    quantiteController.dispose();
    prixController.dispose();
    avanceController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDeliveryDate(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate != null) {
      setState(() => selectedDate = pickedDate);
    }
  }

  Future<void> _pickPhoto() async {
    const typeGroup = XTypeGroup(
      label: 'Images',
      extensions: ['jpg', 'jpeg', 'png', 'webp'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file != null) {
      setState(() => photoPath = file.path);
    }
  }

  /// Sélectionne le type de couture correspondant au nom stocké dans la
  /// commande initiale (mode modification).
  void _syncCoutureTypeFromInitial(List<CoutureType> types) {
    if (selectedCoutureTypeId != null) return;
    final initialNom = widget.initialCommande?.typeCouture;
    if (initialNom == null || initialNom.isEmpty) return;
    final match = types.where((type) => type.nom == initialNom).firstOrNull;
    if (match != null) {
      selectedCoutureTypeId = match.id;
      selectedGenre ??= match.genres.firstOrNull;
      selectedCategorie ??= match.categorie;
    }
  }

  List<CoutureType> _filterCoutureTypes(List<CoutureType> types) {
    return types.where((type) {
      final genreOk = selectedGenre == null ||
          type.genres.contains(selectedGenre) ||
          type.genres.contains(Genres.mixte);
      final categorieOk =
          selectedCategorie == null || type.categorie == selectedCategorie;
      return genreOk && categorieOk;
    }).toList();
  }

  int get _reste {
    final prix = int.tryParse(prixController.text.trim()) ?? 0;
    final avance = int.tryParse(avanceController.text.trim()) ?? 0;
    return prix - avance;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final coutureTypes = await ref.read(coutureTypesProvider.future);
    final selectedType = coutureTypes
        .where((type) => type.id == selectedCoutureTypeId)
        .firstOrNull;
    if (selectedType == null || selectedTissuNom == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Choisissez un type de couture et un tissu'),
          ),
        );
      }
      return;
    }

    final clients = await ref.read(clientsListProvider.future);
    final selectedClient =
        clients.where((client) => client.id == selectedClientId).firstOrNull;
    final typedClientName = clientNameController.text.trim();
    final clientId = selectedClientId ?? const Uuid().v4();
    final clientNom = typedClientName.isNotEmpty
        ? typedClientName
        : selectedClient?.nom ?? 'Client inconnu';

    setState(() => _saving = true);
    try {
      await widget.onSave(
        CommandeFormData(
          clientId: clientId,
          clientNom: clientNom,
          genre: selectedGenre ?? Genres.mixte,
          categorie: selectedCategorie ?? selectedType.categorie,
          typeCouture: selectedType.nom,
          tissu: selectedTissuNom!,
          couleur: couleurController.text.trim(),
          quantite: int.tryParse(quantiteController.text.trim()) ?? 1,
          prix: int.parse(prixController.text.trim()),
          avance: int.tryParse(avanceController.text.trim()) ?? 0,
          dateLivraison: selectedDate,
          photoPath: photoPath,
          notes: notesController.text.trim().isEmpty
              ? null
              : notesController.text.trim(),
          mesures: _mesureFieldsKey.currentState?.values ?? {},
        ),
      );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Commande enregistrée')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l\'enregistrement: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsListProvider);
    final coutureTypesAsync = ref.watch(coutureTypesProvider);
    final tissusAsync = ref.watch(tissusProvider);

    return AlertDialog(
      title: Text(
        widget.initialCommande == null
            ? 'Ajouter une commande'
            : 'Modifier la commande',
      ),
      content: SizedBox(
        width: 420,
        child: clientsAsync.when(
          loading: () => const SizedBox(
            height: 160,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Text('Erreur: $error'),
          data: (clients) {
            final hasClients = clients.isNotEmpty;
            final selectedClient = clients
                .where((client) => client.id == selectedClientId)
                .firstOrNull;

            return SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!hasClients)
                      const Text(
                        'Aucun client disponible. Ajoutez d abord un client avant de creer une commande.',
                      )
                    else ...[
                      TextFormField(
                        controller: clientNameController,
                        decoration: const InputDecoration(
                          labelText: 'Nom du client',
                          hintText: 'Tapez le nom du client',
                        ),
                        onChanged: (value) {
                          setState(() {
                            clientSearchQuery = value.trim();
                            if (selectedClient?.nom != value.trim()) {
                              selectedClientId = null;
                            }
                          });
                        },
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Requis' : null,
                      ),
                      if (clientSearchQuery.isNotEmpty)
                        const SizedBox(height: 8),
                      if (clientSearchQuery.isNotEmpty)
                        SizedBox(
                          height: 100,
                          child: ListView(
                            padding: EdgeInsets.zero,
                            children: clients
                                .where((client) =>
                                    client.nom
                                        .toLowerCase()
                                        .contains(clientSearchQuery.toLowerCase()) ||
                                    client.telephone.contains(clientSearchQuery))
                                .map(
                                  (client) => ListTile(
                                    title: Text(client.nom),
                                    subtitle: Text(client.telephone),
                                    onTap: () {
                                      setState(() {
                                        selectedClientId = client.id;
                                        clientNameController.text = client.nom;
                                        clientSearchQuery = '';
                                      });
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedClient?.id,
                        decoration: const InputDecoration(
                            labelText: 'Choisir un client'),
                        items: clients
                            .map(
                              (client) => DropdownMenuItem<String>(
                                value: client.id,
                                child: Text(
                                    '${client.nom} - ${client.telephone}'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          final selected = clients
                              .where((client) => client.id == value)
                              .firstOrNull;
                          setState(() {
                            selectedClientId = value;
                            if (selected != null) {
                              clientNameController.text = selected.nom;
                            }
                            clientSearchQuery = '';
                          });
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedGenre,
                      decoration: const InputDecoration(labelText: 'Genre'),
                      items: Genres.values
                          .map(
                            (genre) => DropdownMenuItem<String>(
                              value: genre,
                              child: Text(genre),
                            ),
                          )
                          .toList(),
                      validator: (value) => value == null ? 'Requis' : null,
                      onChanged: (value) {
                        setState(() {
                          selectedGenre = value;
                          selectedCoutureTypeId = null;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedCategorie,
                      decoration: const InputDecoration(labelText: 'Catégorie'),
                      items: CoutureCategories.values
                          .map(
                            (categorie) => DropdownMenuItem<String>(
                              value: categorie,
                              child: Text(categorie),
                            ),
                          )
                          .toList(),
                      validator: (value) => value == null ? 'Requis' : null,
                      onChanged: (value) {
                        setState(() {
                          selectedCategorie = value;
                          selectedCoutureTypeId = null;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    coutureTypesAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Text('Erreur types: $error'),
                      data: (types) {
                        _syncCoutureTypeFromInitial(types);
                        final filtered = _filterCoutureTypes(types);
                        final validSelection = filtered.any(
                                (type) => type.id == selectedCoutureTypeId)
                            ? selectedCoutureTypeId
                            : null;
                        return DropdownButtonFormField<String>(
                          value: validSelection,
                          decoration: const InputDecoration(
                              labelText: 'Type de couture'),
                          items: filtered
                              .map(
                                (type) => DropdownMenuItem<String>(
                                  value: type.id,
                                  child: Text(type.nom),
                                ),
                              )
                              .toList(),
                          validator: (value) =>
                              value == null ? 'Requis' : null,
                          onChanged: (value) {
                            setState(() => selectedCoutureTypeId = value);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    tissusAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Text('Erreur tissus: $error'),
                      data: (tissus) {
                        final validSelection = tissus
                                .any((tissu) => tissu.nom == selectedTissuNom)
                            ? selectedTissuNom
                            : null;
                        return DropdownButtonFormField<String>(
                          value: validSelection,
                          decoration:
                              const InputDecoration(labelText: 'Type de tissu'),
                          items: tissus
                              .map(
                                (tissu) => DropdownMenuItem<String>(
                                  value: tissu.nom,
                                  child: Text(tissu.nom),
                                ),
                              )
                              .toList(),
                          validator: (value) =>
                              value == null ? 'Requis' : null,
                          onChanged: (value) {
                            setState(() => selectedTissuNom = value);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: couleurController,
                      decoration: const InputDecoration(labelText: 'Couleur'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: quantiteController,
                            decoration:
                                const InputDecoration(labelText: 'Quantité'),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              final quantite = int.tryParse(value?.trim() ?? '');
                              if (quantite == null || quantite < 1) {
                                return 'Invalide';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: prixController,
                            decoration:
                                const InputDecoration(labelText: 'Prix (FCFA)'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Requis';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Prix invalide';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: avanceController,
                            decoration: const InputDecoration(
                                labelText: 'Avance (FCFA)'),
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }
                              final avance = int.tryParse(value.trim());
                              if (avance == null || avance < 0) {
                                return 'Invalide';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Reste: $_reste FCFA',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDeliveryDate(context),
                        icon: const Icon(Icons.calendar_today),
                        label: Text(
                          selectedDate == null
                              ? 'Choisir la date de livraison'
                              : 'Livraison: ${selectedDate!.day.toString().padLeft(2, '0')}/${selectedDate!.month.toString().padLeft(2, '0')}/${selectedDate!.year}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _pickPhoto,
                        icon: const Icon(Icons.photo_outlined),
                        label: Text(
                          photoPath == null
                              ? 'Photo du modèle'
                              : 'Photo: ${photoPath!.split(RegExp(r'[/\\]')).last}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: notesController,
                      decoration: const InputDecoration(labelText: 'Notes'),
                      maxLines: 2,
                    ),
                    // Section construite dynamiquement selon le type de
                    // couture sélectionné.
                    DynamicMesureFields(
                      key: _mesureFieldsKey,
                      coutureTypeId: selectedCoutureTypeId,
                      clientId: selectedClientId,
                      initialValues: widget.initialMesures,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Enregistrer'),
        ),
      ],
    );
  }
}
