import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'form.dart';
import 'models.dart';
import 'store.dart';

class Accueil extends StatefulWidget {
  const Accueil({super.key, required this.store});
  final Store store;

  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {
  int _onglet = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    // ListenableBuilder : la page se redessine à chaque changement des données.
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('life chris', style: Theme.of(context).textTheme.titleLarge),
              Text('Suivi de dépenses', style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
          actions: [
            SegmentedButton<Devise>(
              showSelectedIcon: false,
              segments: [for (final d in Devise.values) ButtonSegment(value: d, label: Text(d.code))],
              selected: {store.devise},
              onSelectionChanged: (s) => store.changerDevise(s.first),
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: switch (_onglet) {
          0 => _Journal(store),
          1 => _Budgets(store),
          2 => _Statistiques(store),
          _ => _Reglages(store),
        },
        floatingActionButton: _onglet == 0
            ? FloatingActionButton.extended(
                onPressed: () => ouvrirFormulaire(context, store),
                icon: const Icon(Icons.add),
                label: const Text('Ajouter'),
              )
            : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _onglet,
          onDestinationSelected: (i) => setState(() => _onglet = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Journal'),
            NavigationDestination(icon: Icon(Icons.savings_outlined), label: 'Budgets'),
            NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Bilan'),
            NavigationDestination(icon: Icon(Icons.tune), label: 'Réglages'),
          ],
        ),
      ),
    );
  }
}

class _SelecteurMois extends StatelessWidget {
  const _SelecteurMois(this.store);
  final Store store;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
              tooltip: 'Mois précédent',
              onPressed: () => store.changerMois(-1),
              icon: const Icon(Icons.chevron_left)),
          Text(DateFormat.yMMMM('fr_FR').format(store.mois),
              style: Theme.of(context).textTheme.titleMedium),
          IconButton(
              tooltip: 'Mois suivant',
              onPressed: () => store.changerMois(1),
              icon: const Icon(Icons.chevron_right)),
        ],
      );
}

class _Journal extends StatelessWidget {
  const _Journal(this.store);
  final Store store;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final ops = store.operationsDu(store.mois);
    final entrees = store.total(store.mois, revenu: true);
    final sorties = store.total(store.mois, revenu: false);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        _SelecteurMois(store),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Solde du mois'),
                FittedBox(
                  child: Text(store.devise.format(entrees - sorties), style: t.textTheme.displaySmall),
                ),
                const Divider(height: 24),
                Text('Entrées : ${store.devise.format(entrees)}',
                    style: TextStyle(color: t.colorScheme.primary)),
                Text('Sorties : ${store.devise.format(sorties)}',
                    style: TextStyle(color: t.colorScheme.tertiary)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (ops.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text('Aucune opération ce mois. Touchez « Ajouter » pour commencer.',
                textAlign: TextAlign.center),
          ),
        for (final o in ops)
          Dismissible(
            key: ValueKey(o.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: t.colorScheme.errorContainer,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete_outline),
            ),
            onDismissed: (_) {
              store.supprimer(o);
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(SnackBar(
                  content: const Text('Opération supprimée'),
                  persist: false,
                  action: SnackBarAction(label: 'Annuler', onPressed: () => store.enregistrer(o)),
                ));
            },
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: o.categorie.couleur,
                foregroundColor: Colors.white,
                child: Icon(o.categorie.icone, size: 20),
              ),
              title: Text(o.note.isEmpty ? o.categorie.nom : o.note,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(DateFormat.MMMEd('fr_FR').format(o.date)),
              trailing: Text(
                '${o.revenu ? '+' : '−'} ${o.devise.format(o.montant)}',
                style: t.textTheme.titleSmall?.copyWith(
                    color: o.revenu ? t.colorScheme.primary : t.colorScheme.onSurface),
              ),
              onTap: () => ouvrirFormulaire(context, store, existante: o),
            ),
          ),
      ],
    );
  }
}

class _Budgets extends StatelessWidget {
  const _Budgets(this.store);
  final Store store;

