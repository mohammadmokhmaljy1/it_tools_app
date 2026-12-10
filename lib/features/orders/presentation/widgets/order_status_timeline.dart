import 'package:flutter/material.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_status.dart';

class OrderStatusTimeline extends StatelessWidget {
  final OrderStatus status;
  final DeliveryMethod deliveryMethod;
  final List<OrderTimelineStep> timeline;
  final DateTime createdAt;

  const OrderStatusTimeline({
    super.key,
    required this.status,
    required this.deliveryMethod,
    required this.timeline,
    required this.createdAt,
  });

  bool get _isTerminalError =>
      status == OrderStatus.cancelled ||
      status == OrderStatus.refused ||
      status == OrderStatus.returned;

  (Color bg, Color text) _badgeColors() {
    if (_isTerminalError) {
      return (const Color(0xFFFFEBEE), const Color(0xFFD32F2F));
    }
    if (status == OrderStatus.completed) {
      return (const Color(0xFFE8F5E9), const Color(0xFF388E3C));
    }
    return (const Color(0xFFE3F2FD), const Color(0xFF1976D2));
  }

  String _statusNote() {
    return switch (status) {
      OrderStatus.newOrder =>
        'تم استلام طلبك بنجاح وهو بانتظار المراجعة والتأكيد.',
      OrderStatus.confirmed =>
        'تم تأكيد طلبك وجارٍ تجهيزه. يمكنك إرسال طلب إلغاء قبل خروجه للتوصيل.',
      OrderStatus.outForDelivery =>
        'طلبك الآن مع مندوب التوصيل وفي طريقه إليك.',
      OrderStatus.readyForPickup =>
        'طلبك جاهز للاستلام من المتجر خلال ساعات العمل الرسمية.',
      OrderStatus.completed => 'تم تسليم طلبك بنجاح. نتمنى لك تجربة رائعة!',
      OrderStatus.cancelled =>
        'تم إلغاء هذا الطلب. يمكنك إعادة طلبه في أي وقت.',
      OrderStatus.refused => 'تعذّر إتمام الطلب وتم رفضه من قِبل الإدارة.',
      OrderStatus.returned => 'تم إرجاع الطلب وإغلاق عملية التوصيل.',
    };
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return '';
    final hour12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'م' : 'ص';
    return '${dt.year}/${dt.month}/${dt.day} · $hour12:$minute $period';
  }

  List<_TimelineNodeData> _buildNodes() {
    // بناء المراحل الأساسية حسب طريقة الاستلام (شحن أم استلام من المتجر)
    final expectedStatuses = deliveryMethod == DeliveryMethod.pickup
        ? const [
            OrderStatus.newOrder,
            OrderStatus.confirmed,
            OrderStatus.readyForPickup,
            OrderStatus.completed,
          ]
        : const [
            OrderStatus.newOrder,
            OrderStatus.confirmed,
            OrderStatus.outForDelivery,
            OrderStatus.completed,
          ];

    final timelineMap = {for (final step in timeline) step.status: step};
    final nodes = <_TimelineNodeData>[];

    if (_isTerminalError) {
      // في حالة الإلغاء / الرفض / المرتجع: نعرض المراحل المكتملة ثم نقطة التوقف الحمراء
      for (final st in expectedStatuses) {
        final matched = timelineMap[st];
        if (matched != null && matched.isCompleted) {
          nodes.add(
            _TimelineNodeData(
              title: matched.title.isNotEmpty ? matched.title : st.arabicLabel,
              subtitle: _formatDateTime(matched.timestamp),
              isCompleted: true,
              isCurrent: false,
              isErrorStop: false,
            ),
          );
        }
      }
      if (nodes.isEmpty) {
        nodes.add(
          _TimelineNodeData(
            title: OrderStatus.newOrder.arabicLabel,
            subtitle: _formatDateTime(createdAt),
            isCompleted: true,
            isCurrent: false,
            isErrorStop: false,
          ),
        );
      }
      final terminalStep = timelineMap[status];
      nodes.add(
        _TimelineNodeData(
          title: terminalStep?.title.isNotEmpty == true
              ? terminalStep!.title
              : status.arabicLabel,
          subtitle: _formatDateTime(terminalStep?.timestamp),
          isCompleted: false,
          isCurrent: true,
          isErrorStop: true,
        ),
      );
      return nodes;
    }

    // الحالة الطبيعية
    final activeIndex = expectedStatuses.indexOf(status);
    for (int i = 0; i < expectedStatuses.length; i++) {
      final st = expectedStatuses[i];
      final matched = timelineMap[st];
      final isDone = matched?.isCompleted ?? (activeIndex >= i);
      final isCurrent = status == st;
      final timestamp =
          matched?.timestamp ?? (st == OrderStatus.newOrder ? createdAt : null);

      nodes.add(
        _TimelineNodeData(
          title: matched?.title.isNotEmpty == true
              ? matched!.title
              : st.arabicLabel,
          subtitle: isDone ? _formatDateTime(timestamp) : '',
          isCompleted: isDone,
          isCurrent: isCurrent,
          isErrorStop: false,
        ),
      );
    }
    return nodes;
  }

