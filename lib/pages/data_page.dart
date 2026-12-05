
import 'dart:math';

import 'package:flutter/material.dart';

import '../models/measurement_model.dart';

class DataPage extends StatefulWidget {
  final TextEditingController ipController;
  final bool isConnecting;
  final VoidCallback connectEsp32;
  final List<MeasurementModel> measurements;
  final VoidCallback clearMeasurements;

  const DataPage({
    super.key,
    required this.ipController,
    required this.isConnecting,
    required this.connectEsp32,
    required this.measurements,
    required this.clearMeasurements,
  });

  @override
  State<DataPage> createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  static const Color primaryBlue = Color(0xFF159FEA);

  double? averageGravity;
  double? accuracy;
  double? precision;
  double? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 20),
            child: Column(
              children: [
                buildDataTable(),
                const SizedBox(height: 14),
                buildActionButtons(),
                const SizedBox(height: 14),
                buildCalculationCard(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // HEADER
  // ==========================================================================

  Widget buildHeader() {
    return SizedBox(
      height: 132,
      child: ClipPath(
        clipper: HeaderClipper(),
        child: Container(
          width: double.infinity,
          color: primaryBlue,
          child: Stack(
            children: [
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
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Container(
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: const Color(0xFF777777),
                              width: 0.8,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(width: 7),
                              const Icon(
                                Icons.wifi,
                                color: primaryBlue,
                                size: 21,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: TextField(
                                  controller: widget.ipController,
                                  textAlignVertical:
                                      TextAlignVertical.center,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Masukan IP Address ESP32',
                                    hintStyle: TextStyle(
                                      fontSize: 9.5,
                                      color: Color(0xFF555555),
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(width: 5),

                      SizedBox(
                        width: 91,
                        height: 34,
                        child: ElevatedButton(
                          onPressed: widget.isConnecting
                              ? null
                              : widget.connectEsp32,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                const Color(0xFF8CCFF5),
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: widget.isConnecting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'HUBUNGKAN',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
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
  // DATA PERCOBAAN
  // ==========================================================================

  Widget buildDataTable() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color(0xFF333333),
          width: 0.8,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Text(
            'DATA PERCOBAAN',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF12B94E),
              border: Border.all(
                color: Colors.black,
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                buildHeaderCell('No', flex: 1),
                buildHeaderCell('Jarak (m)', flex: 2),
                buildHeaderCell('Waktu (t)', flex: 2),
                buildHeaderCell(
                  'Gravitasi (m/s²)',
                  flex: 3,
                  isLast: true,
                ),
              ],
            ),
          ),

          SizedBox(
            height: 540,
            child: widget.measurements.isEmpty
                ? buildEmptyRows()
                : buildMeasurementRows(),
          ),
        ],
      ),
    );
  }

  Widget buildHeaderCell(
    String text, {
    required int flex,
    bool isLast = false,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        height: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            right: isLast
                ? BorderSide.none
                : const BorderSide(
                    color: Colors.black,
                    width: 0.8,
                  ),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // BARIS KOSONG
  // ==========================================================================

  Widget buildEmptyRows() {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: 10,
      itemBuilder: (context, index) {
        return buildTableRow(
          nomor: index + 1,
          jarak: '',
          waktu: '',
          gravitasi: '',
        );
      },
    );
  }

  // ==========================================================================
  // BARIS DATA
  // ==========================================================================

  Widget buildMeasurementRows() {
    final int jumlahBaris =
        widget.measurements.length < 10
            ? 10
            : widget.measurements.length;

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: jumlahBaris,
      itemBuilder: (context, index) {
        if (index < widget.measurements.length) {
          final data = widget.measurements[index];

          return buildTableRow(
            nomor: data.nomor,
            jarak: data.jarak.toStringAsFixed(2),
            waktu: data.waktu.toStringAsFixed(4),
            gravitasi: data.gravitasi.toStringAsFixed(4),
            hasData: true,
            data: data,
          );
        }

        return buildTableRow(
          nomor: index + 1,
          jarak: '',
          waktu: '',
          gravitasi: '',
        );
      },
    );
  }

  Widget buildTableRow({
    required int nomor,
    required String jarak,
    required String waktu,
    required String gravitasi,
    bool hasData = false,
    MeasurementModel? data,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: hasData && data != null
            ? () => showMeasurementDetail(data)
            : null,
        child: Container(
          height: 54,
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(
                color: Colors.black,
                width: 0.8,
              ),
              right: BorderSide(
                color: Colors.black,
                width: 0.8,
              ),
              bottom: BorderSide(
                color: Colors.black,
                width: 0.8,
              ),
            ),
          ),
          child: Row(
            children: [
              buildDataCell(nomor.toString(), flex: 1),
              buildDataCell(jarak, flex: 2),
              buildDataCell(waktu, flex: 2),
              buildDataCell(
                gravitasi,
                flex: 3,
                isLast: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDataCell(
    String text, {
    required int flex,
    bool isLast = false,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        height: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            right: isLast
                ? BorderSide.none
                : const BorderSide(
                    color: Colors.black,
                    width: 0.8,
                  ),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // TOMBOL
  // ==========================================================================

  Widget buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: buildActionButton(
            icon: Icons.calculate_outlined,
            label: 'Hitung Data',
            color: const Color(0xFF45A34C),
            onPressed: widget.measurements.isEmpty
                ? null
                : calculateData,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: buildActionButton(
            icon: Icons.delete_outline,
            label: 'Hapus Data',
            color: const Color(0xFFE53935),
            onPressed: widget.measurements.isEmpty
                ? null
                : confirmClearData,
          ),
        ),
      ],
    );
  }

  Widget buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: color.withValues(alpha: 0.30),
            width: 1,
          ),
          backgroundColor: Colors.white,
          disabledForegroundColor: const Color(0xFFAAAAAA),
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: onPressed == null
                  ? const Color(0xFFAAAAAA)
                  : color,
              size: 31,
            ),
            const SizedBox(width: 9),
            Text(
              label,
              style: TextStyle(
                color: onPressed == null
                    ? const Color(0xFFAAAAAA)
                    : color,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // HASIL PERHITUNGAN
  // ==========================================================================

  Widget buildCalculationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color(0xFF333333),
          width: 0.8,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Text(
            'Hasil Perhitungan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          buildCalculationRow(
            'Rata Rata (g)',
            averageGravity == null
                ? ':'
                : ': ${averageGravity!.toStringAsFixed(4)} m/s²',
          ),

          const SizedBox(height: 15),

          buildCalculationRow(
            'Akurasi (%)',
            accuracy == null
                ? ':'
                : ': ${accuracy!.toStringAsFixed(2)} %',
          ),

          const SizedBox(height: 15),

          buildCalculationRow(
            'Presisi (%)',
            precision == null
                ? ':'
                : ': ${precision!.toStringAsFixed(2)} %',
          ),

          const SizedBox(height: 15),

          buildCalculationRow(
            'Error (%)',
            error == null
                ? ':'
                : ': ${error!.toStringAsFixed(2)} %',
          ),
        ],
      ),
    );
  }

  Widget buildCalculationRow(
    String title,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // HITUNG DATA
  // ==========================================================================

  void calculateData() {
    if (widget.measurements.isEmpty) {
      return;
    }

    // 1. Ambil seluruh data gravitasi

    final List<double> dataGravitasi = widget.measurements
        .map((data) => data.gravitasi)
        .toList();

    final int n = dataGravitasi.length;

    // Minimal dua pengukuran untuk menghitung SD sampel.

    if (n < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Minimal diperlukan 2 data pengukuran untuk menghitung presisi.',
          ),
        ),
      );
      return;
    }

    // 2. Hitung rata-rata

    double total = 0;

    for (final nilai in dataGravitasi) {
      total += nilai;
    }

    final double rataRata = total / n;

    // 3. Nilai gravitasi acuan

    const double gravitasiSebenarnya = 9.8;

    // 4. Hitung error

    final double hasilError =
        ((rataRata - gravitasiSebenarnya).abs() /
                gravitasiSebenarnya) *
            100;

    // 5. Hitung akurasi

    final double hasilAkurasi = 100 - hasilError;

    // 6. Hitung simpangan baku sampel

    double jumlahKuadratSelisih = 0;

    for (final nilai in dataGravitasi) {
      final double selisih = nilai - rataRata;

      jumlahKuadratSelisih += selisih * selisih;
    }

    final double sd = sqrt(
      jumlahKuadratSelisih / (n - 1),
    );

    // 7. Hitung indeks presisi
    //
    // P = (1 - (SD / |rata-rata|)) x 100%

    double hasilPresisi = 0;

    if (rataRata.abs() > 0) {
      hasilPresisi =
          (1 - (sd / rataRata.abs())) * 100;
    }

    // 8. Simpan dan tampilkan hasil

    setState(() {
      averageGravity = rataRata;
      accuracy = hasilAkurasi;
      precision = hasilPresisi;
      error = hasilError;
    });
  }

  // ==========================================================================
  // DETAIL PERCOBAAN
  // ==========================================================================

  void showMeasurementDetail(
    MeasurementModel data,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 25),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 45,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFBBBBBB),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(height: 15),

              Text(
                'Detail Percobaan ${data.nomor}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              buildDetailRow(
                'Jarak (h)',
                '${data.jarak.toStringAsFixed(2)} m',
              ),

              buildDetailRow(
                'Waktu (t)',
                '${data.waktu.toStringAsFixed(4)} s',
              ),

              buildDetailRow(
                'Gravitasi (g)',
                '${data.gravitasi.toStringAsFixed(4)} m/s²',
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'TUTUP',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildDetailRow(
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // HAPUS DATA
  // ==========================================================================

  void confirmClearData() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Data'),
          content: const Text(
            'Apakah semua data percobaan ingin dihapus?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('BATAL'),
            ),

            TextButton(
              onPressed: () {
                Navigator.of(context).pop();

                widget.clearMeasurements();

                setState(() {
                  averageGravity = null;
                  accuracy = null;
                  precision = null;
                  error = null;
                });
              },
              child: const Text(
                'HAPUS',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ==========================================================================
// HEADER CLIPPER
// ==========================================================================

class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(0, 0);

    path.lineTo(size.width, 0);

    path.lineTo(size.width, 88);

    path.cubicTo(
      size.width - 12,
      111,
      size.width - 38,
      132,
      size.width - 78,
      132,
    );

    path.lineTo(78, 132);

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
