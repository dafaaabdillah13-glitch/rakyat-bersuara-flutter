import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../models/app_models.dart';
import '../services/local_notification_service.dart';

class AppState extends ChangeNotifier {
  AppState(this._db);

  final Database _db;
  AppUser? currentUser;
  final List<CitizenReport> reports = [];
  final List<AppNotification> notifications = [];

  final List<NearbyInformation> nearbyInformation = const [
    NearbyInformation(
      title: 'Perbaikan jalan di kawasan Jakarta Selatan',
      area: 'Jakarta Selatan',
      category: 'Fasilitas umum',
      description: 'Warga dapat menyampaikan laporan kondisi jalan dan fasilitas umum melalui aplikasi Rakyat Bersuara.',
      dateLabel: 'Informasi lingkungan',
      source: 'Rakyat Bersuara',
    ),
    NearbyInformation(
      title: 'Imbauan menjaga keamanan lingkungan',
      area: 'Jakarta Pusat',
      category: 'Keamanan',
      description: 'Jaga komunikasi antarwarga dan hubungi layanan resmi apabila menemukan keadaan darurat.',
      dateLabel: 'Informasi lingkungan',
      source: 'Rakyat Bersuara',
    ),
    NearbyInformation(
      title: 'Kegiatan kebersihan lingkungan',
      area: 'Jakarta Timur',
      category: 'Lingkungan',
      description: 'Warga dapat berkoordinasi dengan pengurus wilayah untuk kegiatan kebersihan dan kerja bakti.',
      dateLabel: 'Informasi lingkungan',
      source: 'Rakyat Bersuara',
    ),
    NearbyInformation(
      title: 'Informasi pelayanan administrasi',
      area: 'Jakarta Barat',
      category: 'Pelayanan publik',
      description: 'Periksa kanal resmi instansi untuk jadwal layanan dan persyaratan administrasi terbaru.',
      dateLabel: 'Informasi pelayanan',
      source: 'Rakyat Bersuara',
    ),
    NearbyInformation(
      title: 'Menjaga kebersihan saluran air',
      area: 'Jakarta Utara',
      category: 'Lingkungan',
      description: 'Jaga saluran air agar tidak tersumbat dan laporkan fasilitas lingkungan yang membutuhkan penanganan.',
      dateLabel: 'Informasi lingkungan',
      source: 'Rakyat Bersuara',
    ),
  ];

  Future<void> initialize() async {
    // Satu-satunya akun bawaan adalah administrator. Akun warga wajib mendaftar.
    await _db.insert(
      'users',
      {
        'email': 'admin@rakyatbersuara.id',
        'name': 'Administrator',
        'password': 'admin123',
        'phone': '',
        'is_admin': 1,
        'is_active': 1,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await _loadReports();
  }

  Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await _db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      final row = existing.first;
      final isAdmin = (row['is_admin'] as int?) == 1;
      final isActive = (row['is_active'] as int? ?? 1) == 1;
      if (isAdmin || isActive) return false;
      await _db.update(
        'users',
        {
          'name': name.trim(),
          'password': password,
          'phone': phone.trim(),
          'is_admin': 0,
          'is_active': 1,
        },
        where: 'email = ?',
        whereArgs: [normalizedEmail],
      );
    } else {
      await _db.insert('users', {
        'email': normalizedEmail,
        'name': name.trim(),
        'password': password,
        'phone': phone.trim(),
        'is_admin': 0,
        'is_active': 1,
      });
    }

    notifyListeners();
    return true;
  }

  List<CitizenReport> get myReports {
    final email = currentUser?.email.toLowerCase();
    if (email == null) return [];
    return reports
        .where((report) => report.reporterEmail.toLowerCase() == email)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  int get unreadNotificationCount =>
      notifications.where((notification) => !notification.isRead).length;

  Future<void> _loadReports() async {
    final rows = await _db.query('reports', orderBy: 'created_at DESC');
    final loaded = <CitizenReport>[];
    for (final row in rows) {
      final id = row['id'] as String;
      final historyRows = await _db.query(
        'report_status_history',
        where: 'report_id = ?',
        whereArgs: [id],
        orderBy: 'changed_at ASC, id ASC',
      );
      final history = historyRows.map(ReportStatusHistory.fromMap).toList();
      loaded.add(CitizenReport.fromMap(row, history: history));
    }
    reports
      ..clear()
      ..addAll(loaded);
  }

  Future<void> _loadNotifications() async {
    final email = currentUser?.email;
    notifications.clear();
    if (email == null) return;
    final rows = await _db.query(
      'app_notifications',
      where: 'user_email = ?',
      whereArgs: [email],
      orderBy: 'created_at DESC, id DESC',
    );
    notifications.addAll(rows.map(AppNotification.fromMap));
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final rows = await _db.query(
      'users',
      where: 'email = ? AND password = ? AND is_active = 1',
      whereArgs: [normalizedEmail, password],
      limit: 1,
    );
    if (rows.isEmpty) return false;

    final row = rows.first;
    currentUser = AppUser(
      name: row['name'] as String,
      email: row['email'] as String,
      phone: (row['phone'] as String?) ?? '',
      isAdmin: (row['is_admin'] as int) == 1,
    );
    await _loadReports();
    await _loadNotifications();
    notifyListeners();
    return true;
  }

  void logout() {
    currentUser = null;
    notifications.clear();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
  }) async {
    final user = currentUser;
    if (user == null) return;
    await _db.update(
      'users',
      {'name': name, 'phone': phone},
      where: 'email = ?',
      whereArgs: [user.email],
    );
    user.name = name;
    user.phone = phone;
    await _db.update(
      'reports',
      {'reporter_name': name},
      where: 'reporter_email = ?',
      whereArgs: [user.email],
    );
    await _loadReports();
    notifyListeners();
  }

