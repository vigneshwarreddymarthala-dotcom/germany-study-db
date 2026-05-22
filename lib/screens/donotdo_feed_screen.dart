import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/donotdo_post.dart';
import '../widgets/donotdo_card.dart';
import 'create_post_screen.dart';
import 'profile_screen.dart';

class DoNotDoFeedScreen extends StatefulWidget {
  const DoNotDoFeedScreen({super.key});

  @override
  State<DoNotDoFeedScreen> createState() => _DoNotDoFeedScreenState();
}

class _DoNotDoFeedScreenState extends State<DoNotDoFeedScreen> {
  final _supabase = Supabase.instance.client;
  List<DoNotDoPost> _posts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await _supabase
          .from('donotdo_posts')
          .select('*, profiles(university)')
          .order('created_at', ascending: false);

      setState(() {
        _posts = (data as List).map((e) => DoNotDoPost.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _openCreate() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CreatePostScreen()),
    );
    if (created == true) _load();
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🚫', style: TextStyle(fontSize: 18)),
            SizedBox(width: 6),
            Text('DoNotDo'),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _openCreate,
            icon: const Icon(Icons.add),
            tooltip: 'New post',
          ),
          IconButton(
            onPressed: _openProfile,
            icon: const Icon(Icons.person_outline),
            tooltip: 'My profile',
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : RefreshIndicator(
              onRefresh: _load,
              child: _posts.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 120),
                        Center(
                          child: Column(
                            children: [
                              Text('🚫',
                                  style: TextStyle(fontSize: 48)),
                              SizedBox(height: 12),
                              Text(
                                'No posts yet.',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Be the first to share a fine!',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF999999),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding:
                          const EdgeInsets.only(top: 8, bottom: 100),
                      itemCount: _posts.length,
                      itemBuilder: (_, i) =>
                          DoNotDoCard(post: _posts[i]),
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreate,
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
        elevation: 2,
        tooltip: 'New post',
        child: const Icon(Icons.add),
      ),
    );
  }
}
