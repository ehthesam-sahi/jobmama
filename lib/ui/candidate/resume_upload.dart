import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants.dart';
import '../../core/supabase_client.dart';

class ResumeUploadScreen extends StatefulWidget {
  const ResumeUploadScreen({super.key});

  @override
  State<ResumeUploadScreen> createState() => _ResumeUploadScreenState();
}

class _ResumeUploadScreenState extends State<ResumeUploadScreen> {
  bool uploading = false;
  String? publicUrl;

  Future<void> _pickAndUpload() async {
    setState(() {
      uploading = true;
      publicUrl = null;
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
        withReadStream: true,
      );
      if (result == null || result.files.isEmpty) {
        setState(() => uploading = false);
        return;
      }

      final file = result.files.first;
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('Not authenticated');

      final path = '$userId/${DateTime.now().millisecondsSinceEpoch}_${file.name}';

      // Upload to Supabase storage bucket
      await supabase.storage.from(AppConstants.resumesBucket).uploadBinary(
            path,
            file.bytes ?? await File(file.path!).readAsBytes(),
            fileOptions: const FileOptions(
              contentType: 'application/octet-stream',
              upsert: true,
            ),
          );

      // Get public URL (ensure bucket policy allows public read or use signed URLs)
      final url = supabase.storage.from(AppConstants.resumesBucket).getPublicUrl(path);
      setState(() => publicUrl = url);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resume uploaded successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resume upload')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.file_upload),
              label: const Text('Pick & upload resume'),
              onPressed: uploading ? null : _pickAndUpload,
            ),
            const SizedBox(height: 16),
            if (uploading) const LinearProgressIndicator(),
            if (publicUrl != null) SelectableText('Public URL: $publicUrl'),
          ],
        ),
      ),
    );
  }
}