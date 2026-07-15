/// Compte couturier (profil sans mot de passe).
class Couturier {
  /// Identifiant unique (UUID), clé primaire métier.
  final String idCouturier;

  final String nom;
  final String email;
  final String telephone;

  const Couturier({
    required this.idCouturier,
    required this.nom,
    required this.email,
    required this.telephone,
  });
}
