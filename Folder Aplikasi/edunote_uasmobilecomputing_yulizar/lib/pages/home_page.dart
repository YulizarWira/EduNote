import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'article_tab.dart';
import 'note_tab.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String namaUser = '';
  String fotoUser = '';

  final String baseImageUrl =
      'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/uploads/profile/';

  @override
  void initState() {
    super.initState();
    getUserData();
  }

  // ================= AMBIL DATA USER =================
  Future<void> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      namaUser = prefs.getString('nama') ?? '';
      fotoUser = prefs.getString('foto') ?? '';
    });
  }

  // ================= LOGOUT =================
  Future<void> logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacementNamed(context, '/');
  }

  // ================= AMBIL INISIAL =================
  String getInitial(String nama) {
    if (nama.isEmpty) return '';
    return nama.trim()[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    String? imageUrl =
    fotoUser.isNotEmpty ? '$baseImageUrl$fotoUser' : null;

    return Scaffold(
      extendBodyBehindAppBar: true,

      // ================= APP BAR =================
      appBar: AppBar(
        title: Text('EduNote'),
        backgroundColor: Colors.transparent,
        elevation: 0,

        actions: [
          PopupMenuButton<String>(
            offset: Offset(0, 50),
            onSelected: (value) async {
              if (value == 'profile') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfilePage()),
                );
                getUserData(); // 🔁 reload setelah edit profile
              } else if (value == 'logout') {
                logout(context);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person, color: Colors.blue),
                    SizedBox(width: 10),
                    Text('Profile'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 10),
                    Text('Logout'),
                  ],
                ),
              ),
            ],

            // ===== AVATAR BULAT (FOTO / INISIAL) =====
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.blueAccent,
                backgroundImage:
                imageUrl != null ? NetworkImage(imageUrl) : null,
                child: imageUrl == null
                    ? Text(
                  getInitial(namaUser),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                )
                    : null,
              ),
            ),
          ),
        ],
      ),

      // ================= BODY =================
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/home.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.6),
                  Colors.black.withOpacity(0.3),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Selamat Datang${namaUser.isNotEmpty ? ', $namaUser' : ''}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Aplikasi untuk membaca artikel dan membuat catatan pribadi',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),

                  SizedBox(height: 40),

                  _menuCard(
                    icon: Icons.article_rounded,
                    title: 'Artikel',
                    subtitle: 'Baca & buat artikel',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ArticleTab()),
                      );
                    },
                  ),

                  SizedBox(height: 20),

                  _menuCard(
                    icon: Icons.note_alt_rounded,
                    title: 'Catatan',
                    subtitle: 'Simpan catatan pribadi',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => NoteTab()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= CARD MENU =================
  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Colors.blue),
            SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
