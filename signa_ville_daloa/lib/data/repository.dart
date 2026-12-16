import 'package:sqflite/sqflite.dart';

import '../core/constants.dart';
import '../core/utils.dart';
import 'database.dart';
import 'demo_data.dart';
import 'models.dart';

const String _reportSelect = '''
SELECT r.*,
  c.name AS category_name, c.icon AS category_icon,
  n.name AS neighborhood_name,
  (SELECT p.photo_path FROM report_photos p WHERE p.report_id = r.id ORDER BY p.id LIMIT 1) AS first_photo,
  TRIM(COALESCE(a.first_name, '') || ' ' || COALESCE(a.last_name, '')) AS agent_name
FROM reports r
JOIN categories c ON c.id = r.category_id
LEFT JOIN neighborhoods n ON n.id = r.neighborhood_id
LEFT JOIN agents a ON a.id = r.agent_id
''';

/// Accès aux données locales (SQLite).
///
/// Pour la future version connectée : créer une classe équivalente qui appelle
/// l'API REST (Laravel) et la brancher à la place de [repo].
class LocalRepository {
  Future<Database> get _db => AppDatabase.instance;

  String _now() => DateTime.now().toIso8601String();

  Future<T> _guard<T>(Future<T> Function() action, String duplicateMessage) async {
    try {
      return await action();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw AppException(duplicateMessage);
      rethrow;
    }
  }

  // ---------------- Quartiers ----------------
  Future<List<Neighborhood>> getNeighborhoods() async {
    final db = await _db;
    final rows = await db.query('neighborhoods', orderBy: 'name COLLATE NOCASE');
    return rows.map(Neighborhood.fromMap).toList();
  }

  Future<void> addNeighborhood(String name) async {
    final db = await _db;
    await _guard(
      () => db.insert('neighborhoods', {'name': name.trim(), 'is_demo': 0, 'created_at': _now()}),
      'Ce quartier existe déjà.',
    );
  }

  Future<void> updateNeighborhood(int id, String name) async {
    final db = await _db;
    await _guard(
      () => db.update('neighborhoods', {'name': name.trim(), 'is_demo': 0}, where: 'id = ?', whereArgs: [id]),
      'Ce quartier existe déjà.',
    );
  }

  Future<void> deleteNeighborhood(int id) async {
    final db = await _db;
    await db.delete('neighborhoods', where: 'id = ?', whereArgs: [id]);
  }

  /// Nombre de signalements par quartier (id du quartier -> nombre).
  Future<Map<int, int>> neighborhoodReportCounts() async {
    final db = await _db;
    final rows = await db.rawQuery(
        'SELECT neighborhood_id AS id, COUNT(*) AS n FROM reports WHERE neighborhood_id IS NOT NULL GROUP BY neighborhood_id');
    return {for (final r in rows) r['id'] as int: r['n'] as int};
  }

  // ---------------- Catégories ----------------
  Future<List<Category>> getCategories() async {
    final db = await _db;
    final rows = await db.query('categories', orderBy: 'id');
    return rows.map(Category.fromMap).toList();
  }

  Future<void> addCategory(String name, String? description, String icon) async {
    final db = await _db;
    await _guard(
      () => db.insert('categories', {
        'name': name.trim(),
        'description': description?.trim(),
        'icon': icon,
        'created_at': _now(),
      }),
      'Cette catégorie existe déjà.',
    );
  }

  Future<void> updateCategory(int id, String name, String? description, String icon) async {
    final db = await _db;
    await _guard(
      () => db.update('categories', {'name': name.trim(), 'description': description?.trim(), 'icon': icon},
          where: 'id = ?', whereArgs: [id]),
      'Cette catégorie existe déjà.',
    );
  }

