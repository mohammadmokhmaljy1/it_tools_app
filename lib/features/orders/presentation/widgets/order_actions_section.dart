import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/onboarding/presentation/providers/app_config_provider.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';
import 'package:it_tools_app/features/orders/presentation/pages/my_orders_page.dart';
import 'package:it_tools_app/features/orders/presentation/widgets/cancel_order_sheet.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderActionsSection extends ConsumerStatefulWidget {
  final Order order;
  final VoidCallback? onRate;
  final ValueChanged<Order>? onOrderUpdated;

  const OrderActionsSection({
    super.key,
    required this.order,
    this.onRate,
    this.onOrderUpdated,
  });

  @override
  ConsumerState<OrderActionsSection> createState() =>
      _OrderActionsSectionState();
}

class _OrderActionsSectionState extends ConsumerState<OrderActionsSection> {
  bool _isBusy = false;

  bool get _canReorder =>
      widget.order.status == OrderStatus.completed ||
      widget.order.status == OrderStatus.cancelled;

  Future<void> _contactStore() async {
    final config = ref.read(appConfigProvider).asData?.value;
    final rawPhone = (config?.storePhone ?? '+963900000000').trim();
    final digitsOnly = rawPhone.replaceAll(RegExp(r'[^\d]'), '');
    final message = Uri.encodeComponent(
      'مرحباً، أحتاج مساعدة بخصوص الطلب #${widget.order.number}',
    );

    final whatsappUri = Uri.parse('https://wa.me/$digitsOnly?text=$message');
    final telUri = Uri.parse('tel:$rawPhone');

    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('رقم التواصل مع المتجر: $rawPhone')),
      );
    }
  }

  Future<void> _openCancelSheet(CancelMode mode) async {
    final result = await CancelOrderSheet.show(
      context,
      order: widget.order,
      mode: mode,
    );

    if (!mounted || result == null) return;

    if (result.updatedOrder != null) {
      ref.read(ordersRefreshTickProvider.notifier).bump();

      widget.onOrderUpdated?.call(result.updatedOrder!);
      return;
    }

    // عند حدوث CANNOT_CANCEL أو CANCEL_REQUEST_EXISTS نُحدّث تفاصيل الطلب من المستودع
    if (result.shouldRefresh) {
      try {
        final fresh = await ref
            .read(ordersRepositoryProvider)
            .getOrderById(widget.order.id);
        if (mounted) {
          ref.read(ordersRefreshTickProvider.notifier).bump();

          widget.onOrderUpdated?.call(fresh);
        }
      } catch (_) {}
    }
  }

  Future<void> _handleReorder() async {
    if (widget.order.items.isEmpty) return;
    setState(() => _isBusy = true);
    try {
      final cartController = ref.read(cartControllerProvider);
      for (final item in widget.order.items) {
        await cartController.addItem(item.variantId, item.quantity);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تمت إضافة منتجات الطلب إلى السلة')),
      );
      context.go(AppRouter.cart);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cancelReq = widget.order.cancelRequest;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cancelReq != null) ...[
          _CancelRequestBanner(cancelRequest: cancelReq),
          const SizedBox(height: 12),
        ],

        if (widget.order.canRate && widget.onRate != null) ...[
          ElevatedButton.icon(
            onPressed: _isBusy ? null : widget.onRate,
            icon: const Icon(Icons.star_outline_rounded),
            label: const Text(
              'قيّم المنتجات',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0077B6),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        if (_canReorder && widget.order.items.isNotEmpty) ...[
          ElevatedButton.icon(
            onPressed: _isBusy ? null : _handleReorder,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text(
              'إعادة الطلب',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0077B6),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // نمط الإلغاء المباشر (CancelMode.direct)
        if (widget.order.canCancel) ...[
          OutlinedButton.icon(
            onPressed: _isBusy
                ? null
                : () => _openCancelSheet(CancelMode.direct),
            icon: const Icon(Icons.cancel_outlined, size: 18),
            label: const Text(
              'إلغاء الطلب',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFD32F2F),
              side: const BorderSide(color: Color(0xFFD32F2F)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // نمط طلب الإلغاء للإدارة (CancelMode.request)
        if (widget.order.canRequestCancel) ...[
          OutlinedButton.icon(
            onPressed: _isBusy
                ? null
                : () => _openCancelSheet(CancelMode.request),
            icon: const Icon(Icons.report_gmailerrorred_outlined, size: 18),
            label: const Text(
              'طلب إلغاء',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB45309),
              side: const BorderSide(color: Color(0xFFD97706)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        OutlinedButton.icon(
          onPressed: _contactStore,
          icon: const Icon(Icons.support_agent_outlined, size: 20),
          label: const Text(
            'تواصل معنا',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF0077B6),
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFD0E1ED)),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}

class _CancelRequestBanner extends StatelessWidget {
  final CancelRequest cancelRequest;

  const _CancelRequestBanner({required this.cancelRequest});

  @override
  Widget build(BuildContext context) {
    final isPending =
        cancelRequest.status.toLowerCase() == 'pending' ||
        cancelRequest.status == 'معلق';
    final isApproved =
        cancelRequest.status.toLowerCase() == 'approved' ||
        cancelRequest.status == 'مقبول';

    final bgColor = isPending
        ? const Color(0xFFFFFBEB)
        : (isApproved ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE));
    final borderColor = isPending
        ? const Color(0xFFFDE68A)
        : (isApproved ? const Color(0xFFC8E6C9) : const Color(0xFFFFCDD2));
    final textColor = isPending
        ? const Color(0xFFB45309)
        : (isApproved ? const Color(0xFF2E7D32) : const Color(0xFFC62828));

    final headline = isPending
        ? 'طلب الإلغاء قيد المراجعة'
        : (isApproved
              ? 'تمت الموافقة على طلب الإلغاء'
              : 'تم رفض طلب الإلغاء من الإدارة');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                headline,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isPending
                    ? Icons.hourglass_top_rounded
                    : (isApproved
                          ? Icons.check_circle_outline
                          : Icons.cancel_outlined),
                color: textColor,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'السبب: ${cancelRequest.reason}',
            style: TextStyle(fontSize: 12, color: textColor),
            textAlign: TextAlign.right,
          ),
          if (cancelRequest.adminNote != null &&
              cancelRequest.adminNote!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'ملاحظة الإدارة: ${cancelRequest.adminNote}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
              textAlign: TextAlign.right,
            ),
          ],
        ],
      ),
    );
  }
}
