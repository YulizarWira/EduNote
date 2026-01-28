import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'edit_article_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailPage extends StatefulWidget {
  final String idArticle;

  const DetailPage({Key? key, required this.idArticle}) : super(key: key);

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {

  // Menyimpan data detail artikel atau catatan
  Map<String, dynamic>? article;

  // Penanda proses loading data
  bool isLoading = true;

  // Menyimpan id user yang sedang login
  String currentUserId = '';

  @override
  void initState() {
    super.initState();
    loadUser();
    fetchDetail();
  }

  // Mengambil data user yang login dari SharedPreferences
  Future<void> loadUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    currentUserId = prefs.getString('id_user') ?? '';
  }

  // Mengecek apakah postingan ini milik user yang sedang login
  bool get isOwner {
    if (article == null) return false;
    return article!['id_user'].toString() == currentUserId;
  }

  // Mengambil detail artikel atau catatan dari server
  Future<void> fetchDetail() async {
    final url = Uri.parse(
      'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/detail.php',
    );

    final response = await http.post(
      url,
      body: {'id_article': widget.idArticle},
    );

    final data = json.decode(response.body);

    setState(() {
      article = data;
      isLoading = false;
    });
  }

  // Menghapus postingan yang dimiliki user
  Future<void> deletePost() async {
    final url = Uri.parse(
      'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/delete.php',
    );

    final response = await http.post(
      url,
      body: {
        'id_article': article!['id_article'].toString(),
        'id_user': currentUserId,
      },
    );

    final data = json.decode(response.body);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(data['message'])),
    );

    if (data['status'] == true) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {

    // Menentukan URL gambar berdasarkan jenis kategori postingan
    String? imageUrl;

    if (article != null &&
        article!['gambar'] != null &&
        article!['gambar'] != '') {
      if (article!['nama_kategori'] == 'Artikel') {
        imageUrl =
        'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/uploads/artikel/${article!['gambar']}';
      } else {
        imageUrl =
        'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/uploads/catatan/${article!['gambar']}';
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xffF4F6F8),
      appBar: AppBar(
        title: const Text('Detail Postingan'),
        actions: article == null || !isOwner
            ? []
            : [

          // Navigasi ke halaman edit postingan
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditArticlePage(
                    id: article!['id_article'].toString(),
                    judul: article!['judul'],
                    isi: article!['isi'],
                    idKategori:
                    article!['id_kategori'].toString(),
                  ),
                ),
              );

              if (result == true) fetchDetail();
            },
          ),

          // Menampilkan dialog konfirmasi penghapusan data
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Hapus Postingan'),
                  content: const Text(
                      'Yakin ingin menghapus data ini?'),
                  actions: [
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(context, true),
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              );

              if (confirm == true) deletePost();
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : article == null
          ? const Center(child: Text('Data tidak ditemukan'))
          : ListView(
        children: [

          // Menampilkan gambar hanya jika tersedia
          if (imageUrl != null)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                imageUrl,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),

          // Bagian utama konten detail postingan
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [

                    Text(
                      article!['judul'],
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Text(
                          article!['nama'],
                          style: const TextStyle(
                              color: Colors.grey),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          article!['tanggal'],
                          style: const TextStyle(
                              color: Colors.grey),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Chip(
                      label: Text(
                          article!['nama_kategori']),
                      backgroundColor:
                      Colors.green.shade50,
                    ),

                    const Divider(height: 30),

                    Text(
                      article!['isi'],
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
