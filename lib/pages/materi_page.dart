import 'package:flutter/material.dart';

class MateriPage extends StatefulWidget {
  final TextEditingController ipController;
  final bool isConnecting;
  final VoidCallback connectEsp32;

  const MateriPage({
    super.key,
    required this.ipController,
    required this.isConnecting,
    required this.connectEsp32,
  });

  @override
  State<MateriPage> createState() => _MateriPageState();
}

class _MateriPageState extends State<MateriPage> {
  // ==========================================================================
  // KONFIGURASI TAMPILAN
  // ==========================================================================

  static const Color primaryBlue = Color(0xFF159FEA);


  String? selectedMateri;

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
Widget build(BuildContext context) {
  return AnimatedSwitcher(
    duration: const Duration(milliseconds: 400),
    reverseDuration: const Duration(milliseconds: 320),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeInCubic,

    transitionBuilder: (
      Widget child,
      Animation<double> animation,
    ) {
      final Animation<Offset> slideAnimation =
          Tween<Offset>(
        begin: const Offset(0.0, 0.08),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ),
      );

      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: slideAnimation,
          child: child,
        ),
      );
    },

    child: selectedMateri == null
        ? KeyedSubtree(
            key: const ValueKey('materi-home'),
            child: _buildMateriHome(),
          )
        : KeyedSubtree(
            key: ValueKey('materi-detail-$selectedMateri'),
            child: _buildMateriDetail(),
          ),
  );
}

  // ==========================================================================
  // HALAMAN UTAMA MATERI
  // ==========================================================================

  Widget _buildMateriHome() {
    return Column(
      children: [
        _buildHeader(),

        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              21,
              23,
              21,
              20,
            ),
            child: Column(
              children: [
                _buildMateriCard(
                  icon: Icons.menu_book_rounded,
                  iconBackground: const Color(0xFFD9F0FF),
                  iconColor: primaryBlue,
                  title: 'Pengertian Gerak Jatuh Bebas',
                  subtitle:
                      'Mengenal Konsep Dasar\nGerak Jatuh Bebas',
                  materiId: 'pengertian',
                ),

                const SizedBox(height: 23),

                _buildMateriCard(
                  icon: Icons.calculate_rounded,
                  iconBackground: const Color(0xFFE1F9D9),
                  iconColor: const Color(0xFF31C94A),
                  title: 'Rumus Gerak Jatuh Bebas',
                  subtitle:
                      'Persamaan dan perhitungan\ngerak jatuh bebas',
                  materiId: 'rumus',
                ),

                const SizedBox(height: 23),

                _buildMateriCard(
                  icon: Icons.settings_rounded,
                  iconBackground: const Color(0xFFFFE6D7),
                  iconColor: const Color(0xFFF07A28),
                  title: 'Prinsip Kerja Alat',
                  subtitle:
                      'Cara kerja dan komponen\nalat praktikum',
                  materiId: 'alat',
                ),

                const SizedBox(height: 23),

                _buildMateriCard(
                  icon: Icons.assignment_rounded,
                  iconBackground: const Color(0xFFF0DFFF),
                  iconColor: const Color(0xFF9645E8),
                  title: 'Prosedur Praktikum',
                  subtitle:
                      'Langkah Langkah Melakukan\nPraktikum Gerak Jatuh Bebas',
                  materiId: 'prosedur',
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // HEADER
  //
  // Header ini dibuat mengikuti HEADER DASHBOARD:
  //
  // tinggi       = 132
  // warna        = #159FEA
  // profile      = kiri
  // setting      = kanan
  // judul        = tengah
  // IP + tombol  = bawah
  //
  // IP Controller dan tombol HUBUNGKAN menggunakan milik main.dart.
  // ==========================================================================

  Widget _buildHeader() {
    return SizedBox(
      height: 132,
      child: ClipPath(
        clipper: HeaderClipper(),
        child: Container(
          width: double.infinity,
          color: primaryBlue,
          child: Stack(
            children: [
              // ----------------------------------------------------------------
              // PROFILE
              // ----------------------------------------------------------------

              Positioned(
                left: 13,
                top: 11,
                child: Container(
                  width: 35,
                  height: 35,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: Colors.black,
                    size: 30,
                  ),
                ),
              ),

              // ----------------------------------------------------------------
              // SETTINGS
              // ----------------------------------------------------------------

              Positioned(
                right: 12,
                top: 10,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.settings_outlined,
                    color: Colors.black,
                    size: 29,
                  ),
                ),
              ),

              // ----------------------------------------------------------------
              // JUDUL
              // ----------------------------------------------------------------

              Positioned(
                top: 17,
                left: 0,
                right: 0,
                child: Column(
                  children: const [
                    Text(
                      'G-FALL',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      'Praktikum Gerak Jatuh Bebas',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // ----------------------------------------------------------------
              // IP ADDRESS + HUBUNGKAN
              // ----------------------------------------------------------------

              Positioned(
                left: 50,
                right: 50,
                bottom: 17,
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.center,
                    children: [
                      // --------------------------------------------------------
                      // FIELD IP
                      // --------------------------------------------------------

                      Expanded(
                        child: Container(
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: const Color(0xFF777777),
                              width: 0.8,
                            ),
                            borderRadius:
                                BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 7),

                              const Icon(
                                Icons.wifi,
                                color: Color(0xFF149FEA),
                                size: 21,
                              ),

                              const SizedBox(width: 4),

                              Expanded(
                                child: TextField(
                                  controller:
                                      widget.ipController,
                                  textAlignVertical:
                                      TextAlignVertical.center,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight:
                                        FontWeight.w500,
                                  ),
                                  decoration:
                                      const InputDecoration(
                                    hintText:
                                        'Masukan IP Address ESP32',
                                    hintStyle: TextStyle(
                                      fontSize: 9.5,
                                      color:
                                          Color(0xFF555555),
                                    ),
                                    border:
                                        InputBorder.none,
                                    isDense: true,
                                    contentPadding:
                                        EdgeInsets.zero,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(width: 5),

                      // --------------------------------------------------------
                      // BUTTON HUBUNGKAN
                      // --------------------------------------------------------

                      SizedBox(
                        width: 91,
                        height: 34,
                        child: ElevatedButton(
                          onPressed:
                              widget.isConnecting
                                  ? null
                                  : widget.connectEsp32,
                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                primaryBlue,
                            foregroundColor:
                                Colors.white,
                            disabledBackgroundColor:
                                const Color(0xFF8CCFF5),
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape:
                                RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(8),
                            ),
                          ),
                          child: widget.isConnecting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'HUBUNGKAN',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // KARTU MATERI
  // ==========================================================================

  Widget _buildMateriCard({
    required IconData icon,
    required Color iconBackground,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String materiId,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        splashColor:
            primaryBlue.withValues(alpha: 0.08),
        highlightColor:
            primaryBlue.withValues(alpha: 0.04),
        onTap: () {
          setState(() {
            selectedMateri = materiId;
          });
        },
        child: Ink(
          width: double.infinity,
          height: 84,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: const Color(0xFF777777),
              width: 0.8,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const SizedBox(width: 13),

              // ICON
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius:
                      BorderRadius.circular(7),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 31,
                ),
              ),

              const SizedBox(width: 10),

              // TEKS
              Expanded(
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight:
                            FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 9,
                        height: 1.3,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              const Padding(
                padding:
                    EdgeInsets.only(right: 9),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 29,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // DETAIL MATERI
  // ==========================================================================

  Widget _buildMateriDetail() {
    return Column(
      children: [
        _buildHeader(),

        Expanded(
          child: _buildDetailPanel(),
        ),
      ],
    );
  }

  // ==========================================================================
  // PANEL DETAIL
  // ==========================================================================

  Widget _buildDetailPanel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        21,
        16,
        21,
        10,
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: const Color(0xFF777777),
            width: 0.8,
          ),
          borderRadius:
              BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            // --------------------------------------------------------------
            // HANDLE ATAS
            // --------------------------------------------------------------

            GestureDetector(
              onTap: _closeMateri,
              onVerticalDragEnd: (details) {
                final double velocity =
                    details.primaryVelocity ?? 0;

                // Swipe ke atas
                if (velocity < -100) {
                  _closeMateri();
                }
              },
              child: SizedBox(
                height: 34,
                width: double.infinity,
                child: Center(
                  child: Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFAAAAAA),
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),

            // --------------------------------------------------------------
            // ISI DETAIL
            // --------------------------------------------------------------

            Expanded(
              child: SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  18,
                  3,
                  18,
                  20,
                ),
                child: _buildDetailContent(),
              ),
            ),

            // --------------------------------------------------------------
            // AREA TOMBOL ↑
            // --------------------------------------------------------------

            GestureDetector(
              behavior:
                  HitTestBehavior.opaque,
              onTap: _closeMateri,
              onVerticalDragEnd: (details) {
                final double velocity =
                    details.primaryVelocity ?? 0;

                if (velocity < -100) {
                  _closeMateri();
                }
              },
              child: Container(
                height: 42,
                width: double.infinity,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.keyboard_arrow_up_rounded,
                  size: 28,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // ISI DETAIL
  // ==========================================================================

  Widget _buildDetailContent() {
    switch (selectedMateri) {
      case 'pengertian':
        return _buildPengertian();

      case 'rumus':
        return _buildRumus();

      case 'alat':
        return _buildPrinsipKerja();

      case 'prosedur':
        return _buildProsedur();

      default:
        return const SizedBox();
    }
  }

  // ==========================================================================
  // PENGERTIAN
  // ==========================================================================

  Widget _buildPengertian() {
    return _contentSection(
      title: 'Pengertian Gerak Jatuh Bebas',
      children: [
        _paragraph(
          'Gerak jatuh bebas diartikan sebagai gerak sebuah '
          'benda atau objek yang jatuh dari ketinggian tertentu, '
          'yang menunjukkan jatuh bebas dikarenakan benda atau '
          'objek tersebut bergerak tanpa adanya gaya dorong '
          'dari luar.',
        ),

        _paragraph(
          'Aristoteles menyatakan bahwa pada gerak ke bawah, '
          'sebuah benda memiliki berat lebih besar akan '
          'dipercepat sebanding dengannya. Pernyataan ini '
          'dipatahkan sampai pada masa Galileo Galilei.',
        ),

        _paragraph(
          'Galileo berpendapat bahwa pada lokasi tertentu di '
          'bumi jika tidak terdapat hambatan udara, maka semua '
          'benda jatuh dengan percepatan konstan yang sama. '
          'Percepatan yang dimaksud adalah percepatan yang '
          'disebabkan oleh gravitasi bumi, yang besarnya kira-kira '
          '9,8 m/s² (Saputra, 2016). Gerak jatuh bebas '
          'dikelompokkan sebagai gerak lurus beraturan '
          '(Toda et al, 2020).',
        ),
      ],
    );
  }

  // ==========================================================================
  // RUMUS
  // ==========================================================================

  Widget _buildRumus() {
    return _contentSection(
      title: 'Rumus Gerak Jatuh Bebas',
      children: [
        _paragraph(
          'Jarak yang ditempuh oleh benda untuk mencapai '
          'permukaan tanah selama selang waktu t detik dengan '
          'mendapat pengaruh percepatan gravitasi sebesar g '
          'dapat dinyatakan dengan persamaan berikut.',
        ),

        _formula('y = v₀t + ½gt²'),

        _paragraph(
          'Dengan v₀ adalah kecepatan awal, g adalah '
          'percepatan gravitasi, dan t adalah waktu yang '
          'diperlukan untuk objek sampai ke permukaan bumi. '
          'Pada prinsip gerak jatuh bebas nilai v₀ adalah 0, '
          'sehingga persamaan dapat disederhanakan menjadi:',
        ),

        _formula('y = ½gt²'),

        _paragraph(
          'Karena pada praktikum ini parameter yang akan '
          'diukur adalah nilai percepatan gravitasi, maka '
          'persamaan menjadi:',
        ),

        _formula('g = 2y / t²'),
      ],
    );
  }

  // ==========================================================================
  // PRINSIP KERJA ALAT
  // ==========================================================================

  Widget _buildPrinsipKerja() {
    return _contentSection(
      title: 'Prinsip Kerja Alat',
      children: [
        _paragraph(
          'Alat peraga praktikum gerak jatuh bebas dirancang '
          'agar dapat dikontrol melalui aplikasi Android pada '
          'smartphone. Pengguna terlebih dahulu mengukur jarak '
          'fisik antara sensor inframerah pertama dan sensor '
          'inframerah kedua menggunakan penggaris atau meteran.',
        ),

        _paragraph(
          'Selanjutnya, aplikasi Android dihubungkan dengan '
          'ESP32 melalui jaringan Wi-Fi. Pengguna memasukkan '
          'nilai jarak antara kedua sensor pada aplikasi sesuai '
          'dengan hasil pengukuran fisik.',
        ),

        _paragraph(
          'Setelah sistem siap, pengguna menekan tombol DROP '
          'untuk memberikan perintah kepada ESP32 memutus arus '
          'listrik menuju elektromagnet melalui MOSFET. '
          'Terputusnya arus menyebabkan elektromagnet kehilangan '
          'gaya magnet sehingga bola terlepas dan jatuh melewati '
          'kedua sensor inframerah.',
        ),

        _paragraph(
          'Sensor inframerah mendeteksi waktu awal dan akhir '
          'pergerakan bola untuk memperoleh waktu tempuh. '
          'Data waktu tempuh tersebut diproses oleh ESP32 '
          'untuk menghitung nilai percepatan gravitasi.',
        ),

        _paragraph(
          'Hasil perhitungan dikirim melalui Wi-Fi ke aplikasi '
          'Android dan ditampilkan pada aplikasi. Pengguna '
          'dapat menekan tombol RESET agar sistem kembali '
          'ke kondisi siap untuk melakukan percobaan berikutnya.',
        ),
      ],
    );
  }

  // ==========================================================================
  // PROSEDUR PRAKTIKUM
  // ==========================================================================

  Widget _buildProsedur() {
    final List<String> steps = [
      'Ukur jarak antara sensor inframerah pertama dan kedua menggunakan penggaris atau meteran.',

      'Hubungkan smartphone dengan Wi-Fi ESP32 menggunakan aplikasi G-FALL.',

      'Pastikan koneksi Wi-Fi antara aplikasi Android dan ESP32 telah terhubung dengan baik.',

      'Masukkan nilai jarak (h) pada aplikasi sesuai dengan hasil pengukuran fisik kedua sensor.',

      'Pastikan bola berada pada posisi awal dan terpasang pada elektromagnet penahan.',

      'Tekan tombol DROP pada aplikasi untuk memberikan perintah kepada ESP32 agar bola dilepaskan.',

      'Tunggu proses pengukuran waktu tempuh bola berdasarkan deteksi kedua sensor inframerah.',

      'Amati hasil perhitungan percepatan gravitasi yang ditampilkan pada aplikasi Android.',

      'Catat atau simpan hasil percobaan pada bagian data aplikasi.',

      'Tekan tombol RESET untuk mengembalikan sistem ke kondisi siap.',

      'Ulangi percobaan sesuai kebutuhan untuk memperoleh beberapa data pengukuran.',
    ];

    return _contentSection(
      title: 'Prosedur Praktikum',
      children: [
        for (int i = 0; i < steps.length; i++)
          _procedureStep(
            number: i + 1,
            text: steps[i],
          ),
      ],
    );
  }

  // ==========================================================================
  // CONTAINER ISI
  // ==========================================================================

  Widget _contentSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),

        const SizedBox(height: 17),

        ...children,
      ],
    );
  }

  // ==========================================================================
  // PARAGRAF
  // ==========================================================================

  Widget _paragraph(String text) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 17,
      ),
      child: Text(
        text,
        textAlign: TextAlign.justify,
        style: const TextStyle(
          fontSize: 12,
          height: 1.55,
          color: Colors.black87,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  // ==========================================================================
  // RUMUS
  // ==========================================================================

  Widget _formula(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(
        bottom: 18,
      ),
      padding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE1F5FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 18,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  // ==========================================================================
  // LANGKAH PROSEDUR
  // ==========================================================================

  Widget _procedureStep({
    required int number,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 12,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: primaryBlue,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.45,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TUTUP DETAIL
  // ==========================================================================

  void _closeMateri() {
    setState(() {
      selectedMateri = null;
    });
  }
}

// =============================================================================
// HEADER CLIPPER
//
// SAMA DENGAN HEADER DASHBOARD
// =============================================================================

class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();

    path.moveTo(0, 0);

    path.lineTo(
      size.width,
      0,
    );

    path.lineTo(
      size.width,
      88,
    );

    path.cubicTo(
      size.width - 12,
      111,
      size.width - 38,
      132,
      size.width - 78,
      132,
    );

    path.lineTo(
      78,
      132,
    );

    path.cubicTo(
      38,
      132,
      12,
      111,
      0,
      88,
    );

    path.close();

    return path;
  }

  @override
  bool shouldReclip(
    covariant CustomClipper<Path> oldClipper,
  ) {
    return false;
  }
}