<?php
// Mengatur agar response dari API selalu berbentuk JSON
// Flutter akan membaca response ini saat proses login
header("Content-Type: application/json");

// Memanggil file konfigurasi database
// File ini digunakan untuk koneksi ke database
include 'config.php';

// Mengambil username yang diinput user di halaman login Flutter
// Data ini berasal dari TextField
$username = $_POST['username'];

// Mengambil password yang diinput user di halaman login Flutter
// Data ini juga berasal dari TextField
$password = $_POST['password'];

// Query untuk mengecek kecocokan username dan password
// Jika cocok, berarti login berhasil
$query = "SELECT id_user, username, nama, foto FROM users
          WHERE username='$username' 
          AND password='$password'";

// Menjalankan query ke database
$result = mysqli_query($connection, $query);

// Mengambil satu data user hasil query
// Data ini akan disimpan ke Shared Preference di Flutter
$data = mysqli_fetch_array($result, MYSQLI_ASSOC);

// Mengecek apakah data user ditemukan
// Jika ditemukan, login dianggap berhasil
if ($data) {
    echo json_encode([
        'status' => true,
        'message' => 'Login berhasil',
        'data' => $data
    ]);
} else {
    // Jika username atau password tidak cocok
    // Flutter akan menampilkan message atau snackbar error
    echo json_encode([
        'status' => false,
        'message' => 'Username atau password salah'
    ]);
}
?>
