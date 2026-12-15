import 'dart:async';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MonApp());

const vert = Color(0xFF1E9E5A);
const vertFonce = Color(0xFF062D1A);
const or_ = Color(0xFFC9A227);
const fond = Color(0xFF0A120E);
const carte = Color(0xFF16211B);

class MonApp extends StatelessWidget {
  const MonApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Conformité Minière RDC',
        themeMode: ThemeMode.dark,
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: const ColorScheme.dark(primary: vert, secondary: or_, surface: carte),
          scaffoldBackgroundColor: fond,
          cardTheme: CardThemeData(
            color: carte,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFF24352A)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: carte,
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF24352A)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: vert, width: 1.6),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: vert,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          chipTheme: ChipThemeData(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          navigationBarTheme: const NavigationBarThemeData(
            backgroundColor: Color(0xFF101A14),
            indicatorColor: vertFonce,
            height: 72,
          ),
        ),
        home: const Splash(),
      );
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 700),
            pageBuilder: (_, __, ___) => const Accueil(),
            transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFF04150C), vertFonce, Color(0xFF0A120E)])),
          child: Center(
            child: FadeTransition(
              opacity: c,
              child: ScaleTransition(
                scale: CurvedAnimation(parent: c, curve: Curves.easeOutBack),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [BoxShadow(color: vert.withOpacity(.35), blurRadius: 40, spreadRadius: 4)],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: Image.asset('assets/icon.png', width: 140, height: 140, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text('CONFORMITÉ\nMINIÈRE RDC',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 33,
                          fontWeight: FontWeight.bold, letterSpacing: 3, height: 1.25)),
                  const SizedBox(height: 18),
                  const SizedBox(width: 70, child: Divider(color: or_, thickness: 3)),
                  const SizedBox(height: 18),
                  const Text('Inspecter. Vérifier. Valider.',
                      style: TextStyle(color: Colors.white70, fontSize: 17, letterSpacing: 1)),
                ]),
              ),
            ),
          ),
        ),
      );
}

const blocs = <String, List<List<Object>>>{
  'Droit de traiter': [
    ['La catégorie correspond au produit ?', 'Art. 2', true],
    ["L'agrément est-il encore valide ?", 'Art. 3 et 15', true],
    ["L'agrément couvre-t-il cette substance ?", 'Art. 3', false],
    ["L'agrément couvre-t-il cette zone ?", 'Art. 3', false],
    ["L'audit des 2 ans a-t-il été fait ?", 'Art. 15', false],
    ['Ancienne usine : acheteurs agréés ?', 'Art. 28', false],
    ['Aucun dirigeant interdit ?', 'Art. 5', false],
  ],
  'Usine en règle': [
    ['Personnel qualifié présent ?', 'Art. 4', false],
    ["Valeur ajoutée au pays d'au moins 35% ?", 'Art. 4', false],
    ['Équipements conformes et en état ?', 'Art. 16', false],
    ['Environnement respecté ?', 'Art. 16', false],
    ['Usine construite et en activité ?', 'Art. 23', false],
    ['Communautés locales respectées ?', 'Art. 23', false],
    ['Aucun danger pour la vie ou la santé ?', 'Art. 26', true],
  ],
  'Provenance': [
    ['Minerai acheté chez des sources légales ?', 'Art. 19', false],
    ['Acheteur officiel agréé et identifié ?', 'Art. 20', false],
  ],
  'Rapports': [
    ['Rapport mensuel déposé sous 10 jours ?', 'Art. 24', false],
    ['Rapport annuel déposé sous 90 jours ?', 'Art. 24', false],
    ['Déclarations quantités, qualités, provenance à jour ?', 'Art. 24', false],
  ],
  'Argent': [
    ['Redevance annuelle payée ?', 'Art. 23', true],
    ["Taxes en règle, pas d'arriérés ?", 'Art. 16', false],
    ['Argent des exportations rapatrié ?', 'Art. 21', false],
  ],
};

final questions = [
  for (final e in blocs.entries)
    for (final q in e.value) {'bloc': e.key, 'texte': q[0], 'article': q[1], 'bloquante': q[2]}
];

