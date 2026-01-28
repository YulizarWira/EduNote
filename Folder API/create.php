<?php
// Mengatur response API agar selalu berbentuk JSON
// Ini penting supaya Flutter bisa membaca hasilnya dengan mudah
header("Content-Type: application/json");

// Memanggil file konfigurasi database
// File ini yang menghubungkan API dengan database
include 'config.php';

// Mengambil data teks yang dikirim dari aplikasi Flutter
// Data ini biasanya berasal dari TextField
$judul       = $_POST['judul'];
$isi         = $_POST['isi'];
$id_user     = $_POST['id_user'];
$id_kategori = $_POST['id_kategori'];

// Menyimpan tanggal saat artikel atau catatan dibuat
// Format disesuaikan dengan tipe data DATE di database
$tanggal     = date('Y-m-d');

// Variabel untuk menyimpan nama file gambar
// Default null jika user tidak mengunggah gambar
$gambar = null;

// Mengecek apakah Flutter mengirim file gambar
// Biasanya dikirim melalui form-data
if (isset($_FILES['gambar'])) {

    // Membuat nama file unik agar tidak bentrok dengan file lain
    // time() dipakai supaya nama file selalu berbeda
    $nama_file = time() . '_' . $_FILES['gambar']['name'];

    // Menentukan folder upload berdasarkan kategori data
    // Jika kategori artikel, gambar masuk ke folder artikel
    // Jika kategori catatan, gambar masuk ke folder catatan
    if ($id_kategori == 2) {
        $folder = 'uploads/artikel/';
    } else {
        $folder = 'uploads/catatan/';
    }

    // Mengecek apakah folder upload sudah ada atau belum
    // Jika belum ada, maka folder akan dibuat otomatis
    if (!file_exists($folder)) {
        mkdir($folder, 0777, true);
    }

    // Memindahkan file dari temporary upload ke folder tujuan
    // Jika berhasil, gambar bisa ditampilkan di aplikasi Flutter
    move_uploaded_file(
        $_FILES['gambar']['tmp_name'],
        $folder . $nama_file
    );

    // Menyimpan nama file ke variabel untuk disimpan ke database
    $gambar = $nama_file;
}

// Query untuk menyimpan data artikel atau catatan ke database
// Data yang disimpan meliputi judul, isi, gambar, dan relasi user
$query = "
INSERT INTO articles SET
 judul='$judul',
 isi='$isi',
 gambar='$gambar',
 tanggal='$tanggal',
 id_user='$id_user',
 id_kategori='$id_kategori'
";

// Menjalankan query insert ke database
$result = mysqli_query($connection, $query);

// Mengirim response ke Flutter berdasarkan hasil insert data
// Response ini akan dipakai untuk message atau snackbar
if ($result) {
    echo json_encode([
        'status' => true,
        'message' => 'Data input successfully'
    ]);
} else {
    echo json_encode([
        'status' => false,
        'message' => 'Data Failed to input'
    ]);
}
?>
