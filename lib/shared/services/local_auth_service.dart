import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tela/features/couturier/domain/entities/couturier.dart';
import 'package:uuid/uuid.dart';

class LocalAuthService {
  static const String _couturiersBoxName = 'couturiers';
  static const String _sessionBox = 'session';
  static const String _settingsBox = 'settings';
  static const String _currentUserKey = 'currentUser';
  static const String _currentCouturierIdKey = 'currentCouturierId';
  static const String _notificationSoundKey = 'notificationSound';

  static String? get currentUser {
    try {
      final sessionBox = Hive.box<String>(_sessionBox);
      return sessionBox.get(_currentUserKey);
    } catch (e) {
      debugPrint('Session box not ready: $e');
      return null;
    }
  }

  /// Identifiant couturier (UUID) de la session active.
  static String? get currentCouturierId {
    try {
      final sessionBox = Hive.box<String>(_sessionBox);
      return sessionBox.get(_currentCouturierIdKey);
    } catch (e) {
      debugPrint('Session box not ready: $e');
      return null;
    }
  }

  /// Profil couturier connecté (sans mot de passe).
  static Couturier? get currentCouturier {
    final email = currentUser;
    if (email == null) return null;
    try {
      final raw =
          Hive.box<String>(_couturiersBoxName).get(_normalizeEmail(email));
      if (raw == null) return null;
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return Couturier(
        idCouturier: m['idCouturier'] as String,
        nom: m['nom'] as String,
        email: m['email'] as String,
        telephone: m['telephone'] as String,
      );
    } catch (e) {
      debugPrint('Couturiers box not ready: $e');
      return null;
    }
  }

  static bool get isSignedIn {
    final email = currentUser;
    final couturierId = currentCouturierId;
    return email != null && couturierId != null && couturierId.isNotEmpty;
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  static Future<void> _setSession(String email, String idCouturier) async {
    try {
      final sessionBox = Hive.box<String>(_sessionBox);
      await sessionBox.put(_currentUserKey, _normalizeEmail(email));
      await sessionBox.put(_currentCouturierIdKey, idCouturier);
    } catch (e) {
      throw Exception('Erreur d\'accès à la session: $e');
    }
  }

  /// Inscription d'un couturier (e-mail et téléphone uniques).
  static Future<void> registerCouturier({
    required String nom,
    required String email,
    required String telephone,
    required String motDePasse,
  }) async {
    try {
      final box = Hive.box<String>(_couturiersBoxName);
      final key = _normalizeEmail(email);
      final tel = telephone.trim();

      if (nom.trim().isEmpty) {
        throw Exception('Le nom est obligatoire');
      }
      if (box.containsKey(key)) {
        throw Exception('Un compte existe déjà avec cet e-mail');
      }

      for (final k in box.keys) {
        final other = box.get(k);
        if (other == null) continue;
        final m = jsonDecode(other) as Map<String, dynamic>;
        if ((m['telephone'] as String? ?? '').trim() == tel) {
          throw Exception('Ce numéro de téléphone est déjà utilisé');
        }
      }

      final idCouturier = const Uuid().v4();
      final payload = <String, dynamic>{
        'idCouturier': idCouturier,
        'nom': nom.trim(),
        'email': key,
        'telephone': tel,
        'motDePasse': motDePasse,
      };

      await box.put(key, jsonEncode(payload));
      await _setSession(key, idCouturier);
      debugPrint('✓ Couturier enregistré: $key');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Erreur d\'accès aux données: $e');
    }
  }

