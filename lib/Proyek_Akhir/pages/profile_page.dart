import 'package:flutter/material.dart';

import '../state/app_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.appState});
  final AppState appState;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.appState.currentUser?.name ?? '');
    _phoneController = TextEditingController(text: widget.appState.currentUser?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama tidak boleh kosong.')));
      return;
    }
    await widget.appState.updateProfile(name: _nameController.text.trim(), phone: _phoneController.text.trim());
    if (!mounted) return;
    setState(() {});
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui.')));
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.appState.currentUser;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE0E6EC)),
          ),
          child: Row(children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: Color(0xFFEAF2F8),
              child: Icon(Icons.person_outline, color: Color(0xFF174A78), size: 30),
            ),
            const SizedBox(width: 13),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.name ?? '-', style: const TextStyle(color: Color(0xFF173B5E), fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(user?.email ?? '-', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                const SizedBox(height: 7),
                const Text('Akun Warga', style: TextStyle(color: Color(0xFF16816F), fontSize: 11, fontWeight: FontWeight.w700)),
              ],
            )),
          ]),
        ),
        const SizedBox(height: 22),
        const Text('Informasi profil', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama lengkap', prefixIcon: Icon(Icons.person_outline))),
        const SizedBox(height: 12),
        TextFormField(initialValue: user?.email ?? '', readOnly: true, decoration: const InputDecoration(labelText: 'Email akun', prefixIcon: Icon(Icons.email_outlined))),
        const SizedBox(height: 12),
        TextField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Nomor telepon (opsional)', prefixIcon: Icon(Icons.phone_outlined))),
        const SizedBox(height: 18),
        SizedBox(height: 50, child: FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined), label: const Text('Simpan perubahan'))),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFB42318), padding: const EdgeInsets.symmetric(vertical: 14)),
          onPressed: () => _confirmLogout(context),
          icon: const Icon(Icons.logout),
          label: const Text('Keluar dari akun'),
        ),
        const SizedBox(height: 16),
        const Text('Perubahan profil disimpan ke database SQLite pada perangkat ini.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.black54)),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu akan kembali ke halaman login.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Keluar')),
        ],
      ),
    );
    if (confirm == true) widget.appState.logout();
  }
}
