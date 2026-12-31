import 'dart:io';

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import 'create_report_page.dart';
import 'nearby_info_page.dart';
import 'notifications_page.dart';
import 'profile_page.dart';
import 'report_detail_page.dart';

class UserDashboardPage extends StatefulWidget {
  const UserDashboardPage({super.key, required this.appState});
  final AppState appState;

  @override
  State<UserDashboardPage> createState() => _UserDashboardPageState();
}

class _UserDashboardPageState extends State<UserDashboardPage> {
  int _selectedIndex = 0;

  Future<void> _openCreateReport() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CreateReportPage(appState: widget.appState)),
    );
  }

  Future<void> _openEditReport(CitizenReport report) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CreateReportPage(
          appState: widget.appState,
          report: report,
        ),
      ),
    );
  }

  Future<void> _deleteReport(CitizenReport report) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus laporan?'),
        content: Text(
          'Laporan "${report.title}" beserta riwayat dan notifikasi terkait akan dihapus dari perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton.tonal(
            style: FilledButton.styleFrom(foregroundColor: const Color(0xFFB42318)),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus laporan'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final deleted = await widget.appState.deleteReport(report);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(deleted
            ? 'Laporan berhasil dihapus.'
            : 'Laporan tidak dapat dihapus. Pastikan laporan milik akun ini.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _UserHomeContent(
        appState: widget.appState,
        onCreate: _openCreateReport,
        onEdit: _openEditReport,
        onDelete: _deleteReport,
      ),
      NearbyInfoPage(appState: widget.appState),
      ProfilePage(appState: widget.appState),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF173B5E),
        surfaceTintColor: Colors.white,
        titleSpacing: 4,
        title: Row(
          children: [
            Image.asset('assets/branding/rakyat_bersuara_mark.png', width: 30, height: 30),
            const SizedBox(width: 9),
            Text(
              _selectedIndex == 0
                  ? 'Rakyat Bersuara'
                  : _selectedIndex == 1
                      ? 'Informasi Sekitar'
                      : 'Profil Akun',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifikasi laporan',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => NotificationsPage(appState: widget.appState),
              ),
            ),
            icon: AnimatedBuilder(
              animation: widget.appState,
              builder: (context, _) => Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_none_rounded),
                  if (widget.appState.unreadNotificationCount > 0)
                    Positioned(
                      right: -5,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Color(0xFFB42318),
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                        child: Text(
                          widget.appState.unreadNotificationCount > 9
                              ? '9+'
                              : '${widget.appState.unreadNotificationCount}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE4E9EF)),
        ),
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openCreateReport,
              icon: const Icon(Icons.add),
              label: const Text('Buat Laporan'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on),
            label: 'Sekitar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _UserHomeContent extends StatelessWidget {
  const _UserHomeContent({
    required this.appState,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
  });

  final AppState appState;
  final VoidCallback onCreate;
  final ValueChanged<CitizenReport> onEdit;
  final ValueChanged<CitizenReport> onDelete;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final reports = appState.myReports;
        final completed = reports.where((r) => r.status == 'Selesai').length;
        final userName = appState.currentUser?.name ?? 'Warga';

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
          children: [
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2F8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD8E4EF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat datang, $userName',
                    style: const TextStyle(
                      color: Color(0xFF173B5E),
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sampaikan laporan dan pantau tindak lanjutnya untuk lingkungan yang lebih baik.',
                    style: TextStyle(color: Color(0xFF43576A), height: 1.4, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: onCreate,
                      icon: const Icon(Icons.add, size: 19),
                      label: const Text('Buat laporan'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionTitle(title: 'Ringkasan laporan'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Total laporan',
                    value: '${reports.length}',
                    icon: Icons.assignment_outlined,
                    color: const Color(0xFF175CD3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryCard(
                    title: 'Selesai',
                    value: '$completed',
                    icon: Icons.task_alt,
                    color: const Color(0xFF16845D),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            SectionTitle(
              title: 'Laporan saya',
              action: Text('${reports.length} laporan', style: const TextStyle(fontSize: 11, color: Colors.black54)),
            ),
            const SizedBox(height: 10),
            if (reports.isEmpty)
              const _EmptyReports()
            else
              ...reports.map(
                (report) => _ReportCard(
                  report: report,
                  appState: appState,
                  onEdit: () => onEdit(report),
                  onDelete: () => onDelete(report),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E6EC)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: color.withOpacity(0.10), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  Text(title, style: const TextStyle(color: Colors.black54, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _EmptyReports extends StatelessWidget {
  const _EmptyReports();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E6EC)),
        ),
        child: const Column(children: [
          Icon(Icons.assignment_outlined, size: 38, color: Colors.black38),
          SizedBox(height: 9),
          Text('Belum ada laporan', style: TextStyle(fontWeight: FontWeight.w700)),
          SizedBox(height: 3),
          Text(
            'Tekan tombol Buat Laporan untuk menyampaikan pengaduan pertama.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.4),
          ),
        ]),
      );
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.report,
    required this.appState,
    required this.onEdit,
    required this.onDelete,
  });

  final CitizenReport report;
  final AppState appState;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE0E6EC)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ReportDetailPage(report: report, appState: appState),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              report.title,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusChip(status: report.status),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '${report.id}  •  ${report.category}',
                        style: const TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.location_on_outlined, size: 15, color: Colors.black54),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            report.location,
                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 7),
                      Text(
                        'Dibuat: ${formatDateTime(report.createdAt)}',
                        style: const TextStyle(fontSize: 10, color: Colors.black54),
                      ),
                      if (report.evidenceImagePath != null && File(report.evidenceImagePath!).existsSync()) ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(report.evidenceImagePath!),
                            height: 112,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      const Text(
                        'Lihat detail dan riwayat laporan',
                        style: TextStyle(fontSize: 11, color: Color(0xFF174A78), fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Ubah'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline, size: 17),
                      label: const Text('Hapus'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFB42318),
                        side: const BorderSide(color: Color(0xFFE8C5C2)),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}
