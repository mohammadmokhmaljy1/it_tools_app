import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';
import 'package:it_tools_app/features/orders/presentation/models/order_preview.dart';
import 'package:it_tools_app/features/orders/presentation/widgets/order_actions_section.dart';
import 'package:it_tools_app/features/orders/presentation/widgets/order_status_timeline.dart';

class OrderDetailsPage extends ConsumerStatefulWidget {
  const OrderDetailsPage({
    super.key,
    required this.order,
    this.domainOrder,
    this.onRate,
  });

  final OrderPreview order;
  final Order? domainOrder;
  final VoidCallback? onRate;

  @override
  ConsumerState<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends ConsumerState<OrderDetailsPage> {
  Order? _currentDomainOrder;

  @override
  void initState() {
    super.initState();
    _currentDomainOrder = widget.domainOrder;
  }

  Order _effectiveOrder() {
    if (_currentDomainOrder != null) return _currentDomainOrder!;

    // تحويل المعاينة الاحتياطية إلى كيان Order متكامل عند عدم تمرير domainOrder
    final status = switch (widget.order) {
      OrderPreview.newOrder => OrderStatus.newOrder,
      OrderPreview.shipping => OrderStatus.outForDelivery,
      OrderPreview.completed => OrderStatus.completed,
      OrderPreview.cancelled => OrderStatus.cancelled,
    };

    return Order(
      id: widget.order.id,
      number: widget.order.id.replaceFirst('IT-2026-', ''),
      status: status,
      timeline: const [],
      items: [
        for (int i = 0; i < orderPreviewProducts.length; i++)
          OrderItem(
            productId: 'prod-$i',
            variantId: 'var-$i',
            productName: orderPreviewProducts[i].name,
            variantLabel: 'افتراضي',
            imageUrl: orderPreviewProducts[i].assetPath,
            unitPrice: 43.23,
            quantity: 1,
          ),
      ],
      deliveryMethod: DeliveryMethod.shipping,
      address: const Address(
        id: 'addr-preview',
        label: 'المنزل',
        governorateId: 'aleppo',
        governorateName: 'حلب',
        details: 'الفرقان · شارع الجامعة',
        phone: '0900000000',
      ),
      paymentCurrency: PaymentCurrency.usd,
      totals: const OrderTotals(
        subtotal: 106.60,
        offersDiscount: 23.13,
        shippingFee: 3.00,
        totalUsd: 86.47,
      ),
      exchangeRate: 13000,
      totalSyp: 1124110,
      canCancel: status == OrderStatus.newOrder,
      canRequestCancel: status == OrderStatus.confirmed,
      canRate: status == OrderStatus.completed,
      createdAt: DateTime(2026, 11, 10, 13, 40),
    );
  }

  String _usd(double value) => '\$${value.toStringAsFixed(2)}';

  String _syp(double value) {
    final rounded = value.round().toString();
    final formatted = rounded.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$formatted ل.س';
  }

  @override
  Widget build(BuildContext context) {
    final order = _effectiveOrder();
    final totals = order.totals;
    final isSyp = order.paymentCurrency == PaymentCurrency.syp;
    final addressText = order.address == null
        ? 'استلام مباشر من المتجر'
        : '${order.address!.governorateName} · ${order.address!.details}';

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4FBFF),
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          'طلب #${order.number}',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: InkWell(
                onTap: () => Navigator.pop(context),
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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. الخط الزمني العمودي للحالة وملاحظتها
              OrderStatusTimeline(
                status: order.status,
                deliveryMethod: order.deliveryMethod,
                timeline: order.timeline,
                createdAt: order.createdAt,
              ),

              const SizedBox(height: 16),

              // 2. المنتجات من لقطة الطلب (BR-23)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2EEF5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'المنتجات (${order.items.length})',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final (index, item) in order.items.indexed) ...[
                      if (index > 0)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(color: Color(0xFFF1F5F9)),
                        ),
                      _OrderSnapshotItemRow(
                        item: item,
                        formattedPrice: _usd(item.lineTotal),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 3. التوصيل والدفع + الملخص المالي (مع دعم SYP وسعر الصرف المثبّت)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2EEF5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'التوصيل والدفع',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(
                      label: 'طريقة الاستلام',
                      value: order.deliveryMethod.arabicLabel,
                    ),
                    if (order.deliveryMethod == DeliveryMethod.shipping) ...[
                      const SizedBox(height: 8),
                      _InfoRow(label: 'العنوان', value: addressText),
                    ],
                    const SizedBox(height: 8),
                    _InfoRow(
                      label: 'الدفع',
                      value:
                          'عند الاستلام · ${order.paymentCurrency.arabicLabel}',
                    ),
                    if (isSyp) ...[
                      const SizedBox(height: 8),
                      _InfoRow(
                        label: 'سعر الصرف المثبّت',
                        value: '1 USD = ${_syp(order.exchangeRate)}',
                      ),
                    ],
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: Color(0xFFF1F5F9)),
                    ),
                    _FinancialRow(
                      label: 'المجموع الفرعي',
                      value: _usd(totals.subtotal),
                    ),
                    const SizedBox(height: 6),
                    _FinancialRow(
                      label: 'الخصومات',
                      value: _usd(
                        -(totals.offersDiscount + totals.couponDiscount),
                      ),
                      isGreen: true,
                    ),
                    const SizedBox(height: 6),
                    _FinancialRow(
                      label: 'التوصيل',
                      value: _usd(totals.shippingFee),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: Color(0xFFF1F5F9)),
                    ),
                    _FinancialRow(
                      label: 'الإجمالي',
                      value: isSyp
                          ? '${_syp(order.totalSyp)} (${_usd(totals.totalUsd)})'
                          : _usd(totals.totalUsd),
                      isBold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // 4. أزرار الإجراءات والتواصل حسب الأعلام (Flags)
              OrderActionsSection(
                order: order,
                onRate: widget.onRate,
                onOrderUpdated: (updated) {
                  setState(() => _currentDomainOrder = updated);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderSnapshotItemRow extends StatelessWidget {
  final OrderItem item;
  final String formattedPrice;
  const _OrderSnapshotItemRow({
    required this.item,
    required this.formattedPrice,
  });
  @override
  Widget build(BuildContext context) {
    final isNetwork =
        item.imageUrl.startsWith('http://') ||
        item.imageUrl.startsWith('https://');
    return Row(
      children: [
        Text(
          formattedPrice,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const Spacer(),
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                item.productName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${item.variantLabel} · ${item.quantity} ×',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image(
              image: isNetwork
                  ? NetworkImage(item.imageUrl) as ImageProvider
                  : AssetImage(item.imageUrl),
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.shopping_bag_outlined,
                size: 20,
                color: Colors.grey,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      ],
    );
  }
}

class _FinancialRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isGreen;
  final bool isBold;
  const _FinancialRow({
    required this.label,
    required this.value,
    this.isGreen = false,
    this.isBold = false,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 16 : 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: isGreen ? const Color(0xFF2E7D32) : Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 15 : 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? Colors.black87 : Colors.grey,
          ),
        ),
      ],
    );
  }
}
