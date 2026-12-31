import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Notifikasi lokal untuk perubahan status laporan pada perangkat ini.
/// Untuk push lintas-perangkat diperlukan layanan server/Firebase tambahan.
class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance =
      LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_notification'),
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;

    // Android 13+ meminta izin notifikasi pada runtime.
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (error) {
      debugPrint('Izin notifikasi tidak dapat diminta saat ini: $error');
    }
  }

  Future<void> showReportStatus({
    required int notificationId,
    required String reportId,
    required String reportTitle,
    required String status,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (!_initialized) await initialize();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'rakyat_bersuara_status',
        'Pembaruan Status Laporan',
        channelDescription: 'Pemberitahuan saat status laporan warga berubah.',
        importance: Importance.max,
        priority: Priority.high,
        icon: 'ic_stat_notification',
      ),
    );

    try {
      await _plugin.show(
        id: notificationId,
        title: 'Status laporan diperbarui',
        body: '"$reportTitle" sekarang berstatus $status.',
        notificationDetails: details,
        payload: reportId,
      );
    } catch (error) {
      debugPrint('Notifikasi lokal tidak dapat ditampilkan: $error');
    }
  }
}
