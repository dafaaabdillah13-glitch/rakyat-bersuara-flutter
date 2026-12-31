import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/app_models.dart';
import '../services/evidence_storage.dart';
import '../state/app_state.dart';

class CreateReportPage extends StatefulWidget {
  const CreateReportPage({
    super.key,
    required this.appState,
    this.report,
  });

  final AppState appState;
  final CitizenReport? report;

  bool get isEditing => report != null;

  @override
  State<CreateReportPage> createState() => _CreateReportPageState();
}

class _CreateReportPageState extends State<CreateReportPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _location;
  final _picker = ImagePicker();
  String _category = 'Fasilitas umum';
  String? _evidencePath;
  String? _originalEvidencePath;
  bool _isSubmitting = false;
  bool _isPickingImage = false;
  bool _didSave = false;

  final _categories = const [
    'Fasilitas umum',
    'Lingkungan',
    'Pelayanan publik',
    'Keamanan',
    'Aspirasi umum',
  ];

  @override
  void initState() {
    super.initState();
    final report = widget.report;
    _title = TextEditingController(text: report?.title ?? '');
    _description = TextEditingController(text: report?.description ?? '');
    _location = TextEditingController(text: report?.location ?? '');
    if (report != null && _categories.contains(report.category)) {
      _category = report.category;
    }
    _evidencePath = report?.evidenceImagePath;
    _originalEvidencePath = report?.evidenceImagePath;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    if (!_didSave && _evidencePath != null && _evidencePath != _originalEvidencePath) {
      unawaited(deleteEvidenceImage(_evidencePath));
    }
    super.dispose();
  }

  Future<void> _pickEvidence(ImageSource source) async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);
    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 82,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (image == null) return;
      final savedPath = await storeEvidenceImage(image);
      if (!mounted) {
        await deleteEvidenceImage(savedPath);
        return;
      }
      final previousPath = _evidencePath;
      setState(() => _evidencePath = savedPath);
      if (previousPath != null && previousPath != _originalEvidencePath) {
        await deleteEvidenceImage(previousPath);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Foto tidak dapat dipilih: $error')),
      );
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  Future<void> _showImageSourcePicker() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Pilih dari galeri'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: const Text('Ambil foto dengan kamera'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
        ]),
      ),
    );
    if (source != null) await _pickEvidence(source);
  }

  Future<void> _removeEvidence() async {
    final currentPath = _evidencePath;
    setState(() => _evidencePath = null);
    if (currentPath != null && currentPath != _originalEvidencePath) {
      await deleteEvidenceImage(currentPath);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      if (widget.report == null) {
        await widget.appState.addReport(
          title: _title.text.trim(),
          category: _category,
          description: _description.text.trim(),
          location: _location.text.trim(),
          evidenceImagePath: _evidencePath,
        );
      } else {
        final updated = await widget.appState.updateReport(
          reportId: widget.report!.id,
          title: _title.text.trim(),
          category: _category,
          description: _description.text.trim(),
          location: _location.text.trim(),
          evidenceImagePath: _evidencePath,
        );
        if (!updated) {
          throw StateError('Laporan tidak ditemukan atau bukan milik akun ini.');
        }
        if (_originalEvidencePath != _evidencePath) {
          await deleteEvidenceImage(_originalEvidencePath);
        }
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan laporan: $error')),
      );
      return;
    }

    if (!mounted) return;
    _didSave = true;
    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.isEditing
            ? 'Perubahan laporan berhasil disimpan.'
            : 'Laporan berhasil disimpan di perangkat ini.'),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.isEditing;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Ubah Laporan' : 'Buat Laporan')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2F8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFD5E2EF)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFF174A78)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isEditing
                            ? 'Periksa kembali informasi laporan sebelum menyimpan perubahan.'
                            : 'Tuliskan informasi dengan jelas dan sesuai fakta. Hindari mencantumkan data pribadi orang lain yang tidak diperlukan.',
                        style: const TextStyle(height: 1.4, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const _FieldLabel('Judul laporan'),
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Contoh: Lampu jalan tidak menyala'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Judul wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Kategori'),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(),
                items: _categories
                    .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                    .toList(),
                onChanged: (value) => setState(() => _category = value ?? _category),
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Lokasi kejadian'),
              TextFormField(
                controller: _location,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Jalan Melati, RT 02 / RW 03',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Lokasi wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Deskripsi laporan'),
              TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                minLines: 5,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText: 'Jelaskan kejadian, kondisi, dan informasi pendukung...',
                  alignLabelWithHint: true,
                ),
                validator: (value) => value == null || value.trim().length < 10
                    ? 'Deskripsi minimal 10 karakter'
                    : null,
              ),
              const SizedBox(height: 18),
              const _FieldLabel('Foto bukti'),
              const SizedBox(height: 8),
              if (_evidencePath == null)
                OutlinedButton.icon(
                  onPressed: _isPickingImage ? null : _showImageSourcePicker,
                  icon: _isPickingImage
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_a_photo_outlined),
                  label: Text(_isPickingImage ? 'Memuat foto...' : 'Tambah foto bukti'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    alignment: Alignment.centerLeft,
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE1E7ED)),
                  ),
                  child: Column(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(_evidencePath!),
                        height: 190,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Row(children: [
                      const Expanded(
                        child: Text('Foto bukti terlampir', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      TextButton.icon(
                        onPressed: _removeEvidence,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Hapus'),
                      ),
                      TextButton.icon(
                        onPressed: _showImageSourcePicker,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Ganti'),
                      ),
                    ]),
                  ]),
                ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Icon(isEditing ? Icons.save_outlined : Icons.send_rounded),
                  label: Text(_isSubmitting
                      ? 'Menyimpan...'
                      : isEditing
                          ? 'Simpan Perubahan'
                          : 'Kirim Laporan'),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Data laporan dan foto bukti disimpan di penyimpanan internal aplikasi.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      );
}
