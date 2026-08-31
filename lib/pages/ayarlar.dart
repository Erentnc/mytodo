// ayarlar.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mytodo/pages/hesap_ekle.dart';
import 'package:mytodo/pages/hesap_yonet.dart';
import 'package:mytodo/providers/auth_provider.dart';
import 'package:mytodo/providers/theme_provider.dart';
import 'package:mytodo/services/auth_service.dart';

class Ayarlar extends ConsumerStatefulWidget {
  const Ayarlar({super.key});

  @override
  ConsumerState<Ayarlar> createState() => _AyarlarState();
}

class _AyarlarState extends ConsumerState<Ayarlar> {
  bool _isLoading = false;
  bool _showCompletedTasks = true;
  bool _confirmBeforeDelete = true;
  bool _reminderNotifications = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeMode = ref.watch(themeModeProvider);
    final user = ref.watch(currentUserProvider);
    final isSignedIn = ref.watch(isSignedInProvider);

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF121214)
          : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'Ayarlar',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            letterSpacing: -0.3,
            color: theme.colorScheme.onSurface,
          ),
        ),
        iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              children: [
                // 1. Hesap & Profil Kartı
                _buildAccountHeader(context, user, isSignedIn, isDark),

                const SizedBox(height: 20),

                // 2. Tema & Görünüm
                _buildSectionTitle('GÖRÜNÜM'),
                const SizedBox(height: 8),
                _buildCardGroup(
                  isDark: isDark,
                  children: [_buildThemeSelector(themeMode, isDark)],
                ),

                const SizedBox(height: 20),

                // 3. Görev Tercihleri
                _buildSectionTitle('GÖREV TERCİHLERİ'),
                const SizedBox(height: 8),
                _buildCardGroup(
                  isDark: isDark,
                  children: [
                    _buildSwitchTile(
                      icon: Icons.notifications_active_outlined,
                      iconColor: const Color(0xFFF59E0B),
                      title: 'Hatırlatıcı Bildirimleri',
                      subtitle: 'Görev zamanı geldiğinde anlık bildirim gönder',
                      value: _reminderNotifications,
                      onChanged: (val) =>
                          setState(() => _reminderNotifications = val),
                    ),
                    _buildDivider(isDark),
                    _buildSwitchTile(
                      icon: Icons.task_alt_rounded,
                      iconColor: const Color(0xFF10B981),
                      title: 'Tamamlananları Göster',
                      subtitle: 'Tamamlanmış görevleri listelerde görünür kıl',
                      value: _showCompletedTasks,
                      onChanged: (val) =>
                          setState(() => _showCompletedTasks = val),
                    ),
                    _buildDivider(isDark),
                    _buildSwitchTile(
                      icon: Icons.shield_outlined,
                      iconColor: const Color(0xFFEF4444),
                      title: 'Silme Öncesi Onay',
                      subtitle:
                          'Görevleri kalıcı silmeden önce uyarı penceresi aç',
                      value: _confirmBeforeDelete,
                      onChanged: (val) =>
                          setState(() => _confirmBeforeDelete = val),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // 4. Hakkında & Bilgi
                _buildSectionTitle('HAKKINDA'),
                const SizedBox(height: 8),
                _buildCardGroup(
                  isDark: isDark,
                  children: [
                    _buildActionTile(
                      icon: Icons.info_outline_rounded,
                      iconColor: const Color(0xFF0EA5E9),
                      title: 'Uygulama Sürümü',
                      trailingText: '1.0.0',
                      onTap: null,
                    ),
                    _buildDivider(isDark),
                    _buildActionTile(
                      icon: Icons.cloud_done_outlined,
                      iconColor: const Color(0xFF14B8A6),
                      title: 'Bulut Altyapısı',
                      trailingText: 'Firebase Firestore',
                      onTap: null,
                    ),
                  ],
                ),

                if (isSignedIn) ...[
                  const SizedBox(height: 24),
                  _buildSignOutButton(context, isDark),
                ],

                const SizedBox(height: 36),
              ],
            ),
    );
  }

  Widget _buildAccountHeader(
    BuildContext context,
    dynamic user,
    bool isSignedIn,
    bool isDark,
  ) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color.fromARGB(255, 18, 18, 21) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2C32) : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            if (isSignedIn) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HesapYonet()),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HesapEkle()),
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                if (isSignedIn)
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: theme.colorScheme.primary.withValues(
                      alpha: 0.15,
                    ),
                    backgroundImage: user?.photoURL != null
                        ? NetworkImage(user!.photoURL!)
                        : null,
                    child: user?.photoURL == null
                        ? Text(
                            AuthService.getInitials(user?.displayName ?? 'K'),
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          )
                        : null,
                  )
                else
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: theme.colorScheme.primary,
                      size: 28,
                    ),
                  ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isSignedIn
                            ? (user?.displayName ?? 'Kullanıcı')
                            : 'Hesap Bağlanmadı',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isSignedIn
                            ? (user?.email ?? 'Microsoft Hesabı')
                            : 'Görevleri buluta eşitlemek için giriş yapın',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF64748B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 2.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: Color(0xFF94A3B8),
        ),
      ),
    );
  }

  Widget _buildCardGroup({
    required bool isDark,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color.fromARGB(255, 18, 18, 21) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2C2C32) : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 58,
      color: isDark ? const Color(0xFF2A2A30) : const Color(0xFFF1F5F9),
    );
  }

  Widget _buildThemeSelector(ThemeMode currentMode, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildThemePill(
                mode: ThemeMode.system,
                label: 'Sistem',
                icon: Icons.brightness_auto_rounded,
                iconColor: const Color(0xFF14B8A6),
                isSelected: currentMode == ThemeMode.system,
                isDark: isDark,
                onTap: () => _setThemeMode(ThemeMode.system),
              ),
              const SizedBox(width: 8),
              _buildThemePill(
                mode: ThemeMode.light,
                label: 'Açık',
                icon: Icons.light_mode_rounded,
                iconColor: const Color(0xFFF59E0B),
                isSelected: currentMode == ThemeMode.light,
                isDark: isDark,
                onTap: () => _setThemeMode(ThemeMode.light),
              ),
              const SizedBox(width: 8),
              _buildThemePill(
                mode: ThemeMode.dark,
                label: 'Koyu',
                icon: Icons.dark_mode_rounded,
                iconColor: const Color(0xFF6366F1),
                isSelected: currentMode == ThemeMode.dark,
                isDark: isDark,
                onTap: () => _setThemeMode(ThemeMode.dark),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThemePill({
    required ThemeMode mode,
    required String label,
    required IconData icon,
    required Color iconColor,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary.withValues(
                    alpha: isDark ? 0.18 : 0.1,
                  )
                : (isDark ? const Color(0xFF25252A) : const Color(0xFFF8FAFC)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : (isDark
                        ? const Color(0xFF323238)
                        : const Color(0xFFE2E8F0)),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? theme.colorScheme.primary : iconColor,
                size: 22,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : (isDark ? Colors.white : const Color(0xFF1E293B)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 24),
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
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? trailingText,
    bool showArrow = false,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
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
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              if (trailingText != null)
                Text(
                  trailingText,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
              if (showArrow) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: Color(0xFF94A3B8),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignOutButton(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E22) : Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showSignOutDialog(context),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 14.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.logout_rounded, color: Color(0xFFEF4444), size: 20),
                SizedBox(width: 8),
                Text(
                  'Oturumu Kapat',
                  style: TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Oturumu Kapat'),
        content: const Text(
          'Hesabınızdan çıkış yapmak istediğinize emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.signOut();
            },
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    setState(() => _isLoading = true);
    try {
      await ref.read(themeModeProvider.notifier).setThemeMode(mode);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tema kaydedilemedi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
