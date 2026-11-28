// Collects and keeps profile biodata in memory for the current app session.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  final _kelasController = TextEditingController();
  final _emailController = TextEditingController();
  final RxBool _profilTersimpan = false.obs;

  Map<String, String>? _dataTersimpan;

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _kelasController.dispose();
    _emailController.dispose();
    _profilTersimpan.close();
    super.dispose();
  }

  void _simpanProfil() {
    _dataTersimpan = {
      'nama': _namaController.text.trim(),
      'nim': _nimController.text.trim(),
      'kelas': _kelasController.text.trim(),
      'email': _emailController.text.trim(),
    };
    _profilTersimpan.value = true;

    Get.snackbar(
      'Profil Disimpan',
      'Data profil tersimpan selama sesi aplikasi ini.',
      backgroundColor: Theme.of(context).colorScheme.primary,
      colorText: Theme.of(context).colorScheme.onPrimary,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _ubahProfil(String value) {
    if (_profilTersimpan.value) {
      _profilTersimpan.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Profil',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Lengkapi biodata untuk profil MyMovieList.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Mode Gelap'),
              subtitle: const Text('Sesuaikan tampilan aplikasi'),
              value: Get.isDarkMode,
              onChanged: (isDark) => Get.changeThemeMode(
                isDark ? ThemeMode.dark : ThemeMode.light,
              ),
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _namaController,
              label: 'Nama Lengkap',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _nimController,
              label: 'NIM',
              icon: Icons.badge_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _kelasController,
              label: 'Kelas',
              icon: Icons.class_outlined,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _emailController,
              label: 'Email',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _simpanProfil,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan'),
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (!_profilTersimpan.value) {
                return const SizedBox.shrink();
              }

              return Text(
                'Profil tersimpan untuk ${_dataTersimpan?['nama'] ?? 'pengguna'}.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colorScheme.primary),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: _ubahProfil,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }
}
