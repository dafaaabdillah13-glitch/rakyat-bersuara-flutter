class AppUser {
  AppUser({
    required this.name,
    required this.email,
    required this.isAdmin,
    this.phone = '',
  });

  String name;
  final String email;
  final bool isAdmin;
  String phone;
}

class ReportStatusHistory {
  const ReportStatusHistory({
    required this.id,
    required this.reportId,
    required this.status,
    required this.changedAt,
    this.note = '',
  });

  final int id;
  final String reportId;
  final String status;
  final DateTime changedAt;
  final String note;

  factory ReportStatusHistory.fromMap(Map<String, Object?> map) {
    return ReportStatusHistory(
      id: map['id'] as int,
      reportId: map['report_id'] as String,
      status: map['status'] as String,
      changedAt: DateTime.parse(map['changed_at'] as String),
      note: (map['note'] as String?) ?? '',
    );
  }
}

class CitizenReport {
  CitizenReport({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.location,
    required this.reporterName,
    required this.reporterEmail,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.evidenceImagePath,
    this.status = 'Terkirim',
    this.history = const [],
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String location;
  final String reporterName;
  final String reporterEmail;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final String? evidenceImagePath;
  String status;
  List<ReportStatusHistory> history;

  factory CitizenReport.fromMap(
    Map<String, Object?> map, {
    List<ReportStatusHistory> history = const [],
  }) {
    return CitizenReport(
      id: map['id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      location: map['location'] as String,
      reporterName: map['reporter_name'] as String,
      reporterEmail: map['reporter_email'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      completedAt: map['completed_at'] == null
          ? null
          : DateTime.parse(map['completed_at'] as String),
      evidenceImagePath: map['evidence_image_path'] as String?,
      status: map['status'] as String,
      history: history,
    );
  }
}

class NearbyInformation {
  const NearbyInformation({
    required this.title,
    required this.area,
    required this.category,
    required this.description,
    required this.dateLabel,
    required this.source,
  });

  final String title;
  final String area;
  final String category;
  final String description;
  final String dateLabel;
  final String source;
}


class AppNotification {
  const AppNotification({
    required this.id,
    required this.userEmail,
    required this.reportId,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
  });

  final int id;
  final String userEmail;
  final String reportId;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  factory AppNotification.fromMap(Map<String, Object?> map) => AppNotification(
        id: map['id'] as int,
        userEmail: map['user_email'] as String,
        reportId: map['report_id'] as String,
        title: map['title'] as String,
        body: map['body'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
        isRead: (map['is_read'] as int? ?? 0) == 1,
      );
}
