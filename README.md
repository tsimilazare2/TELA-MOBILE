# TELA-MOBILE

Application Flutter de gestion d'un atelier de couture (clients, commandes, mesures, rendez-vous, livraisons).

## Stack technique

- Flutter (Material 3)
- Riverpod (gestion d'état)
- Hive (stockage local)
- Architecture par fonctionnalités (Feature First) : `lib/features/<feature>/{domain,data,presentation}`

## Gestion intelligente des mesures

Les mesures d'une commande sont **dynamiques selon le type de vêtement** : aucune mesure n'est codée en dur dans les formulaires.

### Fonctionnement

Lors de la création d'une commande, le couturier choisit :

1. le client ;
2. le genre (Homme, Femme, Enfant, Mixte) ;
3. la catégorie (Haut, Bas, Ensemble, Robe, Traditionnel) ;
4. le type de couture (Robe, Kaba, Chemise, Pantalon, Boubou, Costume, etc.) — filtré selon le genre et la catégorie ;
5. le type de tissu (Wax, Basin, Dentelle, etc.) ;
6. la couleur, la quantité, le prix, l'avance (le reste est calculé), la date de livraison, la photo du modèle et des notes.

Le formulaire des mesures apparaît alors automatiquement : les champs affichés sont ceux configurés pour le type de couture sélectionné (ex. Chemise → tour cou, carrure, tour poitrine, longueur manche, tour poignet).

### Référentiel (Hive)

Les données de configuration sont stockées dans des boxes Hive et **modifiables sans changer le code** :

| Box | Contenu |
| --- | --- |
| `mesures_definitions_box` | Définitions de mesures (id, nom, unité, ordre) |
| `couture_types_box` | Types de couture (id, nom, catégorie, genres, ordre) |
| `tissus_box` | Types de tissus |
| `couture_mesures_box` | Association type de couture → liste de mesures |
| `commande_mesures_box` | Valeurs de mesures par commande (commandeId, mesureId, valeur) |

Des données par défaut sont insérées au premier lancement (`ReferentielSeedData`).

### Mesures d'une commande

Les valeurs de mesures ne sont pas stockées dans la commande : chaque valeur est une entité `CommandeMesure` (commandeId, mesureId, valeur). À l'ouverture d'une commande, les mesures sont chargées et pré-remplies dans le formulaire, puis mises à jour dans Hive à l'enregistrement.

### Réutilisation des mesures

Si le client possède déjà des mesures enregistrées, le bouton **« Réutiliser les anciennes mesures »** pré-remplit le formulaire avec les dernières mesures connues du client ; le couturier ne modifie ensuite que ce qui est nécessaire.

## Démarrage

```bash
flutter pub get
flutter run
```

Pour régénérer les adapters Hive après modification des modèles annotés :

```bash
dart run build_runner build --delete-conflicting-outputs
```
