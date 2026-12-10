import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:it_tools_app/features/auth/presentation/providers/auth_controller.dart';
import 'package:it_tools_app/features/auth/presentation/providers/auth_providers.dart';

/// الغرض من شاشة الـ OTP: إما تأكيد البريد بعد التسجيل أو استعادة كلمة المرور
enum OtpPurpose { verifyEmail, resetPassword }

class EmailOtpPage extends ConsumerStatefulWidget {
  final String email;
  final OtpPurpose purpose;
  final String? returnTo;

  const EmailOtpPage({
    super.key,
    required this.email,
    this.purpose = OtpPurpose.verifyEmail,
    this.returnTo,
  });

  @override
  ConsumerState<EmailOtpPage> createState() => _EmailOtpPageState();
}

class _EmailOtpPageState extends ConsumerState<EmailOtpPage> {
  static const int _initialSeconds = 60;

  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  Timer? _timer;
  int _secondsRemaining = _initialSeconds;
  bool _isVerifying = false;
  bool _isResending = false;
  bool _hasInvalidOtpError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  /// بدء عدّاد الـ 60 ثانية التنازلي
  void _startCountdown() {
    _timer?.cancel();
    setState(() {
      _secondsRemaining = _initialSeconds;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          _secondsRemaining = 0;
        });
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  @override
  void dispose() {
    // إلغاء المؤقت ضروري جداً لمنع تسريب الذاكرة (Memory Leak)
    _timer?.cancel();
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _currentOtp => _controllers.map((c) => c.text).join();

  String get _formattedTime {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// إظهار رسالة Toast خفيفة وعائمة
  void _showToast(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, textAlign: TextAlign.center),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError
              ? Colors.red.shade700
              : Colors.green.shade700,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  /// معالجة الكتابة أو اللصق من الحافظة في أي خانة
  void _handleBoxChanged(int index, String value) {
    if (_hasInvalidOtpError || _errorMessage != null) {
      setState(() {
        _hasInvalidOtpError = false;
        _errorMessage = null;
      });
    }

    // 1. حالة اللصق من الحافظة (أكثر من رقم واحد)
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length > 1) {
      final take = digitsOnly.length > 6 ? 6 : digitsOnly.length;
      for (int i = 0; i < 6; i++) {
        _controllers[i].text = i < take ? digitsOnly[i] : '';
      }
      if (take == 6) {
        _focusNodes[5].unfocus();
        _verifyOtp();
      } else {
        _focusNodes[take].requestFocus();
      }
      setState(() {});
      return;
    }

    // 2. حالة الكتابة العادية لرقم واحد
    if (digitsOnly.isNotEmpty) {
      _controllers[index].text = digitsOnly;
      _controllers[index].selection = const TextSelection.collapsed(offset: 1);

      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }

      // التحقق التلقائي بمجرد اكتمال 6 أرقام
      if (_currentOtp.length == 6) {
        _verifyOtp();
      }
    } else if (value.isEmpty && index > 0) {
      // الرجوع للخانة السابقة عند الحذف
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verifyOtp() async {
    final code = _currentOtp;
    if (code.length != 6 || _isVerifying) return;

    // إذا كان الغرض استعادة كلمة المرور، نعيد الرمز للشاشة التالية/السابقة
    if (widget.purpose == OtpPurpose.resetPassword) {
      if (mounted) {
        Navigator.pop(context, code);
      }
      return;
    }

    setState(() {
      _isVerifying = true;
      _hasInvalidOtpError = false;
      _errorMessage = null;
    });

    final result = await ref
        .read(authControllerProvider.notifier)
        .verifyEmail(email: widget.email, code: code);

    if (!mounted) return;
    setState(() => _isVerifying = false);

    switch (result) {
      case Success<AuthSession>():
        _showToast('تم تأكيد بريدك');
        final target = widget.returnTo;
        if (target != null && target.isNotEmpty) {
          context.go(target);
        } else {
          context.go(AppRouter.home);
        }

      case Error<AuthSession>(:final failure):
        final codeStr = failure.code ?? '';
        if (codeStr == 'OTP_EXPIRED') {
          setState(() {
            _hasInvalidOtpError = true;
            _errorMessage = 'انتهت صلاحية الرمز (10 دقائق)';
          });
        } else if (codeStr == 'OTP_TOO_MANY_ATTEMPTS') {
          setState(() {
            _hasInvalidOtpError = true;
            _errorMessage = 'تجاوزت الحد المسموح للمحاولات، اطلب رمزاً جديداً';
          });
        } else {
          // يشمل INVALID_OTP
          setState(() {
            _hasInvalidOtpError = true;
            _errorMessage = failure.message.isNotEmpty
                ? failure.message
                : 'رمز التحقق غير صحيح';
          });
        }
    }
  }

  Future<void> _resendCode() async {
    if (_secondsRemaining > 0 || _isResending) return;

    setState(() {
      _isResending = true;
      _hasInvalidOtpError = false;
      _errorMessage = null;
    });

    final result = await ref.read(resendCodeUseCaseProvider)(
      email: widget.email,
    );

    if (!mounted) return;
    setState(() => _isResending = false);

    switch (result) {
      case Success<void>():
        for (final c in _controllers) {
          c.clear();
        }
        _focusNodes[0].requestFocus();
        _startCountdown();
        _showToast('تم إرسال رمز جديد إلى بريدك');

      case Error<void>(:final failure):
        final codeStr = failure.code ?? '';
        if (codeStr == 'OTP_RESEND_TOO_SOON') {
          _showToast('يرجى الانتظار قبل إعادة إرسال الرمز', isError: true);
        } else if (codeStr == 'OTP_TOO_MANY_ATTEMPTS') {
          _showToast('تجاوزت الحد المسموح لإعادة الإرسال', isError: true);
        } else {
          _showToast(failure.message, isError: true);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canResend = _secondsRemaining == 0 && !_isResending;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_forward_ios,
            color: Colors.black87,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.mail_outline,
                  color: Color(0xFF0077B6),
                  size: 36,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'تحقق من بريدك الإلكتروني',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'أرسلنا رمزاً من 6 أرقام إلى\n${widget.email}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // ست خانات باتجاه LTR
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: List.generate(6, (index) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _OTPBox(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          hasError: _hasInvalidOtpError,
                          onChanged: (val) => _handleBoxChanged(index, val),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              // عدّاد 60 ثانية + زر إعادة الإرسال
              if (!canResend)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formattedTime,
                      style: const TextStyle(
                        color: Color(0xFF0077B6),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'إعادة إرسال الرمز بعد',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                )
              else
                TextButton(
                  onPressed: _resendCode,
                  child: const Text(
                    'إعادة الإرسال',
                    style: TextStyle(
                      color: Color(0xFF0077B6),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isVerifying ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0077B6),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: _isVerifying
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'تأكيد',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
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
}

/// ويدجت الخانة الواحدة (OTPBox) بحدود تتلون بالأحمر عند الخطأ
class _OTPBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final ValueChanged onChanged;
  const _OTPBox({
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    final borderColor = hasError
        ? Colors.red.shade600
        : const Color(0xFFB3E5FC);
    final focusedColor = hasError
        ? Colors.red.shade700
        : const Color(0xFF0077B6);
    return SizedBox(
      height: 55,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: hasError ? Colors.red.shade700 : const Color(0xFF0077B6),
        ),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: borderColor, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: focusedColor, width: 2),
          ),
          filled: true,
          fillColor: hasError ? Colors.red.shade50 : const Color(0xFFF1F8FF),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
