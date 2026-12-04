
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

import 'package:latihan2/widgets/edit_fullname_dialog.dart';
import '../widgets/profile_info_item.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = false;
  String fullName = '';
  String userName = '';
  int favoriteCandiCount = 0;

  String _imageFile = '';

  final picker = ImagePicker();

  // Inisialisasi
  @override
  void initState() {
    super.initState();
    loadUserData();
    loadFavoriteCount();
    _loadImage();
  }

  // Mengambil gambar dari SharedPreferences
  Future<void> _loadImage() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _imageFile = prefs.getString('profile_image_path') ?? '';
    });
  }

  // Menampilkan pilihan sumber gambar
  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Image Source'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }

  // Mengambil gambar dari kamera atau galeri
  Future<void> _getImage(ImageSource source) async {
    try {
      final pickedFile = await picker.pickImage(
        source: source,
      );

      if (pickedFile != null) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString(
          'profile_image_path',
          pickedFile.path,
        );

        if (!mounted) return;

        setState(() {
          _imageFile = pickedFile.path;
        });
      }
    } catch (e) {
      debugPrint('Gagal mengambil gambar: $e');
    }
  }

  // Mengambil data pengguna
  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    final signedIn = prefs.getBool('isSignedIn') ?? false;

    if (!signedIn) {
      if (!mounted) return;

      setState(() {
        isSignedIn = false;
        fullName = '';
        userName = '';
      });

      return;
    }

    try {
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';

      final encryptedName = prefs.getString('fullname') ?? '';
      final encryptedUsername = prefs.getString('username') ?? '';

      if (keyString.isEmpty ||
          ivString.isEmpty ||
          encryptedName.isEmpty ||
          encryptedUsername.isEmpty) {
        return;
      }

      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);

      final encrypter = encrypt.Encrypter(
        encrypt.AES(key),
      );

      final decryptedName = encrypter.decrypt64(
        encryptedName,
        iv: iv,
      );

      final decryptedUsername = encrypter.decrypt64(
        encryptedUsername,
        iv: iv,
      );

      if (!mounted) return;

      setState(() {
        isSignedIn = true;
        fullName = decryptedName;
        userName = decryptedUsername;
      });
    } catch (e) {
      debugPrint('Gagal mengambil data pengguna: $e');
    }
  }

  // Menghitung jumlah favorit
  Future<void> loadFavoriteCount() async {
    final prefs = await SharedPreferences.getInstance();

    final keys = prefs.getKeys();

    int count = 0;

    for (final key in keys) {
      if (key.startsWith('favorite_') &&
          prefs.getBool(key) == true) {
        count++;
      }
    }

    if (!mounted) return;

    setState(() {
      favoriteCandiCount = count;
    });
  }

  // Fungsi Sign In
  void signIn() async {
    await Navigator.pushNamed(context, '/signin');

    if (!mounted) return;

    await loadUserData();
    await loadFavoriteCount();
  }

  // Fungsi Sign Out
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('isSignedIn', false);
    await prefs.setString('fullname', '');
    await prefs.setString('username', '');
    await prefs.setString('password', '');

    if (!mounted) return;

    setState(() {
      isSignedIn = false;
      fullName = '';
      userName = '';
    });
  }

  // Fungsi Edit Full Name
  Future<void> editFullName() async {
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return EditFullNameDialog(
          initialName: fullName,
        );
      },
    );

    if (!mounted || newName == null || newName.isEmpty) {
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();

      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';

      if (keyString.isEmpty || ivString.isEmpty) {
        throw Exception('Encryption key atau IV tidak ditemukan');
      }

      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);

      final encrypter = encrypt.Encrypter(
        encrypt.AES(key),
      );

      final encryptedName = encrypter.encrypt(
        newName,
        iv: iv,
      );

      await prefs.setString(
        'fullname',
        encryptedName.base64,
      );

      if (!mounted) return;

      setState(() {
        fullName = newName;
      });

      debugPrint('Nama berhasil diperbarui');
    } catch (e) {
      debugPrint('Gagal mengubah nama: $e');
    }
  }

  // Tampilan ProfileScreen
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: Column(
              children: [
                // Profile Header
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 200 - 50,
                    ),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey[300],
                            backgroundImage:
                                _imageFile.isNotEmpty &&
                                        File(_imageFile).existsSync()
                                    ? FileImage(File(_imageFile))
                                    : const AssetImage(
                                        'images/placeholder_image.png',
                                      ),
                          ),
                        ),

                        if (isSignedIn)
                          IconButton(
                            onPressed: _showPicker,
                            icon: Icon(
                              Icons.camera_alt,
                              color: Colors.deepPurple[50],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Profile Info
                const SizedBox(height: 20),

                Divider(color: Colors.deepPurple[100]),

                const SizedBox(height: 4),

                ProfileInfoItem(
                  icon: Icons.lock,
                  label: 'Pengguna',
                  value: userName,
                  iconColor: Colors.amber,
                ),

                const SizedBox(height: 4),

                Divider(color: Colors.deepPurple[100]),

                const SizedBox(height: 4),

                ProfileInfoItem(
                  icon: Icons.person,
                  label: 'Nama',
                  value: fullName,
                  showEditIcon: isSignedIn,
                  onEditPressed: editFullName,
                  iconColor: Colors.blue,
                ),

                const SizedBox(height: 4),

                Divider(color: Colors.deepPurple[100]),

                const SizedBox(height: 4),

                ProfileInfoItem(
                  icon: Icons.favorite,
                  label: 'Favorit',
                  value: favoriteCandiCount.toString(),
                  iconColor: Colors.red,
                ),

                // Profile Actions
                const SizedBox(height: 4),

                Divider(color: Colors.deepPurple[100]),

                const SizedBox(height: 20),

                isSignedIn
                    ? TextButton(
                        onPressed: signOut,
                        child: const Text('Sign Out'),
                      )
                    : TextButton(
                        onPressed: signIn,
                        child: const Text('Sign In'),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