const articles = [
  ['Définitions', "Ce qu'on appelle entité de traitement et entrepôt.", 'Éviter les confusions sur qui est concerné.', "Mauvaise classification de l'activité."],
  ['Les 3 catégories', 'A concentré, B métal pur, C pierres précieuses. A ne peut pas exporter son concentré de cuivre.', 'Garder la transformation au pays.', 'Exportation interdite, saisie du lot.'],
  ['Agrément obligatoire', 'Agrément du Ministre, pour une substance et une zone précise.', 'Contrôler qui traite quoi et où.', 'Fermeture, activité illégale.'],
  ["Conditions d'agrément", 'Société légale, moyens, étude environnementale, personnel qualifié, 35% de valeur ajoutée.', 'Garantir une usine sérieuse.', "Refus ou retrait de l'agrément."],
  ['Personnes interdites', 'Fonctionnaires, militaires, policiers, magistrats, condamnés miniers.', "Éviter les conflits d'intérêts.", "Annulation de l'agrément."],
  ['Dépôt de la demande', '4 exemplaires à la Direction de Métallurgie.', 'Tracer la demande.', 'Dossier non recevable.'],
  ['Pièces du dossier', 'Liste des pièces, complétude confirmée sous 5 jours.', 'Dossier complet avant étude.', 'Retard ou rejet.'],
  ['Frais de dépôt', 'Payés au Trésor, non remboursables.', "Financer l'étude.", 'Demande non traitée.'],
  ['Étude technique', '45 jours ouvrables maximum.', 'Éviter les dossiers bloqués.', "Recours contre l'administration."],
  ['Deux avis', 'Technique et environnemental. Silence environnement sous 30 jours vaut oui.', 'Protéger la technique et la nature.', "Pas d'agrément si avis négatif."],
  ['Paiement après avis', "Taxe d'agrément et redevance annuelle si avis bons.", 'Régulariser avant de commencer.', 'Agrément non délivré.'],
  ['Étude environnementale', 'Selon le Règlement Minier.', 'Prévenir la pollution.', 'Sanctions environnementales.'],
  ['Complément', 'Demandé une seule fois, réponse sous 7 jours.', 'Compléter sans traîner.', 'Dossier classé.'],
  ['Transmission au Ministre', 'Dossier complet transmis sous 5 jours.', 'Décision rapide.', 'Retard de signature.'],
  ['Durée et audit', 'Agrément 4 ans, audit environnemental et rapport technique après 2 ans.', 'Vérifier en cours de route.', 'Non-renouvellement.'],
  ['Renouvellement', 'Être en règle : taxes, environnement, équipements, contrats.', 'Ne renouveler que les usines propres.', 'Refus de renouvellement.'],
  ['Délai de renouvellement', 'Demande entre 6 et 3 mois avant expiration.', 'Éviter le vide juridique.', 'Expiration et arrêt.'],
  ['Pièces de renouvellement', 'Dont les audits.', 'Prouver la conformité.', 'Dossier incomplet.'],
  ['Sources légales', 'Minerai acheté uniquement chez des sources légales.', 'Couper le minerai volé ou illégal.', 'Saisie, sanctions pénales.'],
  ['Acheteur officiel', "Seul lui achète la production artisanale pour l'usine.", "Tracer l'artisanal.", 'Achat illégal, sanctions.'],
  ['Rapatriement', "L'argent des exportations doit revenir au Congo.", 'Faire profiter le pays des devises.', 'Sanctions de change.'],
  ['Inspection', "L'État inspecte, visite programmée ou surprise.", 'Vérifier la réalité du terrain.', "Refus d'accès sanctionné."],
  ["Perte de l'agrément", 'Pas de construction sous 12 mois, redevance impayée, communautés non respectées.', 'Éliminer les agréments dormants.', 'Retrait définitif.'],
  ['Rapports obligatoires', 'Mensuel sous 10 jours, annuel sous 90 jours, quantités, qualités, provenance, taxes.', 'Suivre la production réelle.', 'Amendes, suspension.'],
  ['Sanctions', 'Selon le Code Minier.', 'Punir les manquements.', 'Amendes, prison selon le cas.'],
  ['Suspension immédiate', 'Si danger pour la vie ou la santé.', "Protéger les personnes d'abord.", "Arrêt immédiat de l'usine."],
  ['Litiges', 'Recours administratif, judiciaire ou arbitral.', 'Régler les conflits légalement.', 'Décision imposée.'],
  ['Anciennes usines', "Agrément gardé jusqu'à expiration, acheteurs à faire agréer.", 'Transition en douceur.', 'Acheteurs illégaux.'],
  ['Abrogation', 'Anciens arrêtés de 2007 et 2019 annulés.', 'Un seul texte de référence.', 'Anciennes règles inapplicables.'],
  ['Entrée en vigueur', 'Le 19 avril 2023, jour de signature.', "Savoir depuis quand ça s'applique.", 'Sanctions dès cette date.'],
];

