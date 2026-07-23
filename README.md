# TELA-Mobile

**TELA-Mobile** est une application mobile Flutter dédiée à la gestion complète d’un atelier de couture. Elle aide les couturiers à gérer leurs clients, leurs commandes, les prises de mesures, les rendez-vous, les livraisons et le suivi financier, tout en simplifiant l’organisation quotidienne de l’atelier.

## Fonctionnalités principales

### Gestion des clients

- Création d’un client
- Modification des informations
- Suppression
- Recherche rapide
- Consultation de la fiche client
- Historique des commandes
- Historique des mesures

### Gestion des commandes

Une commande contient notamment :

- Client
- Genre
- Catégorie
- Type de couture
- Type de tissu
- Couleur
- Quantité
- Prix total
- Avance
- Reste à payer calculé automatiquement
- Date de création
- Date de livraison
- Photo du modèle
- Notes
- Statut de la commande

#### Statuts disponibles

- En attente
- En cours
- Essayage
- Terminé
- Livré
- Annulé

### Gestion intelligente des mesures

Contrairement aux applications classiques, **TELA-Mobile** ne possède pas de formulaire de mesures codé en dur.

Les mesures sont **entièrement dynamiques** selon le type de vêtement sélectionné.

#### Fonctionnement

Le couturier sélectionne :

1. Le client
2. Le genre
3. La catégorie
4. Le type de couture
5. Le type de tissu

Le formulaire de mesures est ensuite généré automatiquement.

#### Exemples de vêtements

**Chemise**

- Tour de cou
- Carrure
- Tour de poitrine
- Longueur de manche
- Tour de poignet

**Robe**

- Tour de poitrine
- Tour de taille
- Tour de bassin
- Carrure
- Longueur de robe
- Hauteur de poitrine
- Écart poitrine
- Longueur de manche

**Pantalon**

- Tour de taille
- Tour de bassin
- Tour de cuisse
- Entrejambe
- Longueur du pantalon

**Boubou**

- Tour de poitrine
- Carrure
- Longueur du boubou
- Longueur de manche
- Tour de bras

Ce mécanisme permet d’ajouter facilement de nouveaux vêtements sans modifier le code de l’application.

### Réutilisation automatique des mesures

Lorsqu’un client revient à l’atelier :

- les anciennes mesures sont retrouvées automatiquement ;
- un bouton **« Réutiliser les anciennes mesures »** remplit le formulaire ;
- le couturier modifie uniquement les mesures nécessaires.

Cette fonctionnalité réduit considérablement le temps de prise de mesures.

### Gestion des types de couture

L’application prend en charge différents types de vêtements, notamment :

- Robe
- Kaba
- Chemise
- Pantalon
- Jupe
- Boubou
- Retouche

Les types de couture sont filtrés automatiquement selon :

- le genre ;
- la catégorie.

### Gestion des tissus

Le référentiel contient notamment :

- Wax
- Super Wax
- Vlisco
- Fancy
- Java
- Basin
- Basin Riche
- Ndop
- Toghu
- Dentelle
- Autre

De nouveaux tissus peuvent être ajoutés sans modifier le code.

### Gestion des rendez-vous

- Création
- Modification
- Suppression
- Date et heure
- Notes
- Suivi des rendez-vous clients

### Gestion des livraisons

Suivi complet des livraisons :

- date prévue ;
- statut ;
- observations ;
- commandes livrées ;
- commandes en attente.

## Stockage local avec Hive

L’application fonctionne avec Hive afin d’offrir :

- un fonctionnement rapide ;
- un accès hors connexion ;
- une excellente performance ;
- une architecture légère.

### Boxes utilisées

| Box | Description |
| --- | --- |
| `clients_box` | Clients |
| `commandes_box` | Commandes |
| `mesures_definitions_box` | Définitions des mesures |
| `couture_types_box` | Types de couture |
| `tissus_box` | Types de tissus |
| `couture_mesures_box` | Association type de couture → mesures |
| `commande_mesures_box` | Valeurs des mesures d’une commande |
| `rendezvous_box` | Rendez-vous |
| `livraisons_box` | Livraisons |

Au premier lancement, les données de référence sont automatiquement créées grâce à `ReferentielSeedData`.

## Architecture

Le projet suit une architecture **Feature First**.

```text
lib/
  core/
    constants/
    theme/
    utils/
    widgets/

  shared/
    services/
    providers/
    widgets/

  features/
    clients/
      data/
      domain/
      presentation/
    commandes/
    mesures/
    rendezvous/
    livraisons/

  main.dart
```

Chaque fonctionnalité est organisée en trois couches :

- **Domain** : modèles métiers et logique.
- **Data** : stockage Hive, repositories et sources de données.
- **Presentation** : écrans, widgets et providers.

## Démarrage rapide

```bash
flutter pub get
flutter run
```

### Régénérer les adapters Hive

Après modification d’un modèle annoté, exécute :

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Dépendances clés

- Flutter
- Riverpod
- Hive / Hive Flutter
- Local notifications
- Firebase service

