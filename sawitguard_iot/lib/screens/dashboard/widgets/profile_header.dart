// lib/screens/dashboard/widgets/profile_header.dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/plantation_header.dart';

/// Foto profil (bisa diganti dari galeri/kamera) dan nama pemilik kebun.
/// Foto disimpan di HP ini, per akun.
class ProfileHeader extends StatefulWidget {
  final String uid;
  final String name;
  final String contact;
  final Future<void> Function(String) onRename;

  const ProfileHeader({
    super.key,
    required this.uid,
    required this.name,
    required this.contact,
    required this.onRename,
  });

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
  Uint8List? _photo;

  String get _key => 'profile_photo_${widget.uid}';

  @override
  void initState() {
    super.initState();
    _loadPhoto();
  }

  Future<void> _loadPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null && mounted) {
      setState(() => _photo = base64Decode(saved));
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      // Diperkecil agar ringan disimpan
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, base64Encode(bytes));
      if (mounted) setState(() => _photo = bytes);
    } catch (e) {
      if (mounted) _message('Gagal mengambil foto: $e');
    }
  }

  Future<void> _removePhoto() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    if (mounted) setState(() => _photo = null);
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      showDragHandle: true,
      builder: (sheet) {
        Widget option(IconData icon, String label, VoidCallback action) {
          return ListTile(
            leading: Icon(icon),
            title: Text(label),
            onTap: () {
              Navigator.pop(sheet);
              action();
            },
          );
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              option(
                Icons.photo_library_outlined,
                'Pilih dari galeri',
                () => _pickPhoto(ImageSource.gallery),
              ),
              option(
                Icons.photo_camera_outlined,
                'Ambil foto',
                () => _pickPhoto(ImageSource.camera),
              ),
              if (_photo != null)
                option(Icons.delete_outline, 'Hapus foto', _removePhoto),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editName() async {
    var input = widget.name == 'Isi nama pemilik' ? '' : widget.name;
    final name = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        title: const Text('Nama pemilik kebun'),
        content: TextFormField(
          initialValue: input,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          onChanged: (value) => input = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, input.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    try {
      await widget.onRename(name);
    } catch (e) {
      if (mounted) _message('Gagal menyimpan nama: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo;

    return PlantationHeader(
      child: Column(
        children: [
          const SizedBox(height: 8),
          Semantics(
            button: true,
            label: 'Ganti foto profil',
            child: GestureDetector(
              onTap: _showPhotoOptions,
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: AppColors.surfaceElevated,
                      backgroundImage: photo == null
                          ? null
                          : MemoryImage(photo),
                      child: photo == null
                          ? const Icon(
                              Icons.person,
                              size: 52,
                              color: AppColors.textMuted,
                            )
                          : null,
                    ),
                  ),
                  const Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.safe,
                      child: Icon(
                        Icons.photo_camera,
                        size: 17,
                        color: AppColors.background,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _editName,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    widget.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.edit, size: 16, color: Colors.white70),
              ],
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Pemilik Kebun',
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.contact,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
