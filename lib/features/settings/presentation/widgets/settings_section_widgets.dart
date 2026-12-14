import 'package:flutter/material.dart';
import 'package:it_tools_app/core/theme/theme_extension.dart';

class SettingsSectionTitle extends StatelessWidget {
  final String title;

  const SettingsSectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Text(
      title,
      textAlign: TextAlign.right,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: colors.textTertiary,
      ),
    );
  }
}

class SettingsCardContainer extends StatelessWidget {
  final List<Widget> children;

  const SettingsCardContainer({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(children: children),
    );
  }
}

class SettingsSwitchRow extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingsSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: colors.textOnBrand,
            activeTrackColor: colors.brandBlue,
            inactiveThumbColor: colors.bgSurface,
            inactiveTrackColor: colors.actionDisabled,
          ),
          const Spacer(),
          Text(
            title,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsNavigationRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isDanger;

  const SettingsNavigationRow({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = isDanger ? colors.statusDanger : colors.textPrimary;
    final iconBg = isDanger ? colors.statusDangerBg : colors.statusInfoBg;
    final iconFg = isDanger ? colors.statusDanger : colors.brandBlue;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 14,
              color: colors.textTertiary,
            ),
            const Spacer(),
            Text(
              title,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: iconFg),
            ),
          ],
        ),
      ),
    );
  }
}

/// حوار حذف الحساب الإلزامي لـ App Store: لا يتفعّل الزر إلا بعد كتابة كلمة «حذف»
Future<bool> showDeleteAccountConfirmationDialog(BuildContext context) async {
  final colors = context.colors;
  final controller = TextEditingController();

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final isConfirmedWord = controller.text.trim() == 'حذف';

          return AlertDialog(
            backgroundColor: colors.bgSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: Text(
              'حذف الحساب',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: colors.statusDanger,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'لا يمكن التراجع عن حذف الحساب. للتأكيد اكتب كلمة «حذف» أدناه:',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: colors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  textAlign: TextAlign.right,
                  onChanged: (_) => setDialogState(() {}),
                  decoration: InputDecoration(
                    hintText: 'حذف',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(
                  'إلغاء',
                  style: TextStyle(color: colors.textTertiary),
                ),
              ),
              ElevatedButton(
                onPressed: isConfirmedWord
                    ? () => Navigator.pop(dialogContext, true)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.statusDanger,
                  foregroundColor: colors.textOnBrand,
                  elevation: 0,
                ),
                child: const Text('تأكيد الحذف'),
              ),
            ],
          );
        },
      );
    },
  );

  controller.dispose();
  return result == true;
}
