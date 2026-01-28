<?php
header("Content-Type: application/json");
include 'config.php';

$id_user = $_POST['id_user'];
$nama    = $_POST['nama'];

$fotoName = null;

// ================= UPLOAD FOTO =================
if (isset($_FILES['foto'])) {
    $folder = "uploads/profile/";
    if (!file_exists($folder)) {
        mkdir($folder, 0777, true);
    }

    $ext = pathinfo($_FILES['foto']['name'], PATHINFO_EXTENSION);
    $fotoName = "profile_" . time() . "." . $ext;
    move_uploaded_file($_FILES['foto']['tmp_name'], $folder . $fotoName);

    // update nama + foto
    $query = "UPDATE users SET nama='$nama', foto='$fotoName' WHERE id_user='$id_user'";
} else {
    // update nama saja
    $query = "UPDATE users SET nama='$nama' WHERE id_user='$id_user'";
}

$result = mysqli_query($connection, $query);

if ($result) {
    echo json_encode([
        'status' => true,
        'message' => 'Profile berhasil diperbarui',
        'foto' => $fotoName
    ]);
} else {
    echo json_encode([
        'status' => false,
        'message' => 'Gagal update profile'
    ]);
}
?>
