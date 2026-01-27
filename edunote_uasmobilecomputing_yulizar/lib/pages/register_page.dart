import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Halaman Register (Stateful karena ada perubahan state: loading)
class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  // Controller untuk menangkap input dari TextField
  TextEditingController namaC = TextEditingController();
  TextEditingController usernameC = TextEditingController();
  TextEditingController passwordC = TextEditingController();

  // Status loading saat proses register
  bool isLoading = false;

  // Fungsi register
  Future<void> register() async {

    // ================= VALIDASI INPUT =================
    // Mengecek apakah ada field yang kosong
    if (namaC.text.trim().isEmpty ||
        usernameC.text.trim().isEmpty ||
        passwordC.text.trim().isEmpty) {

      // Menampilkan pesan error jika ada field kosong
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua field wajib diisi'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return; // Menghentikan proses register
    }

    // Mengaktifkan loading
    setState(() {
      isLoading = true;
    });

    // URL API register (PHP)
    var url = Uri.parse(
        'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/register.php'
    );

    // Mengirim data ke server menggunakan metode POST
    var response = await http.post(url, body: {
      'nama': namaC.text.trim(),
      'username': usernameC.text.trim(),
      'password': passwordC.text.trim(),
    });

    // Mengubah response JSON menjadi Map
    var data = json.decode(response.body);

    // Mematikan loading
    setState(() {
      isLoading = false;
    });

    // Menampilkan pesan dari server (berhasil / gagal)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(data['message']),
        backgroundColor: data['status'] == true
            ? Colors.green
            : Colors.redAccent,
      ),
    );

    // Jika register berhasil, kembali ke halaman login
    if (data['status'] == true) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        // Background gradient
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

                  // Icon register
                  Icon(
                    Icons.person_add_alt_1,
                    size: 90,
                    color: Colors.white,
                  ),

                  const SizedBox(height: 10),

                  // Judul halaman
                  const Text(
                    'Register EduNote',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Subjudul
                  const Text(
                    'Buat akun baru',
                    style: TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 30),

                  // Card form register
                  Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [

                          // Input nama lengkap
                          TextField(
                            controller: namaC,
                            decoration: InputDecoration(
                              labelText: 'Nama Lengkap',
                              prefixIcon: Icon(Icons.badge),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // Input username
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

                          const SizedBox(height: 15),

                          // Input password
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

                          const SizedBox(height: 25),

                          // Tombol register
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : register,
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: isLoading
                              // Loading saat proses register
                                  ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                              // Teks tombol
                                  : const Text(
                                'Register',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Tombol kembali ke login
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('Sudah punya akun? Login'),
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
