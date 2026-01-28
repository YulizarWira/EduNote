<?php
// Mengatur agar API selalu mengirim data dalam format JSON
// Flutter membutuhkan format ini untuk menampilkan list data
header("Content-Type: application/json");

// Memanggil file konfigurasi database
// Digunakan agar API bisa terhubung ke database
include 'config.php';

// Query untuk mengambil seluruh data artikel
// Data digabung dengan tabel user dan kategori agar tampil lebih lengkap
$query = "SELECT 
            articles.id_article,
            articles.judul,
            articles.isi,
            articles.gambar,
            articles.tanggal,
            users.nama,
            categories.nama_kategori
          FROM articles
          LEFT JOIN users ON articles.id_user = users.id_user
          LEFT JOIN categories ON articles.id_kategori = categories.id_kategori
          ORDER BY articles.id_article DESC";

// Menjalankan query select ke database
$result = mysqli_query($connection, $query);

// Mengambil semua data hasil query ke dalam bentuk array
// MYSQLI_ASSOC dipakai agar nama kolom menjadi key array
$data = mysqli_fetch_all($result, MYSQLI_ASSOC);

// Mengirim seluruh data artikel ke Flutter dalam bentuk JSON
// Data ini akan ditampilkan sebagai list data di halaman utama
echo json_encode($data);
?>
