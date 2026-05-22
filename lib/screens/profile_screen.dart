import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/donotdo_post.dart';
import '../models/profile.dart';
import '../widgets/donotdo_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _supabase = Supabase.instance.client;

  Profile? _profile;
  List<DoNotDoPost> _posts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final userId = _supabase.auth.currentUser!.id;
    try {
      final profileData =
          await _supabase.from('profiles').select().eq('id', userId).single();
      final postsData = await _supabase
          .from('donotdo_posts')
          .select('*, profiles(university)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      setState(() {
        _profile = Profile.fromJson(profileData);
        _posts = (postsData as List).map((e) => DoNotDoPost.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _deletePost(String id) async {
    try {
      await _supabase.from('donotdo_posts').delete().eq('id', id);
      setState(() => _posts.removeWhere((p) => p.id == id));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _logout() async {
    await _supabase.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          TextButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout, size: 16),
            label: const Text('Sign out'),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF888888),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : ListView(
              padding: const EdgeInsets.only(bottom: 60),
              children: [
                if (_profile != null) _buildProfileCard(),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    'My Posts',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                if (_posts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        "You haven't posted yet.",
                        style:
                            TextStyle(fontSize: 14, color: Color(0xFF999999)),
                      ),
                    ),
                  )
                else
                  ..._posts.map(
                    (p) => DoNotDoCard(
                      post: p,
                      showDelete: true,
                      onDelete: () => _deletePost(p.id),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildProfileCard() {
    final p = _profile!;
    final initials = p.university.isNotEmpty
        ? p.university.trim().split(' ').map((w) => w[0]).take(2).join()
        : '??';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(26),
            ),
            alignment: Alignment.center,
            child: Text(
              initials.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.university,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  p.course,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    _chip(p.language),
                    const SizedBox(width: 6),
                    _chip('${p.intake} intake'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Color(0xFF666666)),
        ),
      );
}
