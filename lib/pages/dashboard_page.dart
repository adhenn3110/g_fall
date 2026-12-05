import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  final TextEditingController ipController;
  final TextEditingController distanceController;

  final String wifiStatus;
  final String actuatorStatus;

  final String measuredDistance;
  final String travelTime;
  final String gravity;

  final bool isConnecting;
  final bool isUploading;
  final bool isDropping;
  final bool isResetting;
  final bool isConnected;

  final VoidCallback connectEsp32;
  final VoidCallback uploadDistance;
  final VoidCallback dropBall;
  final VoidCallback resetSystem;

  const DashboardPage({
    super.key,
    required this.ipController,
    required this.distanceController,
    required this.wifiStatus,
    required this.actuatorStatus,
    required this.measuredDistance,
    required this.travelTime,
    required this.gravity,
    required this.isConnecting,
    required this.isUploading,
    required this.isDropping,
    required this.isResetting,
    required this.isConnected,
    required this.connectEsp32,
    required this.uploadDistance,
    required this.dropBall,
    required this.resetSystem,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(
              top: 23,
              bottom: 20,
            ),
            child: Column(
              children: [
                buildStatusCard(),
                const SizedBox(height: 23),
                buildInputCard(),
                const SizedBox(height: 23),
                buildControlCard(),
                const SizedBox(height: 23),
                buildResultCard(),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget buildHeader() {
    return SizedBox(
      height: 132,
      child: ClipPath(
        clipper: HeaderClipper(),
        child: Container(
          width: double.infinity,
          color: const Color(0xFF159FEA),
          child: Stack(
            children: [
              // PROFILE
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

              // SETTINGS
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

              // JUDUL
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

              // IP + HUBUNGKAN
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
                                  controller: ipController,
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
                          onPressed:
                              isConnecting ? null : connectEsp32,
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF159FEA),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                const Color(0xFF8CCFF5),
                            elevation: 0,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(8),
                            ),
                          ),
                          child: isConnecting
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

  // ============================================================
  // STATUS IOT
  // ============================================================

  Widget buildStatusCard() {
    return buildOuterCard(
      padding: const EdgeInsets.fromLTRB(
        14,
        9,
        14,
        9,
      ),
      child: Column(
        children: [
          const Text(
            'STATUS IOT',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: buildStatusBox(
                  title: 'KONEKSI WI-FI',
                  icon: Icons.wifi,
                  value: wifiStatus,
                  isReady: isConnected,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: buildStatusBox(
                  title: 'AKTUATOR',
                  icon: null,
                  value: actuatorStatus,
                  isReady:
                      actuatorStatus == 'OBJEK SIAP',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STATUS BOX
  // ============================================================

  Widget buildStatusBox({
    required String title,
    required IconData? icon,
    required String value,
    required bool isReady,
  }) {
    final Color statusColor;

    if (value == 'Menghubungkan...' ||
        value == 'MENGHUBUNGKAN...') {
      statusColor = const Color(0xFFE5A800);
    } else if (value == 'MENGUKUR') {
      statusColor = const Color(0xFFE5A800);
    } else {
      statusColor = isReady
          ? const Color(0xFF31AA46)
          : const Color(0xFFE53935);
    }

    return Container(
      height: 76,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color(0xFF777777),
          width: 0.8,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null)
                Icon(
                  icon,
                  color: statusColor,
                  size: 31,
                )
              else
                Container(
                  width: 29,
                  height: 29,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),

              const SizedBox(width: 8),

              Flexible(
                child: Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INPUT VARIABEL
  // ============================================================

  Widget buildInputCard() {
    return buildOuterCard(
      padding: const EdgeInsets.fromLTRB(
        14,
        9,
        14,
        10,
      ),
      child: Column(
        children: [
          const Text(
            'INPUT VARIABEL FISIK',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 13),

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.center,
            children: [
              const SizedBox(
                width: 82,
                child: Text(
                  'JARAK (h)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Expanded(
                child: Container(
                  height: 31,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: const Color(0xFF777777),
                      width: 0.8,
                    ),
                    borderRadius:
                        BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: distanceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textAlign: TextAlign.center,
                    textAlignVertical:
                        TextAlignVertical.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration:
                        const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              const SizedBox(
                width: 63,
                child: Text(
                  'Meter (m)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 11),

          SizedBox(
            width: 95,
            height: 27,
            child: ElevatedButton(
              onPressed:
                  isConnected && !isUploading
                      ? uploadDistance
                      : null,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFF36CC20),
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    const Color(0xFF9DDC92),
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(7),
                ),
              ),
              child: isUploading
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.file_upload_outlined,
                          size: 18,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Upload',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CONTROL
  // ============================================================

  Widget buildControlCard() {
    return buildOuterCard(
      padding: const EdgeInsets.fromLTRB(
        14,
        9,
        14,
        10,
      ),
      child: Column(
        children: [
          const Text(
            'KONTROL',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 41,
                  child: ElevatedButton(
                    onPressed:
                        isConnected &&
                                actuatorStatus ==
                                    'OBJEK SIAP' &&
                                !isDropping
                            ? dropBall
                            : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFFEF3030),
                      foregroundColor: Colors.black,
                      disabledBackgroundColor:
                          const Color(0xFFF09A9A),
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(8),
                      ),
                    ),
                    child: isDropping
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.arrow_downward,
                                color: Colors.white,
                                size: 34,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'DROP',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(width: 41),

              Expanded(
                child: SizedBox(
                  height: 41,
                  child: ElevatedButton(
                    onPressed:
                        isResetting
                            ? null
                            : resetSystem,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF607F8D),
                      foregroundColor: Colors.black,
                      disabledBackgroundColor:
                          const Color(0xFF9AAAB1),
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(8),
                      ),
                    ),
                    child: isResetting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.sync,
                                color: Colors.white,
                                size: 34,
                              ),
                              SizedBox(width: 3),
                              Text(
                                'RESET',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HASIL PENGUKURAN
  // ============================================================

  Widget buildResultCard() {
    return buildOuterCard(
      padding: const EdgeInsets.fromLTRB(
        10,
        9,
        10,
        11,
      ),
      child: Column(
        children: [
          const Text(
            'HASIL PENGUKURAN',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                child: buildMeasurement(
                  title: 'Jarak (m)',
                  value: measuredDistance,
                  unit: 'm',
                  icon: Icons.straighten,
                ),
              ),

              Container(
                height: 105,
                width: 1,
                color: const Color(0xFF555555),
              ),

              Expanded(
                child: buildMeasurement(
                  title: 'Waktu Tempuh (t)',
                  value: travelTime,
                  unit: 's',
                  icon: Icons.access_time,
                ),
              ),

              Container(
                height: 105,
                width: 1,
                color: const Color(0xFF555555),
              ),

              Expanded(
                child: buildMeasurement(
                  title:
                      'Percepatan Gravitasi (g)',
                  value: gravity,
                  unit: 'm/s²',
                  icon: Icons.south,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ITEM HASIL
  // ============================================================

  Widget buildMeasurement({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
  }) {
    return Column(
      children: [
        SizedBox(
          height: 25,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        const SizedBox(height: 5),

        Container(
          width: 72,
          height: 29,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: const Color(0xFF777777),
              width: 0.8,
            ),
            borderRadius:
                BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        const SizedBox(height: 5),

        Text(
          unit,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 7),

        Icon(
          icon,
          color: const Color(0xFF149FEA),
          size: 27,
        ),
      ],
    );
  }

  // ============================================================
  // OUTER CARD
  // ============================================================

  Widget buildOuterCard({
    required Widget child,
    EdgeInsetsGeometry padding =
        const EdgeInsets.fromLTRB(
      14,
      9,
      14,
      10,
    ),
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 21,
      ),
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color(0xFF777777),
          width: 0.8,
        ),
        borderRadius:
            BorderRadius.circular(8),
      ),
      child: child,
    );
  }
}

// ================================================================
// HEADER CLIPPER
// ================================================================

class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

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