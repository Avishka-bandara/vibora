import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import 'glass_container.dart';

/// Reusable glass text field with quick Paste and Clear actions
class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onPaste;
  final VoidCallback? onClear;
  final bool showPasteAction;
  final bool showClearAction;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool autofocus;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.onChanged,
    this.onSubmitted,
    this.onPaste,
    this.onClear,
    this.showPasteAction = true,
    this.showClearAction = true,
    this.keyboardType = TextInputType.url,
    this.textInputAction = TextInputAction.done,
    this.autofocus = false,
  });

  Future<void> _handlePaste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && data!.text!.isNotEmpty) {
      controller.text = data.text!.trim();
      onChanged?.call(controller.text);
      onPaste?.call();
    }
  }

  void _handleClear() {
    controller.clear();
    onChanged?.call('');
    onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final hasText = value.text.isNotEmpty;

        return GlassContainer(
          borderRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          color: AppColors.glassSurface,
          borderColor: hasText ? AppColors.primary.withOpacity(0.4) : AppColors.glassBorder,
          child: Row(
            children: [
              if (prefixIcon != null) ...[
                Icon(
                  prefixIcon,
                  size: 20,
                  color: hasText ? AppColors.primary : AppColors.textMuted,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: autofocus,
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                  cursorColor: AppColors.primary,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    isDense: true,
                  ),
                ),
              ),
              if (hasText && showClearAction) ...[
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: AppColors.textMuted,
                  splashRadius: 18,
                  onPressed: _handleClear,
                  tooltip: 'Clear',
                ),
              ],
              if (!hasText && showPasteAction) ...[
                TextButton.icon(
                  onPressed: _handlePaste,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    backgroundColor: AppColors.primary.withOpacity(0.12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
                    ),
                  ),
                  icon: const Icon(Icons.content_paste_rounded, size: 14, color: AppColors.primary),
                  label: Text(
                    'Paste',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
