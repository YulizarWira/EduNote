import 'package:flutter/material.dart';
// Package http digunakan untuk koneksi ke API (login.php)
import 'package:http/http.dart' as http;
// Digunakan untuk mengubah data JSON dari API menjadi Map
import 'dart:convert';
// SharedPreferences dipakai untuk menyimpan status login user
import 'package:shared_preferences/shared_preferences.dart';

// Halaman login menggunakan StatefulWidget
// Karena ada perubahan state seperti loading dan input user
class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  // Controller untuk menangkap input username dari TextField
  TextEditingController usernameC = TextEditingController();

  // Controller untuk menangkap input password dari TextField
  TextEditingController passwordC = TextEditingController();

  // Digunakan untuk menampilkan loading saat proses login
  bool isLoading = false;

  // Fungsi login untuk mengirim data ke API
  Future<void> login() async {
    // Mengaktifkan loading agar tombol login nonaktif
    setState(() {
      isLoading = true;
    });

    // URL endpoint API login
    var url = Uri.parse(
        'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/login.php'
    );

    // Mengirim request POST ke API dengan data username dan password
    var response = await http.post(url, body: {
      'username': usernameC.text,
      'password': passwordC.text,
    });

    // Mengubah response JSON dari API menjadi Map
    var data = json.decode(response.body);

    // Menonaktifkan loading setelah response diterima
    setState(() {
      isLoading = false;
    });

    // Mengecek status login dari API
    if (data['status'] == true) {

      SharedPreferences prefs = await SharedPreferences.getInstance();

      prefs.setBool('isLogin', true);
      prefs.setString('id_user', data['data']['id_user'].toString());
      prefs.setString('nama', data['data']['nama']);
      prefs.setString('foto', data['data']['foto'] ?? '');
      prefs.setString('username', data['data']['username']);


      Navigator.pushReplacementNamed(context, '/home');
    }
    else {

      // Menampilkan pesan error jika login gagal
      // Pesan ini berasal langsung dari API
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data['message']),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Container dibuat full layar
        width: double.infinity,
        height: double.infinity,

        // Background aplikasi menggunakan gradient warna
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue.shade700,
              Colors.blue.shade300,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                children: [

                  // Icon sebagai identitas aplikasi
                  Icon(
                    Icons.book_rounded,
                    size: 90,
                    color: Colors.white,
                  ),

                  SizedBox(height: 10),

                  // Judul aplikasi
                  Text(
                    'EduNote',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  SizedBox(height: 5),

                  // Deskripsi singkat aplikasi
                  Text(
                    'Catatan & Artikel Digital',
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),

                  SizedBox(height: 30),

                  // Card sebagai container utama form login
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(20),

                      child: Column(
                        children: [

                          // TextField untuk input username
                          TextField(
                            controller: usernameC,
                            decoration: InputDecoration(
                              labelText: 'Username',
                              prefixIcon: Icon(Icons.person),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),

                          SizedBox(height: 15),

                          // TextField untuk input password
                          TextField(
                            controller: passwordC,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.lock),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),

                          SizedBox(height: 25),

                          // Tombol login untuk memanggil fungsi login()
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              // Tombol dinonaktifkan saat loading
                              onPressed: isLoading ? null : login,
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: isLoading
                              // Menampilkan loading saat proses login
                                  ? CircularProgressIndicator(
                                color: Colors.white,
                              )
                              // Text tombol saat tidak loading
                                  : Text(
                                'Login',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),

                          SizedBox(height: 10),

                          // Tombol untuk pindah ke halaman register
                          TextButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/register');
                            },
                            child: Text(
                              'Belum punya akun? Register',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
