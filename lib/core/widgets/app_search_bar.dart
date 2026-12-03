import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import 'package:it_tools_app/core/config/app_router.dart';
import 'package:it_tools_app/core/theme/app_colors.dart';
import 'package:it_tools_app/core/theme/app_radius.dart';
import 'package:it_tools_app/core/theme/app_spacing.dart';
import 'package:it_tools_app/core/theme/app_text_styles.dart';

class AppSearchBar extends StatefulWidget {
  final TextEditingController? controller;
  final String hint;
  final bool readOnly;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;

  const AppSearchBar({
    super.key,
    this.controller,
    this.hint = 'ابحث عن منتج، ماركة أو قسم...',
    this.readOnly = false,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
  });

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  late final TextEditingController _internalController;
  late bool _ownsController;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _internalController = TextEditingController();
    _effectiveController.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant AppSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internalController).removeListener(
        _onTextChanged,
      );
      _ownsController = widget.controller == null;
      _effectiveController.addListener(_onTextChanged);
    }
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_onTextChanged);
    if (_ownsController) {
      _internalController.dispose();
    }
    super.dispose();
  }

  void _handleClear() {
    _effectiveController.clear();
    widget.onChanged?.call('');
  }

  void _handleReadOnlyTap() {
    if (widget.onTap != null) {
      widget.onTap!();
      return;
    }
    context.push(AppRouter.search);
  }

  @override
  Widget build(BuildContext context) {
    final bool hasText = _effectiveController.text.isNotEmpty;

    return SizedBox(
      height: 48,
      child: TextField(
        controller: _effectiveController,
        readOnly: widget.readOnly,
        autofocus: !widget.readOnly && widget.autofocus,
        onTap: widget.readOnly ? _handleReadOnlyTap : widget.onTap,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        textInputAction: TextInputAction.search,
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textTertiary,
          ),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          prefixIcon: const Icon(
            Iconsax.search_normal_1,
            size: 20,
            color: AppColors.textSecondary,
          ),
          suffixIcon: !widget.readOnly && hasText
              ? IconButton(
                  onPressed: _handleClear,
                  tooltip: 'مسح البحث',
                  icon: const Icon(
                    Iconsax.close_circle,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(color: AppColors.borderDefault),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(color: AppColors.borderDefault),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: const BorderSide(
              color: AppColors.borderFocus,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
