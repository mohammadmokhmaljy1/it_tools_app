import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/reviews/presentation/widgets/rating_stars.dart';

class ProductRatingItem {
  final String variantId;
  final String name;
  final String assetPath;
  int rating;
  bool isSaved;
  bool isSaving;

  ProductRatingItem({
    this.variantId = '',
    required this.name,
    required this.assetPath,
    this.rating = 0,
    bool? isSaved,
    this.isSaving = false,
  }) : isSaved = isSaved ?? (rating > 0);
}

class RateProductsPage extends ConsumerStatefulWidget {
  final String? orderId;
  final List<ProductRatingItem> products;

  const RateProductsPage({super.key, this.orderId, required this.products});

  @override
  ConsumerState<RateProductsPage> createState() => _RateProductsPageState();
}

class _RateProductsPageState extends ConsumerState<RateProductsPage> {
  late final List<ProductRatingItem> _items;

  @override
  void initState() {
    super.initState();
    _items = widget.products
        .map(
          (product) => ProductRatingItem(
            variantId: product.variantId,
            name: product.name,
            assetPath: product.assetPath,
            rating: product.rating,
            isSaved: product.rating > 0,
          ),
        )
        .toList();
  }

  String _extractErrorCode(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final code = data['code'] ?? data['error']?['code'];
        if (code != null) return code.toString();
      }
    }
    return error.toString();
  }

  Future<void> _onSelectStar(int index, int newRating) async {
    final item = _items[index];
    final previousRating = item.rating;
    final previousSaved = item.isSaved;

    setState(() {
      item.rating = newRating;
      item.isSaving = true;
      item.isSaved = false;
    });

    final orderId = widget.orderId;
    if (orderId == null || orderId.isEmpty || item.variantId.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      if (!mounted) return;
      setState(() {
        item.isSaving = false;
        item.isSaved = true;
      });
      return;
    }

    try {
      await ref.read(ordersRepositoryProvider).rateOrderItems(orderId, {
        item.variantId: newRating,
      });

      if (!mounted) return;
      ref.invalidate(ordersRepositoryProvider);

      setState(() {
        item.isSaving = false;
        item.isSaved = true;
      });
    } catch (error) {
      if (!mounted) return;
      final code = _extractErrorCode(error);

      setState(() {
        item.rating = previousRating;
        item.isSaving = false;
        item.isSaved = previousSaved;
      });

      final message = code.contains('RATING_NOT_ALLOWED')
          ? 'التقييم متاح بعد استلام الطلب'
          : 'تعذّر حفظ التقييم، حاول مرة أخرى';

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message, textAlign: TextAlign.center),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFFD32F2F),
          ),
        );
    }
  }

  void _closePage() {
    if (context.canPop()) {
      context.pop();
    } else {
      Navigator.maybePop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4FBFF),
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'قيّم مشترياتك',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: InkWell(
                onTap: _closePage,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD0E1ED)),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: Color(0xFF1E293B),
                    size: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBAE6FD)),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'التقييم متاح بعد استلام الطلب. اضغط على النجوم للحفظ الفوري، ويمكنك تعديل تقييمك في أي وقت.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF1E3A8A),
                          height: 1.4,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                    SizedBox(width: 10),
                    Icon(Icons.star_border, color: Color(0xFF0578B7), size: 22),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (_items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'لا توجد منتجات لتقييمها.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                  ),
                )
              else
                ...List.generate(_items.length, (index) {
                  final item = _items[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14.0),
                    child: _buildRatingCard(index, item),
                  );
                }),

              const SizedBox(height: 10),

              // زر «تم» للعودة إلى تفاصيل الطلب
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _closePage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0578B7),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'تم',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRatingCard(int index, ProductRatingItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2EEF5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // مؤشر الحفظ الفوري وعلامة ✓ صغيرة خضراء
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: item.isSaving
                    ? const SizedBox(
                        key: ValueKey('saving'),
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : (item.isSaved
                          ? Container(
                              key: const ValueKey('saved'),
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Color(0xFFE8F5E9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                size: 14,
                                color: Color(0xFF2E7D32),
                              ),
                            )
                          : const SizedBox(key: ValueKey('idle'), width: 22)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.isSaved
                          ? 'تم حفظ تقييمك (${item.rating}/5) · قابل للتعديل'
                          : 'اضغط على النجوم للتقييم',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: item.isSaved
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFF64748B),
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4FBFF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2EEF5)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image(
                    image:
                        item.assetPath.startsWith('http://') ||
                            item.assetPath.startsWith('https://')
                        ? NetworkImage(item.assetPath) as ImageProvider
                        : AssetImage(item.assetPath),
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                        size: 24,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          RatingStars(
            rating: item.rating,
            onRatingChanged: item.isSaving
                ? null
                : (star) => _onSelectStar(index, star),
          ),
        ],
      ),
    );
  }
}
