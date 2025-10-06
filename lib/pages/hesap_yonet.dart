// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:mytodo/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HesapYonet extends StatefulWidget {
  const HesapYonet({super.key});

  @override
  State<HesapYonet> createState() => _HesapYonetState();
}

class _HesapYonetState extends State<HesapYonet> {
  User? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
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

  Future<void> _signOut() async {
    try {
      await AuthService.signOut();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Çıkış yapıldı'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Sayfa kapatılır
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Çıkış yapılamadı: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(
          'Oturumu kapattığınızda, yeniden oturum açana kadar hesabınız bu cihazda unutulur.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('İPTAL', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _signOut();
            },
            child: Text(
              'EVET, OTURUMU KAPAT',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hesap Yönetimi'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : !AuthService.isSignedIn || _currentUser == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Giriş yapılmamış',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            )
          : ListView(
              children: [
                // Kullanıcı Hesap Bilgileri ListTile
                ListTile(
                  leading: CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.teal,
                    backgroundImage: _currentUser?.photoURL != null
                        ? NetworkImage(_currentUser!.photoURL!)
                        : null,
                    child: _currentUser?.photoURL == null
                        ? Text(
                            AuthService.getInitials(
                              _currentUser?.displayName ?? 'K',
                            ),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  title: Text(
                    _currentUser?.displayName ?? 'İsimsiz Kullanıcı',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text(
                    _currentUser?.email ?? 'E-posta bulunamadı',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),

                // Oturumu Kapat
                ListTile(
                  leading: Icon(Icons.logout, color: Colors.red),
                  title: Text(
                    'Oturumu Kapat',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  onTap: _showSignOutDialog,
                ),
              ],
            ),
    );
  }
}
