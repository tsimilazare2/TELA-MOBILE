import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/mesure_definition.dart';
import '../providers/commande_mesure_providers.dart';
import '../providers/referentiel_providers.dart';

/// Section de formulaire construite dynamiquement à partir du référentiel :
/// affiche un champ par mesure requise pour le type de couture sélectionné.
///
/// Propose aussi le bouton « Réutiliser les anciennes mesures » lorsque le
/// client possède déjà des mesures enregistrées.
///
/// Le widget possède ses propres contrôleurs ; le parent récupère les valeurs
/// saisies via [DynamicMesureFieldsState.values] à l'aide d'une [GlobalKey].
class DynamicMesureFields extends ConsumerStatefulWidget {
  /// Type de couture sélectionné (id du référentiel). Si null, rien n'est affiché.
  final String? coutureTypeId;

  /// Client sélectionné, utilisé pour proposer la réutilisation
  /// de ses dernières mesures.
  final String? clientId;

  /// Valeurs initiales (mesureId -> valeur) pour pré-remplir le formulaire
  /// lors de la modification d'une commande existante.
  final Map<String, double> initialValues;

  const DynamicMesureFields({
    required this.coutureTypeId,
    this.clientId,
    this.initialValues = const {},
    super.key,
  });

  @override
  ConsumerState<DynamicMesureFields> createState() =>
      DynamicMesureFieldsState();
}

class DynamicMesureFieldsState extends ConsumerState<DynamicMesureFields> {
  final Map<String, TextEditingController> _controllers = {};

  /// Identifiants des mesures actuellement affichées (celles du type
  /// de couture sélectionné).
  List<String> _visibleMesureIds = [];

  /// Valeurs saisies pour les mesures affichées,
  /// sous forme mesureId -> valeur (champs vides ignorés).
  Map<String, double> get values {
    final result = <String, double>{};
    for (final mesureId in _visibleMesureIds) {
      final controller = _controllers[mesureId];
      if (controller == null) continue;
      final valeur = double.tryParse(controller.text.trim());
      if (valeur != null) {
        result[mesureId] = valeur;
      }
    }
    return result;
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(MesureDefinition mesure) {
    return _controllers.putIfAbsent(mesure.id, () {
      final initial = widget.initialValues[mesure.id];
      return TextEditingController(text: initial != null ? '$initial' : '');
    });
  }

  void _remplirAvec(Map<String, double> valeurs) {
    setState(() {
      valeurs.forEach((mesureId, valeur) {
        final controller = _controllers[mesureId];
        if (controller != null) {
          controller.text = '$valeur';
        }
      });
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Anciennes mesures appliquées')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coutureTypeId = widget.coutureTypeId;
    if (coutureTypeId == null || coutureTypeId.isEmpty) {
      return const SizedBox.shrink();
    }

    final mesuresAsync = ref.watch(mesuresForCoutureTypeProvider(coutureTypeId));

    return mesuresAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Text('Erreur mesures: $error'),
      data: (mesures) {
        if (mesures.isEmpty) {
          return const SizedBox.shrink();
        }

        _visibleMesureIds = mesures.map((mesure) => mesure.id).toList();

        final anciennesMesuresAsync = widget.clientId != null
            ? ref.watch(dernieresMesuresClientProvider(widget.clientId!))
            : null;
        final anciennesMesures = anciennesMesuresAsync?.valueOrNull ?? {};

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.straighten,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Mesures',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            if (anciennesMesures.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton.icon(
                  onPressed: () => _remplirAvec(anciennesMesures),
                  icon: const Icon(Icons.history, size: 18),
                  label: const Text('Réutiliser les anciennes mesures'),
                ),
              ),
            const SizedBox(height: 4),
            ...mesures.map(
              (mesure) => Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextFormField(
                  controller: _controllerFor(mesure),
                  decoration: InputDecoration(
                    labelText: mesure.nom,
                    suffixText: mesure.unite,
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return null; // Mesure facultative
                    }
                    final parsed = double.tryParse(value.trim());
                    if (parsed == null || parsed <= 0) {
                      return 'Valeur invalide';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
