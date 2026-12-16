import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/team_feedback_config.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../agenda/presentation/agenda_provider.dart';
import '../../agenda/presentation/agenda_shared_widgets.dart';
import 'reminder_provider.dart';

/// Fungsi pembuka tautan `mailto:` yang dapat disuntikkan untuk pengujian.
typedef FeedbackUrlLauncher = Future<bool> Function(Uri uri);

/// Layar Settings untuk mengatur pengingat, cache agenda, masuk ormawa, Feedback, dan About Us.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.feedbackLauncher,
  });

  final FeedbackUrlLauncher? feedbackLauncher;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isRefreshingCache = false;
  bool _isClearingCache = false;

  Future<void> _refreshCache() async {
    if (_isRefreshingCache) return;
    setState(() => _isRefreshingCache = true);

    final agendaProvider = context.read<AgendaProvider>();
    final messenger = ScaffoldMessenger.of(context);

    await agendaProvider.loadAgendas();
    if (!mounted) return;

    setState(() => _isRefreshingCache = false);

    final String message;
    if (agendaProvider.status == AgendaStatus.gagal) {
      message = agendaProvider.errorMessage ??
          'Gagal memperbarui cache. Periksa koneksi internet Anda.';
    } else if (agendaProvider.isFromCache) {
      message = 'Sedang offline. Menampilkan cache agenda yang tersimpan.';
    } else {
      message = 'Cache agenda berhasil diperbarui.';
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmAndClearCache() async {
    if (_isClearingCache) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus cache agenda?'),
        content: const Text(
          'Cache daftar agenda umum dan poster cache akan dihapus. '
          'Agenda Saya dan pengingat Anda tidak akan ikut terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isClearingCache = true);
    final agendaProvider = context.read<AgendaProvider>();
    final messenger = ScaffoldMessenger.of(context);

    await agendaProvider.clearCache();
    if (!mounted) return;

    setState(() => _isClearingCache = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Cache agenda berhasil dihapus.')),
      );
  }

  Future<void> _openFeedbackMailto() async {
    final uri = TeamFeedbackConfig.buildFeedbackMailtoUri();
    final messenger = ScaffoldMessenger.of(context);

    bool launched = false;
    try {
      if (widget.feedbackLauncher != null) {
        launched = await widget.feedbackLauncher!(uri);
      } else {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      launched = false;
    }

    if (!mounted || launched) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Tidak ada aplikasi email yang tersedia di perangkat.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final reminderProvider = context.watch<ReminderProvider>();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          AgendaCurvedHeader(
            child: Row(
              children: [
                Material(
                  color: AppColors.white.withValues(alpha: 0.2),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.white,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Settings',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                _SettingsSectionCard(
                  title: 'Notifikasi',
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Pengingat agenda',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      subtitle: Text(
                        'H-1 pukul 19.00 WITA dan 1 jam sebelum acara',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                      value: reminderProvider.isEnabled,
                      onChanged: (value) {
                        reminderProvider.setReminderEnabled(value);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SettingsSectionCard(
                  title: 'Cache Agenda',
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.sync_rounded,
                        color: AppColors.ftkBlue,
                      ),
                      title: const Text('Perbarui cache agenda'),
                      subtitle: const Text(
                        'Sinkronkan ulang daftar agenda terbaru dari server',
                      ),
                      trailing: _isRefreshingCache
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right_rounded),
                      onTap: _isRefreshingCache ? null : _refreshCache,
                    ),
                    const Divider(height: 16, color: AppColors.border),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.ftkBlue,
                      ),
                      title: const Text('Hapus cache agenda'),
                      subtitle: const Text(
                        'Tidak menghapus Agenda Saya dan pengingat Anda',
                      ),
                      trailing: _isClearingCache
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right_rounded),
                      onTap: _isClearingCache ? null : _confirmAndClearCache,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SettingsSectionCard(
                  title: 'Akun & Informasi',
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.login_rounded,
                        color: AppColors.ftkBlue,
                      ),
                      title: const Text('Masuk sebagai Ormawa'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).pushNamed(AppRoutes.ormawaLogin);
                      },
                    ),
                    const Divider(height: 16, color: AppColors.border),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.mail_outline_rounded,
                        color: AppColors.ftkBlue,
                      ),
                      title: const Text('Feedback'),
                      subtitle: const Text('Kirim masukan ke email tim FTKfo'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: _openFeedbackMailto,
                    ),
                    const Divider(height: 16, color: AppColors.border),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.ftkBlue,
                      ),
                      title: const Text('About Us'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).pushNamed(AppRoutes.aboutUs);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.ftkBlue,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}
