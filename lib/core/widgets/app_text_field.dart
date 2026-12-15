import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_radius.dart';
import 'package:it_tools_app/core/theme/app_spacing.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

class AppTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final String? errorText;
  final Widget? prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final bool isPassword;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final int maxLines;

  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.errorText,
    this.prefixIcon,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.enabled = true,
    this.isPassword = false,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.maxLines = 1,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPassword != widget.isPassword) {
      _obscureText = widget.isPassword;
    }
  }

  bool get _forcesLtr {
    return widget.keyboardType == TextInputType.emailAddress ||
        widget.keyboardType == TextInputType.phone;
  }

  OutlineInputBorder _buildBorder(Color color, {double width = 1.2}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasExplicitError =
        widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null && widget.label!.isNotEmpty) ...[
          Text(
            widget.label!,
            style: AppTextStyles.bodyMedium.copyWith(
              color: widget.enabled
                  ? AppColors.textPrimary
                  : AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          enabled: widget.enabled,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          obscureText: widget.isPassword ? _obscureText : false,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          textDirection: _forcesLtr ? TextDirection.ltr : null,
          style: AppTextStyles.bodyMedium.copyWith(
            color: widget.enabled
                ? AppColors.textPrimary
                : AppColors.textTertiary,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            errorText: widget.errorText,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textTertiary,
            ),
            errorStyle: AppTextStyles.caption.copyWith(color: AppColors.danger),
            filled: true,
            fillColor: widget.enabled ? AppColors.surface : AppColors.subtle,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 4,
            ),
            prefixIcon: widget.prefixIcon,
            suffixIcon: widget.isPassword
                ? IconButton(
                    onPressed: widget.enabled
                        ? () => setState(() => _obscureText = !_obscureText)
                        : null,
                    tooltip: _obscureText
                        ? 'إظهار كلمة المرور'
                        : 'إخفاء كلمة المرور',
                    icon: Icon(
                      _obscureText ? Iconsax.eye : Iconsax.eye_slash,
                      size: 20,
                      color: AppColors.textSecondary,
                    ),
                  )
                : null,
            border: _buildBorder(
              hasExplicitError ? AppColors.danger : AppColors.borderDefault,
            ),
            enabledBorder: _buildBorder(
              hasExplicitError ? AppColors.danger : AppColors.borderDefault,
            ),
            focusedBorder: _buildBorder(
              hasExplicitError ? AppColors.danger : AppColors.borderFocus,
              width: 1.5,
            ),
            errorBorder: _buildBorder(AppColors.danger),
            focusedErrorBorder: _buildBorder(AppColors.danger, width: 1.5),
            disabledBorder: _buildBorder(AppColors.borderDefault),
          ),
        ),
      ],
    );
  }
}
