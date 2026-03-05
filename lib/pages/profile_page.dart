// p/lib/pages/profile_page.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:project_akhir1/pages/login_page.dart';
import 'package:project_akhir1/utils/app_theme.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final User? user = FirebaseAuth.instance.currentUser;

  // Fungsi untuk menampilkan dialog ubah password
  void _showChangePasswordDialog() {
    final formKey = GlobalKey<FormState>();
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        // Gunakan StatefulBuilder agar bisa update state (loading) di dalam dialog
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text("Ubah Password"),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: currentPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password Saat Ini',
                        ),
                        validator:
                            (val) => val!.isEmpty ? 'Tidak boleh kosong' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: newPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password Baru',
                        ),
                        validator:
                            (val) =>
                                val!.length < 6 ? 'Minimal 6 karakter' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Konfirmasi Password Baru',
                        ),
                        validator:
                            (val) =>
                                val != newPasswordController.text
                                    ? 'Password tidak sama'
                                    : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text("Batal"),
                ),
                ElevatedButton(
                  onPressed:
                      isLoading
                          ? null
                          : () async {
                            if (formKey.currentState!.validate()) {
                              setDialogState(() => isLoading = true);

                              try {
                                // 1. Re-autentikasi pengguna
                                AuthCredential credential =
                                    EmailAuthProvider.credential(
                                      email: user!.email!,
                                      password: currentPasswordController.text,
                                    );
                                await user!.reauthenticateWithCredential(
                                  credential,
                                );

                                // 2. Jika berhasil, perbarui password
                                await user!.updatePassword(
                                  newPasswordController.text,
                                );

                                if (mounted) {
                                  Navigator.of(context).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Password berhasil diubah!",
                                      ),
                                      backgroundColor: AppColors.incomeColor,
                                    ),
                                  );
                                }
                              } on FirebaseAuthException catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        e.code == 'wrong-password'
                                            ? 'Password saat ini salah.'
                                            : 'Terjadi kesalahan: ${e.message}',
                                      ),
                                      backgroundColor: AppColors.expenseColor,
                                    ),
                                  );
                                }
                              } finally {
                                setDialogState(() => isLoading = false);
                              }
                            }
                          },
                  child:
                      isLoading
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : const Text("Simpan"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _logout() async {
    if (!mounted) return;
    await FirebaseAuth.instance.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (Route<dynamic> route) => false,
    );
  }

  void _showLogoutConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Logout'),
          content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: _logout,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.expenseColor,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String email = user?.email ?? "User";
    final String initial = email.isNotEmpty ? email[0].toUpperCase() : "U";
    final String joinDate =
        user?.metadata.creationTime != null
            ? DateFormat(
              'dd MMMM yyyy',
              'id_ID',
            ).format(user!.metadata.creationTime!)
            : "N/A";

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        children: [
          _buildProfileHeader(initial, email),
          const SizedBox(height: 32),
          Text(
            "Akun",
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          _buildInfoCard(joinDate),
          const SizedBox(height: 24),
          Text(
            "Keamanan",
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          _buildSettingsCard(),
          const SizedBox(height: 32),
          _buildLogoutButton(),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(String initial, String email) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: AppColors.primaryColor.withOpacity(0.1),
          child: Text(
            initial,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: AppColors.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          email,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildInfoCard(String joinDate) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListTile(
          leading: const Icon(
            Icons.date_range_rounded,
            color: AppColors.textSecondary,
          ),
          title: const Text("Tanggal Bergabung"),
          trailing: Text(
            joinDate,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Card(
      child: Column(
        children: [
          _buildMenuOption(
            icon: Icons.lock_outline_rounded,
            title: "Ubah Password",
            onTap: _showChangePasswordDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: AppColors.textSecondary,
      ),
      onTap: onTap,
    );
  }

  Widget _buildLogoutButton() {
    return OutlinedButton.icon(
      onPressed: _showLogoutConfirmationDialog,
      icon: const Icon(Icons.logout),
      label: const Text('Logout'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.expenseColor,
        side: const BorderSide(color: AppColors.expenseColor),
        padding: const EdgeInsets.symmetric(vertical: 14),
        minimumSize: const Size(double.infinity, 50),
      ),
    );
  }
}
