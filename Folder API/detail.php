<?php
// Mengatur response API agar dikirim dalam format JSON
// Flutter akan membaca data ini untuk menampilkan detail artikel
header("Content-Type: application/json");

// Memanggil file konfigurasi database
// Digunakan agar API bisa terhubung ke database
include 'config.php';

// Mengambil id artikel yang dipilih dari halaman list data
// Data ini dikirim dari Flutter menggunakan method POST
$id_article = $_POST['id_article'] ?? '';

// Mengecek apakah id artikel dikirim atau tidak
// Jika kosong, API langsung mengembalikan null
if ($id_article == '') {
    echo json_encode(null);
    exit;
}

// Query untuk mengambil detail satu artikel
// Data diambil dari beberapa tabel agar informasinya lengkap
$query = "
SELECT 
    a.id_article,
    a.judul,
    a.isi,
    a.gambar,
    a.tanggal,
    a.id_user,
    a.id_kategori,
    u.nama,
    c.nama_kategori
FROM articles a
JOIN users u ON a.id_user = u.id_user
JOIN categories c ON a.id_kategori = c.id_kategori
WHERE a.id_article = '$id_article'
LIMIT 1
";

// Menjalankan query select ke database
$result = mysqli_query($connection, $query);

// Mengecek apakah data artikel ditemukan
// Jika ada, data dikirim ke Flutter dalam bentuk JSON
if (mysqli_num_rows($result) > 0) {
    echo json_encode(mysqli_fetch_assoc($result));
} else {
    // Jika data tidak ditemukan, API mengembalikan null
    // Flutter bisa menampilkan message atau halaman kosong
    echo json_encode(null);
}
