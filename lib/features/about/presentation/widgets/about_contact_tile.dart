import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/theme_extension.dart';

class AboutContactTile extends StatelessWidget {
  final IconData trailingIcon;
  final String title;
  final VoidCallback onTap;
  final bool isLtrText;

  const AboutContactTile({
    super.key,
    required this.trailingIcon,
    required this.title,
    required this.onTap,
    this.isLtrText = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 14,
              color: colors.textTertiary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.right,
                textDirection: isLtrText
                    ? TextDirection.ltr
                    : TextDirection.rtl,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colors.statusInfoBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(trailingIcon, color: colors.brandBlue, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
