import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:signa_ville_daloa/core/constants.dart';
import 'package:signa_ville_daloa/core/utils.dart';
import 'package:signa_ville_daloa/data/models.dart';
import 'package:signa_ville_daloa/widgets/common.dart';

void main() {
  test('ReportStatus.fromCode retrouve le bon statut', () {
    expect(ReportStatus.fromCode('resolu'), ReportStatus.resolu);
    expect(ReportStatus.fromCode('inconnu'), ReportStatus.nouveau);
    expect(ReportStatus.values.length, 8);
  });

  test('Groupes de couleur des statuts', () {
    expect(ReportStatus.nouveau.group, StatusGroup.nouveau);
    expect(ReportStatus.interventionEnCours.group, StatusGroup.enCours);
    expect(ReportStatus.cloture.group, StatusGroup.resolu);
  });

  test('Validation des formulaires', () {
    expect(Validators.name('', 'Le nom'), isNotNull);
    expect(Validators.name('Koné', 'Le nom'), isNull);
    expect(Validators.phone(''), isNull);
    expect(Validators.phone('0700000000'), isNull);
    expect(Validators.phone('abc'), isNotNull);
    expect(Validators.description('court'), isNotNull);
    expect(Validators.description('Un nid-de-poule dangereux'), isNull);
  });

  test('Un signalement sans GPS n\'a pas de localisation', () {
    final r = Report.fromMap({
      'id': 1,
      'report_number': 'SIG-2026-000001',
      'citizen_id': 1,
      'category_id': 1,
      'neighborhood_id': 1,
      'description': 'Test',
      'address_details': null,
      'latitude': null,
      'longitude': null,
      'status': 'nouveau',
      'sync_status': 'local',
      'agent_id': null,
      'is_demo': 0,
      'created_at': '2026-01-01T10:00:00',
      'updated_at': '2026-01-01T10:00:00',
    });
    expect(r.hasLocation, isFalse);
    expect(r.syncStatus, SyncStatus.local);
  });

  testWidgets('StatusBadge affiche le libellé du statut', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: StatusBadge(ReportStatus.resolu))));
    expect(find.text('Résolu'), findsOneWidget);
  });
}
