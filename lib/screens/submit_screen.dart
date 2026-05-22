import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _engineeringFields = [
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

class SubmitScreen extends StatefulWidget {
  const SubmitScreen({super.key});

  @override
  State<SubmitScreen> createState() => _SubmitScreenState();
}

class _SubmitScreenState extends State<SubmitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;

  final _cityCtrl = TextEditingController();
  final _universityCtrl = TextEditingController();
  final _courseNameCtrl = TextEditingController();
  final _requirementsCtrl = TextEditingController();
  final _pageLinkCtrl = TextEditingController();

  String _state = 'Bayern';
  String _field = 'Computer Science';
  String _language = 'English';
  String _intake = 'Winter';
  bool _submitting = false;

  @override
  void dispose() {
    _cityCtrl.dispose();
    _universityCtrl.dispose();
    _courseNameCtrl.dispose();
    _requirementsCtrl.dispose();
    _pageLinkCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    try {
      await _supabase.from('courses').insert({
        'state': _state,
        'city': _cityCtrl.text.trim(),
        'university': _universityCtrl.text.trim(),
        'course_name': _courseNameCtrl.text.trim(),
        'field': _field,
        'language': _language,
        'requirements': _requirementsCtrl.text.trim(),
        'intake': _intake,
        'page_link': _pageLinkCtrl.text.trim(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Course submitted!'),
            ],
          ),
          backgroundColor: const Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Submit Course'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                const SizedBox(height: 8),
                _Label('State'),
                DropdownButtonFormField<String>(
                  initialValue: _state,
                  decoration: const InputDecoration(),
                  items: _germanStates
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) _state = v;
                  },
                ),
                const SizedBox(height: 16),
                _Label('City'),
                TextFormField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(hintText: 'e.g. Munich'),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                _Label('University'),
                TextFormField(
                  controller: _universityCtrl,
                  decoration:
                      const InputDecoration(hintText: 'e.g. TU Munich'),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                _Label('Course Name'),
                TextFormField(
                  controller: _courseNameCtrl,
                  decoration: const InputDecoration(
                      hintText: 'e.g. Computer Science M.Sc.'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                _Label('Engineering Field'),
                DropdownButtonFormField<String>(
                  initialValue: _field,
                  decoration: const InputDecoration(),
                  items: _engineeringFields
                      .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) _field = v;
                  },
                ),
                const SizedBox(height: 16),
                _Label('Language'),
                _Toggle(
                  options: const ['English', 'German'],
                  selected: _language,
                  onChanged: (v) => setState(() => _language = v),
                ),
                const SizedBox(height: 16),
                _Label('Intake'),
                _Toggle(
                  options: const ['Winter', 'Summer'],
                  selected: _intake,
                  onChanged: (v) => setState(() => _intake = v),
                ),
                const SizedBox(height: 16),
                _Label('Requirements'),
                TextFormField(
                  controller: _requirementsCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText:
                        "e.g. Bachelor's in CS, IELTS 6.5 or equivalent, min. GPA 2.5",
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                _Label('Course Page Link'),
                TextFormField(
                  controller: _pageLinkCtrl,
                  decoration:
                      const InputDecoration(hintText: 'https://...'),
                  keyboardType: TextInputType.url,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Submit Course'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF444444),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onChanged;

  const _Toggle({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: options.map((opt) {
        final isSelected = opt == selected;
        final isLast = opt == options.last;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(opt),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: EdgeInsets.only(right: isLast ? 0 : 8),
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF1A1A1A)
                    : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF1A1A1A)
                      : const Color(0xFFE5E5E5),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                opt,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFF666666),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
