import 'package:flutter/material.dart';
import 'package:cse_pathfinder/core/localization/app_localizations.dart';
import 'package:cse_pathfinder/core/theme/app_colors.dart';
import 'package:cse_pathfinder/data/models/user_account.dart';

/// Displays compact explicit role tag(s) (`Student`, `Teacher`, `Admin`)
/// immediately after a user's Name on profile cards and sheets.
class UserRoleBadge extends StatelessWidget {
  final UserRole role;
  final List<UserRole>? authorizedRoles;
  final double fontSize;

  const UserRoleBadge({
    super.key,
    required this.role,
    this.authorizedRoles,
    this.fontSize = 10,
  });

  static Color colorFor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return AppColors.accentAmber;
      case UserRole.teacher:
        return AppColors.accentCyan;
      case UserRole.student:
        return AppColors.primaryLight;
    }
  }

  static String labelFor(UserRole role, bool isBangla) {
    switch (role) {
      case UserRole.admin:
        return isBangla ? 'অ্যাডমিন' : 'Admin';
      case UserRole.teacher:
        return isBangla ? 'শিক্ষক' : 'Teacher';
      case UserRole.student:
        return isBangla ? 'শিক্ষার্থী' : 'Student';
    }
  }

  static IconData iconFor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Icons.admin_panel_settings_outlined;
      case UserRole.teacher:
        return Icons.school_outlined;
      case UserRole.student:
        return Icons.person_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBangla = context.isBangla;
    final roles = <UserRole>[
      role,
      ...?authorizedRoles?.where((r) => r != role),
    ];

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: roles.map((r) {
        final color = colorFor(r);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withOpacity(0.45), width: 0.8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(iconFor(r), size: fontSize + 1, color: color),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  labelFor(r, isBangla),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
