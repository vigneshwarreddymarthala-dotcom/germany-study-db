import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/course.dart';
import '../widgets/course_card.dart';
import 'admin_screen.dart';
import 'submit_screen.dart';

const _engineeringFields = [
  'All Fields',
  'Computer Science',
  'Software Engineering',
  'Data Science & AI',
  'Electrical Engineering',
  'Mechanical Engineering',
  'Automotive Engineering',
  'Civil Engineering',
  'Chemical Engineering',
  'Aerospace Engineering',
  'Biomedical Engineering',
  'Industrial Engineering',
  'Robotics & Automation',
  'Environmental Engineering',
  'Information Technology',
  'Electronics & Communication',
  'Other',
];

const _germanStates = [
  'All States',
  'Baden-Württemberg',
  'Bayern',
  'Berlin',
  'Brandenburg',
  'Bremen',
  'Hamburg',
  'Hessen',
  'Mecklenburg-Vorpommern',
  'Niedersachsen',
  'Nordrhein-Westfalen',
  'Rheinland-Pfalz',
  'Saarland',
  'Sachsen',
  'Sachsen-Anhalt',
  'Schleswig-Holstein',
  'Thüringen',
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supabase = Supabase.instance.client;

  List<Course> _courses = [];
  bool _loading = true;
  String? _error;

  String _selectedState = 'All States';
  String _selectedLanguage = 'All';
  String _selectedIntake = 'All';
  String _selectedField = 'All Fields';

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _supabase
          .from('courses')
          .select()
          .order('created_at', ascending: false);

      setState(() {
        _courses = (data as List).map((e) => Course.fromJson(e)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<Course> get _filtered {
    return _courses.where((c) {
      if (_selectedState != 'All States' && c.state != _selectedState) {
        return false;
      }
      if (_selectedLanguage != 'All' &&
          c.language.toLowerCase() != _selectedLanguage.toLowerCase()) {
        return false;
      }
      if (_selectedIntake != 'All' &&
          c.intake.toLowerCase() != _selectedIntake.toLowerCase()) {
        return false;
      }
      if (_selectedField != 'All Fields' && c.field != _selectedField) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> _openSubmit() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SubmitScreen()),
    );
    _loadCourses();
  }

  void _openAdmin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: GestureDetector(
          onLongPress: kIsWeb ? null : _openAdmin,
          child: const Text('GermanyStudyDB'),
        ),
        actions: [
          if (kIsWeb)
            TextButton(
              onPressed: _openAdmin,
              child: const Text(
                'Admin',
                style: TextStyle(
                  color: Color(0xFF888888),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(58),
          child: _FilterBar(
            selectedState: _selectedState,
            selectedLanguage: _selectedLanguage,
            selectedIntake: _selectedIntake,
            selectedField: _selectedField,
            onStateChanged: (v) => setState(() => _selectedState = v),
            onLanguageChanged: (v) => setState(() => _selectedLanguage = v),
            onIntakeChanged: (v) => setState(() => _selectedIntake = v),
            onFieldChanged: (v) => setState(() => _selectedField = v),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Color(0xFFCCCCCC),
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Failed to load courses',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: _loadCourses,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                      child: Text(
                        '${filtered.length} course${filtered.length == 1 ? '' : 's'} found',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF999999),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 40,
                                    color: Color(0xFFCCCCCC),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'No courses match your filters',
                                    style: TextStyle(
                                      color: Color(0xFF999999),
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : isWide
                              ? _wideGrid(filtered)
                              : _narrowList(filtered),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openSubmit,
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
        elevation: 2,
        tooltip: 'Submit a course',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _narrowList(List<Course> courses) {
    return RefreshIndicator(
      onRefresh: _loadCourses,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 4, bottom: 100),
        itemCount: courses.length,
        itemBuilder: (_, i) => CourseCard(course: courses[i]),
      ),
    );
  }

  Widget _wideGrid(List<Course> courses) {
    return RefreshIndicator(
      onRefresh: _loadCourses,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 500,
          mainAxisExtent: 220,
          crossAxisSpacing: 0,
          mainAxisSpacing: 0,
        ),
        itemCount: courses.length,
        itemBuilder: (_, i) => CourseCard(course: courses[i]),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final String selectedState;
  final String selectedLanguage;
  final String selectedIntake;
  final String selectedField;
  final ValueChanged<String> onStateChanged;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<String> onIntakeChanged;
  final ValueChanged<String> onFieldChanged;

  const _FilterBar({
    required this.selectedState,
    required this.selectedLanguage,
    required this.selectedIntake,
    required this.selectedField,
    required this.onStateChanged,
    required this.onLanguageChanged,
    required this.onIntakeChanged,
    required this.onFieldChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0))),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _FilterChip(
            value: selectedField,
            items: _engineeringFields,
            onChanged: onFieldChanged,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            value: selectedState,
            items: _germanStates,
            onChanged: onStateChanged,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            value: selectedLanguage,
            items: const ['All', 'English', 'German'],
            onChanged: onLanguageChanged,
          ),
          const SizedBox(width: 8),
          _FilterChip(
            value: selectedIntake,
            items: const ['All', 'Winter', 'Summer'],
            onChanged: onIntakeChanged,
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const _FilterChip({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF333333),
            fontWeight: FontWeight.w500,
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 16,
            color: Color(0xFF888888),
          ),
          items: items
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
