
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';
import '../utils/app_colors.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  bool _saving = false;
  bool _changingPhoto = false;

  @override
  void initState() {
    super.initState();

    final user = context.read<AccountState>().currentUser;
    _nameController.text = user?.name ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _changePhoto() async {
    setState(() => _changingPhoto = true);

    final error = await context
        .read<AccountState>()
        .updateProfilePhoto();

    if (!mounted) return;

    setState(() => _changingPhoto = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  Future<void> _removePhoto() async {
    final account = context.read<AccountState>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus foto profil?'),
        content: const Text(
          'Foto profil akan dikembalikan menjadi inisial nama.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final error = await account.removeProfilePhoto();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Foto profil berhasil dihapus'),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final account = context.read<AccountState>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _saving = true);

    final error = await account.updateProfile(
      name: _nameController.text.trim(),
    );

    if (!mounted) return;

    setState(() => _saving = false);

    if (error != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    messenger.showSnackBar(
      const SnackBar(
        content: Text('Profil berhasil diperbarui'),
        backgroundColor: AppColors.primary,
      ),
    );

    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AccountState>().currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Pengguna tidak ditemukan'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F1E7),
      appBar: AppBar(
        title: const Text('Edit Profil'),
        backgroundColor: const Color(0xFFF8F1E7),
        elevation: 0,
      ),
      body: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: EditProfileCowPainter(),
              ),
            ),
          ),

          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 10),

                // FOTO PROFIL
                Center(
                  child: GestureDetector(
                    onTap: _changingPhoto ? null : _changePhoto,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 58,
                          backgroundColor: AppColors.primary,
                          backgroundImage:
                              user.photoPath != null &&
                                      File(user.photoPath!).existsSync()
                                  ? FileImage(File(user.photoPath!))
                                  : null,
                          child: user.photoPath == null ||
                                  !File(user.photoPath!).existsSync()
                              ? Text(
                                  user.initial,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 38,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),

                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: AppColors.primaryDeep,
                            shape: BoxShape.circle,
                          ),
                          child: _changingPhoto
                              ? const SizedBox(
                                  width: 19,
                                  height: 19,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                const Center(
                  child: Text(
                    'Ketuk foto untuk mengganti',
                    style: TextStyle(
                      color: Color(0xFF75675D),
                      fontSize: 12,
                    ),
                  ),
                ),

                if (user.photoPath != null)
                  Center(
                    child: TextButton.icon(
                      onPressed: _removePhoto,
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                      ),
                      label: const Text('Hapus foto'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                const Center(
                  child: Text(
                    'Ubah informasi profil kamu',
                    style: TextStyle(
                      color: Color(0xFF75675D),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nama Lengkap',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextFormField(
                        key: const Key('edit_name'),
                        controller: _nameController,
                        textCapitalization:
                            TextCapitalization.words,
                        decoration: InputDecoration(
                          hintText: 'Masukkan nama lengkap',
                          prefixIcon: const Icon(
                            Icons.person_outline,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Color(0xFFE9DCCB),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Nama tidak boleh kosong';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Email',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 8),

                      TextFormField(
                        initialValue: user.email,
                        readOnly: true,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.email_outlined,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF1E9DE),
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          helperText:
                              'Email akun tidak dapat diubah di sini',
                        ),
                      ),

                      const SizedBox(height: 32),

                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          key: const Key('edit_save'),
                          onPressed:
                              _saving ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(16),
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Simpan Perubahan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// BACKGROUND CORAK SAPI
// ==========================================

class EditProfileCowPainter extends CustomPainter {
  const EditProfileCowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFEADAC6)
      ..style = PaintingStyle.fill;

    final spot1 = Path()
      ..moveTo(size.width * 0.78, 0)
      ..cubicTo(
        size.width * 0.65,
        size.height * 0.04,
        size.width * 0.95,
        size.height * 0.08,
        size.width,
        size.height * 0.13,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(spot1, paint);

    final spot2 = Path()
      ..moveTo(0, size.height * 0.30)
      ..cubicTo(
        size.width * 0.12,
        size.height * 0.25,
        size.width * 0.27,
        size.height * 0.35,
        size.width * 0.12,
        size.height * 0.43,
      )
      ..cubicTo(
        size.width * 0.04,
        size.height * 0.49,
        size.width * 0.20,
        size.height * 0.52,
        0,
        size.height * 0.57,
      )
      ..close();

    canvas.drawPath(spot2, paint);

    final spot3 = Path()
      ..moveTo(size.width, size.height * 0.53)
      ..cubicTo(
        size.width * 0.82,
        size.height * 0.47,
        size.width * 0.73,
        size.height * 0.59,
        size.width,
        size.height * 0.65,
      )
      ..close();

    canvas.drawPath(spot3, paint);

    final spot4 = Path()
      ..moveTo(0, size.height * 0.88)
      ..cubicTo(
        size.width * 0.18,
        size.height * 0.78,
        size.width * 0.27,
        size.height * 0.97,
        size.width * 0.48,
        size.height * 0.91,
      )
      ..cubicTo(
        size.width * 0.75,
        size.height * 0.85,
        size.width * 0.82,
        size.height * 0.78,
        size.width,
        size.height * 0.86,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(spot4, paint);
  }

  @override
  bool shouldRepaint(
    covariant EditProfileCowPainter oldDelegate,
  ) {
    return false;
  }
}
