import 'package:flutter/material.dart';
// Mengimpor halaman login yang akan ditampilkan pertama kali
import 'pages/login_page.dart';
// Mengimpor halaman register untuk pendaftaran user baru
import 'pages/register_page.dart';
// Mengimpor halaman home yang tampil setelah login berhasil
import 'pages/home_page.dart';

// Fungsi utama yang pertama kali dijalankan saat aplikasi dibuka
void main() {
  runApp(MyApp());
}

// Widget utama aplikasi
// Semua halaman Flutter berada di dalam widget ini
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Menghilangkan tulisan DEBUG di pojok kanan atas
      debugShowCheckedModeBanner: false,

      // Judul aplikasi
      // Judul ini juga muncul di task manager perangkat
      title: 'EduNote',

      // Menentukan route awal saat aplikasi dijalankan
      // '/' diarahkan ke halaman login
      initialRoute: '/',

      // Daftar route yang digunakan dalam aplikasi
      // Route ini memudahkan perpindahan halaman tanpa Navigator manual
      routes: {
        // Route login sebagai halaman awal
        '/': (context) => LoginPage(),

        // Route ke halaman register
        // Dipanggil saat user memilih daftar akun baru
        '/register': (context) => RegisterPage(),

        // Route ke halaman home
        // Halaman ini diakses setelah login berhasil
        '/home': (context) => HomePage(),
      },
    );
  }
}