  Future<void> _modifier(BuildContext context, Categorie c) async {
    var saisie = store.budget(c.id)?.toString() ?? '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Budget mensuel : ${c.nom}'),
        content: TextFormField(
          initialValue: saisie,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
              labelText: 'Montant en ${store.devise.code}', helperText: 'Vide = pas de budget'),
          onChanged: (v) => saisie = v,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Valider')),
        ],
      ),
    );
    if (ok != true) return;
    final texte = saisie.trim();
    final v = lireMontant(texte);
    if (texte.isEmpty || v != null) {
      store.definirBudget(c.id, v);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Montant invalide')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final depenses = store.depensesParCategorie(store.mois);
    final erreur = Theme.of(context).colorScheme.error;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SelecteurMois(store),
        for (final c in categories.where((c) => !c.revenu))
          Builder(builder: (context) {
            final d = depenses[c.id] ?? 0;
            final b = store.budget(c.id);
            final depasse = b != null && d > b;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(c.icone, color: c.couleur),
              title: Text(c.nom),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b == null
                      ? 'Pas de budget · dépensé ${store.devise.format(d)}'
                      : depasse
                          ? 'Dépassé de ${store.devise.format(d - b)}'
                          : 'Reste ${store.devise.format(b - d)} sur ${store.devise.format(b)}'),
                  if (b != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: LinearProgressIndicator(
                        value: (d / b).clamp(0.0, 1.0),
                        minHeight: 6,
                        color: depasse ? erreur : c.couleur,
                      ),
                    ),
                ],
              ),
              onTap: () => _modifier(context, c),
            );
          }),
      ],
    );
  }
}

class _Statistiques extends StatelessWidget {
  const _Statistiques(this.store);
  final Store store;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final parCat = store.depensesParCategorie(store.mois).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = parCat.fold(0.0, (s, e) => s + e.value);
    final mois = [for (var i = 5; i >= 0; i--) DateTime(store.mois.year, store.mois.month - i)];
    final valeurs = [for (final m in mois) store.total(m, revenu: false)];
    final maxi = valeurs.fold(0.0, (a, b) => b > a ? b : a);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SelecteurMois(store),
        Text('Où part l’argent', style: t.textTheme.titleLarge),
        if (parCat.isEmpty) const Text('Pas encore de dépenses ce mois.'),
        for (final e in parCat)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${categorieDe(e.key).nom} · ${store.devise.format(e.value)} '
                    '(${(e.value / total * 100).round()} %)'),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                    value: e.value / total, minHeight: 10, color: categorieDe(e.key).couleur),
              ],
            ),
          ),
        const SizedBox(height: 28),
        Text('Dépenses sur 6 mois', style: t.textTheme.titleLarge),
        const SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < mois.length; i++)
                Expanded(
                  child: Tooltip(
                    message: store.devise.format(valeurs[i]),
                    triggerMode: TooltipTriggerMode.tap,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: maxi == 0 ? 2 : 2 + 120 * valeurs[i] / maxi,
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: i == 5 ? t.colorScheme.tertiary : t.colorScheme.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        Text(DateFormat.MMM('fr_FR').format(mois[i]), style: t.textTheme.labelSmall),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Reglages extends StatelessWidget {
  const _Reglages(this.store);
  final Store store;

  Future<void> _restaurer(BuildContext context) async {
    final messager = ScaffoldMessenger.of(context);
    final texte = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restaurer la sauvegarde ?'),
        content: const Text('Les données actuelles seront remplacées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Restaurer')),
        ],
      ),
    );
    if (ok != true) return;
    messager.showSnackBar(SnackBar(
        content: Text(store.importer(texte)
            ? 'Données restaurées'
            : 'Le presse-papiers ne contient pas une sauvegarde valide')));
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Apparence'),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
              ButtonSegment(value: ThemeMode.light, label: Text('Clair')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Sombre')),
            ],
            selected: {store.theme},
            onSelectionChanged: (s) => store.changerTheme(s.first),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.copy),
            title: const Text('Copier une sauvegarde'),
            subtitle: const Text('À coller dans un message ou une note'),
            onTap: () async {
              final messager = ScaffoldMessenger.of(context);
              await Clipboard.setData(ClipboardData(text: store.exporter()));
              messager.showSnackBar(const SnackBar(content: Text('Sauvegarde copiée')));
            },
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Restaurer depuis le presse-papiers'),
            onTap: () => _restaurer(context),
          ),
        ],
      );
}
