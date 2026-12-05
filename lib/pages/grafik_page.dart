import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/measurement_model.dart';

class GrafikPage extends StatefulWidget {
  final TextEditingController ipController;

  final bool isConnecting;

  final VoidCallback connectEsp32;

  final List<MeasurementModel> measurements;

  const GrafikPage({
    super.key,
    required this.ipController,
    required this.isConnecting,
    required this.connectEsp32,
    required this.measurements,
  });

  @override
  State<GrafikPage> createState() => _GrafikPageState();
}

class _GrafikPageState extends State<GrafikPage> {
  static const Color primaryBlue = Color(0xFF159FEA);

  int? selectedPoint;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        buildHeader(),

        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              14,
              68,
              14,
              20,
            ),
            child: Column(
              children: [
                buildGraphCard(),

                const SizedBox(height: 20),

                buildDownloadButton(),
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
              // IP ADDRESS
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
                            borderRadius:
                                BorderRadius.circular(8),
                          ),
                          child: Row(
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
                          child:
                              widget.isConnecting
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child:
                                          CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color:
                                            Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'HUBUNGKAN',
                                      style: TextStyle(
                                        fontSize: 10,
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
  // KARTU GRAFIK
  // ==========================================================================

  Widget buildGraphCard() {
    return Container(
      width: double.infinity,
      height: 690,
      padding: const EdgeInsets.fromLTRB(
        15,
        17,
        15,
        18,
      ),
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
            'GRAFIK',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          Expanded(
            child: widget.measurements.isEmpty
                ? buildEmptyGraph()
                : buildGraph(),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // GRAFIK KOSONG
  // ==========================================================================

  Widget buildEmptyGraph() {
    return Center(
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart_outlined,
            size: 65,
            color:
                Colors.grey.withValues(alpha: 0.35),
          ),

          const SizedBox(height: 15),

          const Text(
            'Belum ada data percobaan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF777777),
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Lakukan percobaan pada Dashboard\n'
            'untuk menampilkan grafik.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF999999),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // GRAFIK
  // ==========================================================================

  Widget buildGraph() {
    return Column(
      children: [
        // ---------------------------------------------------------------
        // NILAI TITIK YANG DIPILIH
        // ---------------------------------------------------------------

        SizedBox(
          height: 38,
          child: selectedPoint == null
              ? const SizedBox()
              : buildSelectedValue(),
        ),

        const SizedBox(height: 5),

        Expanded(
          child: LayoutBuilder(
            builder: (
              context,
              constraints,
            ) {
              return GestureDetector(
                onTapDown: (details) {
                  selectPoint(
                    details.localPosition,
                    constraints.biggest,
                  );
                },
                child: CustomPaint(
                  size: constraints.biggest,
                  painter: GravityGraphPainter(
                    measurements:
                        widget.measurements,
                    selectedIndex:
                        selectedPoint,
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // ---------------------------------------------------------------
        // KETERANGAN
        // ---------------------------------------------------------------

        Row(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Color(0xFF159FEA),
                shape: BoxShape.circle,
              ),
            ),

            const SizedBox(width: 7),

            const Text(
              'Gravitasi (m/s²)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================================================
  // NILAI TITIK DIPILIH
  // ==========================================================================

  Widget buildSelectedValue() {
    if (selectedPoint == null ||
        selectedPoint! >=
            widget.measurements.length) {
      return const SizedBox();
    }

    final MeasurementModel data =
        widget.measurements[selectedPoint!];

    return AnimatedContainer(
      duration:
          const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F9FE),
        borderRadius:
            BorderRadius.circular(10),
      ),
      child: Text(
        'Percobaan ${data.nomor}  •  '
        'g = ${data.gravitasi.toStringAsFixed(4)} m/s²',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Color(0xFF159FEA),
        ),
      ),
    );
  }

  // ==========================================================================
  // MEMILIH TITIK GRAFIK
  // ==========================================================================

  void selectPoint(
    Offset position,
    Size size,
  ) {
    if (widget.measurements.isEmpty) {
      return;
    }

    const double leftMargin = 52;
    const double rightMargin = 18;
    const double topMargin = 20;
    const double bottomMargin = 45;

    final double graphWidth =
        size.width -
            leftMargin -  
            rightMargin;

  

    if (position.dx < leftMargin ||
        position.dx >
            size.width - rightMargin ||
        position.dy < topMargin ||
        position.dy >
            size.height - bottomMargin) {
      return;
    }

    final int count =
        widget.measurements.length;

    final double step = count <= 1
        ? 0
        : graphWidth / (count - 1);

    int closestIndex = 0;

    double smallestDistance =
        double.infinity;

    for (int i = 0; i < count; i++) {
      final double x =
          count == 1
              ? leftMargin +
                  graphWidth / 2
              : leftMargin +
                  (step * i);

      final double distance =
          (position.dx - x).abs();

      if (distance < smallestDistance) {
        smallestDistance = distance;
        closestIndex = i;
      }
    }

    if (smallestDistance < 40) {
      setState(() {
        selectedPoint = closestIndex;
      });
    }
  }

  // ==========================================================================
  // TOMBOL UNDUH DATA
  // ==========================================================================

  Widget buildDownloadButton() {
    return SizedBox(
      width: 210,
      height: 58,
      child: OutlinedButton(
        onPressed: widget.measurements.isEmpty
            ? null
            : downloadData,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: BorderSide(
            color: widget.measurements.isEmpty
                ? const Color(0xFFCCCCCC)
                : const Color(0xFF45A34C)
                    .withValues(alpha: 0.30),
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              Icons.download_rounded,
              size: 34,
              color: widget.measurements.isEmpty
                  ? const Color(0xFFAAAAAA)
                  : const Color(0xFF00B050),
            ),

            const SizedBox(width: 12),

            Text(
              'Unduh Data',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: widget.measurements.isEmpty
                    ? const Color(0xFFAAAAAA)
                    : const Color(0xFF45A34C),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // UNDUH DATA
  // ==========================================================================

  void downloadData() {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Fitur Unduh Data akan dihubungkan '
          'dengan export Excel.',
        ),
      ),
    );
  }
}

// ============================================================================
// PAINTER GRAFIK
// ============================================================================

class GravityGraphPainter
    extends CustomPainter {
  final List<MeasurementModel> measurements;
  final int? selectedIndex;

  GravityGraphPainter({
    required this.measurements,
    required this.selectedIndex,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    if (measurements.isEmpty) {
      return;
    }

    const double leftMargin = 52;
    const double rightMargin = 18;
    const double topMargin = 20;
    const double bottomMargin = 45;

    final double graphWidth =
        size.width -
            leftMargin -
            rightMargin;

    final double graphHeight =
        size.height -
            topMargin -
            bottomMargin;

    final Paint axisPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final Paint gridPaint = Paint()
      ..color =
          const Color(0xFFE1E1E1)
      ..strokeWidth = 0.8;

    final Paint linePaint = Paint()
      ..color =
          const Color(0xFF159FEA)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final Paint pointPaint = Paint()
      ..color =
          const Color(0xFF159FEA)
      ..style = PaintingStyle.fill;

    // ========================================================================
    // NILAI Y
    // ========================================================================

    double maxGravity = measurements
        .map(
          (data) => data.gravitasi,
        )
        .reduce(math.max);

    double minGravity = measurements
        .map(
          (data) => data.gravitasi,
        )
        .reduce(math.min);

    if (maxGravity <= 0) {
      maxGravity = 1;
    }

    if (minGravity > 0) {
      minGravity = 0;
    }

    if ((maxGravity - minGravity).abs() <
        0.001) {
      maxGravity += 1;
    }

    final double range =
        maxGravity - minGravity;

    maxGravity += range * 0.10;

    // ========================================================================
    // AREA GRAFIK
    // ========================================================================

    final Rect graphRect = Rect.fromLTWH(
      leftMargin,
      topMargin,
      graphWidth,
      graphHeight,
    );

    // ========================================================================
    // GRID HORIZONTAL
    // ========================================================================

    const int gridCount = 5;

    for (int i = 0;
        i <= gridCount;
        i++) {
      final double fraction =
          i / gridCount;

      final double y =
          graphRect.bottom -
              (graphHeight * fraction);

      canvas.drawLine(
        Offset(
          graphRect.left,
          y,
        ),
        Offset(
          graphRect.right,
          y,
        ),
        gridPaint,
      );

      final double value =
          minGravity +
              ((maxGravity - minGravity) *
                  fraction);

      drawText(
        canvas,
        value.toStringAsFixed(1),
        Offset(
          5,
          y - 7,
        ),
        fontSize: 9,
        bold: false,
      );
    }

    // ========================================================================
    // SUMBU
    // ========================================================================

    canvas.drawLine(
      Offset(
        graphRect.left,
        graphRect.top,
      ),
      Offset(
        graphRect.left,
        graphRect.bottom,
      ),
      axisPaint,
    );

    canvas.drawLine(
      Offset(
        graphRect.left,
        graphRect.bottom,
      ),
      Offset(
        graphRect.right,
        graphRect.bottom,
      ),
      axisPaint,
    );

    // ========================================================================
    // TITIK DAN GARIS
    // ========================================================================

    final Path graphPath = Path();

    final int count =
        measurements.length;

    final double step = count <= 1
        ? 0
        : graphWidth / (count - 1);

    for (int i = 0;
        i < count;
        i++) {
      final MeasurementModel data =
          measurements[i];

      final double x = count == 1
          ? graphRect.left +
              graphWidth / 2
          : graphRect.left +
              (step * i);

      final double normalized =
          (data.gravitasi -
                  minGravity) /
              (maxGravity -
                  minGravity);

      final double y =
          graphRect.bottom -
              (normalized *
                  graphHeight);

      final Offset point =
          Offset(x, y);

      if (i == 0) {
        graphPath.moveTo(
          point.dx,
          point.dy,
        );
      } else {
        graphPath.lineTo(
          point.dx,
          point.dy,
        );
      }
    }

    if (count > 1) {
      canvas.drawPath(
        graphPath,
        linePaint,
      );
    }

    // ========================================================================
    // TITIK DATA
    // ========================================================================

    for (int i = 0;
        i < count;
        i++) {
      final MeasurementModel data =
          measurements[i];

      final double x = count == 1
          ? graphRect.left +
              graphWidth / 2
          : graphRect.left +
              (step * i);

      final double normalized =
          (data.gravitasi -
                  minGravity) /
              (maxGravity -
                  minGravity);

      final double y =
          graphRect.bottom -
              (normalized *
                  graphHeight);

      final Offset point =
          Offset(x, y);

      if (selectedIndex == i) {
        final Paint selectedPaint =
            Paint()
              ..color =
                  const Color(0xFF159FEA)
              ..style =
                  PaintingStyle.stroke
              ..strokeWidth = 3;

        canvas.drawCircle(
          point,
          8,
          selectedPaint,
        );

        canvas.drawCircle(
          point,
          4,
          pointPaint,
        );
      } else {
        canvas.drawCircle(
          point,
          4.5,
          pointPaint,
        );
      }

      // --------------------------------------------------------------
      // LABEL X
      // --------------------------------------------------------------

      drawText(
        canvas,
        '${data.nomor}',
        Offset(
          x - 3,
          graphRect.bottom + 8,
        ),
        fontSize: 9,
        bold: false,
      );
    }

    // ========================================================================
    // LABEL SUMBU X
    // ========================================================================

    drawText(
      canvas,
      'Percobaan',
      Offset(
        graphRect.left +
            (graphWidth / 2) -
            28,
        size.height - 18,
      ),
      fontSize: 10,
      bold: true,
    );

    // ========================================================================
    // LABEL SUMBU Y
    // ========================================================================

    drawRotatedText(
      canvas,
      'Gravitasi (m/s²)',
      Offset(
        13,
        graphRect.top +
            (graphHeight / 2),
      ),
    );
  }

  // ==========================================================================
  // TEXT
  // ==========================================================================

  void drawText(
    Canvas canvas,
    String text,
    Offset position, {
    required double fontSize,
    required bool bold,
  }) {
    final TextPainter painter =
        TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.black,
          fontSize: fontSize,
          fontWeight: bold
              ? FontWeight.bold
              : FontWeight.normal,
        ),
      ),
      textDirection:
          TextDirection.ltr,
    );

    painter.layout();

    painter.paint(
      canvas,
      position,
    );
  }

  void drawRotatedText(
    Canvas canvas,
    String text,
    Offset position,
  ) {
    canvas.save();

    canvas.translate(
      position.dx,
      position.dy,
    );

    canvas.rotate(
      -math.pi / 2,
    );

    final TextPainter painter =
        TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection:
          TextDirection.ltr,
    );

    painter.layout();

    painter.paint(
      canvas,
      const Offset(-45, -5),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant GravityGraphPainter oldDelegate,
  ) {
    return oldDelegate.measurements !=
            measurements ||
        oldDelegate.selectedIndex !=
            selectedIndex;
  }
}

// ============================================================================
// HEADER CLIPPER
// ============================================================================

class HeaderClipper
    extends CustomClipper<Path> {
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