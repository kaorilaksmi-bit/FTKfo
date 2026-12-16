import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Avatar bulat untuk menampilkan logo ormawa dengan fallback inisial berwarna.
///
/// Widget ini dapat dipakai ulang oleh fitur lain (misalnya `Community` dan
/// `Detail Ormawa` pada `T13`) untuk menampilkan logo dari [logoUrl] dengan
/// cache-buster [updatedAt], serta inisial berwarna saat logo kosong/offline.
class OrmawaAvatar extends StatelessWidget {
  /// Membuat avatar bulat ormawa berukuran diameter `radius * 2`.
  const OrmawaAvatar({
    super.key,
    required this.nama,
    this.logoUrl,
    this.updatedAt,
    this.radius = 26,
  });

  static const Color _hmjTekInColor = Color(0xFF2477D6);
  static const Color _studyClubColor = Color(0xFF0E7C9B);
  static const Color _pokjaColor = Color(0xFF4F63D8);

  /// Nama ormawa (dipakai untuk menentukan inisial dan warna latar fallback).
  final String nama;

  /// URL logo publik ormawa dari Storage Supabase.
  final String? logoUrl;

  /// Waktu pembaruan terakhir profil ormawa untuk penanda versi URL (`?v=`).
  final DateTime? updatedAt;

  /// Jari-jari lingkaran avatar (bawaan `26`).
  final double radius;

  /// Menambahkan parameter versi `v=<ms>` dari [updatedAt] ke [logoUrl].
  static String? versionedLogoUrl(String? logoUrl, DateTime? updatedAt) {
    final trimmed = logoUrl?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (updatedAt == null) return trimmed;

    final separator = trimmed.contains('?') ? '&' : '?';
    final version = updatedAt.toUtc().millisecondsSinceEpoch;
    return '$trimmed${separator}v=$version';
  }

  /// Mengembalikan pasangan `(initials, color)` berdasarkan [nama] ormawa.
  static ({String initials, Color color}) styleForOrmawa(String nama) {
    final normalized = nama.trim().toLowerCase();
    switch (normalized) {
      case 'bem ftk':
        return (initials: 'BEM', color: AppColors.darkBlue);
      case 'hmj ti':
        return (initials: 'TI', color: AppColors.ftkBlue);
      case 'hmj tek-in':
        return (initials: 'TK', color: _hmjTekInColor);
      case 'study club':
        return (initials: 'SC', color: _studyClubColor);
      case 'pokja':
        return (initials: 'PJ', color: _pokjaColor);
      default:
        return (initials: _autoInitials(nama), color: AppColors.ftkBlue);
    }
  }

  static String _autoInitials(String nama) {
    final words = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      return words.first[0].toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final url = versionedLogoUrl(logoUrl, updatedAt);
    final fallback = _InitialsCircle(nama: nama, size: size, radius: radius);

    if (url == null) {
      return fallback;
    }

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return fallback;
          },
          errorBuilder: (_, _, _) => fallback,
        ),
      ),
    );
  }
}

class _InitialsCircle extends StatelessWidget {
  const _InitialsCircle({
    required this.nama,
    required this.size,
    required this.radius,
  });

  final String nama;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final style = OrmawaAvatar.styleForOrmawa(nama);
    final fontSize = style.initials.length >= 3 ? radius * 0.54 : radius * 0.65;

    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: style.color,
        alignment: Alignment.center,
        child: Text(
          style.initials,
          maxLines: 1,
          style: TextStyle(
            color: AppColors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
