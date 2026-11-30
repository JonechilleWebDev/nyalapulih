import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'dart:typed_data';

import '../../../../app/core/theme/app_colors.dart';
import '../controllers/records_controller.dart';

class RecordsView extends GetView<RecordsController> {
  const RecordsView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.bgMain,
        appBar: AppBar(
          title: const Text('Lokasi & Laporan'),
          bottom: const TabBar(
            labelColor: AppColors.accent,
            unselectedLabelColor: AppColors.mutedText,
            indicatorColor: AppColors.accent,
            tabs: [
              Tab(text: 'Lokasi'),
              Tab(text: 'Laporan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _LocationList(controller: controller),
            _ReportList(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _LocationList extends StatelessWidget {
  const _LocationList({required this.controller});
  final RecordsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingLocations.value) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        );
      }
      return RefreshIndicator(
        color: AppColors.accent,
        onRefresh: controller.loadLocations,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () => _editLocation(context, controller),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Tambah lokasi'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.bgMain,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (controller.locations.isEmpty)
              const _EmptyRecords(text: 'Belum ada lokasi penanaman.')
            else
              ...controller.locations.map((location) {
                final id =
                    int.tryParse(
                      (location['id_p_location'] ?? '').toString(),
                    ) ??
                    0;
                return Card(
                  color: AppColors.cardSurface,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: ListTile(
                    title: Text(
                      (location['name'] ?? 'Lokasi').toString(),
                      style: const TextStyle(
                        color: AppColors.dark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'ID #$id • ${location['region'] ?? '-'}\n${location['description'] ?? ''}',
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'edit') {
                          _editLocation(context, controller, location);
                        } else if (action == 'delete' && id > 0) {
                          _confirmDelete(
                            context,
                            title: 'Hapus lokasi?',
                            message: 'Lokasi yang masih digunakan grup tidak dapat dihapus.',
                            onConfirm: () => controller.deleteLocation(id),
                          );
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'edit', child: Text('Ubah')),
                        PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      );
    });
  }
}

class _ReportList extends StatelessWidget {
  const _ReportList({required this.controller});
  final RecordsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingReports.value) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        );
      }
      return RefreshIndicator(
        color: AppColors.accent,
        onRefresh: controller.loadReports,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () => _createReport(context, controller),
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('Unggah PDF'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.bgMain,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (controller.reports.isEmpty)
              const _EmptyRecords(text: 'Belum ada laporan.')
            else
              ...controller.reports.map((report) {
                final id =
                    int.tryParse((report['id_report'] ?? '').toString()) ?? 0;
                return Card(
                  color: AppColors.cardSurface,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.picture_as_pdf_outlined,
                      color: AppColors.accent,
                    ),
                    title: Text(
                      (report['report_title'] ?? 'Laporan').toString(),
                      style: const TextStyle(
                        color: AppColors.dark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${report['location_name'] ?? 'Lokasi'} • ${report['total_trees'] ?? 0} pohon • Survival ${report['survival_rate'] ?? 0}%',
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'edit') {
                          _editReport(context, controller, report);
                        } else if (action == 'delete' && id > 0) {
                          _confirmDelete(
                            context,
                            title: 'Hapus laporan?',
                            message: 'File PDF dan data laporan akan dihapus.',
                            onConfirm: () => controller.deleteReport(id),
                          );
                        } else if (action == 'download' && id > 0) {
                          controller.downloadReport(id);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'download',
                          child: Text('Unduh PDF'),
                        ),
                        PopupMenuItem(value: 'edit', child: Text('Ubah judul')),
                        PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      );
    });
  }
}

class _EmptyRecords extends StatelessWidget {
  const _EmptyRecords({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(color: AppColors.dark),
    ),
  );
}

Future<void> _editLocation(
  BuildContext context,
  RecordsController controller, [
  Map<String, dynamic>? location,
]) async {
  final fields = <String, TextEditingController>{
    'name': TextEditingController(text: (location?['name'] ?? '').toString()),
    'region': TextEditingController(
      text: (location?['region'] ?? '').toString(),
    ),
    'description': TextEditingController(
      text: (location?['description'] ?? '').toString(),
    ),
    'center_lat': TextEditingController(
      text: (location?['center_lat'] ?? '').toString(),
    ),
    'center_lng': TextEditingController(
      text: (location?['center_lng'] ?? '').toString(),
    ),
  };
  try {
    final payload = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.bgMain,
        title: Text(location == null ? 'Tambah Lokasi' : 'Ubah Lokasi'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: fields.entries
                .map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: entry.value,
                      maxLines: entry.key == 'description' ? 3 : 1,
                      style: const TextStyle(color: AppColors.dark),
                      decoration: InputDecoration(
                        labelText: switch (entry.key) {
                          'name' => 'Nama lokasi',
                          'region' => 'Wilayah',
                          'description' => 'Deskripsi',
                          'center_lat' => 'Latitude',
                          _ => 'Longitude',
                        },
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final name = fields['name']!.text.trim();
              final latitude = double.tryParse(
                fields['center_lat']!.text.trim(),
              );
              final longitude = double.tryParse(
                fields['center_lng']!.text.trim(),
              );
              if (name.isEmpty ||
                  latitude == null ||
                  longitude == null ||
                  latitude < -90 ||
                  latitude > 90 ||
                  longitude < -180 ||
                  longitude > 180) {
                Get.snackbar('Validasi', 'Isi nama dan koordinat yang valid.');
                return;
              }
              Navigator.pop(dialogContext, {
                if (location != null)
                  'id_p_location': location['id_p_location'],
                'name': name,
                'region': fields['region']!.text.trim(),
                'description': fields['description']!.text.trim(),
                'center_lat': latitude,
                'center_lng': longitude,
              });
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.bgMain,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (payload != null) {
      await controller.saveLocation(payload);
    }
  } finally {
    for (final field in fields.values) {
      field.dispose();
    }
  }
}

Future<void> _createReport(
  BuildContext context,
  RecordsController controller,
) async {
  final locationId = TextEditingController();
  final title = TextEditingController();
  PlatformFile? selectedFile;
  Uint8List? selectedBytes;
  try {
    final result =
        await showDialog<
          ({int locationId, String title, PlatformFile file, Uint8List bytes})
        >(
          context: context,
          builder: (dialogContext) => StatefulBuilder(
            builder: (context, setState) => AlertDialog(
              backgroundColor: AppColors.bgMain,
              title: const Text('Unggah Laporan PDF'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: locationId,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'ID lokasi',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: title,
                    decoration: const InputDecoration(
                      labelText: 'Judul laporan',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final selection = await FilePicker.pickFile(
                        type: FileType.custom,
                        allowedExtensions: const ['pdf'],
                      );
                      if (selection != null) {
                        final bytes = await selection.readAsBytes();
                        setState(() {
                          selectedFile = selection;
                          selectedBytes = bytes;
                        });
                      }
                    },
                    icon: const Icon(Icons.attach_file_rounded),
                    label: Text(selectedFile?.name ?? 'Pilih file PDF'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () {
                    final id = int.tryParse(locationId.text.trim());
                    if (id == null ||
                        id <= 0 ||
                        title.text.trim().isEmpty ||
                        selectedBytes == null ||
                        selectedBytes!.isEmpty) {
                      Get.snackbar(
                        'Validasi',
                        'Isi ID lokasi, judul, dan pilih file PDF.',
                      );
                      return;
                    }
                    Navigator.pop(dialogContext, (
                      locationId: id,
                      title: title.text.trim(),
                      file: selectedFile!,
                      bytes: selectedBytes!,
                    ));
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.bgMain,
                  ),
                  child: const Text('Unggah'),
                ),
              ],
            ),
          ),
        );
    if (result != null) {
      await controller.createReport(
        locationId: result.locationId,
        title: result.title,
        pdfBytes: result.bytes,
        fileName: result.file.name,
      );
    }
  } finally {
    locationId.dispose();
    title.dispose();
  }
}

Future<void> _editReport(
  BuildContext context,
  RecordsController controller,
  Map<String, dynamic> report,
) async {
  final title = TextEditingController(
    text: (report['report_title'] ?? '').toString(),
  );
  try {
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.bgMain,
        title: const Text('Ubah Judul Laporan'),
        content: TextField(
          controller: title,
          decoration: const InputDecoration(
            labelText: 'Judul laporan',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (title.text.trim().isEmpty) {
                Get.snackbar('Validasi', 'Judul laporan tidak boleh kosong.');
                return;
              }
              Navigator.pop(dialogContext, title.text.trim());
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.bgMain,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (value != null) {
      await controller.updateReport({
        'id_report': report['id_report'],
        'report_title': value,
      });
    }
  } finally {
    title.dispose();
  }
}

Future<void> _confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
  required Future<void> Function() onConfirm,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.bgMain,
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.bgMain,
          ),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await onConfirm();
  }
}
