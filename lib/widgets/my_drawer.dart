import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mytodo/pages/ayarlar.dart';
import 'package:mytodo/pages/hesap_ekle.dart';
import 'package:mytodo/pages/hesap_yonet.dart';
import 'package:mytodo/providers/auth_provider.dart';
import 'package:mytodo/services/auth_service.dart';

class MyDrawer extends ConsumerWidget {
  const MyDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // authStateProvider ile kullanıcıyı dinle — giriş/çıkış anında güncellenir
    final userAsync = ref.watch(authStateProvider);
    final user = switch (userAsync) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final isSignedIn = user != null;

    return Drawer(
      child: Column(
        children: [
          _buildUserHeader(context, user, isSignedIn, userAsync.isLoading),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (!isSignedIn) ...[
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HesapEkle(),
                          ),
                        );
                      },
                      child: const ListTile(
                        leading: Icon(Icons.add, color: Colors.blue),
                        title: Text('Hesap Ekle'),
                        subtitle: Text('Microsoft hesabı ile giriş yapın'),
                      ),
                    ),
                  ] else ...[
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HesapYonet(),
                          ),
                        );
                      },
                      child: const ListTile(
                        leading: Icon(FontAwesomeIcons.userPen, size: 20),
                        title: Text('Hesapları Yönet'),
                      ),
                    ),
                  ],

                  const Divider(),

                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const Ayarlar()),
                      );
                    },
                    child: const ListTile(
                      leading: Icon(Icons.settings_outlined, size: 24),
                      title: Text('Ayarlar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserHeader(
    BuildContext context,
    dynamic user,
    bool isSignedIn,
    bool isLoading,
  ) {
    if (isLoading) {
      return const UserAccountsDrawerHeader(
        accountName: Text('Yükleniyor...'),
        accountEmail: Text(''),
        currentAccountPicture: CircleAvatar(
          backgroundColor: Colors.black12,
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (!isSignedIn) {
      return UserAccountsDrawerHeader(
        accountName: const Text('Misafir Kullanıcı'),
        accountEmail: const Text('Giriş yapmadınız'),
        currentAccountPicture: const CircleAvatar(
          backgroundColor: Colors.black12,
          child: Icon(Icons.person, color: Colors.white, size: 30),
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.grey[800]!, Colors.grey[600]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      );
    }

    final displayName = user?.displayName ?? 'İsimsiz Kullanıcı';
    final email = user?.email ?? 'E-posta bulunamadı';
    final photoUrl = user?.photoURL;
    final initials = AuthService.getInitials(displayName);

    return UserAccountsDrawerHeader(
      accountName: Text(
        displayName,
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
      ),
      accountEmail: Text(
        email,
        style: const TextStyle(color: Colors.white70, fontSize: 13),
      ),
      currentAccountPicture: CircleAvatar(
        backgroundColor: Colors.white,
        backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
        child: photoUrl == null
            ? Text(
                initials,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
