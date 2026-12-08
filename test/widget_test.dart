import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masroufi/main.dart';

void main() {
  testWidgets('Masroufi app renders Accueil and navigates across all 4 tabs and Quick Add',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MasroufiApp(requireAuth: false));
    await tester.pumpAndSettle();

    // Accueil screen
    expect(find.text('Masroufi'), findsOneWidget);
    expect(find.text('SOLDE RESTANT'), findsOneWidget);
    expect(find.text('1 480 MAD'), findsOneWidget);
    expect(find.text('Gestion des Revenus'), findsOneWidget);
    expect(find.text('Dernières Dépenses'), findsOneWidget);

    // Navigate to Catégories
    await tester.tap(find.text('Catégories'));
    await tester.pumpAndSettle();
    expect(find.text('Courantes'), findsOneWidget);
    expect(find.text('Provisions'), findsOneWidget);

    // Switch to Provisions
    await tester.tap(find.text('Provisions'));
    await tester.pumpAndSettle();
    expect(find.text('Provisions mensualisées'), findsOneWidget);

    // Navigate to Planif.
    await tester.tap(find.text('Planif.'));
    await tester.pumpAndSettle();
    expect(find.text('Planification & Historique'), findsOneWidget);
    expect(find.text('Plafonds mensuels'), findsOneWidget);

    // Navigate to Stats
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Statistiques'), findsOneWidget);
    expect(find.text('Comparer deux mois'), findsOneWidget);

    // Open Ajout Rapide via centered FAB
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Ajout Rapide'), findsOneWidget);
    expect(find.text('Enregistrer'), findsOneWidget);
  });

  testWidgets('Mobile 360x780 viewport renders without overflow and toggles alert SnackBar accurately',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MasroufiApp(requireAuth: false));
    await tester.pumpAndSettle();

    // Switch across all tabs including Stats bar chart
    await tester.tap(find.text('Catégories'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Barres'));
    await tester.pumpAndSettle();

    // Navigate to Planif. and toggle alert on first category (Nourriture: true -> false)
    await tester.tap(find.text('Planif.'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('Alerte désactivée pour Nourriture'), findsOneWidget);

    // Open Quick Add modal on 360x780 viewport
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Ajout Rapide'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // Return to Accueil and open Alerts & Income sheets
    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Alertes & Contrôles Démo'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gérer'));
    await tester.pumpAndSettle();
    expect(find.text('Revenu Fixe Mensuel (MAD)'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('Bottom add-category button, Stats PDF/CSV export sheet, and AI Coach work on 360x780',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MasroufiApp(requireAuth: false));
    await tester.pumpAndSettle();

    // 1. Catégories: scroll to bottom and tap "Ajouter une nouvelle catégorie"
    await tester.tap(find.text('Catégories'));
    await tester.pumpAndSettle();

    final bottomAddFinder = find.byKey(const Key('add_category_bottom_button'));
    await tester.scrollUntilVisible(
      bottomAddFinder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(bottomAddFinder, findsOneWidget);
    await tester.tap(bottomAddFinder);
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle catégorie'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // 2. Stats: open export sheet (PDF & CSV)
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    final exportBtn = find.byKey(const Key('stats_export_button'));
    expect(exportBtn, findsOneWidget);
    await tester.tap(exportBtn);
    await tester.pumpAndSettle();
    expect(find.text('Télécharger en PDF (.pdf)'), findsOneWidget);
    expect(find.text('Télécharger en CSV (.csv)'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // 3. Stats: trigger AI Monthly Financial Coach inside "Comparer deux mois"
    final coachBtn = find.byKey(const Key('analyze_coach_button'));
    await tester.scrollUntilVisible(
      coachBtn,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(coachBtn);
    await tester.pumpAndSettle();

    expect(find.text('Points forts & réussites'), findsOneWidget);
    expect(find.text('Conseils pour le mois prochain'), findsOneWidget);
    expect(find.textContaining('Catégorie à surveiller :'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('Auth flow (Admin + 9 users), Admin console, Couple Foyer & Objectifs work on 360x780',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MasroufiApp());
    await tester.pumpAndSettle();

    // 1. Auth screen displays Admin + 9 standard users
    expect(find.text('Accès rapide (1 Admin + 9 Utilisateurs)'), findsOneWidget);
    expect(find.byKey(const Key('quick_login_admin')), findsOneWidget);
    expect(find.byKey(const Key('quick_login_u1')), findsOneWidget);
    expect(find.byKey(const Key('quick_login_u9')), findsOneWidget);

    // Log in as Admin via quick login
    await tester.tap(find.byKey(const Key('quick_login_admin')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('top_admin_button')), findsOneWidget);

    // Open Admin Console
    await tester.tap(find.byKey(const Key('top_admin_button')));
    await tester.pumpAndSettle();
    expect(find.text('Console Administrateur'), findsOneWidget);
    expect(find.text('Utilisateurs (10)'), findsOneWidget);

    // Return and log out to switch to Amine (u1)
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('user_foyer_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();

    // Sign in as Amine using form
    await tester.tap(find.byKey(const Key('auth_submit_button')));
    await tester.pumpAndSettle();
    expect(find.text('1 480 MAD'), findsOneWidget);

    // 2. Combine Amine (u1) + Salma (u2) into a Couple / Foyer
    await tester.tap(find.byKey(const Key('open_foyer_chip')));
    await tester.pumpAndSettle();
    final salmaChip = find.byKey(const Key('pair_with_u2'));
    await tester.scrollUntilVisible(
      salmaChip,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(salmaChip);
    await tester.pumpAndSettle();

    // Combined view shows Foyer mode & updated combined balance (13500 + 10100 = 23600)
    expect(find.byKey(const Key('dissociate_couple_button')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.text('23 600 MAD'), findsOneWidget);

    // Toggle back to personal view on Accueil
    await tester.tap(find.byKey(const Key('toggle_foyer_mode_chip')));
    await tester.pumpAndSettle();
    expect(find.text('1 480 MAD'), findsOneWidget);

    // 3. Open Objectifs screen, create a new objectif & contribute
    final openObjBtn = find.byKey(const Key('accueil_open_objectifs_button'));
    await tester.scrollUntilVisible(
      openObjBtn,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(openObjBtn);
    await tester.pumpAndSettle();
    expect(find.text('Mes Objectifs & Projets'), findsOneWidget);

    await tester.tap(find.byKey(const Key('objectifs_add_appbar_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('objectif_title_field')),
      'Voyage Japon',
    );
    await tester.enterText(
      find.byKey(const Key('objectif_target_field')),
      '30000',
    );
    final saveObjBtn = find.byKey(const Key('save_objectif_button'));
    await tester.ensureVisible(saveObjBtn);
    await tester.tap(saveObjBtn);
    await tester.pumpAndSettle();

    expect(find.text('Voyage Japon'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
