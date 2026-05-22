import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/course.dart';

class CourseCard extends StatelessWidget {
  final Course course;

  const CourseCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    course.university,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _LanguageBadge(language: course.language),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              course.courseName,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF444444),
              ),
            ),
            if (course.field.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Text(
                  course.field,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF16A34A),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: Color(0xFF999999),
                ),
                const SizedBox(width: 3),
                Text(
                  '${course.city}, ${course.state}',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF999999)),
                ),
                const SizedBox(width: 14),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: Color(0xFF999999),
                ),
                const SizedBox(width: 3),
                Text(
                  course.intake,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF999999)),
                ),
              ],
            ),
            if (course.requirements.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                course.requirements,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF666666),
                  height: 1.45,
                ),
              ),
            ],
            if (course.pageLink.isNotEmpty) ...[
              const SizedBox(height: 10),
              InkWell(
                onTap: () => _launchUrl(course.pageLink),
                borderRadius: BorderRadius.circular(4),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.open_in_new,
                      size: 14,
                      color: Color(0xFF1A73E8),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Course Page',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF1A73E8),
                        decoration: TextDecoration.underline,
                        decorationColor: Color(0xFF1A73E8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _LanguageBadge extends StatelessWidget {
  final String language;

  const _LanguageBadge({required this.language});

  @override
  Widget build(BuildContext context) {
    final isEnglish = language.toLowerCase() == 'english';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isEnglish ? const Color(0xFFE8F0FE) : const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        language,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: isEnglish ? const Color(0xFF1A73E8) : const Color(0xFF666666),
        ),
      ),
    );
  }
}
