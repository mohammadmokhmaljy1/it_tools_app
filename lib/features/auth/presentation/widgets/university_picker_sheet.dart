import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/auth/domain/entities/auth_entities.dart';
import 'package:it_tools_app/features/auth/presentation/providers/auth_providers.dart';

final universitiesProvider = FutureProvider<List<University>>((ref) async {
  final result = await ref.read(getUniversitiesUseCaseProvider)();
  return switch (result) {
    Success<List<University>>(:final data) => data,
    Error() => const [],
  };
});

class UniversityPickerSheet extends ConsumerWidget {
  final University? selectedUniversity;

  const UniversityPickerSheet({super.key, required this.selectedUniversity});

  static Future<University?> show(
    BuildContext context, {
    University? currentSelection,
  }) async {
    return showModalBottomSheet<University?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          UniversityPickerSheet(selectedUniversity: currentSelection),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final universitiesAsync = ref.watch(universitiesProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'اختر الجهة التعليمية',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            universitiesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'تعذّر تحميل قائمة الجهات التعليمية',
                  textAlign: TextAlign.center,
                ),
              ),
              data: (universities) {
                return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.55,
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      // الخيار الأول والافتراضي: لا أنتمي لأي منها
                      RadioListTile<String?>(
                        value: null,
                        // ignore: deprecated_member_use
                        groupValue: selectedUniversity?.id,
                        activeColor: const Color(0xFF0077B6),
                        title: const Text(
                          'لا أنتمي لأي منها',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        // ignore: deprecated_member_use
                        onChanged: (_) => Navigator.pop(context, null),
                      ),
                      const Divider(height: 1),
                      for (final uni in universities)
                        RadioListTile<String?>(
                          value: uni.id,
                          // ignore: deprecated_member_use
                          groupValue: selectedUniversity?.id,
                          activeColor: const Color(0xFF0077B6),
                          title: Text(
                            uni.name,
                            style: const TextStyle(fontSize: 14),
                          ),
                          // ignore: deprecated_member_use
                          onChanged: (_) => Navigator.pop(context, uni),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
