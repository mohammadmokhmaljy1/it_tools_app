import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_tools_app/core/widgets/app_button.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';

enum CancelMode { direct, request }

class CancelOrderSheet extends ConsumerStatefulWidget {
  final Order order;
  final CancelMode mode;

  const CancelOrderSheet({super.key, required this.order, required this.mode});

  /// دالة مساعدة لفتح الـ BottomSheet وإرجاع الطلب المحدّث (أو طلب تحديث الشاشة)
  static Future<({Order? updatedOrder, bool shouldRefresh})?> show(
    BuildContext context, {
    required Order order,
    required CancelMode mode,
  }) {
    return showModalBottomSheet<({Order? updatedOrder, bool shouldRefresh})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CancelOrderSheet(order: order, mode: mode),
    );
  }

  @override
  ConsumerState<CancelOrderSheet> createState() => _CancelOrderSheetState();
}

class _CancelOrderSheetState extends ConsumerState<CancelOrderSheet> {
  static const String _otherOption = 'سبب آخر';

  static const List<String> _presetReasons = [
    'غيّرت رأيي',
    'طلبت بالغلط',
    'التوصيل متأخر',
    'لقيت سعر أفضل',
    _otherOption,
  ];

  final _formKey = GlobalKey<FormState>();
  final _otherController = TextEditingController();

  String _selectedReason = _presetReasons.first;
  bool _isSubmitting = false;

  bool get _isDirect => widget.mode == CancelMode.direct;
  bool get _isOtherSelected => _selectedReason == _otherOption;

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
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

  void _showToast(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textAlign: TextAlign.center),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError
              ? const Color(0xFFD32F2F)
              : const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (_isOtherSelected && !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final finalReason = _isOtherSelected
        ? _otherController.text.trim()
        : _selectedReason;

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(ordersRepositoryProvider);
      final Order updatedOrder;

      if (_isDirect) {
        updatedOrder = await repo.cancelOrder(
          widget.order.id,
          reason: finalReason,
        );
      } else {
        updatedOrder = await repo.requestCancel(
          widget.order.id,
          reason: finalReason,
        );
      }

      if (!mounted) return;

      // تحديث مزودات الطلبات لإعادة بناء الشاشات المرتبطة
      ref.invalidate(ordersRepositoryProvider);

      _showToast(_isDirect ? 'تم إلغاء الطلب' : 'أرسلنا طلب الإلغاء للإدارة');

      Navigator.pop(context, (updatedOrder: updatedOrder, shouldRefresh: true));
    } catch (error) {
      if (!mounted) return;
      final code = _extractErrorCode(error);

      if (code.contains('CANNOT_CANCEL') ||
          code.contains('CANCEL_REQUEST_NOT_ALLOWED')) {
        ref.invalidate(ordersRepositoryProvider);
        _showToast('تغيّرت حالة الطلب ولا يمكن إلغاؤه الآن', isError: true);
        Navigator.pop(context, (updatedOrder: null, shouldRefresh: true));
        return;
      }

      if (code.contains('CANCEL_REQUEST_EXISTS')) {
        ref.invalidate(ordersRepositoryProvider);
        _showToast(
          'يوجد طلب إلغاء مسبق قيد المراجعة لهذا الطلب',
          isError: true,
        );
        Navigator.pop(context, (updatedOrder: null, shouldRefresh: true));
        return;
      }

      setState(() => _isSubmitting = false);
      _showToast('حدث خطأ أثناء تنفيذ الطلب، حاول مرة أخرى', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isDirect
        ? 'إلغاء الطلب #${widget.order.number}'
        : 'طلب إلغاء الطلب #${widget.order.number}';

    final description = _isDirect
        ? 'طلبك ما زال جديداً، سيتم إلغاؤه مباشرةً واستعادة المنتجات.'
        : 'طلبك مؤكد وقيد التجهيز، لذلك سيُرسل طلب الإلغاء للإدارة للموافقة وسنُعلمك بالنتيجة.';

    final submitLabel = _isDirect ? 'تأكيد إلغاء الطلب' : 'إرسال طلب الإلغاء';

    return SafeArea(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 12,
          ),
          child: Form(
            key: _formKey,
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
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                const Text(
                  'سبب الإلغاء (إجباري)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                RadioGroup<String>(
                  groupValue: _selectedReason,
                  onChanged: (val) {
                    if (val != null && !_isSubmitting) {
                      setState(() => _selectedReason = val);
                    }
                  },
                  child: Column(
                    children: [
                      for (final reason in _presetReasons)
                        RadioListTile<String>(
                          title: Text(
                            reason,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                          value: reason,
                          activeColor: const Color(0xFF0077B6),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                    ],
                  ),
                ),
                if (_isOtherSelected) ...[
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _otherController,
                    maxLines: 3,
                    minLines: 2,
                    enabled: !_isSubmitting,
                    decoration: InputDecoration(
                      hintText:
                          'اكتب سبب الإلغاء بالتفصيل (10 أحرف على الأقل)...',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF0077B6),
                          width: 1.5,
                        ),
                      ),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) {
                        return 'يرجى كتابة سبب الإلغاء';
                      }
                      if (text.length < 10) {
                        return 'يجب أن يكون السبب 10 أحرف على الأقل';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'تراجع',
                        type: AppButtonType.outline,
                        expand: true,
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: AppButton(
                        label: submitLabel,
                        type: AppButtonType.accent,
                        isLoading: _isSubmitting,
                        expand: true,
                        onPressed: _submit,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
