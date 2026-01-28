import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Halaman untuk menambah artikel atau catatan baru
class AddPostPage extends StatefulWidget {
  @override
  State<AddPostPage> createState() => _AddPostPageState();
}

class _AddPostPageState extends State<AddPostPage> {

  // Controller untuk input judul
  final TextEditingController judulController = TextEditingController();

  // Controller untuk input isi
  final TextEditingController isiController = TextEditingController();

  /*
    Kategori postingan
    1 = Catatan
    2 = Artikel
    Default diset ke Artikel
  */
  String selectedKategori = '2';

  // Menyimpan file gambar yang dipilih user
  File? selectedImage;

  // Menyimpan ID user yang sedang login
  String? currentUserId;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  // Mengambil data user yang login dari SharedPreferences
  Future<void> loadUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    currentUserId = prefs.getString('id_user');
  }

  // Membuka galeri dan mengambil gambar
  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedImage =
    await picker.pickImage(source: ImageSource.gallery);

    // Jika user memilih gambar, simpan ke variabel
    if (pickedImage != null) {
      setState(() {
        selectedImage = File(pickedImage.path);
      });
    }
  }

  // Mengirim data postingan ke server
  Future<void> submitPost() async {

    // Mengecek apakah user sudah login
    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User belum login')),
      );
      return;
    }

    // Validasi input judul dan isi
    if (judulController.text.isEmpty || isiController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul dan isi wajib diisi')),
      );
      return;
    }

    // Endpoint API untuk menyimpan postingan
    var uri = Uri.parse(
      'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/create.php',
    );

    // Membuat request multipart karena bisa mengirim file gambar
    var request = http.MultipartRequest('POST', uri);

    // Data yang dikirim ke server
    request.fields['judul'] = judulController.text;
    request.fields['isi'] = isiController.text;
    request.fields['id_user'] = currentUserId!;
    request.fields['id_kategori'] = selectedKategori;

    // Jika user memilih gambar, kirim juga gambarnya
    if (selectedImage != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'gambar',
          selectedImage!.path,
        ),
      );
    }

    // Mengirim request ke server
    await request.send();

    // Kembali ke halaman sebelumnya setelah berhasil
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6F8),
      appBar: AppBar(
        title: const Text('Tambah Postingan'),
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [

                // Dropdown untuk memilih jenis postingan
                DropdownButtonFormField<String>(
                  value: selectedKategori,
                  decoration: InputDecoration(
                    labelText: 'Jenis Postingan',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: '1',
                      child: Text('Catatan'),
                    ),
                    DropdownMenuItem(
                      value: '2',
                      child: Text('Artikel'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedKategori = value!;
                    });
                  },
                ),

                const SizedBox(height: 20),

                // Area untuk memilih dan menampilkan gambar
                GestureDetector(
                  onTap: pickImage,
                  child: Container(
                    height: 180,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: selectedImage == null
                        ? const Center(
                      child: Text('Tap untuk pilih gambar'),
                    )
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        selectedImage!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Input judul postingan
                TextField(
                  controller: judulController,
                  decoration: InputDecoration(
                    labelText: 'Judul',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Input isi postingan
                TextField(
                  controller: isiController,
                  maxLines: 6,
                  decoration: InputDecoration(
                    labelText: 'Isi',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Tombol untuk menyimpan postingan
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: submitPost,
                    child: const Text(
                      'Simpan Postingan',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
