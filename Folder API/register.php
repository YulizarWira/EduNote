<?php
// Mengatur agar API mengirim response dalam format JSON
// Flutter membaca response ini saat proses register
header("Content-Type: application/json");

// Memanggil file konfigurasi database
// Digunakan agar API bisa terhubung ke database
include 'config.php';

// Mengambil data yang diinput user di halaman register
// Semua data ini berasal dari TextField Flutter
$username = $_POST['username'];
$password = $_POST['password'];
$nama     = $_POST['nama'];

// Mengecek apakah username sudah pernah digunakan
// Tujuannya agar tidak ada username yang sama
$cek = mysqli_query($connection, 
"SELECT * FROM users WHERE username='$username'");

// Jika username ditemukan, proses register dihentikan
if (mysqli_num_rows($cek) > 0) {
    echo json_encode([
        'status' => false,
        'message' => 'Username sudah digunakan'
    ]);
    exit;
}

// Query untuk menyimpan data user baru ke database
// Data ini akan dipakai saat login
$result = mysqli_query($connection,
"INSERT INTO users SET
 username='$username',
 password='$password',
 nama='$nama'"
);

// Mengirim response ke Flutter berdasarkan hasil insert data
// Message ini akan ditampilkan sebagai snackbar
if ($result) {
    echo json_encode([
        'status' => true,
        'message' => 'Register berhasil'
    ]);
} else {
    echo json_encode([
        'status' => false,
        'message' => 'Register gagal'
    ]);
}
?>
