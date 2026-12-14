import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_tools_app/core/theme/theme_extension.dart';
import 'package:it_tools_app/features/about/data/fake_store_info_provider.dart';

class LegalPage extends ConsumerWidget {
  final String slug;

  const LegalPage({super.key, required this.slug})
    : assert(slug == 'terms' || slug == 'privacy');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final title = slug == 'privacy' ? 'سياسة الخصوصية' : 'الشروط والأحكام';
    final markdownAsync = ref.watch(legalPageMarkdownProvider(slug));

    return Scaffold(
      backgroundColor: colors.bgPage,
      appBar: AppBar(
        backgroundColor: colors.bgPage,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          title,
          style: TextStyle(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.bgSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.borderDefault),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    color: colors.textPrimary,
                    size: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: markdownAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Center(child: Text('تعذّر تحميل الصفحة')),
            data: (data) => Markdown(
              data: data,
              padding: const EdgeInsets.all(16),
              styleSheet: MarkdownStyleSheet(
                h1: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
                p: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: colors.textSecondary,
                ),
                listBullet: TextStyle(fontSize: 14, color: colors.brandBlue),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