  @override
  Widget build(BuildContext context) {
    final (badgeBg, badgeText) = _badgeColors();
    final nodes = _buildNodes();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2EEF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status.arabicLabel,
                  style: TextStyle(
                    color: badgeText,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Text(
                'حالة الطلب',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // الخط الزمني العمودي
          for (int i = 0; i < nodes.length; i++)
            _TimelineStepRow(
              node: nodes[i],
              hasLine: i < nodes.length - 1,
              nextIsError: i + 1 < nodes.length && nodes[i + 1].isErrorStop,
            ),

          // مربع ملاحظة الحالة
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _isTerminalError
                  ? const Color(0xFFFFEBEE)
                  : const Color(0xFFF4FBFF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isTerminalError
                    ? const Color(0xFFFFCDD2)
                    : const Color(0xFFD0E1ED),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _statusNote(),
                    style: TextStyle(
                      fontSize: 12,
                      color: _isTerminalError
                          ? const Color(0xFFB71C1C)
                          : const Color(0xFF0F4C81),
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _isTerminalError ? Icons.error_outline : Icons.info_outline,
                  color: _isTerminalError
                      ? const Color(0xFFD32F2F)
                      : const Color(0xFF0077B6),
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineNodeData {
  final String title;
  final String subtitle;
  final bool isCompleted;
  final bool isCurrent;
  final bool isErrorStop;

  const _TimelineNodeData({
    required this.title,
    required this.subtitle,
    required this.isCompleted,
    required this.isCurrent,
    required this.isErrorStop,
  });
}

class _TimelineStepRow extends StatelessWidget {
  final _TimelineNodeData node;
  final bool hasLine;
  final bool nextIsError;

  const _TimelineStepRow({
    required this.node,
    required this.hasLine,
    required this.nextIsError,
  });

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF0077B6);
    const errorRed = Color(0xFFD32F2F);

    final activeColor = node.isErrorStop ? errorRed : primaryBlue;
    final lineColor = nextIsError
        ? errorRed
        : (node.isCompleted ? primaryBlue : Colors.grey.shade300);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                node.title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: (node.isCurrent || node.isCompleted)
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: node.isErrorStop
                      ? errorRed
                      : ((node.isCurrent || node.isCompleted)
                            ? Colors.black87
                            : Colors.grey),
                ),
              ),
              if (node.subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  node.subtitle,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: (node.isCurrent || node.isCompleted)
                      ? activeColor
                      : Colors.grey.shade300,
                  width: 2,
                ),
                color: node.isErrorStop
                    ? errorRed
                    : (node.isCurrent
                          ? Colors.white
                          : (node.isCompleted ? primaryBlue : Colors.white)),
              ),
              child: node.isErrorStop
                  ? const Icon(Icons.close, size: 13, color: Colors.white)
                  : (node.isCurrent
                        ? Center(
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: primaryBlue,
                              ),
                            ),
                          )
                        : (node.isCompleted
                              ? const Icon(
                                  Icons.check,
                                  size: 12,
                                  color: Colors.white,
                                )
                              : null)),
            ),
            if (hasLine) Container(width: 2, height: 28, color: lineColor),
          ],
        ),
      ],
    );
  }
}