class Accueil extends StatefulWidget {
  const Accueil({super.key});
  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {
  int vue = 0;
  List<Map<String, dynamic>> societes = [];
  List<Map<String, dynamic>> inspections = [];
  List<Map<String, dynamic>> sauvegardes = [];
  int? inspActive;
  String recherche = '';
  String rechercheArticle = '';
  final nomC = TextEditingController();
  final subC = TextEditingController();
  final zoneC = TextEditingController();
  final agrC = TextEditingController();
  final expC = TextEditingController();
  String categorie = 'A';
  int? socEdit;

  @override
  void initState() {
    super.initState();
    charger();
  }

  Future<void> charger() async {
    final p = await SharedPreferences.getInstance();
    final base = p.getString('base');
    final sauv = p.getString('sauvegardes');
    if (!mounted) return;
    setState(() {
      if (base != null) appliquer(jsonDecode(base));
      if (sauv != null) {
        sauvegardes = List<Map<String, dynamic>>.from(
            (jsonDecode(sauv) as List).map((e) => Map<String, dynamic>.from(e)));
      }
    });
  }

  void appliquer(Map<String, dynamic> d) {
    societes = List<Map<String, dynamic>>.from(
        ((d['societes'] ?? []) as List).map((e) => Map<String, dynamic>.from(e)));
    inspections = List<Map<String, dynamic>>.from(
        ((d['inspections'] ?? []) as List).map((e) => Map<String, dynamic>.from(e)));
    inspActive = inspections.isEmpty ? null : inspections.last['id'];
  }

  Map<String, dynamic> get base => {'societes': societes, 'inspections': inspections};

  Future<void> persister() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('base', jsonEncode(base));
    await p.setString('sauvegardes', jsonEncode(sauvegardes));
  }

  Map<String, dynamic>? get ins => inspections.where((x) => x['id'] == inspActive).firstOrNull;
  Map<String, dynamic>? societeDe(Map<String, dynamic> i) =>
      societes.where((s) => s['id'] == i['societeId']).firstOrNull;

  String verdict(Map<String, dynamic> i) {
    final r = Map<String, dynamic>.from(i['reponses'] ?? {});
    for (var k = 0; k < questions.length; k++) {
      if (questions[k]['bloquante'] == true && r['$k'] == 'Non') return 'BLOQUÉ';
    }
    if (r.length < 22 || r.values.contains('Non') || r.values.contains('À vérifier')) return 'À VÉRIFIER';
    return 'EN RÈGLE';
  }

  int score(Map<String, dynamic> i) {
    final r = Map<String, dynamic>.from(i['reponses'] ?? {});
    return (r.values.where((v) => v == 'Oui').length / 22 * 100).round();
  }

  Color couleur(String v) =>
      v == 'EN RÈGLE' ? Colors.greenAccent : v == 'BLOQUÉ' ? Colors.redAccent : Colors.orangeAccent;

