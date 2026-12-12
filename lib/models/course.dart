import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/parsing.dart';

class Course {
  Course({
    required this.id,
    required this.code,
    required this.name,
    required this.color,
    this.createdBy = '',
    this.createdAt,
  });

  final String id;
  final String code;
  final String name;
  final Color color;
  final String createdBy;
  final DateTime? createdAt;

  factory Course.fromMap(Map<String, dynamic> map, String id) {
    return Course(
      id: id,
      code: Parsing.string(map['code'], 'COURSE'),
      name: Parsing.string(map['name'], 'Untitled course'),
      color: Color(
        Parsing.integer(
          map['color'],
          AppColors.courseColors.first.toARGB32(),
        ),
      ),
      createdBy: Parsing.string(map['createdBy']),
      createdAt: Parsing.date(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'name': name,
      'color': color.toARGB32(),
    };
  }
}
