import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'models.dart';
import 'store.dart';

double? lireMontant(String texte) {
  final v = double.tryParse(texte.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.'));
  return v != null && v.isFinite && v > 0 ? v : null;
}

Future<void> ouvrirFormulaire(BuildContext context, Store store, {Operation? existante}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _Formulaire(store: store, existante: existante),
    );

class _Formulaire extends StatefulWidget {
  const _Formulaire({required this.store, this.existante});
  final Store store;
  final Operation? existante;

  @override
  State<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends State<_Formulaire> {
  final _cle = GlobalKey<FormState>();
  late final _montant = TextEditingController(text: widget.existante?.montant.toString() ?? '');
  late final _note = TextEditingController(text: widget.existante?.note ?? '');
  late bool _revenu = widget.existante?.revenu ?? false;
  late String _categorie = widget.existante?.categorieId ?? 'food';
  late DateTime _date = widget.existante?.date ?? DateTime.now();

  @override
  void dispose() {
    _montant.dispose();
    _note.dispose();
    super.dispose();
  }

  void _valider() {
    if (!_cle.currentState!.validate()) return;
    widget.store.enregistrer(Operation(
      id: widget.existante?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      montant: lireMontant(_montant.text)!,
      devise: widget.existante?.devise ?? widget.store.devise,
      categorieId: _categorie,
      date: _date,
      note: _note.text.trim(),
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final devise = widget.existante?.devise ?? widget.store.devise;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _cle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Dépense')),
                ButtonSegment(value: true, label: Text('Revenu')),
              ],
              selected: {_revenu},
              onSelectionChanged: (s) => setState(() {
                _revenu = s.first;
                _categorie = _revenu ? 'salary' : 'food';
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _montant,
              autofocus: widget.existante == null,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Montant (${devise.code})'),
              validator: (v) => lireMontant(v ?? '') == null ? 'Entrez un montant valide' : null,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final c in categories.where((c) => c.revenu == _revenu))
                  ChoiceChip(
                    avatar: Icon(c.icone, size: 18, color: c.couleur),
                    showCheckmark: false,
                    label: Text(c.nom),
                    selected: _categorie == c.id,
                    onSelected: (_) => setState(() => _categorie = c.id),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              maxLength: 60,
              decoration: const InputDecoration(labelText: 'Note (facultatif)'),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.event),
              label: Text(DateFormat.yMMMMd('fr_FR').format(_date)),
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (d != null) setState(() => _date = d);
              },
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _valider, child: const Text('Enregistrer')),
          ],
        ),
      ),
    );
  }
}
