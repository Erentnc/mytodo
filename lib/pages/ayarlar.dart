// ayarlar.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mytodo/providers/theme_provider.dart';
import 'package:mytodo/theme/app_colors.dart';

class Ayarlar extends ConsumerStatefulWidget {
  const Ayarlar({super.key});

  @override
  ConsumerState<Ayarlar> createState() => _AyarlarState();
}

class _AyarlarState extends ConsumerState<Ayarlar> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ayarlar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: 18.0,
                vertical: 12.0,
              ),
              children: [
                // Uygulama Başlık & Marka Kartı
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                          : [
                              AppColors.lightPrimary,
                              AppColors.lightPrimary.withValues(alpha: 0.85),
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (isDark ? Colors.black : AppColors.lightPrimary)
                            .withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.check_circle_outline_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'MyTodo',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Düzenli ve verimli bir gün',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'v1.0.0',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Tema ve Görünüm Bölümü
                _buildSectionHeader('GÖRÜNÜM & TEMA'),
                const SizedBox(height: 10),
                _buildCardContainer(
                  isDark: isDark,
                  child: Column(children: [_buildThemeSelector(themeMode)]),
                ),

                const SizedBox(height: 24),

                // Tercihler Bölümü
                _buildSectionHeader('GÖREV TERCİHLERİ'),
                const SizedBox(height: 10),
                _buildCardContainer(
                  isDark: isDark,
                  child: Column(
                    children: [
                      _buildSettingTile(
                        icon: Icons.notifications_none_rounded,
                        iconColor: Colors.amber.shade700,
                        title: 'Hatırlatıcı Bildirimleri',
                        subtitle: 'Görev saatinde anlık bildirim al',
                        trailing: Switch(value: true, onChanged: (_) {}),
                      ),
                      const Divider(height: 1),
                      _buildSettingTile(
                        icon: Icons.delete_outline_rounded,
                        iconColor: Colors.redAccent,
                        title: 'Silme Onayı',
                        subtitle: 'Görevleri silmeden önce onay iste',
                        trailing: Switch(value: true, onChanged: (_) {}),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Uygulama & Hakkında Bölümü
                _buildSectionHeader('HAKKINDA'),
                const SizedBox(height: 10),
                _buildCardContainer(
                  isDark: isDark,
                  child: Column(
                    children: [
                      _buildInfoTile(
                        icon: Icons.info_outline_rounded,
                        iconColor: Colors.blueAccent,
                        title: 'Uygulama Sürümü',
                        value: '1.0.0 (Build 2026)',
                      ),
                      const Divider(height: 1),
                      _buildInfoTile(
                        icon: Icons.person_outline_rounded,
                        iconColor: Colors.purpleAccent,
                        title: 'Geliştirici',
                        value: 'ern',
                      ),
                      const Divider(height: 1),
                      _buildInfoTile(
                        icon: Icons.security_rounded,
                        iconColor: Colors.teal,
                        title: 'Veri Güvenliği',
                        value: 'Firebase Bulut Senkronizasyonu',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 6.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildCardContainer({required bool isDark, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E22) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF323238) : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(16), child: child),
    );
  }

  Widget _buildThemeSelector(ThemeMode currentMode) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.palette_outlined,
                  color: Colors.indigoAccent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Tema Seçimi',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildThemeOptionCard(
                mode: ThemeMode.system,
                label: 'Sistem',
                icon: Icons.brightness_auto_rounded,
                iconColor: Colors.teal,
                isSelected: currentMode == ThemeMode.system,
                onTap: () => _setThemeMode(ThemeMode.system),
              ),
              const SizedBox(width: 10),
              _buildThemeOptionCard(
                mode: ThemeMode.light,
                label: 'Açık',
                icon: Icons.light_mode_rounded,
                iconColor: Colors.amber.shade600,
                isSelected: currentMode == ThemeMode.light,
                onTap: () => _setThemeMode(ThemeMode.light),
              ),
              const SizedBox(width: 10),
              _buildThemeOptionCard(
                mode: ThemeMode.dark,
                label: 'Koyu',
                icon: Icons.dark_mode_rounded,
                iconColor: Colors.indigoAccent,
                isSelected: currentMode == ThemeMode.dark,
                onTap: () => _setThemeMode(ThemeMode.dark),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOptionCard({
    required ThemeMode mode,
    required String label,
    required IconData icon,
    required Color iconColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.12)
                : (isDark ? const Color(0xFF24242A) : Colors.grey.shade100),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.topRight,
                clipBehavior: Clip.none,
                children: [Icon(icon, color: iconColor, size: 24)],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
      trailing: trailing,
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      trailing: Text(
        value,
        style: TextStyle(
          fontSize: 13,
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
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
