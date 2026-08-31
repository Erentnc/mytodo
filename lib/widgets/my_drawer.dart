// lib/widgets/my_drawer.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mytodo/pages/ayarlar.dart';
import 'package:mytodo/pages/hesap_ekle.dart';
import 'package:mytodo/pages/hesap_yonet.dart';
import 'package:mytodo/providers/auth_provider.dart';
import 'package:mytodo/providers/task_provider.dart';
import 'package:mytodo/providers/todo_list_provider.dart';
import 'package:mytodo/services/auth_service.dart';
import 'package:mytodo/theme/app_colors.dart';

class MyDrawer extends ConsumerWidget {
  const MyDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Kullanıcı bilgisi
    final userAsync = ref.watch(authStateProvider);
    final user = switch (userAsync) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final isSignedIn = user != null;

    // Görev ve liste istatistikleri
    final todayCount = switch (ref.watch(todayTasksProvider)) {
      AsyncData(:final value) => value.length,
      _ => 0,
    };

    final importantCount = switch (ref.watch(importantTasksProvider)) {
      AsyncData(:final value) => value.length,
      _ => 0,
    };

    final plannedCount = switch (ref.watch(
      tasksByCategoryProvider('planlanan'),
    )) {
      AsyncData(:final value) => value.length,
      _ => 0,
    };

    final allTasksCount = switch (ref.watch(allTasksProvider)) {
      AsyncData(:final value) => value.length,
      _ => 0,
    };

    final customListsCount = switch (ref.watch(todoListsProvider)) {
      AsyncData(:final value) => value.length,
      _ => 0,
    };

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF141416) : Colors.white,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // 1. Profil / Marka Başlığı
            _buildDrawerHeader(context, user, isSignedIn, isDark),

            // 2. İçerik
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                children: [
                  // Veri ve Özet Bölümü
                  _buildSectionLabel('VERİ VE ÖZET'),
                  const SizedBox(height: 8),
                  _buildSummaryGrid(
                    isDark: isDark,
                    todayCount: todayCount,
                    importantCount: importantCount,
                    plannedCount: plannedCount,
                    totalTasksCount: allTasksCount,
                    customListsCount: customListsCount,
                  ),

                  const SizedBox(height: 20),

                  // Menü Öğeleri
                  _buildSectionLabel('HESAP VE UYGULAMA'),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E1E22)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF2C2C32)
                            : const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Column(
                        children: [
                          if (!isSignedIn)
                            _buildDrawerMenuItem(
                              isDark: isDark,
                              context: context,
                              icon: Icons.person_add_alt_1_rounded,
                              iconColor: const Color(0xFF3B82F6),
                              title: 'Hesap Ekle',
                              subtitle: 'Microsoft ile senkronize et',
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const HesapEkle(),
                                  ),
                                );
                              },
                            )
                          else
                            _buildDrawerMenuItem(
                              isDark: isDark,
                              context: context,
                              icon: FontAwesomeIcons.userGear,
                              iconColor: const Color(0xFF3B82F6),
                              title: 'Hesapları Yönet',
                              subtitle: user.email ?? 'Profil detayları',
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const HesapYonet(),
                                  ),
                                );
                              },
                            ),
                          Divider(
                            height: 1,
                            indent: 52,
                            color: isDark
                                ? const Color(0xFF2A2A30)
                                : const Color(0xFFE2E8F0),
                          ),
                          _buildDrawerMenuItem(
                            isDark: isDark,
                            context: context,
                            icon: Icons.settings_outlined,
                            iconColor: theme.colorScheme.primary,
                            title: 'Ayarlar',
                            subtitle: 'Görünüm, tercihler ve bildirimler',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const Ayarlar(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 3. Alt Sürüm Bilgisi
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'MyTodo v1.0.0 Pro',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? Colors.grey.shade600
                          : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader(
    BuildContext context,
    dynamic user,
    bool isSignedIn,
    bool isDark,
  ) {
    final theme = Theme.of(context);
    final displayName = isSignedIn
        ? (user?.displayName ?? 'Kullanıcı')
        : 'Misafir Kullanıcı';
    final email = isSignedIn
        ? (user?.email ?? 'Microsoft Hesabı')
        : 'Çevrimdışı Mod';
    final photoUrl = user?.photoURL;
    final initials = AuthService.getInitials(displayName);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20,
        bottom: 20,
        left: 20,
        right: 20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withValues(alpha: 0.85),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  backgroundImage: photoUrl != null
                      ? NetworkImage(photoUrl)
                      : null,
                  child: photoUrl == null
                      ? Text(
                          initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: isSignedIn
                            ? const Color(0xFF34D399)
                            : Colors.orangeAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isSignedIn ? 'Bulut Aktif' : 'Yerel Mod',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            displayName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            email,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: Color(0xFF94A3B8),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid({
    required bool isDark,
    required int todayCount,
    required int importantCount,
    required int plannedCount,
    required int totalTasksCount,
    required int customListsCount,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? const Color.fromARGB(255, 18, 18, 21)
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2C32) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMiniStat(
                  icon: Icons.wb_sunny_rounded,
                  color: Colors.orange,
                  label: 'Günüm',
                  count: '$todayCount',
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniStat(
                  icon: Icons.star_rounded,
                  color: Colors.pinkAccent,
                  label: 'Önemli',
                  count: '$importantCount',
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMiniStat(
                  icon: Icons.calendar_month_rounded,
                  color: isDark
                      ? AppColors.planlananDark
                      : AppColors.planlananLight,
                  label: 'Planlanan',
                  count: '$plannedCount',
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniStat(
                  icon: Icons.task_alt_rounded,
                  color: const Color(0xFF3B82F6),
                  label: 'Toplam',
                  count: '$totalTasksCount',
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat({
    required IconData icon,
    required Color color,
    required String label,
    required String count,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color.fromARGB(255, 18, 18, 21) : Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerMenuItem({
    required bool isDark,
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isDark ? const Color.fromARGB(255, 18, 18, 21) : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
