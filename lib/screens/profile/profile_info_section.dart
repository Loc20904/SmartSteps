import 'package:flutter/material.dart';

import 'package:smartsteps/theme/duo_theme.dart';
import 'package:smartsteps/widgets/duo_components.dart';

class ProfileInfoSection extends StatelessWidget {
  const ProfileInfoSection({
    super.key,
    required this.title,
    required this.icon,
    required this.rows,
  });

  final String title;
  final IconData icon;
  final List<ProfileInfoRowData> rows;

  @override
  Widget build(BuildContext context) {
    return DuoCard(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 8),
      borderColor: DuoColors.border.withValues(alpha: 0.72),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: DuoColors.darkYellow, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final row in rows) _BasicInfoRow(data: row),
        ],
      ),
    );
  }
}

class _BasicInfoRow extends StatelessWidget {
  const _BasicInfoRow({required this.data});

  final ProfileInfoRowData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 42),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF3E7BA), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              data.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: DuoColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              data.value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: DuoColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w900,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileInfoRowData {
  const ProfileInfoRowData(this.label, this.value);

  final String label;
  final String value;
}
