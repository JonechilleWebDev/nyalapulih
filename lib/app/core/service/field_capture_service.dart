// lib/app/core/services/field_capture_service.dart
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class FieldCaptureResult {
  final String photoPath;
  final Uint8List photoBytes;
  final String photoFileName;
  final double latitude;
  final double longitude;
  final String timestamp; // Format: YYYY-MM-DD HH:mm:ss

  const FieldCaptureResult({
    required this.photoPath,
    required this.photoBytes,
    required this.photoFileName,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });
}

class FieldCaptureService {
  final ImagePicker _picker = ImagePicker();

  /// Membuka kamera langsung, mengompres foto, lalu mengambil GPS & waktu kejadian.
  /// Mengembalikan null jika pengguna membatalkan pemotretan.
  Future<FieldCaptureResult?> capturePhotoAndLocation() async {
    // 1. Cek layanan GPS & izin lokasi terlebih dahulu agar tidak sia-sia memotret
    await _ensureLocationReady();

    // 2. Buka kamera langsung dengan kompresi moderat
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 75,
    );

    // Jika pengguna menekan tombol kembali / batal di kamera, hentikan alur secara bersih
    if (picked == null) {
      return null;
    }

    final photoBytes = await picked.readAsBytes();

    // 3. Simpan foto ke direktori permanen lokal agar aman untuk offline queue
    final savedPath = kIsWeb
        ? ''
        : await _persistPhotoLocally(picked, photoBytes);

    // 4. Ambil koordinat terkini & timestamp saat pengambilan
    final Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12),
      ),
    );

    final now = DateTime.now();
    final formattedTime = _formatSqlDateTime(now);

    return FieldCaptureResult(
      photoPath: savedPath,
      photoBytes: photoBytes,
      photoFileName: picked.name,
      latitude: double.parse(position.latitude.toStringAsFixed(8)),
      longitude: double.parse(position.longitude.toStringAsFixed(8)),
      timestamp: formattedTime,
    );
  }

  Future<void> _ensureLocationReady() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(
        'GPS perangkat mati. Aktifkan layanan lokasi (GPS) lalu coba lagi.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception(
        'Izin lokasi ditolak. Aplikasi membutuhkan akses GPS untuk geo-tagging.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      throw Exception(
        'Izin lokasi diblokir permanen. Silakan aktifkan izin lokasi di Pengaturan Aplikasi.',
      );
    }
  }

  Future<String> _persistPhotoLocally(
    XFile picked,
    Uint8List photoBytes,
  ) async {
    final appDir = await getApplicationDocumentsDirectory();
    final sep = Platform.pathSeparator;
    final photoDir = Directory('${appDir.path}${sep}offline_photos');
    if (!await photoDir.exists()) {
      await photoDir.create(recursive: true);
    }

    final fileNamePart = picked.path.split(RegExp(r'[/\\]')).last;
    final dotIndex = fileNamePart.lastIndexOf('.');
    final ext = dotIndex != -1 ? fileNamePart.substring(dotIndex) : '.jpg';
    final fileName = 'capture_${DateTime.now().millisecondsSinceEpoch}$ext';
    final targetPath = '${photoDir.path}$sep$fileName';

    final savedFile = await File(targetPath).writeAsBytes(photoBytes);
    return savedFile.path;
  }

  String _formatSqlDateTime(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} '
        '${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';
  }
}
