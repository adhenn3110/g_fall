import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:plugin_wifi_connect/plugin_wifi_connect.dart';
import 'package:permission_handler/permission_handler.dart';

import 'models/measurement_model.dart';
import 'pages/dashboard_page.dart';
import 'pages/materi_page.dart';
import 'pages/data_page.dart';
import 'pages/grafik_page.dart';

void main() {
  runApp(const GFallApp());
}

// ============================================================================
// APLIKASI
// ============================================================================

class GFallApp extends StatelessWidget {
  const GFallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'G-FALL',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: const Color(0xFFF4F5F6),
      ),
      home: const GFallHome(),
    );
  }
}

// ============================================================================
// HOME
// ============================================================================

class GFallHome extends StatefulWidget {
  const GFallHome({super.key});

  @override
  State<GFallHome> createState() => _GFallHomeState();
}

class _GFallHomeState extends State<GFallHome> {
  // ==========================================================================
  // KONFIGURASI
  // ==========================================================================

  static const String wifiSsid = 'G-Fall';
  static const String wifiPassword = '12345678';
  static const String defaultEsp32Ip = '192.168.4.1';

  // ==========================================================================
  // NAVIGASI
  // ==========================================================================

  int selectedIndex = 0;

  // ==========================================================================
  // CONTROLLER
  // ==========================================================================

  final TextEditingController ipController =
      TextEditingController();

  final TextEditingController distanceController =
      TextEditingController();

  // ==========================================================================
  // STATUS
  // ==========================================================================

  String wifiStatus = 'Belum Terhubung';
  String actuatorStatus = 'OBJEK BELUM SIAP';

  String measuredDistance = '--';
  String travelTime = '--';
  String gravity = '--';

  // ==========================================================================
  // DATA PERCOBAAN
  // ==========================================================================

  final List<MeasurementModel> measurements = [];

  bool isConnecting = false;
  bool isUploading = false;
  bool isDropping = false;
  bool isResetting = false;

  // ==========================================================================
  // GET IP ESP32
  // ==========================================================================

  String get esp32Ip {
    final String ip = ipController.text.trim();

    if (ip.isEmpty) {
      return defaultEsp32Ip;
    }

    return ip;
  }

  // ==========================================================================
  // STATUS TERHUBUNG
  // ==========================================================================

  bool get isConnected {
    return wifiStatus == 'Terhubung';
  }

  // ==========================================================================
  // DISPOSE
  // ==========================================================================

  @override
  void dispose() {
    ipController.dispose();
    distanceController.dispose();

    super.dispose();
  }

  // ==========================================================================
  // PERMISSION WIFI
  // ==========================================================================

