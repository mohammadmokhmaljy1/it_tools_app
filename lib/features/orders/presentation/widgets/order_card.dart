import 'package:flutter/material.dart';
import 'package:it_tools_app/core/constants/app_assets.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;

  const OrderCard({super.key, required this.order, required this.onTap});

  (Color bg, Color text) _statusColors(OrderStatus status) {
    return switch (status) {
      OrderStatus.newOrder => (
        const Color(0xFFE3F2FD),
        const Color(0xFF1976D2),
      ),
      OrderStatus.confirmed ||
      OrderStatus.outForDelivery ||
      OrderStatus.readyForPickup ||
      OrderStatus.completed => (
        const Color(0xFFE8F5E9),
        const Color(0xFF388E3C),
      ),
      OrderStatus.cancelled || OrderStatus.refused || OrderStatus.returned => (
        const Color(0xFFFFEBEE),
        const Color(0xFFD32F2F),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (statusColor, textColor) = _statusColors(order.status);
    final itemsCount = order.items.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );
    final dateLabel =
        '${order.createdAt.year}/${order.createdAt.month}/${order.createdAt.day} - $itemsCount منتجات';
    final total = '\$${order.totals.totalUsd.toStringAsFixed(2)}';

    final thumbs = order.items.isEmpty
        ? const [
            AppAssets.productMouse,
            AppAssets.productKeyboard,
            AppAssets.productHeadset,
          ]
        : order.items.take(3).map((e) => e.imageUrl).toList(growable: false);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      order.status.arabicLabel,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    'طلب #${order.number}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  dateLabel,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (int i = 0; i < thumbs.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    _ProductThumbnail(assetPath: thumbs[i]),
                  ],
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, color: Color(0xFFF1F5F9)),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.arrow_back_ios,
                        size: 14,
                        color: Color(0xFF0077B6),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'التفاصيل',
                        style: TextStyle(
                          color: Color(0xFF0077B6),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        total,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'الإجمالي:',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductThumbnail extends StatelessWidget {
  final String assetPath;

  const _ProductThumbnail({required this.assetPath});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.shopping_bag_outlined,
              size: 24,
              color: Colors.grey,
            );
          },
        ),
      ),
    );
  }
}
