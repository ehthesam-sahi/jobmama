import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/profile_service.dart';
import '../../core/supabase_client.dart';

class SimpleProfileScreen extends StatefulWidget {
  final bool isCandidate;
  const SimpleProfileScreen({super.key, required this.isCandidate});

  @override
  State<SimpleProfileScreen> createState() => _SimpleProfileScreenState();
}

class _SimpleProfileScreenState extends State<SimpleProfileScreen> {
  final profileService = ProfileService();
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _location = TextEditingController();
  final _about = TextEditingController();

  bool loading = true;
  bool saving = false;
  String? avatarUrl;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final userEmail = supabase.auth.currentUser?.email ?? '';
      final res = widget.isCandidate
          ? await profileService.fetchCandidateProfile()
          : await profileService.fetchEmployerProfile();

      _email.text = userEmail;

      if (res != null) {
        _name.text = widget.isCandidate
            ? (res['full_name'] ?? '')
            : (res['company_name'] ?? '');
        _location.text = (res['location'] ?? '');
        _about.text = (res['about'] ?? '');
        avatarUrl = widget.isCandidate ? res['avatar_url'] : res['logo_url'];
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load profile: $e')),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      if (widget.isCandidate) {
        await profileService.upsertCandidateProfile(
          fullName: _name.text.trim(),
          headline: '',
          location: _location.text.trim(),
          about: _about.text.trim(),
          avatarUrl: avatarUrl,
        );
      } else {
        await profileService.upsertEmployerProfile(
          companyName: _name.text.trim(),
          website: '',
          location: _location.text.trim(),
          about: _about.text.trim(),
          contactEmail: _email.text.trim(), // ✅ FIXED
          logoUrl: avatarUrl,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save: $e')),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> _pickAvatar() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked == null) return;
      final file = File(picked.path);
      final url = await profileService.uploadAvatar(
        file: file,
        path: widget.isCandidate ? 'candidate_avatars' : 'employer_logos',
      );
      if (mounted) setState(() => avatarUrl = url);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image uploaded')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _location.dispose();
    _about.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final title = widget.isCandidate ? 'Candidate Profile' : 'Employer Profile';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: avatarUrl != null && avatarUrl!.isNotEmpty
                      ? NetworkImage(avatarUrl!)
                      : null,
                  child: (avatarUrl == null || avatarUrl!.isEmpty)
                      ? Icon(widget.isCandidate ? Icons.person : Icons.business, size: 40)
                      : null,
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  icon: const Icon(Icons.upload),
                  label: const Text('Change photo'),
                  onPressed: _pickAvatar,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                labelText: widget.isCandidate ? 'Full name' : 'Company name',
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              readOnly: true,
            ),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(labelText: 'Location'),
            ),
            TextFormField(
              controller: _about,
              decoration: const InputDecoration(labelText: 'About'),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: saving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: Text(saving ? 'Saving...' : 'Save'),
              onPressed: saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}