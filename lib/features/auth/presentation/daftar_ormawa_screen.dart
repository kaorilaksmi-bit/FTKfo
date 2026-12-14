import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import 'auth_provider.dart';

/// Layar pendaftaran dan klaim akun ormawa FTK.
class DaftarOrmawaScreen extends StatefulWidget {
  const DaftarOrmawaScreen({super.key});

  @override
  State<DaftarOrmawaScreen> createState() => _DaftarOrmawaScreenState();
}

class _DaftarOrmawaScreenState extends State<DaftarOrmawaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _selectedOrmawaId;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthProvider>().loadAvailableOrmawa();
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.registerAndClaim(
      ormawaId: _selectedOrmawaId,
      verificationCode: _codeController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted || !success) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.ormawaDashboard,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _RegisterHeader(),
            Transform.translate(
              offset: const Offset(0, -24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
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
                            Text(
                              'Pilih ormawa',
                              style: textTheme.labelLarge?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _OrmawaSelector(
                              selectedId: _selectedOrmawaId,
                              onSelected: (id) {
                                auth.clearError();
                                setState(() => _selectedOrmawaId = id);
                              },
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Kode verifikasi',
                              style: textTheme.labelLarge?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _codeController,
                              textInputAction: TextInputAction.next,
                              validator: AuthProvider.validateVerificationCode,
                              onChanged: (_) => auth.clearError(),
                              decoration: _inputDecoration(
                                hintText: 'Kode dari pengurus fakultas',
                                prefixIcon: Icons.verified_user_outlined,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Email',
                              style: textTheme.labelLarge?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: AuthProvider.validateEmail,
                              onChanged: (_) => auth.clearError(),
                              decoration: _inputDecoration(
                                hintText: 'hmjti@undiksha.ac.id',
                                prefixIcon: Icons.mail_outline_rounded,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Password',
                              style: textTheme.labelLarge?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.next,
                              validator: AuthProvider.validateRegisterPassword,
                              onChanged: (_) => auth.clearError(),
                              decoration: _inputDecoration(
                                hintText: 'Minimal 8 karakter',
                                prefixIcon: Icons.lock_outline_rounded,
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Konfirmasi password',
                              style: textTheme.labelLarge?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: _obscureConfirm,
                              textInputAction: TextInputAction.done,
                              validator: (value) =>
                                  AuthProvider.validateConfirmPassword(
                                value,
                                _passwordController.text,
                              ),
                              onChanged: (_) => auth.clearError(),
                              onFieldSubmitted: (_) => _submit(),
                              decoration: _inputDecoration(
                                hintText: 'Ulangi password',
                                prefixIcon: Icons.lock_outline_rounded,
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm,
                                  ),
                                  icon: Icon(
                                    _obscureConfirm
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                            if (auth.errorMessage != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF1F2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFFECDD3),
                                  ),
                                ),
                                child: Text(
                                  auth.errorMessage!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: const Color(0xFFBE123C),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 22),
                            FilledButton(
                              onPressed: auth.isLoading ? null : _submit,
                              child: auth.isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: AppColors.white,
                                      ),
                                    )
                                  : const Text('Daftar'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Sudah punya akun? ',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.maybePop(context),
                          child: Text(
                            'Masuk',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.ftkBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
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
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    const borderRadius = BorderRadius.all(Radius.circular(14));
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: AppColors.textMuted),
      prefixIcon: Icon(prefixIcon, color: AppColors.ftkBlue, size: 20),
      suffixIcon: suffixIcon,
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
      focusedBorder: const OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: AppColors.ftkBlue, width: 1.5),
      ),
    );
  }
}

class _RegisterHeader extends StatelessWidget {
  const _RegisterHeader();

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
              'Daftar Ormawa',
              style: textTheme.headlineSmall?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Pilih ormawa Anda dan masukkan kode verifikasi.',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.white.withValues(alpha: 0.88),
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrmawaSelector extends StatelessWidget {
  const _OrmawaSelector({
    required this.selectedId,
    required this.onSelected,
  });

  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final textTheme = Theme.of(context).textTheme;

    if (auth.isLoadingOrmawa) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (auth.ormawaError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            auth.ormawaError!,
            style: textTheme.bodySmall?.copyWith(
              color: const Color(0xFFBE123C),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => auth.loadAvailableOrmawa(),
            child: const Text('Muat ulang'),
          ),
        ],
      );
    }

    if (auth.availableOrmawa.isEmpty) {
      return Text(
        'Seluruh ormawa sudah memiliki akun terdaftar.',
        style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: auth.availableOrmawa.map((ormawa) {
        final isSelected = ormawa.id == selectedId;
        return ChoiceChip(
          label: Text(ormawa.nama),
          selected: isSelected,
          onSelected: (_) => onSelected(ormawa.id),
          selectedColor: AppColors.ftkBlue,
          backgroundColor: AppColors.white,
          checkmarkColor: AppColors.white,
          labelStyle: textTheme.labelLarge?.copyWith(
            color: isSelected ? AppColors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
          side: BorderSide(
            color: isSelected ? AppColors.ftkBlue : AppColors.border,
          ),
          shape: const StadiumBorder(),
        );
      }).toList(),
    );
  }
}
