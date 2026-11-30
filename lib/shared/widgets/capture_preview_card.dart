// lib/shared/widgets/capture_preview_card.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:nyalapulih/app/core/service/field_capture_service.dart';
import 'package:nyalapulih/app/core/theme/app_colors.dart';

class CapturePreviewCard extends StatelessWidget {
  const CapturePreviewCard({
    super.key,
    required this.captureResult,
    required this.isCapturing,
    required this.onCapturePressed,
  });

  final FieldCaptureResult? captureResult;
  final bool isCapturing;
  final VoidCallback onCapturePressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isCapturing ? null : onCapturePressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.dark,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: isCapturing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.camera_alt_rounded, size: 20),
              label: Text(
                isCapturing
                    ? 'Mengambil Foto & Lokasi GPS...'
                    : (captureResult == null
                        ? 'Ambil Foto & Lokasi'
                        : 'Ambil Ulang Foto & Lokasi'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          if (captureResult != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(captureResult!.photoPath),
                height: 190,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'GPS: ${captureResult!.latitude}, ${captureResult!.longitude}',
                    style: const TextStyle(
                      color: AppColors.dark,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: AppColors.mutedText,
                ),
                const SizedBox(width: 6),
                Text(
                  'Waktu: ${captureResult!.timestamp}',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 8),
            const Text(
              'Foto diambil langsung dari kamera beserta koordinat GPS otomatis sebagai bukti lapangan.',
              style: TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}