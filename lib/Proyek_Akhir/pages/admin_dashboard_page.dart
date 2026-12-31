import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import 'report_detail_page.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key, required this.appState});
  final AppState appState;

  static const statusOptions = [
    'Semua Laporan',
    'Terkirim',
    'Diverifikasi',
    'Dalam Tinjauan',
    'Ditindaklanjuti',
    'Selesai',
    'Ditolak',
  ];

  static const _statusIcons = <String, IconData>{
    'Semua Laporan': Icons.assignment_outlined,
    'Terkirim': Icons.mark_email_unread_outlined,
    'Diverifikasi': Icons.verified_outlined,
    'Dalam Tinjauan': Icons.pending_actions_outlined,
    'Ditindaklanjuti': Icons.engineering_outlined,
    'Selesai': Icons.task_alt,
    'Ditolak': Icons.cancel_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: appState.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2F8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(children: [
                  Icon(Icons.admin_panel_settings, size: 38, color: Color(0xFF174A78)),
                  SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Panel administrator', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      SizedBox(height: 4),
                      Text('Pilih status untuk melihat dan mengelola laporan sesuai tahap penanganannya.', style: TextStyle(fontSize: 12, height: 1.4)),
                    ],
                  )),
                ]),
              ),
              const SizedBox(height: 22),
              const SectionTitle(title: 'Ringkasan laporan'),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: statusOptions.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.48,
                ),
                itemBuilder: (context, index) {
                  final status = statusOptions[index];
                  return _StatusSummaryCard(
                    title: status,
                    count: appState.countByStatus(status),
                    icon: _statusIcons[status]!,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AdminStatusReportsPage(
                          appState: appState,
                          status: status,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              const Text(
                'Pilih salah satu kotak di atas untuk membuka daftar laporan dengan status tersebut.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 12),
              const Text(
                'Catatan: informasi dan laporan ini merupakan data prototipe aplikasi, bukan sistem pengaduan resmi Pemerintah Provinsi DKI Jakarta.',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusSummaryCard extends StatelessWidget {
  const _StatusSummaryCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final int count;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5EAF0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  Icon(icon, color: const Color(0xFF174A78), size: 22),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_ios, size: 13, color: Colors.black38),
                ]),
                Text('$count', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      );
}

class AdminStatusReportsPage extends StatelessWidget {
  const AdminStatusReportsPage({
    super.key,
    required this.appState,
    required this.status,
  });

  final AppState appState;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(status)),
      body: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          final reports = appState.reports
              .where((report) => status == 'Semua Laporan' || report.status == status)
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          if (reports.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.inbox_outlined, size: 48, color: Colors.black38),
                  SizedBox(height: 10),
                  Text('Belum ada laporan pada status ini.', textAlign: TextAlign.center),
                ]),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reports.length,
            itemBuilder: (context, index) => _AdminReportCard(
              report: reports[index],
              appState: appState,
            ),
          );
        },
      ),
    );
  }
}

class _AdminReportCard extends StatelessWidget {
  const _AdminReportCard({required this.report, required this.appState});
  final CitizenReport report;
  final AppState appState;

  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE5EAF0)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(report.title, style: const TextStyle(fontWeight: FontWeight.w800))),
              StatusChip(status: report.status),
            ]),
            const SizedBox(height: 7),
            Text('${report.id} • ${report.category}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 5),
            Text('Pelapor: ${report.reporterName} (${report.reporterEmail})', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 5),
            Text('Lokasi: ${report.location}', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 9),
            _DateLine(label: 'Dibuat', value: formatDateTime(report.createdAt)),
            _DateLine(label: 'Terakhir diperbarui', value: formatDateTime(report.updatedAt)),
            if (report.completedAt != null)
              _DateLine(label: 'Diselesaikan', value: formatDateTime(report.completedAt!)),
            const SizedBox(height: 8),
            Text(report.description, style: const TextStyle(height: 1.4)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: report.status,
              decoration: const InputDecoration(labelText: 'Perbarui status', isDense: true),
              items: AdminDashboardPage.statusOptions
                  .where((status) => status != 'Semua Laporan')
                  .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                  .toList(),
              onChanged: (value) async {
                if (value == null) return;
                await appState.updateReportStatus(report, value);
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ReportDetailPage(report: report, appState: appState),
                  ),
                ),
                icon: const Icon(Icons.history, size: 18),
                label: const Text('Lihat riwayat tanggal'),
              ),
            ),
          ]),
        ),
      );
}

class _DateLine extends StatelessWidget {
  const _DateLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 130, child: Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
        ]),
      );
}
