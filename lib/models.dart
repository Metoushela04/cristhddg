import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum Devise { usd, cdf }

extension DeviseX on Devise {
  String get code => this == Devise.usd ? 'USD' : 'CDF';

  String format(double v) => NumberFormat.currency(
        locale: 'fr_FR',
        symbol: this == Devise.usd ? '\$' : 'FC',
        decimalDigits: this == Devise.usd ? 2 : 0,
      ).format(v);
}

class Categorie {
  const Categorie(this.id, this.nom, this.icone, this.couleur, {this.revenu = false});
  final String id;
  final String nom;
  final IconData icone;
  final Color couleur;
  final bool revenu;
}

const categories = <Categorie>[
  Categorie('food', 'Nourriture', Icons.restaurant, Color(0xFFC2622D)),
  Categorie('transport', 'Transport', Icons.two_wheeler, Color(0xFF2F6F8F)),
  Categorie('home', 'Loyer & maison', Icons.home_outlined, Color(0xFF6B5B3E)),
  Categorie('phone', 'Crédit & internet', Icons.wifi, Color(0xFF3F7D5A)),
  Categorie('health', 'Santé', Icons.medical_services_outlined, Color(0xFFB0413E)),
  Categorie('school', 'Études', Icons.school_outlined, Color(0xFF4A5A99)),
  Categorie('family', 'Famille', Icons.people_outline, Color(0xFF8C4A6B)),
  Categorie('leisure', 'Loisirs', Icons.sports_soccer, Color(0xFFA8862A)),
  Categorie('other', 'Autre', Icons.more_horiz, Color(0xFF6E706B)),
  Categorie('salary', 'Salaire', Icons.work_outline, Color(0xFF2E7D4F), revenu: true),
  Categorie('business', 'Commerce', Icons.storefront_outlined, Color(0xFF2A7A78), revenu: true),
  Categorie('gift', 'Don reçu', Icons.card_giftcard, Color(0xFF7A6A2F), revenu: true),
  Categorie('income', 'Autre revenu', Icons.add_card, Color(0xFF55705A), revenu: true),
];

Categorie categorieDe(String id) =>
    categories.firstWhere((c) => c.id == id, orElse: () => categories[8]);

class Operation {
  Operation({
    required this.id,
    required this.montant,
    required this.devise,
    required this.categorieId,
    required this.date,
    this.note = '',
  });

  final String id;
  final double montant;
  final Devise devise;
  final String categorieId;
  final DateTime date;
  final String note;

  Categorie get categorie => categorieDe(categorieId);
  bool get revenu => categorie.revenu;

  Map<String, dynamic> toJson() => {
        'id': id,
        'montant': montant,
        'devise': devise.name,
        'categorie': categorieId,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory Operation.fromJson(Map<String, dynamic> j) => Operation(
        id: j['id'] as String,
        montant: (j['montant'] as num).toDouble(),
        devise: Devise.values.byName(j['devise'] as String),
        categorieId: j['categorie'] as String,
        date: DateTime.parse(j['date'] as String),
        note: j['note'] as String? ?? '',
      );
}
