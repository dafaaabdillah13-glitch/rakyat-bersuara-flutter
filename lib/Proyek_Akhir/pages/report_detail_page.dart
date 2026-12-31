import 'dart:io';

import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';

class ReportDetailPage extends StatelessWidget {
  const ReportDetailPage({
    super.key,
    required this.report,
    required this.appState,
  });

  final CitizenReport report;
  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final isAdmin = appState.currentUser?.isAdmin ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Laporan')),
      body: AnimatedBuilder(
        animation: appState,
        builder: (context, _) {
          final current = appState.reports.firstWhere(
            (item) => item.id == report.id,
            orElse: () => report,
          );
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      current.title,
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
                    ),
                  ),
                  StatusChip(status: current.status),
                ],
              ),
              const SizedBox(height: 8),
              Text('${current.id} • ${current.category}', style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 18),
              _InfoCard(
                children: [
                  _InfoRow(label: 'Pelapor', value: current.reporterName),
                  _InfoRow(label: 'Email', value: current.reporterEmail),
                  _InfoRow(label: 'Lokasi', value: current.location),
                  _InfoRow(label: 'Tanggal dibuat', value: formatDateTime(current.createdAt)),
                  _InfoRow(label: 'Terakhir diperbarui', value: formatDateTime(current.updatedAt)),
                  if (current.completedAt != null)
                    _InfoRow(
                      label: 'Tanggal diselesaikan',
                      value: formatDateTime(current.completedAt!),
                    ),
                ],
              ),
              if (current.evidenceImagePath != null && File(current.evidenceImagePath!).existsSync()) ...[
                const SizedBox(height: 14),
                const Text('Foto bukti', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(File(current.evidenceImagePath!), height: 230, width: double.infinity, fit: BoxFit.cover),
                ),
              ],
              const SizedBox(height: 14),
              const Text('Deskripsi laporan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              _InfoCard(children: [Text(current.description, style: const TextStyle(height: 1.5))]),
              const SizedBox(height: 22),
              const Text('Riwayat status', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (current.history.isEmpty)
                const Text('Belum ada riwayat status.')
              else
                ...current.history.reversed.map(
                  (entry) => _TimelineItem(entry: entry, isLast: entry == current.history.first),
                ),
              if (isAdmin) ...[
                const SizedBox(height: 18),
                const Text('Perbarui status laporan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: current.status,
                  decoration: const InputDecoration(labelText: 'Status laporan'),
                  items: const [
                    'Terkirim', 'Diverifikasi', 'Dalam Tinjauan',
                    'Ditindaklanjuti', 'Selesai', 'Ditolak',
                  ].map((status) => DropdownMenuItem(value: status, child: Text(status))).toList(),
                  onChanged: (value) async {
                    if (value == null) return;
                    await appState.updateReportStatus(current, value);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Status laporan diperbarui menjadi $value.')),
                      );
                    }
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5EAF0)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 145, child: Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12))),
          const Text(': '),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
        ]),
      );
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.entry, required this.isLast});
  final ReportStatusHistory entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 28,
            child: Column(children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(color: Color(0xFF174A78), shape: BoxShape.circle),
              ),
              if (!isLast) Expanded(child: Container(width: 2, color: const Color(0xFFDCE3EC))),
            ]),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(entry.status, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(formatDateTime(entry.changedAt), style: const TextStyle(fontSize: 11, color: Colors.black54)),
                if (entry.note.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(entry.note, style: const TextStyle(fontSize: 12)),
                ],
              ]),
            ),
          ),
        ]),
      );
}