  Future<void> deleteCategory(int id) async {
    final db = await _db;
    final rows = await db.rawQuery('SELECT COUNT(*) AS n FROM reports WHERE category_id = ?', [id]);
    final n = rows.first['n'] as int;
    if (n > 0) {
      throw AppException('Impossible de supprimer : $n signalement(s) utilisent cette catégorie.');
    }
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Agents (fictifs) ----------------
  Future<List<Agent>> getAgents() async {
    final db = await _db;
    final rows = await db.query('agents', orderBy: 'id');
    return rows.map(Agent.fromMap).toList();
  }

  // ---------------- Citoyens ----------------
  Future<List<Citizen>> getCitizens() async {
    final db = await _db;
    final rows = await db.query('citizens', orderBy: 'created_at DESC');
    return rows.map(Citizen.fromMap).toList();
  }

  Future<Citizen?> getCitizen(int id) async {
    final db = await _db;
    final rows = await db.query('citizens', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Citizen.fromMap(rows.first);
  }

  Future<Citizen> createCitizen({
    required String firstName,
    required String lastName,
    String? phone,
    int? neighborhoodId,
  }) async {
    final db = await _db;
    final now = _now();
    final id = await db.insert('citizens', {
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'neighborhood_id': neighborhoodId,
      'created_at': now,
    });
    return Citizen(
      id: id,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      neighborhoodId: neighborhoodId,
      createdAt: now,
    );
  }

  // ---------------- Signalements ----------------
  Future<String> _nextNumber(DatabaseExecutor ex) async {
    final year = DateTime.now().year;
    final prefix = '${AppConstantsNumber.prefix}-$year-';
    final rows = await ex.rawQuery(
      'SELECT report_number FROM reports WHERE report_number LIKE ? ORDER BY report_number DESC LIMIT 1',
      ['$prefix%'],
    );
    var next = 1;
    if (rows.isNotEmpty) {
      final last = (rows.first['report_number'] as String).split('-').last;
      next = (int.tryParse(last) ?? 0) + 1;
    }
    return '$prefix${next.toString().padLeft(6, '0')}';
  }

  Future<Report> createReport({
    required int citizenId,
    required int categoryId,
    required int neighborhoodId,
    required String description,
    String? addressDetails,
    double? latitude,
    double? longitude,
    List<String> photoPaths = const [],
  }) async {
    final db = await _db;
    return db.transaction((txn) async {
      final now = _now();
      final number = await _nextNumber(txn);
      final id = await txn.insert('reports', {
        'report_number': number,
        'citizen_id': citizenId,
        'category_id': categoryId,
        'neighborhood_id': neighborhoodId,
        'description': description.trim(),
        'address_details': (addressDetails == null || addressDetails.trim().isEmpty) ? null : addressDetails.trim(),
        'latitude': latitude,
        'longitude': longitude,
        'status': ReportStatus.nouveau.code,
        'sync_status': SyncStatus.local.code,
        'is_demo': 0,
        'created_at': now,
        'updated_at': now,
      });
      for (final path in photoPaths) {
        await txn.insert('report_photos', {'report_id': id, 'photo_path': path, 'created_at': now});
      }
      await txn.insert('report_history', {
        'report_id': id,
        'previous_status': null,
        'new_status': ReportStatus.nouveau.code,
        'comment': 'Signalement créé sur ce téléphone.',
        'changed_at': now,
      });
      final rows = await txn.rawQuery('$_reportSelect WHERE r.id = ?', [id]);
      return Report.fromMap(rows.first);
    });
  }

  Future<List<Report>> getReports({
    int? citizenId,
    int? categoryId,
    int? neighborhoodId,
    StatusGroup? group,
  }) async {
    final db = await _db;
    final where = <String>[];
    final args = <Object?>[];
    if (citizenId != null) {
      where.add('r.citizen_id = ?');
      args.add(citizenId);
    }
    if (categoryId != null) {
      where.add('r.category_id = ?');
      args.add(categoryId);
    }
    if (neighborhoodId != null) {
      where.add('r.neighborhood_id = ?');
      args.add(neighborhoodId);
    }
    if (group != null) {
      final codes = ReportStatus.values.where((s) => s.group == group).map((s) => s.code).toList();
      where.add('r.status IN (${List.filled(codes.length, '?').join(',')})');
      args.addAll(codes);
    }
    final sql = '$_reportSelect ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} ORDER BY r.created_at DESC';
    final rows = await db.rawQuery(sql, args);
    return rows.map(Report.fromMap).toList();
  }

  Future<Report?> getReport(int id) async {
    final db = await _db;
    final rows = await db.rawQuery('$_reportSelect WHERE r.id = ?', [id]);
    return rows.isEmpty ? null : Report.fromMap(rows.first);
  }

  Future<List<String>> getPhotos(int reportId) async {
    final db = await _db;
    final rows = await db.query('report_photos', where: 'report_id = ?', whereArgs: [reportId], orderBy: 'id');
    return rows.map((r) => r['photo_path'] as String).toList();
  }

  Future<List<ReportHistory>> getHistory(int reportId) async {
    final db = await _db;
    final rows = await db.query('report_history', where: 'report_id = ?', whereArgs: [reportId], orderBy: 'id');
    return rows.map(ReportHistory.fromMap).toList();
  }

  Future<void> updateStatus({
    required int reportId,
    required ReportStatus newStatus,
    String? comment,
    int? agentId,
  }) async {
    final db = await _db;
    await db.transaction((txn) async {
      final rows = await txn.query('reports', columns: ['status'], where: 'id = ?', whereArgs: [reportId]);
      if (rows.isEmpty) throw AppException('Ce signalement est introuvable.');
      final previous = rows.first['status'] as String;
      final now = _now();
      await txn.update(
        'reports',
        {'status': newStatus.code, 'updated_at': now, if (agentId != null) 'agent_id': agentId},
        where: 'id = ?',
        whereArgs: [reportId],
      );
      await txn.insert('report_history', {
        'report_id': reportId,
        'previous_status': previous,
        'new_status': newStatus.code,
        'comment': (comment == null || comment.trim().isEmpty) ? null : comment.trim(),
        'changed_at': now,
      });
    });
  }

  /// Ajoute un commentaire administratif sans changer le statut.
  Future<void> addComment(int reportId, String comment) async {
    final db = await _db;
    final rows = await db.query('reports', columns: ['status'], where: 'id = ?', whereArgs: [reportId]);
    if (rows.isEmpty) throw AppException('Ce signalement est introuvable.');
    final status = rows.first['status'] as String;
    final now = _now();
    await db.insert('report_history', {
      'report_id': reportId,
      'previous_status': status,
      'new_status': status,
      'comment': comment.trim(),
      'changed_at': now,
    });
    await db.update('reports', {'updated_at': now}, where: 'id = ?', whereArgs: [reportId]);
  }

  // ---------------- Statistiques ----------------
  Future<ReportStats> getStats() async {
    final db = await _db;
    final rows = await db.rawQuery('SELECT status, COUNT(*) AS n FROM reports GROUP BY status');
    var total = 0, nouveau = 0, enCours = 0, resolu = 0, rejete = 0;
    for (final r in rows) {
      final n = r['n'] as int;
      total += n;
      switch (ReportStatus.fromCode(r['status'] as String?).group) {
        case StatusGroup.nouveau:
          nouveau += n;
        case StatusGroup.enCours:
          enCours += n;
        case StatusGroup.resolu:
          resolu += n;
        case StatusGroup.rejete:
          rejete += n;
      }
    }
    return ReportStats(total: total, nouveau: nouveau, enCours: enCours, resolu: resolu, rejete: rejete);
  }

  Future<List<MapEntry<String, int>>> categoryCounts() async {
    final db = await _db;
    final rows = await db.rawQuery(
        'SELECT c.name AS label, COUNT(r.id) AS n FROM categories c LEFT JOIN reports r ON r.category_id = c.id GROUP BY c.id ORDER BY n DESC, c.name');
    return rows.map((r) => MapEntry(r['label'] as String, r['n'] as int)).toList();
  }

  Future<List<MapEntry<String, int>>> neighborhoodCounts() async {
    final db = await _db;
    final rows = await db.rawQuery(
        'SELECT n.name AS label, COUNT(r.id) AS n FROM neighborhoods n LEFT JOIN reports r ON r.neighborhood_id = n.id GROUP BY n.id ORDER BY n DESC, n.name');
    return rows.map((r) => MapEntry(r['label'] as String, r['n'] as int)).toList();
  }

  // ---------------- Données de démonstration ----------------
  Future<void> clearDemoReports() async {
    final db = await _db;
    await db.delete('reports', where: 'is_demo = 1');
  }

  Future<void> seedDemoReports() async {
    final cats = await getCategories();
    final nbs = await getNeighborhoods();
    if (cats.isEmpty) throw AppException('Aucune catégorie disponible pour créer les exemples.');
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('reports', where: 'is_demo = 1');
      var i = 0;
      for (final d in DemoData.reports) {
        i++;
        final created = DateTime.now().subtract(Duration(days: d.daysAgo));
        final createdIso = created.toIso8601String();
        final cat = cats[d.catIndex % cats.length];
        final nb = nbs.isEmpty ? null : nbs[d.nbIndex % nbs.length];
        final id = await txn.insert('reports', {
          'report_number': 'DEMO-${DateTime.now().year}-${i.toString().padLeft(6, '0')}',
          'citizen_id': null,
          'category_id': cat.id,
          'neighborhood_id': nb?.id,
          'description': d.description,
          'latitude': d.lat,
          'longitude': d.lng,
          'status': d.status.code,
          'sync_status': SyncStatus.local.code,
          'is_demo': 1,
          'created_at': createdIso,
          'updated_at': _now(),
        });
        await txn.insert('report_history', {
          'report_id': id,
          'previous_status': null,
          'new_status': ReportStatus.nouveau.code,
          'comment': 'Signalement fictif de démonstration.',
          'changed_at': createdIso,
        });
        if (d.status != ReportStatus.nouveau) {
          await txn.insert('report_history', {
            'report_id': id,
            'previous_status': ReportStatus.nouveau.code,
            'new_status': d.status.code,
            'comment': 'Mise à jour fictive (démonstration).',
            'changed_at': _now(),
          });
        }
      }
    });
  }
}

/// Préfixe du numéro de signalement (SIG-2026-000001).
class AppConstantsNumber {
  AppConstantsNumber._();
  static const String prefix = 'SIG';
}

/// Instance unique utilisée par tous les écrans.
final LocalRepository repo = LocalRepository();
