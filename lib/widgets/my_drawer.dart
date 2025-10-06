import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mytodo/pages/ayarlar.dart';
import 'package:mytodo/pages/hesap_ekle.dart';
import 'package:mytodo/pages/hesap_yonet.dart';
import 'package:mytodo/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MyDrawer extends StatefulWidget {
  const MyDrawer({super.key});

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  User? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();

    AuthService.authStateChanges.listen((User? user) {
      if (mounted) {
        setState(() {
          _currentUser = user;
        });
        _loadUserInfo();
      }
    });
  }

  Future<void> _loadUserInfo() async {
    setState(() => _isLoading = true);

    try {
      final currentUser = AuthService.currentUser;

      if (mounted) {
        setState(() {
          _currentUser = currentUser;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Kullanıcı bilgileri yüklenirken hata: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          _buildUserHeader(),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (!AuthService.isSignedIn) ...[
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HesapEkle(),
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
                            builder: (context) => const HesapYonet(),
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
                        MaterialPageRoute(
                          builder: (context) => const Ayarlar(),
                        ),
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

  Widget _buildUserHeader() {
    if (_isLoading) {
      return const UserAccountsDrawerHeader(
        accountName: Text('Yükleniyor...'),
        accountEmail: Text(''),
        currentAccountPicture: CircleAvatar(
          backgroundColor: Colors.black12,
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (!AuthService.isSignedIn) {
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

    final displayName = _currentUser?.displayName ?? 'İsimsiz Kullanıcı';
    final email = _currentUser?.email ?? 'E-posta bulunamadı';
    final photoUrl = _currentUser?.photoURL;
    final initials = AuthService.getInitials(displayName);

    return UserAccountsDrawerHeader(
      accountName: Text(
        displayName,
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
      ),
      accountEmail: Text(email, style: TextStyle(color: Colors.teal)),
      currentAccountPicture: CircleAvatar(
        backgroundColor: Colors.teal,
        backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
        child: photoUrl == null
            ? Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      ),
      decoration: BoxDecoration(color: Colors.black12),
    );
  }
}
