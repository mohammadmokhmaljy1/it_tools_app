import 'package:flutter_riverpod/flutter_riverpod.dart';

class StoreInfo {
  final String name;
  final String description;
  final String address;
  final String weekdayHours;
  final String fridayHours;
  final String phone;
  final String whatsapp;
  final String email;
  final String mapUrl;

  const StoreInfo({
    required this.name,
    required this.description,
    required this.address,
    required this.weekdayHours,
    required this.fridayHours,
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.mapUrl,
  });
}

/// قيم ثابتة مؤقتة (Fake) تُستبدل في المهمة 60 ببيانات GET /app/config
final storeInfoProvider = Provider<StoreInfo>((ref) {
  return const StoreInfo(
    name: 'المحيط',
    description: 'متجر متخصص بملحقات الحاسوب والطرفيات الميكانيكية ومستلزمات طلاب المعلوماتية في حلب.',
    address: 'حلب - الجميلية، قرب ساحة سعد الله',
    weekdayHours: '10:00 ص - 9:00 م',
    fridayHours: 'مغلق',
    phone: '+963 969 146 843',
    whatsapp: '+963969146843',
    email: 'support@almuheet.app',
    mapUrl: 'https://google.com',
  );
});

/// محتوى Markdown مؤقت يُستبدل في المهمة 60 باستجابة GET /pages/:slug
final legalPageMarkdownProvider = FutureProvider.family<String, String>((
  ref,
  slug,
) async {
  await Future<void>.delayed(const Duration(milliseconds: 100));
  if (slug == 'privacy') {
    return '''
# سياسة الخصوصية

نحترم خصوصيتك في متجر **المحيط** ونجمع فقط البيانات اللازمة لتنفيذ طلباتك:

- الاسم ورقم الهاتف وعنوان التوصيل داخل المحافظة المختارة.
- البريد الإلكتروني لتأكيد الحساب واستعادة كلمة المرور.
- لا نبيع بياناتك أو نشاركها مع أي جهة إعلانية خارجية.

يمكنك طلب حذف حسابك نهائياً في أي وقت من شاشة **الإعدادات ← حذف الحساب**.
''';
  }

  return '''
# الشروط والأحكام

باستخدامك لتطبيق **المحيط** فإنك توافق على الشروط التالية:

- تُحسب رسوم التوصيل حسب المحافظة المختارة عند إتمام الطلب.
- الاستلام من المتجر في **الجميلية، حلب** مجاني دائماً خلال أوقات الدوام.
- يمكنك إلغاء الطلب مباشرة طالما حالته **جديد**، أو إرسال طلب إلغاء للإدارة بعد تأكيده.
''';
});