  Future<void> addReport({
    required String title,
    required String category,
    required String description,
    required String location,
    String? evidenceImagePath,
  }) async {
    final user = currentUser;
    if (user == null || user.isAdmin) return;

    final now = DateTime.now();
    final id = 'RB-${now.microsecondsSinceEpoch}';
    await _db.transaction((txn) async {
      await txn.insert('reports', {
        'id': id,
        'title': title,
        'category': category,
        'description': description,
        'location': location,
        'reporter_name': user.name,
        'reporter_email': user.email,
        'status': 'Terkirim',
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
        'completed_at': null,
        'evidence_image_path': evidenceImagePath,
      });
      await txn.insert('report_status_history', {
        'report_id': id,
        'status': 'Terkirim',
        'changed_at': now.toIso8601String(),
        'note': 'Laporan diterima oleh aplikasi.',
      });
    });
    await _loadReports();
    notifyListeners();
  }

  /// Memperbarui isi laporan milik warga yang sedang login.
  /// Status dan riwayat penanganan tetap dipertahankan.
  Future<bool> updateReport({
    required String reportId,
    required String title,
    required String category,
    required String description,
    required String location,
    String? evidenceImagePath,
  }) async {
    final user = currentUser;
    if (user == null || user.isAdmin) return false;

    final existing = await _db.query(
      'reports',
      columns: ['id'],
      where: 'id = ? AND reporter_email = ?',
      whereArgs: [reportId, user.email],
      limit: 1,
    );
    if (existing.isEmpty) return false;

    await _db.update(
      'reports',
      {
        'title': title.trim(),
        'category': category,
        'description': description.trim(),
        'location': location.trim(),
        'evidence_image_path': evidenceImagePath,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ? AND reporter_email = ?',
      whereArgs: [reportId, user.email],
    );

    await _loadReports();
    notifyListeners();
    return true;
  }

  /// Menghapus laporan milik warga yang sedang login beserta histori dan notifikasinya.
  Future<bool> deleteReport(CitizenReport report) async {
    final user = currentUser;
    if (user == null || user.isAdmin) return false;

    final existing = await _db.query(
      'reports',
      columns: ['id'],
      where: 'id = ? AND reporter_email = ?',
      whereArgs: [report.id, user.email],
      limit: 1,
    );
    if (existing.isEmpty) return false;

    await _db.transaction((txn) async {
      await txn.delete(
        'app_notifications',
        where: 'report_id = ? AND user_email = ?',
        whereArgs: [report.id, user.email],
      );
      // Riwayat status ikut terhapus melalui ON DELETE CASCADE.
      await txn.delete(
        'reports',
        where: 'id = ? AND reporter_email = ?',
        whereArgs: [report.id, user.email],
      );
    });

    final imagePath = report.evidenceImagePath;
    if (imagePath != null && imagePath.isNotEmpty) {
      try {
        final imageFile = File(imagePath);
        if (await imageFile.exists()) await imageFile.delete();
      } catch (_) {
        // Kegagalan membersihkan file tidak membatalkan penghapusan data laporan.
      }
    }

    await _loadReports();
    await _loadNotifications();
    notifyListeners();
    return true;
  }

  Future<void> updateReportStatus(
    CitizenReport report,
    String status, {
    String note = '',
  }) async {
    if (report.status == status) return;
    final now = DateTime.now();
    final notificationTitle = 'Status laporan diperbarui';
    final notificationBody = 'Laporan "${report.title}" sekarang berstatus $status.';
    late int notificationId;

    await _db.transaction((txn) async {
      final updates = <String, Object?>{
        'status': status,
        'updated_at': now.toIso8601String(),
      };
      if (status == 'Selesai') {
        updates['completed_at'] = now.toIso8601String();
      }
      await txn.update(
        'reports',
        updates,
        where: 'id = ?',
        whereArgs: [report.id],
      );
      await txn.insert('report_status_history', {
        'report_id': report.id,
        'status': status,
        'changed_at': now.toIso8601String(),
        'note': note.isEmpty ? 'Status diperbarui oleh administrator.' : note,
      });
      notificationId = await txn.insert('app_notifications', {
        'user_email': report.reporterEmail,
        'report_id': report.id,
        'title': notificationTitle,
        'body': notificationBody,
        'created_at': now.toIso8601String(),
        'is_read': 0,
      });
    });

    // Notifikasi sistem tampil pada perangkat tempat status diubah.
    await LocalNotificationService.instance.showReportStatus(
      notificationId: notificationId,
      reportId: report.id,
      reportTitle: report.title,
      status: status,
    );
    await _loadReports();
    if (currentUser?.email.toLowerCase() == report.reporterEmail.toLowerCase()) {
      await _loadNotifications();
    }
    notifyListeners();
  }

  Future<void> markNotificationRead(int notificationId) async {
    await _db.update(
      'app_notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [notificationId],
    );
    await _loadNotifications();
    notifyListeners();
  }

  int countByStatus(String status) {
    if (status == 'Semua Laporan') return reports.length;
    return reports.where((report) => report.status == status).length;
  }
}
