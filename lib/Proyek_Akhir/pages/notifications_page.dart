import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../widgets/common_widgets.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi Laporan')),
      body: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          final items = appState.notifications;
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.notifications_none, size: 52, color: Colors.black38),
                  SizedBox(height: 10),
                  Text('Belum ada notifikasi laporan.'),
                  SizedBox(height: 4),
                  Text('Pemberitahuan perubahan status akan muncul di sini.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12)),
                ]),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 9),
            itemBuilder: (context, index) {
              final notification = items[index];
              return Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(
                    color: notification.isRead
                        ? const Color(0xFFE5EAF0)
                        : const Color(0xFFB8D2E8),
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: notification.isRead
                        ? const Color(0xFFF1F4F8)
                        : const Color(0xFFEAF2F8),
                    child: Icon(
                      notification.isRead
                          ? Icons.notifications_none
                          : Icons.notifications_active_outlined,
                      color: const Color(0xFF174A78),
                    ),
                  ),
                  title: Text(notification.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notification.body),
                        const SizedBox(height: 5),
                        Text(formatDateTime(notification.createdAt), style: const TextStyle(fontSize: 11, color: Colors.black54)),
                      ],
                    ),
                  ),
                  trailing: notification.isRead
                      ? null
                      : const Icon(Icons.circle, size: 9, color: Color(0xFF175CD3)),
                  onTap: notification.isRead
                      ? null
                      : () => appState.markNotificationRead(notification.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
