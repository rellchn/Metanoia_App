import 'package:material_ui/material_ui.dart';

import '../../models/nasabah.dart';
import '../../services/api_client.dart';
import '../../services/auth_services.dart';
import '../../services/session_manager.dart';
import '../login_screen.dart';
import 'app_bottom_navigation.dart';
import 'informasi_screen.dart';
import 'scan_qr_screen.dart';

class SayaScreen extends StatefulWidget {
  const SayaScreen({super.key});

  @override
  State<SayaScreen> createState() => _SayaScreenState();
}

class _SayaScreenState extends State<SayaScreen> {
  static const Color teal = Color(0xFF5B8E8B);
  static const Color background = Color(0xFFEEEEEE);
  static const Color blue = Color(0xFF45A9E0);

  bool isEditing = false;
  bool isSaving = false;
  bool isLoggingOut = false;

  final namaController = TextEditingController();
  final nikController = TextEditingController();
  final teleponController = TextEditingController();
  final alamatController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _syncFromSession(Session.current);
    Session.nasabah.addListener(_onSessionChanged);
    _refreshProfile();
  }

  @override
  void dispose() {
    Session.nasabah.removeListener(_onSessionChanged);
    namaController.dispose();
    nikController.dispose();
    teleponController.dispose();
    alamatController.dispose();
    super.dispose();
  }

  void _onSessionChanged() {
    if (!isEditing && mounted) {
      _syncFromSession(Session.current);
    }
  }

  void _syncFromSession(Nasabah? nasabah) {
    namaController.text = nasabah?.nama ?? '';
    nikController.text = nasabah?.nik ?? '';
    teleponController.text = nasabah?.noTelp ?? '';
    alamatController.text = nasabah?.alamat ?? '';
  }

  Future<void> _refreshProfile() async {
    try {
      await AuthService.instance.fetchMe();
    } catch (_) {
      // Gunakan data sesi yang sudah ada jika penyegaran gagal.
    }
  }

  Widget labelField(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 9, bottom: 4),
      child: Text(
        label,
        style: const TextStyle(fontSize: 10, color: Colors.black),
      ),
    );
  }

  Widget profileField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        labelField(label),
        TextField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 12),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 11,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
          ),
        ),
      ],
    );
  }

  Widget actionButton({
    required String text,
    required VoidCallback? onPressed,
    Color color = blue,
    Color textColor = Colors.white,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 37,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Future<void> simpanPerubahan() async {
    final nama = namaController.text.trim();
    final noTelp = teleponController.text.trim();
    final alamat = alamatController.text.trim();

    if (nama.isEmpty || noTelp.isEmpty || alamat.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama, nomor telepon, dan alamat wajib diisi!'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final updated = await AuthService.instance.updateProfile(
        nama: nama,
        noTelp: noTelp,
        alamat: alamat,
      );
      if (!mounted) return;
      _syncFromSession(updated);

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.fromLTRB(15, 30, 15, 15),
            content: const SizedBox(
              width: 280,
              child: Text(
                'Perubahan telah disimpan!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    setState(() {
                      isEditing = false;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Oke'),
                ),
              ),
            ],
          );
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan perubahan profil.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void batalEdit() {
    _syncFromSession(Session.current);
    setState(() {
      isEditing = false;
    });
  }

  Future<void> _bukaDialogUbahPassword() async {
    final berhasil = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ChangePasswordDialog(),
    );

    if (!mounted) return;
    if (berhasil == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password berhasil diubah.')),
      );
    }
  }

  Future<void> _logout() async {
    if (isLoggingOut) return;
    setState(() {
      isLoggingOut = true;
    });

    await AuthService.instance.logout();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void bukaMenu(String menu) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$menu akan segera tersedia.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: isEditing ? 188 : 225,
              color: teal,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Akun Saya',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: isEditing ? 105 : 132,
                    height: isEditing ? 105 : 132,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFDCE6F8),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      'assets/images/profile.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.person, size: 90, color: teal);
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    profileField(
                      label: 'Nama',
                      controller: namaController,
                      enabled: isEditing && !isSaving,
                    ),
                    const SizedBox(height: 10),

                    if (isEditing) ...[
                      profileField(
                        label: 'NIK',
                        controller: nikController,
                        enabled: false,
                      ),
                      const SizedBox(height: 10),
                    ],

                    profileField(
                      label: 'No Telepon',
                      controller: teleponController,
                      enabled: isEditing && !isSaving,
                    ),
                    const SizedBox(height: 10),
                    profileField(
                      label: 'Alamat',
                      controller: alamatController,
                      maxLines: isEditing ? 4 : 1,
                      enabled: isEditing && !isSaving,
                    ),
                    const SizedBox(height: 10),

                    if (isEditing) ...[
                      InkWell(
                        onTap: isSaving ? null : _bukaDialogUbahPassword,
                        child: const Text(
                          'Ubah Password',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      actionButton(
                        text: 'Simpan Perubahan',
                        onPressed: isSaving ? null : simpanPerubahan,
                      ),
                      const SizedBox(height: 8),
                      actionButton(
                        text: 'Batal',
                        color: Colors.grey,
                        onPressed: isSaving ? null : batalEdit,
                      ),
                    ] else ...[
                      const SizedBox(height: 15),
                      actionButton(
                        text: 'Edit Profil',
                        onPressed: () {
                          setState(() {
                            isEditing = true;
                          });
                        },
                      ),
                      const SizedBox(height: 28),
                      Align(
                        alignment: Alignment.centerRight,
                        child: InkWell(
                          onTap: isLoggingOut ? null : _logout,
                          child: const Text(
                            'Log out',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 4,
        onTap: (index) {
          if (index == 0 || index == 1) {
            Navigator.pop(context);
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ScanQrScreen()),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const InformasiScreen()),
            );
          }
        },
      ),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  static const Color teal = Color(0xFF5B8E8B);

  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isSubmitting = false;
  String? errorMessage;

  @override
  void dispose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final oldPassword = oldPasswordController.text;
    final newPassword = newPasswordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (oldPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
      setState(() {
        errorMessage = 'Semua kolom wajib diisi.';
      });
      return;
    }

    if (newPassword.length < 8) {
      setState(() {
        errorMessage = 'Password baru minimal 8 karakter.';
      });
      return;
    }

    if (newPassword != confirmPassword) {
      setState(() {
        errorMessage = 'Konfirmasi password tidak cocok.';
      });
      return;
    }

    setState(() {
      isSubmitting = true;
      errorMessage = null;
    });

    try {
      await AuthService.instance.changePassword(
        passwordLama: oldPassword,
        password: newPassword,
        passwordConfirmation: confirmPassword,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        isSubmitting = false;
        errorMessage = e.displayMessage;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        isSubmitting = false;
        errorMessage = 'Gagal mengubah password.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text(
        'Ubah Password',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Password Lama', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              TextField(
                controller: oldPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Masukkan password lama',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: teal),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Password Baru', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Minimal 8 karakter',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: teal),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Konfirmasi Password', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 6),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Masukkan ulang password baru',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: teal),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 11),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isSubmitting ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: teal,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            child: isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Simpan Password'),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: isSubmitting ? null : () => Navigator.of(context).pop(),
            child: const Text('Batal', style: TextStyle(color: Colors.black54)),
          ),
        ),
      ],
    );
  }
}
