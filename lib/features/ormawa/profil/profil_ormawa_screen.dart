import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/presentation/auth_provider.dart';
import 'ormawa_profile_provider.dart';

/// Layar pengelolaan profil ormawa (logo, deskripsi, dan kontak).
class ProfilOrmawaScreen extends StatefulWidget {
  const ProfilOrmawaScreen({super.key});

  @override
  State<ProfilOrmawaScreen> createState() => _ProfilOrmawaScreenState();
}

class _ProfilOrmawaScreenState extends State<ProfilOrmawaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _errorBoxKey = GlobalKey();
  final _namaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _kontakController = TextEditingController();
  final _emailController = TextEditingController();
  final _picker = ImagePicker();
  bool _controllersSynced = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OrmawaProfileProvider>().loadProfile();
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    _kontakController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _syncControllersIfNeeded(OrmawaProfileProvider provider, String? email) {
    final profile = provider.profile;
    if (profile == null || _controllersSynced) return;
    _namaController.text = profile.nama;
    _deskripsiController.text = profile.deskripsi;
    _kontakController.text = profile.kontak;
    _emailController.text = email ?? '-';
    _controllersSynced = true;
  }

  Future<void> _showLogoSourceSheet() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.ftkBlue,
                ),
                title: const Text('Kamera'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.ftkBlue,
                ),
                title: const Text('Galeri'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null || !mounted) return;

    final picked = await _picker.pickImage(source: source);
    if (picked == null || !mounted) return;

    final rawBytes = await picked.readAsBytes();
    final compressed = await FlutterImageCompress.compressWithList(
      rawBytes,
      minWidth: 1024,
      minHeight: 1024,
      quality: 80,
      format: CompressFormat.jpeg,
    );

    if (!mounted) return;
    context.read<OrmawaProfileProvider>().setPendingLogo(
          bytes: compressed,
          extension: 'jpg',
        );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final provider = context.read<OrmawaProfileProvider>();
    final ok = await provider.saveProfile(
      deskripsi: _deskripsiController.text,
      kontak: _kontakController.text,
    );

    if (!mounted) return;
    if (!ok) {
      final message =
          provider.errorMessage ?? 'Gagal menyimpan profil ormawa.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _errorBoxKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 250),
          );
        }
      });
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil ormawa berhasil disimpan.')),
    );
  }

  Future<void> _signOut() async {
    final ok = await context.read<AuthProvider>().signOut();
    if (!mounted || !ok) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.welcome,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<OrmawaProfileProvider>();
    final authProvider = context.watch<AuthProvider>();
    _syncControllersIfNeeded(profileProvider, authProvider.currentUserEmail);

    final textTheme = Theme.of(context).textTheme;
    final profile = profileProvider.profile;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _ProfileHeader(),
            Transform.translate(
              offset: const Offset(0, -24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: profileProvider.isLoading
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : profile == null
                        ? _ProfileLoadErrorCard(
                            message: profileProvider.errorMessage ??
                                'Gagal memuat profil ormawa.',
                            isAuthLoading: authProvider.isLoading,
                            onRetry: () => profileProvider.loadProfile(),
                            onSignOut: _signOut,
                          )
                        : Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.darkBlue.withValues(alpha: 0.08),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(
                                child: _LogoAvatar(
                                  pendingBytes:
                                      profileProvider.pendingLogoBytes,
                                  logoUrl: profile.logoUrl,
                                  onPickTap: profileProvider.isSaving
                                      ? null
                                      : _showLogoSourceSheet,
                                ),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                'Nama ormawa',
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _namaController,
                                readOnly: true,
                                enabled: false,
                                decoration: _inputDecoration(
                                  hintText: '-',
                                  helperText: 'Nama ormawa tidak dapat diubah',
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Deskripsi',
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _deskripsiController,
                                maxLines: 3,
                                maxLength:
                                    OrmawaProfileProvider.maxDeskripsiLength,
                                validator:
                                    OrmawaProfileProvider.validateDeskripsi,
                                decoration: _inputDecoration(
                                  hintText: 'Deskripsi singkat ormawa...',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Kontak (Instagram / WhatsApp)',
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _kontakController,
                                maxLength: OrmawaProfileProvider.maxKontakLength,
                                validator: OrmawaProfileProvider.validateKontak,
                                decoration: _inputDecoration(
                                  hintText: '@hmjti_undiksha / 0812...',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Email akun',
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _emailController,
                                readOnly: true,
                                enabled: false,
                                decoration: _inputDecoration(hintText: '-'),
                              ),
                              if (profileProvider.errorMessage != null) ...[
                                const SizedBox(height: 16),
                                Container(
                                  key: _errorBoxKey,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF1F2),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFFECDD3),
                                    ),
                                  ),
                                  child: Text(
                                    profileProvider.errorMessage!,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: const Color(0xFFBE123C),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 22),
                              FilledButton(
                                onPressed:
                                    profileProvider.isSaving ? null : _save,
                                child: profileProvider.isSaving
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: AppColors.white,
                                        ),
                                      )
                                    : const Text('Simpan Perubahan'),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed:
                                    authProvider.isLoading ? null : _signOut,
                                icon: const Icon(Icons.logout_rounded, size: 19),
                                label: const Text('Keluar dari akun'),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    String? helperText,
  }) {
    const borderRadius = BorderRadius.all(Radius.circular(14));
    return InputDecoration(
      hintText: hintText,
      helperText: helperText,
      hintStyle: const TextStyle(color: AppColors.textMuted),
      filled: true,
      fillColor: const Color(0xFFF8FAFF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: const OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: AppColors.border),
      ),
      disabledBorder: const OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: AppColors.ftkBlue, width: 1.5),
      ),
    );
  }
}

class _ProfileLoadErrorCard extends StatelessWidget {
  const _ProfileLoadErrorCard({
    required this.message,
    required this.isAuthLoading,
    required this.onRetry,
    required this.onSignOut,
  });

  final String message;
  final bool isAuthLoading;
  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBlue.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 44,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba lagi'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: isAuthLoading ? null : onSignOut,
            icon: const Icon(Icons.logout_rounded, size: 19),
            label: const Text('Keluar dari akun'),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 44),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.ftkBlue, AppColors.darkBlue],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              onPressed: () => Navigator.maybePop(context),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.white.withValues(alpha: 0.16),
                foregroundColor: AppColors.white,
              ),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            const SizedBox(height: 16),
            Text(
              'Profil Ormawa',
              style: textTheme.headlineSmall?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoAvatar extends StatelessWidget {
  const _LogoAvatar({
    required this.pendingBytes,
    required this.logoUrl,
    required this.onPickTap,
  });

  final dynamic pendingBytes;
  final String? logoUrl;
  final VoidCallback? onPickTap;

  @override
  Widget build(BuildContext context) {
    Widget imageChild;
    if (pendingBytes != null) {
      imageChild = Image.memory(pendingBytes, fit: BoxFit.cover);
    } else if (logoUrl != null && logoUrl!.isNotEmpty) {
      imageChild = Image.network(
        logoUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Icon(
          Icons.groups_rounded,
          color: AppColors.ftkBlue,
          size: 40,
        ),
      );
    } else {
      imageChild = const Icon(
        Icons.groups_rounded,
        color: AppColors.ftkBlue,
        size: 40,
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 92,
          height: 92,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.sky,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border, width: 2),
          ),
          child: imageChild,
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: Material(
            color: AppColors.ftkBlue,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPickTap,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: AppColors.white,
                  size: 18,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
