import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'add_post_page.dart';
import 'detail_page.dart';

// Tab khusus untuk menampilkan daftar artikel
class ArticleTab extends StatefulWidget {
  @override
  State<ArticleTab> createState() => _ArticleTabState();
}

class _ArticleTabState extends State<ArticleTab> {

  // Menyimpan data artikel dari API
  List articles = [];

  // Penanda apakah data masih dimuat atau sudah selesai
  bool isLoading = true;

  // ================= AMBIL DATA ARTIKEL DARI API =================
  Future<void> getArticles() async {

    // Endpoint API untuk mengambil semua data artikel & catatan
    var url = Uri.parse(
      'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/list.php',
    );

    // Request GET ke server
    var response = await http.get(url);

    // Decode JSON menjadi bentuk List / Map
    var data = json.decode(response.body);

    // List sementara untuk filter kategori artikel saja
    List result = [];

    // Loop semua data lalu ambil yang kategorinya "Artikel"
    for (var item in data) {
      if (item['nama_kategori'] == 'Artikel') {
        result.add(item);
      }
    }

    // Update state agar UI ikut berubah
    setState(() {
      articles = result;
      isLoading = false;
    });
  }

  // Dipanggil pertama kali saat halaman dibuka
  @override
  void initState() {
    super.initState();
    getArticles();
  }

  // ================= TAMPILAN UTAMA =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6F8),

      // AppBar halaman artikel
      appBar: AppBar(
        title: const Text('Artikel'),
        elevation: 0,
        backgroundColor: Colors.blue,
      ),

      // ================= FLOATING BUTTON =================
      // Tombol tambah artikel
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
        onPressed: () async {

          // Pindah ke halaman tambah artikel
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddPostPage()),
          );

          // Refresh data setelah kembali
          getArticles();
        },
      ),

      // Kondisi UI berdasarkan status data
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : articles.isEmpty
          ? _emptyUI()
          : _listUI(),
    );
  }

  // ================= UI SAAT DATA KOSONG =================
  Widget _emptyUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.article_outlined, size: 90, color: Colors.blue),
          SizedBox(height: 16),
          Text(
            'Belum Ada Artikel',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Tap tombol + untuk menambahkan',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // ================= LIST ARTIKEL =================
  Widget _listUI() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: articles.length,
      itemBuilder: (context, index) {

        // Data artikel per item
        final item = articles[index];

        // Cek apakah artikel punya gambar atau tidak
        final String? imageUrl =
        (item['gambar'] != null && item['gambar'] != '')
            ? 'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/uploads/artikel/${item['gambar']}'
            : null;

        return GestureDetector(
          onTap: () {

            // Masuk ke halaman detail artikel
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailPage(
                  idArticle: item['id_article'],
                ),
              ),
            );
          },

          child: Container(
            margin: const EdgeInsets.only(bottom: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: Offset(0, 6),
                ),
              ],
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ================= GAMBAR ARTIKEL =================
                // Hanya tampil jika artikel memiliki gambar
                if (imageUrl != null)
                  Stack(
                    children: [

                      // Gambar artikel
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: Image.network(
                          imageUrl,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                      // Overlay gradasi agar teks lebih jelas
                      Container(
                        height: 180,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.55),
                              Colors.transparent,
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),

                      // Judul artikel di atas gambar
                      Positioned(
                        bottom: 12,
                        left: 12,
                        right: 12,
                        child: Text(
                          item['judul'],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                // ================= ISI KONTEN =================
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [

                      // Avatar penulis (huruf awal nama)
                      CircleAvatar(
                        backgroundColor: Colors.blue,
                        child: Text(
                          item['nama'][0].toUpperCase(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Informasi artikel
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // Judul hanya tampil jika tanpa gambar
                            if (imageUrl == null)
                              Text(
                                item['judul'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                            const SizedBox(height: 4),

                            // Nama penulis
                            Text(
                              item['nama'],
                              style: const TextStyle(
                                color: Colors.black54,
                              ),
                            ),

                            // Tanggal artikel
                            Text(
                              item['tanggal'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