  void message(String t) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t), behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      );

  Future<bool> confirmer(String t, [String bouton = 'Supprimer']) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Text(t),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(bouton)),
          ],
        ),
      ) ??
      false;

  Widget titre(String t) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 14),
        child: Row(children: [
          Container(width: 5, height: 24, decoration: BoxDecoration(
              color: or_, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 12),
          Text(t, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white)),
        ]),
      );

  Future<void> sauvegarderNommee() async {
    final c = TextEditingController(
        text: 'Sauvegarde du ${DateTime.now().toIso8601String().substring(0, 10)}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Nommer la sauvegarde'),
        content: TextField(controller: c, autofocus: true,
            decoration: const InputDecoration(labelText: 'Nom de la sauvegarde')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sauvegarder')),
        ],
      ),
    );
    if (ok != true || c.text.trim().isEmpty) return;
    setState(() => sauvegardes.insert(0, {
          'nom': c.text.trim(),
          'date': DateTime.now().toIso8601String().substring(0, 16).replaceAll('T', ' '),
          'data': base,
        }));
    await persister();
    message('Sauvegarde "${c.text.trim()}" enregistrée');
  }

  Future<void> ouvrirSauvegarde(Map<String, dynamic> s) async {
    if (!await confirmer('Ouvrir la sauvegarde "${s['nom']}" ? Les données actuelles seront remplacées.', 'Ouvrir')) return;
    setState(() => appliquer(Map<String, dynamic>.from(s['data'])));
    await persister();
    message('Sauvegarde "${s['nom']}" ouverte');
  }

  Widget listeSauvegardes() => Column(children: [
        titre('Mes sauvegardes'),
        if (sauvegardes.isEmpty)
          const Padding(padding: EdgeInsets.only(bottom: 14),
              child: Text('Aucune sauvegarde nommée pour le moment.')),
        for (final s in sauvegardes)
          Card(child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            leading: const CircleAvatar(backgroundColor: vertFonce, child: Icon(Icons.save, color: or_)),
            title: Text('${s['nom']}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${s['date']}'),
            trailing: Wrap(children: [
              IconButton(icon: const Icon(Icons.folder_open, color: vert),
                  tooltip: 'Ouvrir', onPressed: () => ouvrirSauvegarde(s)),
              IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () async {
                    if (!await confirmer('Supprimer la sauvegarde "${s['nom']}" ?')) return;
                    setState(() => sauvegardes.remove(s));
                    await persister();
                  }),
            ]),
          )),
      ]);

  Widget vueBord() {
    final vs = inspections.map(verdict).toList();
    Widget compteur(IconData ic, String n, String l, Color c) => Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              gradient: LinearGradient(colors: [c, c.withOpacity(.6)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(20)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(ic, color: Colors.white70, size: 26),
            const SizedBox(height: 8),
            Text(n, style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(l, style: const TextStyle(color: Colors.white70)),
          ]),
        );
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 30), children: [
      GridView.count(crossAxisCount: 2, shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 1.45, children: [
        compteur(Icons.business, '${societes.length}', 'Sociétés', const Color(0xFF0B4F2E)),
        compteur(Icons.fact_check, '${inspections.length}', 'Inspections', const Color(0xFF123B2A)),
        compteur(Icons.verified, '${vs.where((v) => v == 'EN RÈGLE').length}', 'En règle', const Color(0xFF1B7A43)),
        compteur(Icons.block, '${vs.where((v) => v == 'BLOQUÉ').length}', 'Bloquées', const Color(0xFF8E1F1F)),
      ]),
      const SizedBox(height: 22),
      TextField(
        decoration: const InputDecoration(labelText: 'Rechercher une société', prefixIcon: Icon(Icons.search)),
        onChanged: (v) => setState(() => recherche = v.toLowerCase()),
      ),
      titre('Sociétés'),
      for (final s in societes.where((s) => '${s['nom']}'.toLowerCase().contains(recherche)))
        Card(child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          leading: CircleAvatar(backgroundColor: vertFonce,
              child: Text('${s['categorie']}', style: const TextStyle(color: or_, fontWeight: FontWeight.bold))),
          title: Text('${s['nom']}', style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Padding(padding: const EdgeInsets.only(top: 4),
              child: Text('${s['substance']} • ${s['zone']}')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => setState(() { chargerSociete(s); vue = 1; }),
        )),
      listeSauvegardes(),
    ]);
  }

  void chargerSociete(Map<String, dynamic> s) {
    socEdit = s['id'];
    nomC.text = s['nom'] ?? '';
    subC.text = s['substance'] ?? '';
    zoneC.text = s['zone'] ?? '';
    agrC.text = s['agrement'] ?? '';
    expC.text = s['expiration'] ?? '';
    categorie = s['categorie'] ?? 'A';
  }

  Widget vueCreation() {
    Widget champ(TextEditingController c, String l) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TextField(controller: c, decoration: InputDecoration(labelText: l)),
        );
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 30), children: [
      Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [
        Text(socEdit == null ? 'Créer la société' : 'Modifier la société',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 22),
        champ(nomC, 'Nom de la société'),
        DropdownButtonFormField<String>(
          value: categorie,
          decoration: const InputDecoration(labelText: 'Catégorie'),
          items: ['A', 'B', 'C'].map((c) => DropdownMenuItem(value: c, child: Text('Catégorie $c'))).toList(),
          onChanged: (v) => setState(() => categorie = v!),
        ),
        const SizedBox(height: 16),
        champ(subC, 'Substance'),
        champ(zoneC, 'Zone'),
        champ(agrC, "Numéro d'agrément"),
        champ(expC, "Expiration de l'agrément (AAAA-MM-JJ)"),
        const SizedBox(height: 6),
        Wrap(spacing: 12, runSpacing: 12, children: [
          FilledButton.icon(icon: const Icon(Icons.save), onPressed: sauverSociete, label: const Text('Enregistrer')),
          if (socEdit != null) ...[
            OutlinedButton(onPressed: () => setState(() {
                  socEdit = null;
                  nomC.clear(); subC.clear(); zoneC.clear(); agrC.clear(); expC.clear();
                }), child: const Text('Nouvelle société')),
            FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.red.shade800),
                onPressed: supprimerSociete, child: const Text('Supprimer')),
          ],
        ]),
      ]))),
      titre('Sociétés'),
      for (final s in societes)
        Card(child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          leading: CircleAvatar(backgroundColor: vertFonce,
              child: Text('${s['categorie']}', style: const TextStyle(color: or_, fontWeight: FontWeight.bold))),
          title: Text('${s['nom']}', style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Padding(padding: const EdgeInsets.only(top: 4),
              child: Text('${s['substance']} • ${s['zone']}')),
          trailing: Wrap(children: [
            IconButton(icon: const Icon(Icons.edit), onPressed: () => setState(() => chargerSociete(s))),
            IconButton(icon: const Icon(Icons.add_circle, color: vert),
                tooltip: 'Nouvelle inspection', onPressed: () => creerInspection(s['id'])),
          ]),
        )),
      titre('Inspections'),
      for (final i in inspections)
        Card(child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          title: Text('${societeDe(i)?['nom'] ?? '?'} : ${i['date']}'),
          subtitle: Padding(padding: const EdgeInsets.only(top: 4),
              child: Text('${verdict(i)} (${score(i)}%)',
                  style: TextStyle(color: couleur(verdict(i)), fontWeight: FontWeight.bold))),
          trailing: Wrap(children: [
            IconButton(icon: const Icon(Icons.question_answer), onPressed: () => setState(() { inspActive = i['id']; vue = 2; })),
            IconButton(icon: const Icon(Icons.description), onPressed: () => setState(() { inspActive = i['id']; vue = 3; })),
            IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => supprimerInspection(i['id'])),
          ]),
        )),
    ]);
  }

  Future<void> sauverSociete() async {
    if (nomC.text.trim().isEmpty) return message('Nom obligatoire');
    final d = {'nom': nomC.text.trim(), 'categorie': categorie, 'substance': subC.text.trim(),
      'zone': zoneC.text.trim(), 'agrement': agrC.text.trim(), 'expiration': expC.text.trim()};
    setState(() {
      if (socEdit != null) {
        societes.firstWhere((s) => s['id'] == socEdit).addAll(d);
      } else {
        socEdit = DateTime.now().millisecondsSinceEpoch;
        societes.add({'id': socEdit, ...d});
      }
    });
    await persister();
    message('Société enregistrée');
  }

  Future<void> supprimerSociete() async {
    if (!await confirmer('Supprimer cette société et ses inspections ?')) return;
    setState(() {
      societes.removeWhere((s) => s['id'] == socEdit);
      inspections.removeWhere((i) => i['societeId'] == socEdit);
      socEdit = null;
      nomC.clear(); subC.clear(); zoneC.clear(); agrC.clear(); expC.clear();
    });
    await persister();
  }

  Future<void> creerInspection(int societeId) async {
    final i = {'id': DateTime.now().millisecondsSinceEpoch, 'societeId': societeId,
      'date': DateTime.now().toIso8601String().substring(0, 10), 'inspecteur': '',
      'reponses': <String, dynamic>{}, 'remarques': <String, dynamic>{}};
    setState(() { inspections.add(i); inspActive = i['id'] as int; vue = 2; });
    await persister();
  }

  Future<void> supprimerInspection(int id) async {
    if (!await confirmer('Supprimer cette inspection ?')) return;
    setState(() => inspections.removeWhere((i) => i['id'] == id));
    await persister();
  }

  Widget vueQuestions() {
    final i = ins;
    if (i == null) {
      return const Center(child: Padding(padding: EdgeInsets.all(28),
          child: Text("Crée d'abord une société puis une inspection dans le module Création.",
              textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.5))));
    }
    final r = Map<String, dynamic>.from(i['reponses'] ?? {});
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 30), children: [
      Text('${societeDe(i)?['nom'] ?? ''} : ${i['date']}',
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Colors.white)),
      const SizedBox(height: 18),
      TextFormField(
          key: const ValueKey('inspecteur'),
          initialValue: i['inspecteur'] ?? '',
          decoration: const InputDecoration(labelText: "Nom de l'inspecteur"),
          onChanged: (v) { i['inspecteur'] = v; persister(); }),
      for (var k = 0; k < questions.length; k++) ...[
        if (k == 0 || questions[k]['bloc'] != questions[k - 1]['bloc'])
          titre('${questions[k]['bloc']}'),
        Card(
          key: ValueKey('question-$k'),
          child: Padding(padding: const EdgeInsets.all(20), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Q${k + 1}. ${questions[k]['texte']} (${questions[k]['article']})${questions[k]['bloquante'] == true ? '  BLOQUANTE' : ''}',
                  style: TextStyle(fontSize: 16, height: 1.4, fontWeight: FontWeight.w600,
                      color: questions[k]['bloquante'] == true ? Colors.redAccent : Colors.white)),
              const SizedBox(height: 16),
              Wrap(spacing: 10, runSpacing: 10, children: [
                for (final rep in ['Oui', 'Non', 'À vérifier'])
                  ChoiceChip(label: Text(rep), selected: r['$k'] == rep,
                      selectedColor: rep == 'Oui' ? Colors.green.shade800
                          : rep == 'Non' ? Colors.red.shade800 : Colors.orange.shade800,
                      onSelected: (_) { setState(() => (i['reponses'] as Map)['$k'] = rep); persister(); }),
              ]),
              const SizedBox(height: 16),
              TextFormField(
                  key: ValueKey('remarque-$k'),
                  initialValue: (i['remarques'] as Map)['$k'] ?? '',
                  decoration: const InputDecoration(labelText: 'Remarque / preuve'),
                  onChanged: (v) { (i['remarques'] as Map)['$k'] = v; persister(); }),
            ])),
        ),
      ],
    ]);
  }

  Widget vueRapport() {
    if (inspections.isEmpty) {
      return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 30), children: [
        const Padding(padding: EdgeInsets.all(24), child: Text('Aucune inspection.', textAlign: TextAlign.center)),
        FilledButton.icon(icon: const Icon(Icons.save), onPressed: sauvegarderNommee,
            label: const Text('Sauvegarder avec un nom')),
        listeSauvegardes(),
      ]);
    }
    inspActive ??= inspections.last['id'];
    final i = ins ?? inspections.last;
    final s = societeDe(i);
    final r = Map<String, dynamic>.from(i['reponses'] ?? {});
    final rem = Map<String, dynamic>.from(i['remarques'] ?? {});
    final v = verdict(i);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 30), children: [
      DropdownButtonFormField<int>(
        value: i['id'],
        decoration: const InputDecoration(labelText: 'Choisir le rapport'),
        items: inspections.map((x) => DropdownMenuItem<int>(value: x['id'],
            child: Text('${societeDe(x)?['nom'] ?? '?'} : ${x['date']}'))).toList(),
        onChanged: (val) => setState(() => inspActive = val),
      ),
      const SizedBox(height: 20),
      Card(child: Column(children: [
        Container(width: double.infinity, padding: const EdgeInsets.all(22),
            decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [vertFonce, Color(0xFF0B4F2E)]),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(14),
                  child: Image.asset('assets/icon.png', width: 62, height: 62, fit: BoxFit.cover)),
              const SizedBox(width: 18),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text("RAPPORT D'INSPECTION",
                    style: TextStyle(color: or_, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                const SizedBox(height: 6),
                Text('${s?['nom'] ?? ''}',
                    style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Catégorie ${s?['categorie']} • ${s?['substance']} • ${s?['zone']}',
                    style: const TextStyle(color: Colors.white70, height: 1.4)),
                Text("Agrément ${s?['agrement']} expire ${s?['expiration']}",
                    style: const TextStyle(color: Colors.white70, height: 1.4)),
                Text('Inspection ${i['date']} par ${i['inspecteur']}',
                    style: const TextStyle(color: Colors.white70, height: 1.4)),
              ])),
            ])),
        Padding(padding: const EdgeInsets.all(22), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Chip(
              label: Text('$v : ${score(i)}%',
                  style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
              backgroundColor: v == 'EN RÈGLE' ? Colors.green.shade800
                  : v == 'BLOQUÉ' ? Colors.red.shade800 : Colors.orange.shade800,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12))),
            const SizedBox(height: 20),
            for (var k = 0; k < questions.length; k++)
              Padding(padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(r['$k'] == 'Oui' ? Icons.check_circle
                        : r['$k'] == 'Non' ? Icons.cancel : Icons.help,
                        color: r['$k'] == 'Oui' ? Colors.greenAccent
                            : r['$k'] == 'Non' ? Colors.redAccent : Colors.orangeAccent, size: 21),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Q${k + 1}. ${questions[k]['texte']} (${questions[k]['article']}) : ${r['$k'] ?? 'Sans réponse'}'
                        '${rem['$k'] != null && rem['$k'] != '' ? '\n${rem['$k']}' : ''}',
                        style: const TextStyle(height: 1.45))),
                  ])),
          ])),
      ])),
      const SizedBox(height: 8),
      Wrap(spacing: 12, runSpacing: 12, children: [
        FilledButton.icon(icon: const Icon(Icons.picture_as_pdf),
            label: const Text('PDF : lire et imprimer'), onPressed: () => pdfRapport(i, s, 0)),
        FilledButton.icon(icon: const Icon(Icons.save_alt),
            label: const Text('Enregistrer le PDF'), onPressed: () => pdfRapport(i, s, 2)),
        FilledButton.icon(icon: const Icon(Icons.share),
            label: const Text('Partager le PDF'), onPressed: () => pdfRapport(i, s, 1)),
        FilledButton.icon(icon: const Icon(Icons.save),
            label: const Text('Sauvegarder avec un nom'), onPressed: sauvegarderNommee),
        OutlinedButton.icon(icon: const Icon(Icons.verified),
            label: const Text('Validité (outil 2)'),
            onPressed: () => copier(jsonEncode({'societe': s, 'inspection': i, 'verdict': v, 'score': score(i)}))),
        OutlinedButton.icon(icon: const Icon(Icons.upload),
            label: const Text('Exporter la base'), onPressed: () => copier(jsonEncode(base))),
        OutlinedButton.icon(icon: const Icon(Icons.download),
            label: const Text('Importer une base'), onPressed: importerBase),
      ]),
      listeSauvegardes(),
    ]);
  }

  Future<void> pdfRapport(Map<String, dynamic> i, Map<String, dynamic>? s, int mode) async {
    final logoBytes = (await rootBundle.load('assets/icon.png')).buffer.asUint8List();
    final logo = pw.MemoryImage(logoBytes);
    final doc = pw.Document();
    final r = Map<String, dynamic>.from(i['reponses'] ?? {});
    final rem = Map<String, dynamic>.from(i['remarques'] ?? {});
    final v = verdict(i);
    final cv = v == 'EN RÈGLE' ? PdfColors.green700
        : v == 'BLOQUÉ' ? PdfColors.red700 : PdfColors.orange700;
    const pv = PdfColor.fromInt(0xFF0B4F2E);
    const pf = PdfColor.fromInt(0xFF062D1A);
    const po = PdfColor.fromInt(0xFFC9A227);
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      header: (_) => pw.Container(
        padding: const pw.EdgeInsets.all(16),
        decoration: const pw.BoxDecoration(
            gradient: pw.LinearGradient(colors: [pf, pv]),
            borderRadius: pw.BorderRadius.all(pw.Radius.circular(10))),
        child: pw.Row(children: [
          pw.ClipRRect(horizontalRadius: 10, verticalRadius: 10,
              child: pw.Image(logo, width: 58, height: 58)),
          pw.SizedBox(width: 14),
          pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text("RAPPORT D'INSPECTION : CONFORMITE MINIERE RDC",
                style: pw.TextStyle(color: po, fontWeight: pw.FontWeight.bold, fontSize: 11)),
            pw.SizedBox(height: 6),
            pw.Text('${s?['nom'] ?? ''}',
                style: pw.TextStyle(color: PdfColors.white, fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.Text('Categorie ${s?['categorie']} - ${s?['substance']} - ${s?['zone']}',
                style: const pw.TextStyle(color: PdfColors.white)),
            pw.Text("Agrement ${s?['agrement']} expire ${s?['expiration']} | Inspection ${i['date']} par ${i['inspecteur']}",
                style: const pw.TextStyle(color: PdfColors.white, fontSize: 10)),
          ])),
        ]),
      ),
      footer: (ctx) => pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text('Conformite Miniere RDC : Inspecter. Verifier. Valider.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
        pw.Text('Page ${ctx.pageNumber} / ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
      ]),
      build: (_) => [
        pw.SizedBox(height: 16),
        pw.Center(child: pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          decoration: pw.BoxDecoration(color: cv,
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(20))),
          child: pw.Text('$v : ${score(i)}%',
              style: pw.TextStyle(color: PdfColors.white, fontSize: 18, fontWeight: pw.FontWeight.bold)),
        )),
        pw.SizedBox(height: 16),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
          headerDecoration: const pw.BoxDecoration(color: pv),
          cellPadding: const pw.EdgeInsets.all(7),
          oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
          columnWidths: {0: const pw.FlexColumnWidth(5), 1: const pw.FlexColumnWidth(1.4), 2: const pw.FlexColumnWidth(1.6)},
          headers: ['Question', 'Article', 'Reponse'],
          data: [
            for (var k = 0; k < questions.length; k++)
              [
                'Q${k + 1}. ${questions[k]['texte']}'
                    '${rem['$k'] != null && rem['$k'] != '' ? '\nRemarque : ${rem['$k']}' : ''}',
                '${questions[k]['article']}',
                '${r['$k'] ?? 'Sans reponse'}',
              ]
          ],
        ),
        pw.SizedBox(height: 26),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Column(children: [pw.Text('________________________'), pw.Text("Signature de l'inspecteur")]),
          pw.Column(children: [pw.Text('________________________'), pw.Text('Signature de la societe')]),
        ]),
      ],
    ));
    final nomFichier = 'Rapport_${s?['nom'] ?? 'societe'}_${i['date']}.pdf'.replaceAll(' ', '_');
    final bytes = await doc.save();
    if (mode == 1) {
      await Printing.sharePdf(bytes: bytes, filename: nomFichier);
    } else if (mode == 2) {
      final chemin = await FilePicker.saveFile(
        dialogTitle: 'Enregistrer le rapport PDF',
        fileName: nomFichier,
        bytes: bytes,
      );
      if (chemin != null) message('PDF enregistré : $nomFichier');
    } else {
      await Printing.layoutPdf(name: nomFichier, onLayout: (_) async => bytes);
    }
  }

  Future<void> copier(String t) async {
    await Clipboard.setData(ClipboardData(text: t));
    message('Copié. Colle-le dans un fichier pour le garder ou le partager.');
  }

  Future<void> importerBase() async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Importer une base'),
        content: TextField(controller: c, maxLines: 8,
            decoration: const InputDecoration(hintText: 'Colle ici le contenu exporté')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Importer')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      setState(() => appliquer(jsonDecode(c.text)));
      await persister();
      message('Base importée');
    } catch (_) {
      message('Contenu invalide');
    }
  }

  Widget vueArticles() => Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 8), child: TextField(
          decoration: const InputDecoration(
              labelText: 'Rechercher : redevance, audit, provenance...',
              prefixIcon: Icon(Icons.search)),
          onChanged: (v) => setState(() => rechercheArticle = v.toLowerCase()),
        )),
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(20, 10, 20, 30), children: [
          for (var k = 0; k < articles.length; k++)
            if (articles[k].join(' ').toLowerCase().contains(rechercheArticle))
              Card(child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                leading: CircleAvatar(backgroundColor: vertFonce,
                    child: Text('${k + 1}', style: const TextStyle(color: or_, fontSize: 13))),
                title: Text(articles[k][0], style: const TextStyle(fontWeight: FontWeight.bold)),
                children: [Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Text('${articles[k][1]}\n\nPourquoi le suivre : ${articles[k][2]}\n\nSi non suivi : ${articles[k][3]}',
                        style: const TextStyle(height: 1.55)))],
              )),
        ])),
      ]);

  @override
  Widget build(BuildContext context) {
    final i = ins;
    final pages = [vueBord(), vueCreation(), vueQuestions(), vueRapport(), vueArticles()];
    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        toolbarHeight: 68,
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: ClipRRect(borderRadius: BorderRadius.circular(12),
              child: Image.asset('assets/icon.png', fit: BoxFit.cover)),
        ),
        title: const Text('Conformité Minière RDC',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: .5)),
        flexibleSpace: Container(
            decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF04150C), vertFonce]))),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, .02), end: Offset.zero).animate(a),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(vue), child: pages[vue]),
      ),
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        if (vue == 2 && i != null)
          Container(width: double.infinity, color: const Color(0xFF101A14),
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Text('Score : ${score(i)}%  |  ${(i['reponses'] as Map).length}/22  |  ${verdict(i)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: couleur(verdict(i))))),
        NavigationBar(
          selectedIndex: vue,
          onDestinationSelected: (v) => setState(() => vue = v),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard), label: 'Tableau de bord'),
            NavigationDestination(icon: Icon(Icons.add_business), label: 'Création'),
            NavigationDestination(icon: Icon(Icons.question_answer), label: 'Questions'),
            NavigationDestination(icon: Icon(Icons.description), label: 'Rapport'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Articles'),
          ],
        ),
      ]),
    );
  }
}
