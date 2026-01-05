import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_client.dart';

class ProfileService {
  // Fetch candidate profile from 'profiles' table
  Future<Map<String, dynamic>?> fetchCandidateProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) throw 'Not authenticated';
    final res = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    return res;
  }

  // Save or update candidate profile
  Future<void> upsertCandidateProfile({
    required String fullName,
    required String headline,
    required String location,
    required String about,
    String? avatarUrl,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw 'Not authenticated';
    await supabase.from('profiles').upsert({
      'id': user.id,
      'full_name': fullName,
      'headline': headline,
      'location': location,
      'about': about,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // Fetch employer profile from 'employers' table
  Future<Map<String, dynamic>?> fetchEmployerProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) throw 'Not authenticated';
    final res = await supabase
        .from('employers')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    return res;
  }

  // Save or update employer profile
  Future<void> upsertEmployerProfile({
    required String companyName,
    required String website,
    required String location,
    required String about,
    required String contactEmail, // ✅ required to avoid null error
    String? logoUrl,
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw 'Not authenticated';
    await supabase.from('employers').upsert({
      'id': user.id,
      'company_name': companyName,
      'contact_email': contactEmail, // ✅ must be included
      'website': website,
      'location': location,
      'about': about,
      if (logoUrl != null) 'logo_url': logoUrl,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // Upload avatar or logo to Supabase Storage
  Future<String> uploadAvatar({
    required File file,
    required String path,
    String bucket = 'resumes', // reuse or change to 'candidate_avatars' / 'employer_logos'
  }) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw 'Not authenticated';
    final objectPath = '$path/${user.id}-${DateTime.now().millisecondsSinceEpoch}${_ext(file.path)}';
    await supabase.storage.from(bucket).upload(objectPath, file);
    final publicUrl = supabase.storage.from(bucket).getPublicUrl(objectPath);
    return publicUrl;
  }

  // Helper to extract file extension
  String _ext(String p) {
    final idx = p.lastIndexOf('.');
    return idx == -1 ? '' : p.substring(idx);
  }
}