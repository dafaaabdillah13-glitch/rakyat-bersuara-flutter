import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../state/app_state.dart';

class NearbyInfoPage extends StatefulWidget {
  const NearbyInfoPage({super.key, required this.appState});
  final AppState appState;

  @override
  State<NearbyInfoPage> createState() => _NearbyInfoPageState();
}

class _NearbyInfoPageState extends State<NearbyInfoPage> {
  String _filter = 'Semua';
  final _filters = const ['Semua', 'Keamanan', 'Fasilitas umum', 'Lingkungan', 'Pelayanan publik'];

  @override
  Widget build(BuildContext context) {
    final items = widget.appState.nearbyInformation.where((item) => _filter == 'Semua' || item.category == _filter).toList();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 6),
        const Text('Informasi layanan dan lingkungan', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        const Text('Pilih kategori untuk menyaring informasi.'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _filters.map((filter) => ChoiceChip(
            label: Text(filter),
            selected: _filter == filter,
            onSelected: (_) => setState(() => _filter = filter),
          )).toList(),
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(30), child: Text('Belum ada informasi untuk kategori ini.')))
        else
          ...items.map((item) => _NearbyCard(item: item)),
      ],
    );
  }
}

class _NearbyCard extends StatelessWidget {
  const _NearbyCard({required this.item});
  final NearbyInformation item;

  IconData get _icon {
    switch (item.category) {
      case 'Keamanan': return Icons.shield_outlined;
      case 'Fasilitas umum': return Icons.construction_outlined;
      case 'Lingkungan': return Icons.park_outlined;
      default: return Icons.account_balance_outlined;
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE5EAF0))),
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [CircleAvatar(backgroundColor: const Color(0xFFEAF2F8), child: Icon(_icon, color: const Color(0xFF174A78))), const SizedBox(width: 10), Expanded(child: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800))) ]),
        const SizedBox(height: 10),
        Text(item.description, style: const TextStyle(height: 1.4)),
        const SizedBox(height: 12),
        Wrap(spacing: 6, runSpacing: 6, children: [
          _InfoTag(icon: Icons.category_outlined, text: item.category),
          _InfoTag(icon: Icons.location_on_outlined, text: item.area),
        ]),
        const SizedBox(height: 9),
        Text('${item.dateLabel} • ${item.source}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ]),
    ),
  );
}

class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(color: const Color(0xFFF1F4F8), borderRadius: BorderRadius.circular(30)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 12, color: Colors.black54), const SizedBox(width: 4), Text(text, style: const TextStyle(fontSize: 10, color: Colors.black87))]),
  );
}
