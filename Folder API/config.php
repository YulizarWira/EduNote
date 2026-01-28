<?php
// Menyimpan alamat server database
// Biasanya "localhost" karena API dan database ada di hosting yang sama
$host = "localhost";

// Username database yang dipakai oleh API
// User ini punya hak akses ke database aplikasi
$user = "pencari2_yulizar_user";

// Password untuk login ke database
// Digunakan API agar bisa membaca dan menulis data
$pass = "yulizarwira12";

// Nama database utama aplikasi
// Semua data login, artikel, dan list data disimpan di sini
$db   = "pencari2_yulizar_edunote";

// Membuat koneksi antara API dan database MySQL
// Koneksi ini akan dipakai oleh semua file API lain
$connection = new mysqli($host, $user, $pass, $db);

// Mengecek apakah koneksi ke database berhasil atau gagal
if ($connection->connect_error) {

    // Jika gagal, API akan mengirim response JSON ke Flutter
    // Response ini bisa ditampilkan sebagai message atau snackbar
    die(json_encode([
        "status" => false,
        "message" => "Koneksi database gagal"
    ]));
}
?>
