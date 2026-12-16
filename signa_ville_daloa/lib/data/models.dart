import '../core/constants.dart';

String? _nonEmpty(String? s) => (s == null || s.trim().isEmpty) ? null : s;

class Neighborhood {
  const Neighborhood({this.id, required this.name, this.isDemo = false, required this.createdAt});
  final int? id;
  final String name;
  final bool isDemo;
  final String createdAt;

  factory Neighborhood.fromMap(Map<String, Object?> m) => Neighborhood(
        id: m['id'] as int?,
        name: m['name'] as String,
        isDemo: ((m['is_demo'] as int?) ?? 0) == 1,
        createdAt: m['created_at'] as String,
      );
}

class Category {
  const Category({this.id, required this.name, this.description, this.icon, required this.createdAt});
  final int? id;
  final String name;
  final String? description;
  final String? icon;
  final String createdAt;

  factory Category.fromMap(Map<String, Object?> m) => Category(
        id: m['id'] as int?,
        name: m['name'] as String,
        description: m['description'] as String?,
        icon: m['icon'] as String?,
        createdAt: m['created_at'] as String,
      );
}

class Citizen {
  const Citizen({
    this.id,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.neighborhoodId,
    required this.createdAt,
  });
  final int? id;
  final String firstName;
  final String lastName;
  final String? phone;
  final int? neighborhoodId;
  final String createdAt;

  String get fullName => '$firstName $lastName';

  factory Citizen.fromMap(Map<String, Object?> m) => Citizen(
        id: m['id'] as int?,
        firstName: m['first_name'] as String,
        lastName: m['last_name'] as String,
        phone: m['phone'] as String?,
        neighborhoodId: m['neighborhood_id'] as int?,
        createdAt: m['created_at'] as String,
      );
}

class Agent {
  const Agent({this.id, required this.firstName, required this.lastName, this.department});
  final int? id;
  final String firstName;
  final String lastName;
  final String? department;

  String get fullName => '$firstName $lastName';

  factory Agent.fromMap(Map<String, Object?> m) => Agent(
        id: m['id'] as int?,
        firstName: m['first_name'] as String,
        lastName: m['last_name'] as String,
        department: m['department'] as String?,
      );
}

class ReportHistory {
  const ReportHistory({
    this.id,
    required this.reportId,
    this.previousStatus,
    required this.newStatus,
    this.comment,
    required this.changedAt,
  });
  final int? id;
  final int reportId;
  final String? previousStatus;
  final String newStatus;
  final String? comment;
  final String changedAt;

  /// Vrai si l'entrée est seulement un commentaire (le statut n'a pas changé).
  bool get isCommentOnly => previousStatus != null && previousStatus == newStatus;

  factory ReportHistory.fromMap(Map<String, Object?> m) => ReportHistory(
        id: m['id'] as int?,
        reportId: m['report_id'] as int,
        previousStatus: m['previous_status'] as String?,
        newStatus: m['new_status'] as String,
        comment: m['comment'] as String?,
        changedAt: m['changed_at'] as String,
      );
}

class Report {
  const Report({
    this.id,
    required this.reportNumber,
    this.citizenId,
    required this.categoryId,
    this.neighborhoodId,
    required this.description,
    this.addressDetails,
    this.latitude,
    this.longitude,
    required this.status,
    required this.syncStatus,
    this.agentId,
    this.isDemo = false,
    required this.createdAt,
    required this.updatedAt,
    this.categoryName,
    this.categoryIcon,
    this.neighborhoodName,
    this.firstPhoto,
    this.agentName,
  });

  final int? id;
  final String reportNumber;
  final int? citizenId;
  final int categoryId;
  final int? neighborhoodId;
  final String description;
  final String? addressDetails;
  final double? latitude;
  final double? longitude;
  final ReportStatus status;
  final SyncStatus syncStatus;
  final int? agentId;
  final bool isDemo;
  final String createdAt;
  final String updatedAt;

  // Champs issus des jointures (lecture seule)
  final String? categoryName;
  final String? categoryIcon;
  final String? neighborhoodName;
  final String? firstPhoto;
  final String? agentName;

  bool get hasLocation => latitude != null && longitude != null;

  factory Report.fromMap(Map<String, Object?> m) => Report(
        id: m['id'] as int?,
        reportNumber: m['report_number'] as String,
        citizenId: m['citizen_id'] as int?,
        categoryId: m['category_id'] as int,
        neighborhoodId: m['neighborhood_id'] as int?,
        description: m['description'] as String,
        addressDetails: m['address_details'] as String?,
        latitude: (m['latitude'] as num?)?.toDouble(),
        longitude: (m['longitude'] as num?)?.toDouble(),
        status: ReportStatus.fromCode(m['status'] as String?),
        syncStatus: SyncStatus.fromCode(m['sync_status'] as String?),
        agentId: m['agent_id'] as int?,
        isDemo: ((m['is_demo'] as int?) ?? 0) == 1,
        createdAt: m['created_at'] as String,
        updatedAt: m['updated_at'] as String,
        categoryName: m['category_name'] as String?,
        categoryIcon: m['category_icon'] as String?,
        neighborhoodName: m['neighborhood_name'] as String?,
        firstPhoto: m['first_photo'] as String?,
        agentName: _nonEmpty(m['agent_name'] as String?),
      );
}

class ReportStats {
  const ReportStats({
    this.total = 0,
    this.nouveau = 0,
    this.enCours = 0,
    this.resolu = 0,
    this.rejete = 0,
  });
  final int total;
  final int nouveau;
  final int enCours;
  final int resolu;
  final int rejete;
}
