<?php
// Mengatur agar API mengirim response dalam format JSON
// Format ini dibaca oleh aplikasi Flutter
header("Content-Type: application/json");

// Memanggil file konfigurasi database
// Digunakan agar API bisa mengakses database
include 'config.php';

// Mengambil id user yang sedang login
// Biasanya nilai ini diambil dari Shared Preference di Flutter
$id_user = $_GET['id_user'] ?? '';

// Mengecek apakah id user tersedia
// Jika kosong, API mengembalikan data kosong
if ($id_user == '') {
    echo json_encode([]);
    exit;
}

// Query untuk mengambil data catatan milik user tertentu
// Data difilter berdasarkan kategori "Catatan Kuliah"
$query = "
  SELECT 
    a.id_article,
    a.judul,
    a.isi,
    a.gambar,
    a.tanggal,
    a.id_user,
    a.id_kategori,
    c.nama_kategori
  FROM articles a
  JOIN categories c ON a.id_kategori = c.id_kategori
  WHERE a.id_user = '$id_user'
    AND c.nama_kategori = 'Catatan Kuliah'
  ORDER BY a.id_article DESC
";

// Menjalankan query select ke database
$result = mysqli_query($connection, $query);

// Menyusun hasil query ke dalam array
// Data ini akan ditampilkan sebagai list data di Flutter
$data = [];
while ($row = mysqli_fetch_assoc($result)) {
  $data[] = $row;
}

// Mengirim data catatan ke Flutter dalam bentuk JSON
// Jika data kosong, Flutter bisa menampilkan message
echo json_encode($data);
