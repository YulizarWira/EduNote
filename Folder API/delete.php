<?php
// Mengatur agar response dari API selalu berbentuk JSON
// Ini wajib supaya Flutter bisa membaca hasil response dengan benar
header("Content-Type: application/json");

// Memanggil file konfigurasi database
// File ini berfungsi sebagai penghubung API dengan database
include 'config.php';

// Mengambil id artikel yang ingin dihapus
// Data ini dikirim dari aplikasi Flutter
$id_article = $_POST['id_article'] ?? '';

// Mengambil id user yang sedang login
// Digunakan untuk memastikan user hanya bisa menghapus datanya sendiri
$id_user    = $_POST['id_user'] ?? '';

// Mengecek apakah parameter yang dikirim sudah lengkap
// Jika ada yang kosong, API langsung mengembalikan message error
if ($id_article == '' || $id_user == '') {
    echo json_encode([
        'status' => false,
        'message' => 'Parameter tidak lengkap'
    ]);
    exit;
}

// Query untuk menghapus data artikel berdasarkan id artikel
// Syarat id_user ditambahkan agar lebih aman
$query = "
  DELETE FROM articles
  WHERE id_article = '$id_article'
    AND id_user = '$id_user'
";

// Menjalankan query delete ke database
$result = mysqli_query($connection, $query);

// Mengecek apakah proses hapus berhasil
// mysqli_affected_rows digunakan untuk memastikan ada data yang benar-benar terhapus
if ($result && mysqli_affected_rows($connection) > 0) {
    echo json_encode([
        'status' => true,
        'message' => 'Data berhasil dihapus'
    ]);
} else {
    echo json_encode([
        'status' => false,
        'message' => 'Data gagal dihapus'
    ]);
}
