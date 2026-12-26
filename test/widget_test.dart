import 'package:chistiant/models.dart';
import 'package:chistiant/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('les opérations sont calculées et conservées', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final date = DateTime(2026, 12, 10);
    Store(prefs).enregistrer(Operation(
        id: '1', montant: 25, devise: Devise.usd, categorieId: 'food', date: date));

    final relu = Store(prefs);
    expect(relu.total(date, revenu: false), 25);
    expect(relu.importer('n’importe quoi'), false);
    expect(relu.total(date, revenu: false), 25);
  });
}
