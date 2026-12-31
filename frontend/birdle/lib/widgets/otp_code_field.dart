import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_theme.dart';
import '../core/utils/validators.dart';

/// 4-digit SMS OTP input displayed left-to-right inside an RTL Arabic screen.
///
/// Supports typing, automatic focus advance, pasting a full code, and
/// Arabic-Indic digits (`٠-٩`).
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.onChanged,
    this.onCompleted,
    this.length = 4,
    this.errorText,
  });

  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final int length;
  final String? errorText;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  late final List<TextEditingController> _controllers =
      List.generate(widget.length, (_) => TextEditingController());
  late final List<FocusNode> _focusNodes =
      List.generate(widget.length, (_) => FocusNode());

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _currentCode => _controllers.map((c) => c.text).join();

  void _notifyCodeChanged() {
    final code = _currentCode;
    widget.onChanged(code);
    if (code.length == widget.length && widget.onCompleted != null) {
      widget.onCompleted!(code);
    }
  }

  void _handleChanged(int index, String rawValue) {
    final normalized = AppValidators.normalizeDigits(rawValue)
        .replaceAll(RegExp(r'\D'), '');

    if (normalized.isEmpty) {
      _controllers[index].clear();
      _notifyCodeChanged();
      return;
    }

    // Handle pasting multiple digits into any box.
    if (normalized.length > 1) {
      for (var i = 0; i < widget.length; i++) {
        _controllers[i].text = i < normalized.length ? normalized[i] : '';
      }
      final nextIndex = normalized.length >= widget.length
          ? widget.length - 1
          : normalized.length;
      _focusNodes[nextIndex].requestFocus();
      _notifyCodeChanged();
      return;
    }

    _controllers[index].value = TextEditingValue(
      text: normalized,
      selection: const TextSelection.collapsed(offset: 1),
    );

    if (index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else {
      _focusNodes[index].unfocus();
    }
    _notifyCodeChanged();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.length, (index) {
              return Flexible(
                child: Container(
                  width: 64,
                  height: 68,
                  margin: EdgeInsets.symmetric(
                    horizontal: widget.length <= 4 ? 7 : 4,
                  ),
                  child: Focus(
                    onKeyEvent: (node, event) {
                      if (event is KeyDownEvent &&
                          event.logicalKey == LogicalKeyboardKey.backspace &&
                          _controllers[index].text.isEmpty &&
                          index > 0) {
                        _focusNodes[index - 1].requestFocus();
                        _controllers[index - 1].clear();
                        _notifyCodeChanged();
                        return KeyEventResult.handled;
                      }
                      return KeyEventResult.ignored;
                    },
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: widget.length,
                      autofillHints: index == 0
                          ? const [AutofillHints.oneTimeCode]
                          : null,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]')),
                      ],
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: EdgeInsets.zero,
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          borderSide: BorderSide(
                            color: hasError
                                ? AppColors.error
                                : AppColors.border,
                            width: 1.4,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          borderSide: BorderSide(
                            color: hasError
                                ? AppColors.error
                                : AppColors.primary,
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (value) => _handleChanged(index, value),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 10),
          Text(
            widget.errorText!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.error,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
