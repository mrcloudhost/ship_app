import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/api/api_client.dart';
import '../core/constants/app_constants.dart';

class ImageInputWidget extends StatefulWidget {
  final Function(String) onImageUploaded; // Callback saat sukses upload
  final String? initialUrl; // Jika edit data

  const ImageInputWidget({
    super.key,
    required this.onImageUploaded,
    this.initialUrl,
  });

  @override
  State<ImageInputWidget> createState() => _ImageInputWidgetState();
}

class _ImageInputWidgetState extends State<ImageInputWidget> {
  File? _imageFile;
  String? _uploadedUrl;
  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _uploadedUrl = widget.initialUrl;
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 50, // Kompresi biar tidak berat
    );

    if (picked == null) return;

    setState(() {
      _imageFile = File(picked.path);
      _isUploading = true;
    });

    _uploadImage(File(picked.path));
  }

  Future<void> _uploadImage(File file) async {
    try {
      String fileName = file.path.split('/').last;

      // Siapkan Form Data
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(file.path, filename: fileName),
      });

      // Panggil API langsung (Bisa dipisah ke Service, tapi disini biar ringkas)
      final dio = Provider.of<ApiClient>(context, listen: false).dio;
      final response = await dio.post("/api/upload", data: formData);

      if (response.statusCode == 200) {
        final url = response.data['photo_url']; // /uploads/123.jpg
        setState(() {
          _uploadedUrl = url;
          _isUploading = false;
        });

        // Kirim URL ke Parent Form
        widget.onImageUploaded(url);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Foto berhasil diupload!")),
        );
      }
    } catch (e) {
      print("Upload Error: $e");
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal upload foto.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Area Preview Gambar
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[200],
          ),
          child: _isUploading
              ? const Center(child: CircularProgressIndicator())
              : _imageFile != null
              ? Image.file(_imageFile!, fit: BoxFit.cover)
              : _uploadedUrl != null
              ? Image.network(
                  "${AppConstants.baseUrl}$_uploadedUrl",
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) =>
                      const Icon(Icons.broken_image),
                )
              : const Center(
                  child: Icon(Icons.camera_alt, size: 50, color: Colors.grey),
                ),
        ),

        const SizedBox(height: 12),

        // Tombol Aksi
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera),
              label: const Text("Kamera"),
            ),
            const SizedBox(width: 16),
            OutlinedButton.icon(
              onPressed: () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.image),
              label: const Text("Galeri"),
            ),
          ],
        ),
      ],
    );
  }
}
