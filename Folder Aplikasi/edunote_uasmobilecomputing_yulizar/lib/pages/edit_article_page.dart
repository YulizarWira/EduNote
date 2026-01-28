import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';

class EditArticlePage extends StatefulWidget {
  final String id;
  final String judul;
  final String isi;
  final String idKategori;
  final String? gambar;

  const EditArticlePage({
    Key? key,
    required this.id,
    required this.judul,
    required this.isi,
    required this.idKategori,
    this.gambar,
  }) : super(key: key);

  @override
  State<EditArticlePage> createState() => _EditArticlePageState();
}

class _EditArticlePageState extends State<EditArticlePage> {
  late TextEditingController judulController;
  late TextEditingController isiController;

  late String selectedKategori;
  File? selectedImage;

  @override
  void initState() {
    super.initState();
    judulController = TextEditingController(text: widget.judul);
    isiController = TextEditingController(text: widget.isi);
    selectedKategori = widget.idKategori;
  }

  // ================= PICK IMAGE =================
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        selectedImage = File(picked.path);
      });
    }
  }

  // ================= UPDATE DATA =================
  Future<void> updatePost() async {
    if (judulController.text.isEmpty || isiController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul dan isi tidak boleh kosong')),
      );
      return;
    }

    var uri = Uri.parse(
      'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/update.php',
    );

    var request = http.MultipartRequest('POST', uri);

    request.fields['id'] = widget.id;
    request.fields['judul'] = judulController.text;
    request.fields['isi'] = isiController.text;
    request.fields['id_kategori'] = selectedKategori;
    request.fields['gambar_lama'] = widget.gambar ?? '';

    if (selectedImage != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'gambar',
          selectedImage!.path,
        ),
      );
    }

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();
    final data = json.decode(responseBody);

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(data['message'])));

    if (data['status'] == true) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    String? imageUrl;

    if (widget.gambar != null && widget.gambar != '') {
      if (selectedKategori == '2') {
        imageUrl =
        'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/uploads/artikel/${widget.gambar}';
      } else {
        imageUrl =
        'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/uploads/catatan/${widget.gambar}';
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xffF4F6F8),
      appBar: AppBar(
        title: const Text('Edit Postingan'),
        backgroundColor: Colors.blue,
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
                // ================= KATEGORI =================
                DropdownButtonFormField<String>(
                  value: selectedKategori,
                  decoration: InputDecoration(
                    labelText: 'Jenis Postingan',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: '1', child: Text('Catatan')),
                    DropdownMenuItem(value: '2', child: Text('Artikel')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedKategori = value!;
                    });
                  },
                ),

                const SizedBox(height: 20),

                // ================= GAMBAR =================
                GestureDetector(
                  onTap: pickImage,
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: selectedImage != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        selectedImage!,
                        fit: BoxFit.cover,
                      ),
                    )
                        : imageUrl != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                      ),
                    )
                        : const Center(
                      child: Text('Tap untuk pilih gambar'),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ================= JUDUL =================
                TextField(
                  controller: judulController,
                  decoration: InputDecoration(
                    labelText: 'Judul',
                    prefixIcon: const Icon(Icons.title),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ================= ISI =================
                TextField(
                  controller: isiController,
                  maxLines: 6,
                  decoration: InputDecoration(
                    labelText: 'Isi',
                    prefixIcon: const Icon(Icons.notes),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ================= BUTTON =================
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Simpan Perubahan'),
                    onPressed: updatePost,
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
