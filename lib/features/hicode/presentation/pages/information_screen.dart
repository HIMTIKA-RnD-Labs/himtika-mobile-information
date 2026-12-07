import 'package:flutter/material.dart';

class InformationScreen extends StatelessWidget {
  const InformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // --- BAGIAN ATAS (TOP BAR) ---
            _buildTopBar(context),

            // --- KONTEN UTAMA (BISA DI-SCROLL) ---
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Selamat Datang di HiCode'),
                    _buildParagraph(
                        'HiCode adalah platform pembelajaran interaktif multi-bidang yang dirancang untuk membantumu memahami pemrograman dan teknologi secara bertahap dan terarah.'),
                    const SizedBox(height: 24),
                    _buildSectionTitle('Bidang Pembelajaran HiCode'),
                    _buildParagraph(
                        'HiCode menyediakan jalur belajar yang terbagi ke dalam empat bidang utama:'),
                    _buildBulletPoint('Web Development (HTML, CSS, JavaScript, Git & GitHub, REST API)'),
                    _buildBulletPoint('Networking (Dasar Jaringan, Model OSI, TCP/IP, Subnetting, Routing, Network Security)'),
                    _buildBulletPoint('Data Science (Python, NumPy, Pandas, Visualisasi Data, Statistik, Machine Learning)'),
                    _buildBulletPoint('Artificial Intelligence (C++, Arduino, Sensor & Aktuator, IoT, Dasar AI)'),
                    _buildParagraph(
                        'Kamu bebas memilih bidang dan materi mana saja yang ingin dipelajari terlebih dahulu. Di dalam setiap materi, chapter disusun berurutan sehingga kamu perlu menyelesaikan satu chapter sebelum membuka chapter berikutnya.'),
                    const SizedBox(height: 24),
                    _buildSectionTitle('Sistem Penguncian dan Progres'),
                    _buildBulletPoint(
                        'Setiap chapter terbuka secara berurutan setelah kamu membaca materi hingga selesai dan lulus kuis chapter.'),
                    _buildBulletPoint(
                        'Setelah seluruh chapter dalam satu materi selesai, Latihan Soal Final untuk materi tersebut akan terbuka.'),
                    _buildBulletPoint(
                        'Setelah semua materi dalam suatu bidang lulus Latihan Soal Final, kamu dapat mengikuti Ujian Akhir Bidang tersebut.'),
                    const SizedBox(height: 24),
                    _buildSectionTitle('Quiz, Latihan Final, dan Ujian Akhir'),
                    _buildBulletPoint(
                        'Setiap chapter dilengkapi dengan kuis singkat untuk memastikan pemahamanmu (100% benar untuk lanjut).'),
                    _buildBulletPoint(
                        'Latihan Soal Final menguji pemahaman satu materi secara menyeluruh (minimal 60% benar untuk lulus).'),
                    _buildBulletPoint(
                        'Ujian Akhir Bidang terdiri dari hingga 30 soal pilihan ganda berdurasi 30 menit (minimal 15 benar untuk lulus) dengan periode cooldown 1 kali per minggu per bidang.'),
                    const SizedBox(height: 24),
                    _buildSectionTitle('Penilaian dan Leaderboard'),
                    _buildBulletPoint(
                        'Skor ujian dihitung berdasarkan tingkat kesulitan soal serta kecepatan pengerjaan.'),
                    _buildBulletPoint(
                        'Setiap bidang memiliki Leaderboard masing-masing (All Time dan Weekly) untuk menampilkan peserta dengan skor tertinggi.'),
                    _buildBulletPoint(
                        'Hanya skor terbaik dan waktu tercepatmu yang dicatat jika kamu mengulang ujian di bidang yang sama.'),
                    const SizedBox(height: 24),
                    _buildSectionTitle('Penyimpanan Progres Otomatis'),
                    _buildParagraph(
                        'Seluruh progres belajarmu — mulai dari posisi baca chapter, kelulusan kuis, hingga skor ujian akhir — tersimpan otomatis di akunmu sehingga tetap aman meski kamu keluar aplikasi atau berganti perangkat.'),
                    _buildParagraph(
                        'Pilih bidang yang paling menarik bagimu dan mulai perjalanan belajarmu bersama HiCode!'),

                    const SizedBox(height: 80), // Beri ruang ekstra di bawah
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // --- TOMBOL MELAYANG DI BAWAH ---
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: const Text('Saya Mengerti'),
        ),
      ),
    );
  }

  // --- WIDGET-WIDGET PEMBANTU ---

  // Widget untuk Top Bar
  Widget _buildTopBar(BuildContext context) {
    return Container(
      color: const Color(0xFFDBF7FF), // 2. Tambahkan warna background Anda
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Image.asset(
              'src/features/hicode/icon/kembali.png', 
              width: 32,
              height: 32,
            ),
          ),
          Expanded(
            child: Text(
              'HiCode Information',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF006EBD), 
              ),
            ),
          ),
          // Widget kosong untuk menyeimbangkan Row
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  // Widget untuk judul setiap section
  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  // Widget untuk paragraf biasa
  Widget _buildParagraph(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Text(
        text,
        style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.5),
      ),
    );
  }

  // Widget untuk item bullet point
  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, left: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6.0, right: 8.0),
            child: CircleAvatar(
              radius: 3,
              backgroundColor: Colors.grey.shade700,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}