  Future<bool> requestWifiPermission() async {
    try {
      // ----------------------------------------------------------------------
      // Android 13+
      // ----------------------------------------------------------------------

      final PermissionStatus nearbyStatus =
          await Permission.nearbyWifiDevices.request();

      if (nearbyStatus.isGranted) {
        debugPrint(
          'Permission NEARBY_WIFI_DEVICES: GRANTED',
        );

        return true;
      }

      debugPrint(
        'Permission NEARBY_WIFI_DEVICES: $nearbyStatus',
      );

      // ----------------------------------------------------------------------
      // Android lama
      // ----------------------------------------------------------------------

      final PermissionStatus locationStatus =
          await Permission.locationWhenInUse.request();

      if (locationStatus.isGranted) {
        debugPrint(
          'Permission lokasi: GRANTED',
        );

        return true;
      }

      // ----------------------------------------------------------------------
      // Permission ditolak permanen
      // ----------------------------------------------------------------------

      if (nearbyStatus.isPermanentlyDenied ||
          locationStatus.isPermanentlyDenied) {
        if (!mounted) {
          return false;
        }

        await showDialog<void>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text(
                'Izin Wi-Fi Diperlukan',
              ),
              content: const Text(
                'G-FALL membutuhkan izin '
                '"Perangkat di sekitar" untuk '
                'menyambungkan HP ke Wi-Fi ESP32 '
                'secara otomatis.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('BATAL'),
                ),
                TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await openAppSettings();
                  },
                  child: const Text(
                    'BUKA PENGATURAN',
                  ),
                ),
              ],
            );
          },
        );
      }

      return false;
    } catch (e) {
      debugPrint(
        'ERROR PERMISSION WIFI: $e',
      );

      return false;
    }
  }

  // ==========================================================================
  // CEK HTTP ESP32
  // ==========================================================================

  Future<bool> checkEsp32Connection() async {
    try {
      final String ip = esp32Ip;

      debugPrint(
        'Mengecek ESP32: http://$ip/status',
      );

      final response = await http
          .get(
            Uri.parse(
              'http://$ip/status',
            ),
          )
          .timeout(
            const Duration(seconds: 3),
          );

      debugPrint(
        'HTTP status ESP32: ${response.statusCode}',
      );

      debugPrint(
        'HTTP body ESP32: ${response.body}',
      );

      if (response.statusCode != 200) {
        return false;
      }

      final dynamic decoded =
          jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        return false;
      }

      final bool objekSiap =
          decoded['objekSiap'] == true;

      final bool sistemAktif =
          decoded['sistemAktif'] == true;

      final bool dataSiap =
          decoded['dataSiap'] == true;

      if (!mounted) {
        return false;
      }

      setState(() {
        wifiStatus = 'Terhubung';

        if (dataSiap) {
          actuatorStatus = 'SELESAI';
        } else if (sistemAktif) {
          actuatorStatus = 'MENGUKUR';
        } else if (objekSiap) {
          actuatorStatus = 'OBJEK SIAP';
        } else {
          actuatorStatus = 'OBJEK BELUM SIAP';
        }
      });

      return true;
    } catch (e) {
      debugPrint(
        'ESP32 belum dapat diakses: $e',
      );

      return false;
    }
  }

  // ==========================================================================
  // HUBUNGKAN ESP32
  // ==========================================================================

  Future<void> connectEsp32() async {
    if (isConnecting) {
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      isConnecting = true;
      wifiStatus = 'Menghubungkan...';
      actuatorStatus = 'OBJEK BELUM SIAP';
    });

    try {
      // ----------------------------------------------------------------------
      // 1. IP DEFAULT
      // ----------------------------------------------------------------------

      if (ipController.text.trim().isEmpty) {
        ipController.text = defaultEsp32Ip;
      }

      debugPrint(
        '========================================',
      );

      debugPrint(
        'MULAI KONEKSI G-FALL',
      );

      debugPrint(
        'SSID: $wifiSsid',
      );

      debugPrint(
        'IP ESP32: $esp32Ip',
      );

      // ----------------------------------------------------------------------
      // 2. PERMISSION
      // ----------------------------------------------------------------------

      final bool permission =
          await requestWifiPermission();

      if (!permission) {
        if (!mounted) {
          return;
        }

        setState(() {
          wifiStatus = 'Belum Terhubung';
          actuatorStatus = 'OBJEK BELUM SIAP';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Izin "Perangkat di sekitar" belum diberikan.',
            ),
          ),
        );

        return;
      }

      // ----------------------------------------------------------------------
      // 3. CEK APAKAH SUDAH TERHUBUNG
      // ----------------------------------------------------------------------

      debugPrint(
        'Mengecek apakah ESP32 sudah terhubung...',
      );

      final bool alreadyConnected =
          await checkEsp32Connection();

      if (alreadyConnected) {
        debugPrint(
          'ESP32 SUDAH TERHUBUNG.',
        );

        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'ESP32 sudah terhubung melalui Wi-Fi.',
            ),
          ),
        );

        return;
      }

      // ----------------------------------------------------------------------
      // 4. MINTA ANDROID CONNECT KE WIFI ESP32
      // ----------------------------------------------------------------------

      debugPrint(
        'Meminta Android terhubung ke:',
      );

      debugPrint(
        'SSID = $wifiSsid',
      );

      final bool? pluginResult =
          await PluginWifiConnect
              .connectToSecureNetwork(
        wifiSsid,
        wifiPassword,
        saveNetwork: true,
      );

      debugPrint(
        'Hasil connectToSecureNetwork = '
        '$pluginResult',
      );

      // ----------------------------------------------------------------------
      // 5. TUNGGU PERPINDAHAN WIFI
      // ----------------------------------------------------------------------

      bool connected = false;

      for (int attempt = 1;
          attempt <= 12;
          attempt++) {
        if (!mounted) {
          return;
        }

        debugPrint(
          'Percobaan cek ESP32 ke-$attempt/12',
        );

        await Future.delayed(
          const Duration(seconds: 1),
        );

        connected =
            await checkEsp32Connection();

        if (connected) {
          debugPrint(
            'KONEKSI ESP32 BERHASIL.',
          );

          break;
        }
      }

      // ----------------------------------------------------------------------
      // 6. HASIL AKHIR
      // ----------------------------------------------------------------------

      if (!mounted) {
        return;
      }

      if (connected) {
        setState(() {
          wifiStatus = 'Terhubung';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Wi-Fi G-Fall dan ESP32 berhasil terhubung.',
            ),
          ),
        );
      } else {
        setState(() {
          wifiStatus = 'Belum Terhubung';
          actuatorStatus = 'OBJEK BELUM SIAP';
        });

        String detail;

        if (pluginResult == false) {
          detail =
              'Plugin melaporkan koneksi gagal.';
        } else if (pluginResult == null) {
          detail =
              'Plugin tidak memberikan hasil koneksi.';
        } else {
          detail =
              'Wi-Fi mungkin tersambung, tetapi '
              'ESP32 belum dapat diakses.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration:
                const Duration(seconds: 5),
            content: Text(
              'Koneksi gagal. $detail '
              'Pastikan SSID G-Fall aktif.',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint(
        '========================================',
      );

      debugPrint(
        'ERROR KONEKSI ESP32',
      );

      debugPrint(
        '$e',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        wifiStatus = 'Belum Terhubung';
        actuatorStatus = 'OBJEK BELUM SIAP';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration:
              const Duration(seconds: 6),
          content: Text(
            'Gagal menghubungkan ESP32: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isConnecting = false;
        });
      }

      debugPrint(
        '========================================',
      );
    }
  }

  // ==========================================================================
  // CEK STATUS ESP32
  // ==========================================================================

  Future<void> checkEsp32Status() async {
    if (!isConnected) {
      return;
    }

    try {
      final response = await http
          .get(
            Uri.parse(
              'http://$esp32Ip/status',
            ),
          )
          .timeout(
            const Duration(seconds: 3),
          );

      if (!mounted) {
        return;
      }

      if (response.statusCode != 200) {
        setState(() {
          wifiStatus = 'Belum Terhubung';
        });

        return;
      }

      final dynamic decoded =
          jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        return;
      }

      final bool objekSiap =
          decoded['objekSiap'] == true;

      final bool sistemAktif =
          decoded['sistemAktif'] == true;

      final bool dataSiap =
          decoded['dataSiap'] == true;

      setState(() {
        wifiStatus = 'Terhubung';

        if (dataSiap) {
          actuatorStatus = 'SELESAI';
        } else if (sistemAktif) {
          actuatorStatus = 'MENGUKUR';
        } else if (objekSiap) {
          actuatorStatus = 'OBJEK SIAP';
        } else {
          actuatorStatus = 'OBJEK BELUM SIAP';
        }
      });
    } catch (e) {
      debugPrint(
        'Gagal membaca status ESP32: $e',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        wifiStatus = 'Belum Terhubung';
      });
    }
  }

  // ==========================================================================
  // UPLOAD JARAK
  //
  // ESP32:
  // /setjarak?h=1.20
  // ==========================================================================

  Future<void> uploadDistance() async {
    if (!isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Hubungkan ESP32 terlebih dahulu.',
          ),
        ),
      );

      return;
    }

    final String distance =
        distanceController.text.trim();

    if (distance.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Masukkan nilai jarak terlebih dahulu.',
          ),
        ),
      );

      return;
    }

    final double? distanceValue =
        double.tryParse(
      distance.replaceAll(',', '.'),
    );

    if (distanceValue == null ||
        distanceValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nilai jarak tidak valid.',
          ),
        ),
      );

      return;
    }

    setState(() {
      isUploading = true;
    });

    try {
      final String formattedDistance =
          distanceValue.toString();

      final Uri url = Uri.parse(
        'http://$esp32Ip/setjarak'
        '?h=$formattedDistance',
      );

      debugPrint(
        'Mengirim jarak: $url',
      );

      final response = await http
          .get(url)
          .timeout(
            const Duration(seconds: 3),
          );

      debugPrint(
        'Response setjarak: '
        '${response.statusCode}',
      );

      debugPrint(
        'Body setjarak: '
        '${response.body}',
      );

      if (!mounted) {
        return;
      }

      if (response.statusCode == 200) {
        setState(() {
          measuredDistance =
              distanceValue.toStringAsFixed(2);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Jarak berhasil dikirim ke ESP32.',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Jarak gagal dikirim. '
              'HTTP ${response.statusCode}.',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint(
        'Error upload jarak: $e',
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal mengirim jarak ke ESP32.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isUploading = false;
        });
      }
    }
  }

  // ==========================================================================
  // DROP BOLA
  // ==========================================================================

  Future<void> dropBall() async {
    if (!isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Hubungkan ESP32 terlebih dahulu.',
          ),
        ),
      );

      return;
    }

    // Pastikan status sensor terbaru
    await checkEsp32Status();

    if (!mounted) {
      return;
    }

    // DROP hanya jika objek siap
    if (actuatorStatus != 'OBJEK SIAP') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Objek belum siap untuk dijatuhkan.',
          ),
        ),
      );

      return;
    }

    setState(() {
      isDropping = true;
      actuatorStatus = 'MENGUKUR';
    });

    try {
      debugPrint(
        'Mengirim perintah DROP...',
      );

      final response = await http
          .get(
            Uri.parse(
              'http://$esp32Ip/drop',
            ),
          )
          .timeout(
            const Duration(seconds: 5),
          );

      debugPrint(
        'Response DROP: '
        '${response.statusCode}',
      );

      debugPrint(
        'Body DROP: '
        '${response.body}',
      );

      if (!mounted) {
        return;
      }

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Perintah DROP berhasil dikirim.',
            ),
          ),
        );

        await waitForMeasurement();
      } else {
        setState(() {
          actuatorStatus =
              'OBJEK BELUM SIAP';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Perintah DROP gagal. '
              'HTTP ${response.statusCode}.',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint(
        'Error DROP: $e',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        actuatorStatus =
            'OBJEK BELUM SIAP';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal mengirim perintah DROP.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isDropping = false;
        });
      }
    }
  }

  // ==========================================================================
  // MENUNGGU DATA HASIL
  // ==========================================================================

  Future<void> waitForMeasurement() async {
    const int maxAttempts = 40;

    for (int attempt = 1;
        attempt <= maxAttempts;
        attempt++) {
      await Future.delayed(
        const Duration(milliseconds: 500),
      );

      if (!mounted) {
        return;
      }

      try {
        final response = await http
            .get(
              Uri.parse(
                'http://$esp32Ip/status',
              ),
            )
            .timeout(
              const Duration(seconds: 2),
            );

        if (response.statusCode != 200) {
          continue;
        }

        final dynamic decoded =
            jsonDecode(response.body);

        if (decoded is! Map<String, dynamic>) {
          continue;
        }

        final bool dataSiap =
            decoded['dataSiap'] == true;

        final bool sistemAktif =
            decoded['sistemAktif'] == true;

        final bool objekSiap =
            decoded['objekSiap'] == true;

        debugPrint(
          'Pengukuran $attempt/$maxAttempts '
          '| aktif=$sistemAktif '
          '| siap=$objekSiap '
          '| data=$dataSiap',
        );

        if (dataSiap) {
          await getMeasurementData();

          return;
        }

        if (mounted) {
          setState(() {
            actuatorStatus = 'MENGUKUR';
          });
        }
      } catch (e) {
        debugPrint(
          'Polling pengukuran gagal: $e',
        );
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      actuatorStatus =
          'OBJEK BELUM SIAP';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Waktu tunggu pengukuran habis. '
          'Periksa posisi bola dan sensor ESP32.',
        ),
      ),
    );
  }

  // ==========================================================================
  // AMBIL DATA HASIL
  // ==========================================================================

  Future<void> getMeasurementData() async {
    try {
      debugPrint(
        'Mengambil data pengukuran...',
      );

      final response = await http
          .get(
            Uri.parse(
              'http://$esp32Ip/data',
            ),
          )
          .timeout(
            const Duration(seconds: 3),
          );

      debugPrint(
        'Response DATA: '
        '${response.statusCode}',
      );

      debugPrint(
        'Body DATA: '
        '${response.body}',
      );

      if (!mounted) {
        return;
      }

      if (response.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Data pengukuran tidak dapat diambil.',
            ),
          ),
        );

        return;
      }

      final dynamic decoded =
          jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        return;
      }

      final dynamic jarakData =
          decoded['jarak'];

      final dynamic waktuData =
          decoded['waktu'];

      final dynamic gravitasiData =
          decoded['gravitasi'];

      setState(() {
        if (jarakData != null) {
          final double? value =
              double.tryParse(
            jarakData.toString(),
          );

          measuredDistance =
              value != null
                  ? value.toStringAsFixed(2)
                  : jarakData.toString();
        }

        if (waktuData != null) {
          final double? value =
              double.tryParse(
            waktuData.toString(),
          );

          travelTime =
              value != null
                  ? value.toStringAsFixed(4)
                  : waktuData.toString();
        }

        if (gravitasiData != null) {
          final double? value =
              double.tryParse(
            gravitasiData.toString(),
          );

          gravity =
              value != null
                  ? value.toStringAsFixed(4)
                  : gravitasiData.toString();
        }

        actuatorStatus = 'SELESAI';
      });

      // ==========================================================================
      // SIMPAN HASIL SEBAGAI DATA PERCOBAAN
      // ==========================================================================

      final double? jarak =
          double.tryParse(jarakData?.toString() ?? '');

      final double? waktu =
          double.tryParse(waktuData?.toString() ?? '');

      final double? gravitasi =
          double.tryParse(
        gravitasiData?.toString() ?? '',
      );

      if (jarak != null &&
          waktu != null &&
          gravitasi != null &&
          mounted) {
        setState(() {
          measurements.add(
            MeasurementModel(
              nomor: measurements.length + 1,
              jarak: jarak,
              waktu: waktu,
              gravitasi: gravitasi,
            ),
          );
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Hasil pengukuran berhasil diterima.',
          ),
        ),
      );
    } catch (e) {
      debugPrint(
        'Error mengambil data: $e',
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal mengambil hasil pengukuran.',
          ),
        ),
      );
    }
  }

  // ==========================================================================
  // RESET
  // ==========================================================================

  Future<void> resetSystem() async {
    if (!isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Hubungkan ESP32 terlebih dahulu.',
          ),
        ),
      );

      return;
    }

    setState(() {
      isResetting = true;
    });

    try {
      debugPrint(
        'Mengirim RESET...',
      );

      final response = await http
          .get(
            Uri.parse(
              'http://$esp32Ip/reset',
            ),
          )
          .timeout(
            const Duration(seconds: 3),
          );

      debugPrint(
        'Response RESET: '
        '${response.statusCode}',
      );

      debugPrint(
        'Body RESET: '
        '${response.body}',
      );

      if (!mounted) {
        return;
      }

      if (response.statusCode == 200) {
        // --------------------------------------------------------------------
        // Reset tampilan hasil
        // --------------------------------------------------------------------

        setState(() {
          measuredDistance = '--';
          travelTime = '--';
          gravity = '--';
        });

        // --------------------------------------------------------------------
        // Tunggu ESP32 memperbarui status
        // --------------------------------------------------------------------

        await Future.delayed(
          const Duration(milliseconds: 300),
        );

        await checkEsp32Status();

        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sistem berhasil di-reset.',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Reset gagal. '
              'HTTP ${response.statusCode}.',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint(
        'Error RESET: $e',
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal menghubungi ESP32.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isResetting = false;
        });
      }
    }
  }

  // ==========================================================================
  // HAPUS SEMUA DATA PERCOBAAN
  // ==========================================================================

  void clearMeasurements() {
    setState(() {
      measurements.clear();
    });
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      // ----------------------------------------------------------------------
      // DASHBOARD
      // ----------------------------------------------------------------------

      DashboardPage(
        ipController: ipController,
        distanceController: distanceController,
        wifiStatus: wifiStatus,
        actuatorStatus: actuatorStatus,
        measuredDistance: measuredDistance,
        travelTime: travelTime,
        gravity: gravity,
        isConnecting: isConnecting,
        isUploading: isUploading,
        isDropping: isDropping,
        isResetting: isResetting,
        isConnected: isConnected,
        connectEsp32: connectEsp32,
        uploadDistance: uploadDistance,
        dropBall: dropBall,
        resetSystem: resetSystem,
      ),

      // ----------------------------------------------------------------------
      // MATERI
      // ----------------------------------------------------------------------

      MateriPage(
        ipController: ipController,
        isConnecting: isConnecting,
        connectEsp32: connectEsp32,
      ),

      // ----------------------------------------------------------------------
      // DATA
      // ----------------------------------------------------------------------

      DataPage(
        ipController: ipController,
        isConnecting: isConnecting,
        connectEsp32: connectEsp32,
        measurements: measurements,
        clearMeasurements: clearMeasurements,
      ),

      // ----------------------------------------------------------------------
      // GRAFIK
      // ----------------------------------------------------------------------

      GrafikPage(
  ipController: ipController,
  isConnecting: isConnecting,
  connectEsp32: connectEsp32,
  measurements: measurements,
),
    ];

    return Scaffold(
      backgroundColor:
          const Color(0xFFF4F5F6),

      body: SafeArea(
        bottom: false,
        child: pages[selectedIndex],
      ),

      bottomNavigationBar:
          buildBottomNavigation(),
    );
  }

  // ==========================================================================
  // BOTTOM NAVIGATION
  // ==========================================================================

  Widget buildBottomNavigation() {
    return Container(
      height: 68,
      margin: const EdgeInsets.fromLTRB(
        6,
        0,
        6,
        5,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF159FEA),
        borderRadius:
            BorderRadius.circular(35),
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceAround,
        children: [
          buildNavItem(
            index: 0,
            icon: Icons.home_outlined,
            label: 'Dashboard',
          ),

          buildNavItem(
            index: 1,
            icon: Icons.menu_book_outlined,
            label: 'Materi',
          ),

          buildNavItem(
            index: 2,
            icon: Icons.storage_outlined,
            label: 'Data',
          ),

          buildNavItem(
            index: 3,
            icon: Icons.bar_chart_outlined,
            label: 'Grafik',
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // NAV ITEM
  // ==========================================================================

  Widget buildNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool selected =
        selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },
      child: SizedBox(
        width: 80,
        height: 64,
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 30,
              color: selected
                  ? Colors.white
                  : Colors.black,
            ),

            const SizedBox(height: 2),

            Text(
              label,
              style: TextStyle(
                color: selected
                    ? Colors.white
                    : Colors.black,
                fontSize: 9.5,
                fontWeight: selected
                    ? FontWeight.w600
                    : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