  static Future<void> signIn(String email, String password) async {
    try {
      final box = Hive.box<String>(_couturiersBoxName);
      final key = _normalizeEmail(email);
      final raw = box.get(key);

      debugPrint('Connexion: $key, trouvé: ${raw != null}');

      if (raw == null) {
        throw Exception('Aucun compte couturier pour cet e-mail');
      }

      final m = jsonDecode(raw) as Map<String, dynamic>;
      final stored = m['motDePasse'] as String?;
      if (stored != password) {
        debugPrint('Mot de passe incorrect');
        throw Exception('Mot de passe incorrect');
      }

      final id = m['idCouturier'] as String;
      await _setSession(key, id);
      debugPrint('✓ Session couturier: $id');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Erreur d\'accès aux données: $e');
    }
  }

  static Future<void> updateCurrentCouturier({
    required String nom,
    required String email,
    required String telephone,
    String? motDePasse,
  }) async {
    try {
      final box = Hive.box<String>(_couturiersBoxName);
      final currentEmail = currentUser;
      final currentId = currentCouturierId;

      if (currentEmail == null || currentId == null) {
        throw Exception('Aucun compte couturier connecté');
      }

      final currentKey = _normalizeEmail(currentEmail);
      final raw = box.get(currentKey);
      if (raw == null) {
        throw Exception('Compte introuvable');
      }

      final existing = jsonDecode(raw) as Map<String, dynamic>;
      final trimmedNom = nom.trim();
      final normalizedEmail = _normalizeEmail(email);
      final trimmedTelephone = telephone.trim();
      final trimmedPassword = motDePasse?.trim();

      if (trimmedNom.isEmpty) {
        throw Exception('Le nom est obligatoire');
      }
      if (normalizedEmail.isEmpty) {
        throw Exception('L\'e-mail est obligatoire');
      }
      if (trimmedTelephone.isEmpty) {
        throw Exception('Le téléphone est obligatoire');
      }
      if (trimmedPassword != null && trimmedPassword.isNotEmpty && trimmedPassword.length < 6) {
        throw Exception('Le mot de passe doit contenir au moins 6 caractères');
      }

      if (normalizedEmail != currentKey && box.containsKey(normalizedEmail)) {
        throw Exception('Un compte existe déjà avec cet e-mail');
      }

      for (final key in box.keys) {
        if (key.toString() == currentKey) continue;

        final otherRaw = box.get(key);
        if (otherRaw == null) continue;

        final other = jsonDecode(otherRaw) as Map<String, dynamic>;
        if ((other['telephone'] as String? ?? '').trim() == trimmedTelephone) {
          throw Exception('Ce numéro de téléphone est déjà utilisé');
        }
      }

      final payload = <String, dynamic>{
        'idCouturier': existing['idCouturier'] ?? currentId,
        'nom': trimmedNom,
        'email': normalizedEmail,
        'telephone': trimmedTelephone,
        'motDePasse': trimmedPassword?.isNotEmpty == true
            ? trimmedPassword
            : (existing['motDePasse'] as String? ?? ''),
      };

      if (normalizedEmail != currentKey) {
        await box.delete(currentKey);
      }

      await box.put(normalizedEmail, jsonEncode(payload));
      await _setSession(normalizedEmail, payload['idCouturier'] as String);
      debugPrint('✓ Couturier mis à jour: $normalizedEmail');
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Erreur d\'accès aux données: $e');
    }
  }

  static Future<void> signOut() async {
    try {
      final sessionBox = Hive.box<String>(_sessionBox);
      await sessionBox.delete(_currentUserKey);
      await sessionBox.delete(_currentCouturierIdKey);
    } catch (e) {
      debugPrint('Erreur lors de la déconnexion: $e');
      // Ne pas throw car la déconnexion ne devrait pas échouer
    }
  }

  static String get notificationSound {
    try {
      final settingsBox = Hive.box<String>(_settingsBox);
      return settingsBox.get(_notificationSoundKey, defaultValue: 'Standard') ??
          'Standard';
    } catch (e) {
      debugPrint('Notification settings box not ready: $e');
      return 'Standard';
    }
  }

  static Future<void> setNotificationSound(String sound) async {
    try {
      final settingsBox = Hive.box<String>(_settingsBox);
      await settingsBox.put(_notificationSoundKey, sound);
    } catch (e) {
      throw Exception('Erreur lors de l enregistrement du son: $e');
    }
  }

  /// Compte de démonstration créé une seule fois si absent.
  static Future<void> initializeDefaultCouturier() async {
    try {
      final box = Hive.box<String>(_couturiersBoxName);
      const key = 'admin@gmail.com';
      if (box.containsKey(key)) return;

      final idCouturier = const Uuid().v4();
      await box.put(
        key,
        jsonEncode({
          'idCouturier': idCouturier,
          'nom': 'Administrateur',
          'email': key,
          'telephone': '+237000000000',
          'motDePasse': 'password123',
        }),
      );
      debugPrint('✓ Compte couturier par défaut: $key');
    } catch (e) {
      debugPrint('Erreur lors de l\'initialisation du compte par défaut: $e');
      // Ne pas throw car c'est juste l'initialisation
    }
  }
}
