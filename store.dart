import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class Store extends ChangeNotifier {
  Store(this._prefs) {
    final raw = _prefs.getString(_cle);
    if (raw != null) {
      try {
        _lire(raw);
      } catch (_) {
        // Données illisibles : on les met de côté au lieu de les écraser.
        _prefs.setString('${_cle}_corrompu', raw);
      }
    }
  }

  static const _cle = 'chistiant_v1';
  final SharedPreferences _prefs;

  final List<Operation> _operations = [];
  final Map<String, double> _budgets = {};
  Devise devise = Devise.usd;
  ThemeMode theme = ThemeMode.system;
  DateTime mois = DateTime(DateTime.now().year, DateTime.now().month);

  void _lire(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final ops = (j['operations'] as List)
        .map((e) => Operation.fromJson(e as Map<String, dynamic>))
        .toList();
    final budgets = (j['budgets'] as Map<String, dynamic>)
        .map((k, v) => MapEntry(k, (v as num).toDouble()));
    final d = Devise.values.byName(j['devise'] as String);
    final t = ThemeMode.values.byName(j['theme'] as String);
    _operations
      ..clear()
      ..addAll(ops);
    _budgets
      ..clear()
      ..addAll(budgets);
    devise = d;
    theme = t;
  }

  String exporter() => jsonEncode({
        'operations': _operations.map((o) => o.toJson()).toList(),
        'budgets': _budgets,
        'devise': devise.name,
        'theme': theme.name,
      });

  bool importer(String raw) {
    try {
      _lire(raw);
    } catch (_) {
      return false;
    }
    _sauver();
    return true;
  }

  void _sauver() {
    _prefs.setString(_cle, exporter());
    notifyListeners();
  }

  List<Operation> operationsDu(DateTime m) => _operations
      .where((o) => o.devise == devise && o.date.year == m.year && o.date.month == m.month)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  double total(DateTime m, {required bool revenu}) => operationsDu(m)
      .where((o) => o.revenu == revenu)
      .fold(0.0, (s, o) => s + o.montant);

  Map<String, double> depensesParCategorie(DateTime m) {
    final r = <String, double>{};
    for (final o in operationsDu(m).where((o) => !o.revenu)) {
      r[o.categorieId] = (r[o.categorieId] ?? 0) + o.montant;
    }
    return r;
  }

  double? budget(String categorieId) => _budgets['${devise.name}:$categorieId'];

  void definirBudget(String categorieId, double? v) {
    final k = '${devise.name}:$categorieId';
    if (v == null || v <= 0) {
      _budgets.remove(k);
    } else {
      _budgets[k] = v;
    }
    _sauver();
  }

  void enregistrer(Operation op) {
    _operations.removeWhere((o) => o.id == op.id);
    _operations.add(op);
    _sauver();
  }

  void supprimer(Operation op) {
    _operations.removeWhere((o) => o.id == op.id);
    _sauver();
  }

  void changerDevise(Devise d) {
    devise = d;
    _sauver();
  }

  void changerTheme(ThemeMode t) {
    theme = t;
    _sauver();
  }

  void changerMois(int delta) {
    mois = DateTime(mois.year, mois.month + delta);
    notifyListeners();
  }
}
