import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'add_post_page.dart';
import 'detail_page.dart';

// Tab khusus untuk menampilkan catatan milik user yang sedang login
class NoteTab extends StatefulWidget {
  @override
  State<NoteTab> createState() => _NoteTabState();
}

class _NoteTabState extends State<NoteTab> {

  // Menyimpan daftar catatan dari API
  List notes = [];

  // Penanda proses loading data
  bool isLoading = true;

  // ================= AMBIL DATA CATATAN USER =================
  Future<void> getNotes() async {

    // Ambil data login yang tersimpan di SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? idUser = prefs.getString('id_user');

    // Jika user belum login / id tidak ditemukan
    if (idUser == null || idUser.isEmpty) {
      setState(() {
        notes = [];
        isLoading = false;
      });
      return;
    }

    // Endpoint API untuk mengambil catatan berdasarkan id user
    var url = Uri.parse(
      'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/list_note_user.php?id_user=$idUser',
    );

    // Request GET ke server
    var response = await http.get(url);

    // Decode response JSON
    var data = json.decode(response.body);

    // Update state agar UI berubah
    setState(() {
      notes = data;
      isLoading = false;
    });
  }

  // Dipanggil pertama kali saat halaman dibuka
  @override
  void initState() {
    super.initState();
    getNotes();
  }

  // ================= TAMPILAN UTAMA =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6F8),

      // AppBar halaman catatan
      appBar: AppBar(
        title: const Text('Catatan Saya'),
        backgroundColor: Colors.green,
        elevation: 0,
      ),

      // Tombol tambah catatan
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
        onPressed: () async {

          // Pindah ke halaman tambah catatan
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddPostPage()),
          );

          // Refresh data setelah kembali
          getNotes();
        },
      ),

      // Kondisi UI berdasarkan status data
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notes.isEmpty
          ? _emptyUI()
          : _listUI(),
    );
  }

  // ================= UI SAAT CATATAN KOSONG =================
  Widget _emptyUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.note_alt_outlined, size: 90, color: Colors.green),
          SizedBox(height: 16),
          Text(
            'Belum Ada Catatan',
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

  // ================= LIST CATATAN =================
  Widget _listUI() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notes.length,
      itemBuilder: (context, index) {

        // Data catatan per item
        final item = notes[index];

        // Cek apakah catatan memiliki gambar
        final String? imageUrl =
        (item['gambar'] != null && item['gambar'] != '')
            ? 'https://pencarijawabankaisen.my.id/pencari2_yulizar_edunote_api/uploads/catatan/${item['gambar']}'
            : null;

        return GestureDetector(
          onTap: () {

            // Masuk ke halaman detail catatan
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailPage(
                  idArticle: item['id_article'].toString(),
                ),
              ),
            );
          },

          child: Container(
            margin: const EdgeInsets.only(bottom: 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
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

                // ================= GAMBAR CATATAN =================
                // Ditampilkan hanya jika ada gambar
                if (imageUrl != null)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: Image.network(
                          imageUrl,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                      // Overlay gradasi agar judul terlihat jelas
                      Container(
                        height: 160,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.5),
                              Colors.transparent,
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),

                      // Judul catatan di atas gambar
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

                // ================= ISI CATATAN =================
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // Judul ditampilkan jika tidak ada gambar
                      if (imageUrl == null)
                        Text(
                          item['judul'],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                      if (imageUrl == null)
                        const SizedBox(height: 8),

                      // Informasi tanggal catatan
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item['tanggal'],
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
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
