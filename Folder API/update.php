<?php
// Mengatur agar API selalu mengirim response dalam format JSON
// Flutter akan membaca response ini setelah proses update data
header("Content-Type: application/json");

// Memanggil file konfigurasi database
// Digunakan agar API terhubung ke database
include 'config.php';

// Menyiapkan response default jika proses update gagal
$response = [
  'status' => false,
  'message' => 'Gagal update data'
];

// Mengambil data yang dikirim dari Flutter
// Data ini berasal dari TextField dan form edit
$id = $_POST['id'] ?? '';
$judul = $_POST['judul'] ?? '';
$isi = $_POST['isi'] ?? '';
$id_kategori = $_POST['id_kategori'] ?? '';
$gambar_lama = $_POST['gambar_lama'] ?? '';

// Validasi awal untuk memastikan data penting tidak kosong
// Jika ada yang kosong, proses update dihentikan
if ($id == '' || $judul == '' || $isi == '' || $id_kategori == '') {
  echo json_encode($response);
  exit;
}

// Menentukan folder upload berdasarkan kategori data
// Kategori artikel dan catatan dipisahkan agar lebih rapi
$folder = ($id_kategori == '2')
  ? 'uploads/artikel/'
  : 'uploads/catatan/';

// Menyimpan nama gambar lama sebagai default
// Akan diganti jika user mengupload gambar baru
$gambar_baru = $gambar_lama;

// Mengecek apakah user mengupload gambar baru saat edit data
if (!empty($_FILES['gambar']['name'])) {

  // Membuat folder upload jika belum tersedia
  if (!file_exists($folder)) {
    mkdir($folder, 0777, true);
  }

  // Mengambil ekstensi file gambar
  // Digunakan agar format file tetap sesuai
  $ext = pathinfo($_FILES['gambar']['name'], PATHINFO_EXTENSION);

  // Membuat nama file baru yang unik
  // Digunakan untuk menghindari nama file yang sama
  $nama_file = time() . '_' . rand(100,999) . '.' . $ext;
  $target = $folder . $nama_file;

  // Memindahkan file gambar ke folder tujuan
  if (move_uploaded_file($_FILES['gambar']['tmp_name'], $target)) {

    // Menghapus gambar lama jika ada
    // Agar tidak menumpuk file yang tidak terpakai
    if ($gambar_lama != '' && file_exists($folder . $gambar_lama)) {
      unlink($folder . $gambar_lama);
    }

    // Menyimpan nama gambar baru untuk diupdate ke database
    $gambar_baru = $nama_file;
  }
}

// Qu
