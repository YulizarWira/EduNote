import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // ================= DATA ASLI =================
  String idUser = '';
  String username = '';
  String nama = '';
  String foto = '';

  // ================= DATA EDIT =================
  File? newImage;
  final TextEditingController namaController = TextEditingController();
  bool isEditNama = false;
  bool isLoading = false;

  final String apiUrl =
      'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/update_profile.php';

  final String baseImageUrl =
      'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/uploads/profile/';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // ================= LOAD DATA =================
  Future<void> loadProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      idUser = prefs.getString('id_user') ?? '';
      username = prefs.getString('username') ?? '';
      nama = prefs.getString('nama') ?? '';
      foto = prefs.getString('foto') ?? '';
      namaController.text = nama;
    });
  }

  // ================= PICK IMAGE (BELUM UPLOAD) =================
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        newImage = File(picked.path);
      });
    }
  }

  // ================= SAVE KE API (ICON ✔) =================
  Future<void> saveProfile() async {
    if (namaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama tidak boleh kosong')),
      );
      return;
    }

    setState(() => isLoading = true);

    var request = http.MultipartRequest('POST', Uri.parse(apiUrl));
    request.fields['id_user'] = idUser;
    request.fields['nama'] = namaController.text;

    if (newImage != null) {
      request.files.add(
        await http.MultipartFile.fromPath('foto', newImage!.path),
      );
    }

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();
    final data = json.decode(responseBody);

    setState(() => isLoading = false);

    if (data['status'] == true) {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      prefs.setString('nama', namaController.text);

      if (data['foto'] != null) {
        prefs.setString('foto', data['foto']);
        foto = data['foto'];
      }

      setState(() {
        nama = namaController.text;
        newImage = null;
        isEditNama = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile berhasil diperbarui')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'])),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String? imageUrl = foto.isNotEmpty ? '$baseImageUrl$foto' : null;

    ImageProvider avatarImage;
    if (newImage != null) {
      avatarImage = FileImage(newImage!);
    } else if (imageUrl != null) {
      avatarImage = NetworkImage(imageUrl);
    } else {
      avatarImage = const AssetImage('assets/avatar.png');
    }

    return Scaffold(
      backgroundColor: const Color(0xffF4F6F8),
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Icon(Icons.check),
            onPressed: isLoading ? null : saveProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ================= AVATAR =================
            GestureDetector(
              onTap: pickImage,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: avatarImage,
                  ),
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.blue,
                      child: const Icon(
                        Icons.camera_alt,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ================= NAMA =================
            Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const Icon(Icons.badge),
                title: isEditNama
                    ? TextField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                  ),
                )
                    : Text(
                  nama,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: const Icon(Icons.edit),
                onTap: () {
                  setState(() {
                    isEditNama = true;
                  });
                },
              ),
            ),

            const SizedBox(height: 12),

            // ================= USERNAME =================
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const Icon(Icons.person),
                title: Text(username),
                subtitle: const Text('Username (tidak dapat diubah)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
